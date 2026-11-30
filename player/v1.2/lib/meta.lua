-- lib/meta.lua : track tags, file-name fallback, Latin-only text, tag cache
local _config = require("lib.config")
local LIST_DIR, MUSIC_DIR = _config.LIST_DIR, _config.MUSIC_DIR
local _util = require("lib.util")
local u32 = _util.u32

-- Title / artist / album come from the file tags (Ogg Vorbis comments, WAV LIST-INFO),
-- else from the file name ("Artist - Title.ogg"). Text is converted to what the CC font
-- can draw (Cyrillic is transliterated). Results are cached in meta.cache.
local META_FILE, META_VER = fs.combine(LIST_DIR, "meta.cache"), 1
local META = { files = {}, dirty = false }

local TR = {}
do
    local pairsList = {
        "а","a","б","b","в","v","г","g","д","d","е","e","ё","yo","ж","zh","з","z","и","i",
        "й","y","к","k","л","l","м","m","н","n","о","o","п","p","р","r","с","s","т","t",
        "у","u","ф","f","х","kh","ц","ts","ч","ch","ш","sh","щ","shch","ъ","","ы","y",
        "ь","","э","e","ю","yu","я","ya","і","i","ї","yi","є","ye","ґ","g",
        "А","A","Б","B","В","V","Г","G","Д","D","Е","E","Ё","Yo","Ж","Zh","З","Z","И","I",
        "Й","Y","К","K","Л","L","М","M","Н","N","О","O","П","P","Р","R","С","S","Т","T",
        "У","U","Ф","F","Х","Kh","Ц","Ts","Ч","Ch","Ш","Sh","Щ","Shch","Ъ","","Ы","Y",
        "Ь","","Э","E","Ю","Yu","Я","Ya","І","I","Ї","Yi","Є","Ye","Ґ","G",
        "‘","'","’","'","“",'"',"”",'"',"–","-","—","-","…","...","№","No",
    }
    for i = 1, #pairsList, 2 do TR[pairsList[i]] = pairsList[i + 1] end
end

-- UTF-8 text -> text the CC terminal can show
local function latin(s)
    s = s:gsub("%c", "")
    s = s:gsub("[\194-\244][\128-\191]*", function(ch)
        local r = TR[ch]
        if r then return r end
        if #ch == 2 then
            local cp = (ch:byte(1) - 192) * 64 + (ch:byte(2) - 128)
            if cp >= 160 and cp <= 255 then return string.char(cp) end -- Latin-1 letters
        end
        return "?"
    end)
    s = s:gsub("^%s+", "")
    s = s:gsub("%s+$", "")
    return s
end

-- Ogg Vorbis comments: the comment header is the 2nd packet, it may span several pages
local function oggTags(head)
    local bodies, pos, n = {}, 1, #head
    while pos + 26 <= n and head:sub(pos, pos + 3) == "OggS" do
        local nseg = head:byte(pos + 26)
        local size = 0
        for i = 1, nseg do size = size + (head:byte(pos + 26 + i) or 0) end
        local b0 = pos + 27 + nseg
        bodies[#bodies + 1] = head:sub(b0, b0 + size - 1)
        pos = b0 + size
        if pos > #head then break end
    end
    local data = table.concat(bodies)
    local p = data:find("\3vorbis", 1, true)
    if not p then return nil end
    local i = p + 7
    local vlen = u32(data, i)
    if not vlen then return nil end
    i = i + 4 + vlen
    local count = u32(data, i)
    if not count then return nil end
    i = i + 4
    local tags, rows = {}, {}
    for _ = 1, math.min(count, 256) do
        local len = u32(data, i)
        if not len or i + 3 + len > #data then break end
        if len <= 16384 then -- very large entries (usually embedded cover art) are skipped
            local k, v = data:sub(i + 4, i + 3 + len):match("^([^=]+)=(.*)$")
            if k then
                k = k:upper()
                tags[k] = v
                rows[#rows + 1] = { key = k, value = v }
            end
        end
        i = i + 4 + len
    end
    return tags, rows
end

-- WAV: LIST/INFO chunk. Known INFO IDs get readable names; unknown IDs are preserved.
local INFO_NAMES = {
    INAM = "TITLE", IART = "ARTIST", IPRD = "ALBUM", ICRD = "DATE",
    IGNR = "GENRE", ITRK = "TRACKNUMBER", ICMT = "COMMENT", ICOP = "COPYRIGHT",
    ISFT = "ENCODED_BY", IENG = "ENGINEER", IKEY = "KEYWORDS", ILYR = "LYRICS",
    IMED = "MEDIUM", IORG = "ORGANIZATION", ISBJ = "SUBJECT", IURL = "URL",
    ITCH = "TECHNICIAN",
}

-- WAV LIST/INFO: preserve every INFO field, including uncommon four-character IDs.
local function wavTags(head)
    if head:sub(1, 4) ~= "RIFF" or head:sub(9, 12) ~= "WAVE" then return nil end
    local tags, rows, pos = {}, {}, 13
    while pos + 7 <= #head do
        local id, len = head:sub(pos, pos + 3), u32(head, pos + 4)
        if not len or len < 0 then break end
        if id == "LIST" and head:sub(pos + 8, pos + 11) == "INFO" then
            local p, e = pos + 12, math.min(#head, pos + 7 + len)
            while p + 7 <= e do
                local sid, slen = head:sub(p, p + 3), u32(head, p + 4)
                if not slen or slen > e - p - 7 then break end
                local v = head:sub(p + 8, p + 7 + slen)
                local z = v:find("\0", 1, true)
                if z then v = v:sub(1, z - 1) end
                local key = INFO_NAMES[sid] or ("INFO_" .. sid)
                if v ~= "" then
                    tags[key] = v
                    rows[#rows + 1] = { key = key, value = v }
                end
                p = p + 8 + slen + (slen % 2)
            end
        end
        pos = pos + 8 + len + (len % 2)
    end
    return tags, rows
end

-- Read WAV LIST/INFO chunks by seeking through RIFF chunks. INFO is often
-- stored after the large "data" chunk, so a fixed-size file prefix misses it.
-- Audio payloads are skipped without being loaded into memory.
local function wavTagsFile(path, fileSize)
    local f = fs.open(path, "rb")
    if not f then return nil end
    local function close() pcall(f.close) end
    local ok, tags, rows = pcall(function()
        local riff = f.read(12)
        if not riff or riff:sub(1, 4) ~= "RIFF" or riff:sub(9, 12) ~= "WAVE" then
            return nil
        end
        local outTags, outRows = {}, {}
        local pos = 13 -- 1-based position of the next RIFF chunk header
        local limit = math.min(fileSize or 0, (u32(riff, 5) or 0) + 8)
        if limit < 13 then limit = fileSize or 0 end
        while pos + 7 <= limit do
            local seekOk = pcall(f.seek, "set", pos - 1)
            if not seekOk then break end
            local ch = f.read(8)
            if not ch or #ch < 8 then break end
            local id, len = ch:sub(1, 4), u32(ch, 5)
            if not len or len < 0 then break end
            local dataPos = pos + 8
            if id == "LIST" and len >= 4 and dataPos + 3 <= limit then
                local head = f.read(4)
                if head == "INFO" then
                    local amount = math.min(math.max(0, len - 4), 262144)
                    local body = f.read(amount) or ""
                    local p, e = 1, #body
                    while p + 7 <= e do
                        local sid, slen = body:sub(p, p + 3), u32(body, p + 4)
                        if not slen or slen > e - p - 7 then break end
                        local v = body:sub(p + 8, p + 7 + slen)
                        local z = v:find("\0", 1, true)
                        if z then v = v:sub(1, z - 1) end
                        local key = INFO_NAMES[sid] or ("INFO_" .. sid)
                        if v ~= "" then
                            outTags[key] = v
                            outRows[#outRows + 1] = { key = key, value = v }
                        end
                        p = p + 8 + slen + (slen % 2)
                    end
                end
            end
            local nextPos = dataPos + len + (len % 2)
            if nextPos <= pos then break end
            pos = nextPos
        end
        return outTags, outRows
    end)
    close()
    if not ok then return nil end
    return tags, rows
end

-- "01 - Artist - Title.ogg" -> artist, title  (artist is nil if there is no " - ")
local function nameParts(file)
    local n = file:gsub("%.%w+$", "")
    n = n:gsub("_", " ")
    n = n:gsub("^%d+%s*[%.%-]%s*", "")
    local a, t = n:match("^(.-)%s+%-%s+(.+)$")
    if a and a ~= "" and t ~= "" then return a, t end
    return nil, n
end

local function clean(v)
    if not v then return nil end
    v = latin(v)
    if v == "" then return nil end
    return v
end

local function readMeta(file)
    local path = fs.combine(MUSIC_DIR, file)
    local raw = {}
    local okSize, size = pcall(fs.getSize, path)
    pcall(function()
        local tags
        if file:lower():match("%.ogg$") then
            local f = fs.open(path, "rb")
            if not f then return end
            local head = f.read(65536)
            f.close()
            if head then tags = oggTags(head) end
        else
            tags = wavTagsFile(path, okSize and size or 0)
        end
        if tags then
            raw.title = tags.TITLE
            raw.artist = tags.ARTIST or tags.PERFORMER or tags.ALBUMARTIST
            raw.album = tags.ALBUM
        end
    end)
    local fnArtist, fnTitle = nameParts(file)
    return {
        size = okSize and size or 0,
        title = clean(raw.title) or clean(fnTitle) or file,
        artist = clean(raw.artist) or clean(fnArtist),
        album = clean(raw.album),
    }
end

local function loadMeta()
    if not fs.exists(META_FILE) then return end
    local f = fs.open(META_FILE, "r")
    if not f then return end
    local t = textutils.unserialize(f.readAll())
    f.close()
    if type(t) == "table" and t.v == META_VER and type(t.files) == "table" then
        META.files = t.files
    end
end

local function saveMeta()
    if not META.dirty then return end
    local f = fs.open(META_FILE, "w") -- may fail when the disk is full: the cache is optional
    if not f then return end
    pcall(f.write, textutils.serialize({ v = META_VER, files = META.files }))
    pcall(f.close)
    META.dirty = false
end

local function getMeta(file)
    local m = META.files[file]
    if not m then
        m = readMeta(file)
        META.files[file] = m
        META.dirty = true
    end
    return m
end

-- read tags of new / changed files; drops cache entries of deleted files
local function scanMeta(list)
    local present = {}
    for _, file in ipairs(list) do
        present[file] = true
        local m = META.files[file]
        local ok, size = pcall(fs.getSize, fs.combine(MUSIC_DIR, file))
        if not m or (ok and m.size ~= size) then
            META.files[file] = readMeta(file)
            META.dirty = true
        end
    end
    for file in pairs(META.files) do
        if not present[file] then META.files[file] = nil; META.dirty = true end
    end
    saveMeta()
end

-- "Artist - Title" (or just the title) for lists
local function trackLabel(file)
    local m = getMeta(file)
    if m.artist then return m.artist .. " - " .. m.title end
    return m.title
end


-- Detailed metadata is deliberately kept as a one-track in-memory cache only.
-- It is read when the Metadata view is opened/changed, never during library scan.
local DETAILS = { file = nil, size = nil, value = nil }
local function readPrefix(path, amount)
    local f = fs.open(path, "rb")
    if not f then return nil end
    local data = f.read(amount)
    f.close()
    return data or ""
end

local function readTail(path, size, amount)
    local f = fs.open(path, "rb")
    if not f then return nil end
    local n = math.min(size, amount)
    local ok = pcall(f.seek, "end", -n)
    if not ok then f.close(); return nil end
    local data = f.read(n)
    f.close()
    return data
end

local function wavTechnical(head, size)
    if not head or head:sub(1, 4) ~= "RIFF" or head:sub(9, 12) ~= "WAVE" then return nil end
    local pos, rate, channels, bits, tag, byteRate, dataLen = 13, nil, nil, nil, nil, nil, nil
    while pos + 7 <= #head do
        local id, len = head:sub(pos, pos + 3), u32(head, pos + 4)
        if not len then break end
        if id == "fmt " and len >= 16 and pos + 23 <= #head then
            tag = head:byte(pos + 8) + head:byte(pos + 9) * 256
            channels = head:byte(pos + 10) + head:byte(pos + 11) * 256
            rate = u32(head, pos + 12)
            byteRate = u32(head, pos + 16)
            bits = head:byte(pos + 22) + head:byte(pos + 23) * 256
        elseif id == "data" then
            dataLen = math.min(len, math.max(0, size - (pos + 7)))
            break
        end
        pos = pos + 8 + len + (len % 2)
    end
    if (not byteRate or byteRate <= 0) and rate and channels and bits then
        byteRate = rate * channels * math.ceil(bits / 8)
    end
    local codec = ({ [1] = "PCM", [3] = "IEEE Float", [6] = "A-law", [7] = "mu-law", [65534] = "Extensible" })[tag]
        or (tag and ("WAV format " .. tag) or "WAV")
    return { format = codec, rate = rate, channels = channels, bits = bits,
        duration = (dataLen and byteRate and byteRate > 0) and (dataLen / byteRate) or nil }
end

local function oggTechnical(head, tail)
    local p = head and head:find("vorbis", 1, true)
    if not p then return nil end
    local channels = head:byte(p + 10)
    local rate = u32(head, p + 11)
    local duration
    if tail and rate and rate > 0 then
        -- The final Ogg page is at most 65,307 bytes. Validate its lacing table
        -- and exact end offset so an "OggS" byte sequence inside audio is ignored.
        local reversed, rp = tail:reverse(), 1
        while true do
            local at = reversed:find("SggO", rp, true)
            if not at then break end
            local found = #tail - at - 2
            if found >= 1 and found + 26 <= #tail then
                local nseg = tail:byte(found + 26)
                local pageSize = 27 + nseg
                for i = 1, nseg do pageSize = pageSize + (tail:byte(found + 26 + i) or 0) end
                if found + pageSize - 1 == #tail then
                    local lo, hi = u32(tail, found + 6), u32(tail, found + 10)
                    if lo and hi and not (lo == 4294967295 and hi == 4294967295) then
                        duration = (lo + hi * 4294967296) / rate
                    end
                    break
                end
            end
            rp = at + 1
        end
    end
    return { format = "Ogg Vorbis", rate = rate, channels = channels, duration = duration }
end

local function makeTagRows(tags, sourceRows)
    local rows = {}
    if sourceRows then
        for _, item in ipairs(sourceRows) do
            if type(item.value) == "string" and item.value ~= "" then
                rows[#rows + 1] = { key = item.key, value = clean(item.value) or item.value }
            end
        end
    else
        for key, value in pairs(tags or {}) do
            if type(value) == "string" and value ~= "" then
                rows[#rows + 1] = { key = key, value = clean(value) or value }
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.key == b.key then return a.value < b.value end
        return a.key < b.key
    end)
    return rows
end

local function getDetails(file)
    if not file then return nil end
    local path = fs.combine(MUSIC_DIR, file)
    local okSize, size = pcall(fs.getSize, path)
    if not okSize then size = 0 end
    if DETAILS.file == file and DETAILS.size == size and DETAILS.value then return DETAILS.value end

    local prefix = readPrefix(path, 1048576) -- bounded read; enough for normal Vorbis comments
    local tags, tagRows, tech
    if file:lower():match("%.ogg$") then
        if prefix then tags, tagRows = oggTags(prefix) end
        local tail = readTail(path, size, 65536) -- one maximum-sized Ogg page
        tech = oggTechnical(prefix, tail)
    else
        tags, tagRows = wavTagsFile(path, size)
        tech = wavTechnical(prefix, size)
    end
    local result = {
        file = file,
        size = size,
        format = tech and (tech.format == "Ogg Vorbis" and tech.format or ("WAV / " .. tech.format))
            or (file:lower():match("%.ogg$") and "Ogg Vorbis" or "WAV"),
        rate = tech and tech.rate,
        channels = tech and tech.channels,
        bits = tech and tech.bits,
        duration = tech and tech.duration,
        tags = makeTagRows(tags, tagRows),
    }
    DETAILS.file, DETAILS.size, DETAILS.value = file, size, result
    return result
end

return {
    getMeta = getMeta,
    loadMeta = loadMeta,
    saveMeta = saveMeta,
    scanMeta = scanMeta,
    trackLabel = trackLabel,
    getDetails = getDetails,
}
