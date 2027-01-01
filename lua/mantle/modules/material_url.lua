local fileOpen = file.Open
local fileWrite = file.Write
local fileCreateDir = file.CreateDir
local getPathFromFilename = string.GetPathFromFilename
local fetch = http.Fetch
local getMaterial = Material

local errorMat = getMaterial('error')
local webImageCache = {}
local pendingLoads = {}

local function getCacheKey(url, path)
    return url .. '\0' .. path
end

local function hasImageHeader(data)
    if !data or #data < 18 then return false end

    local signature = data:sub(1, 6)
    if signature == 'GIF87a' or signature == 'GIF89a' then return true end
    if data:sub(1, 8) == '\137PNG\r\n\26\n' or data:sub(1, 3) == '\255\216\255' then return true end

    local palette, kind = data:byte(2, 3)
    local depth = data:byte(17)
    return ((palette == 1 and (kind == 1 or kind == 9))
        or (palette == 0 and (kind == 2 or kind == 3 or kind == 10 or kind == 11)))
        and (depth == 8 or depth == 15 or depth == 16 or depth == 24 or depth == 32)
end

local function loadFromDisk(cacheKey, path)
    local material = getMaterial('data/' .. path, 'noclamp mips')
    if !material or material:IsError() then return end

    webImageCache[cacheKey] = material
    return material
end

local function getCachedMaterial(cacheKey, path)
    local cached = webImageCache[cacheKey]
    if cached then return cached end

    local handle = fileOpen(path, 'rb', 'DATA')
    if !handle then return end
    local header = handle:Read(18)
    handle:Close()

    if hasImageHeader(header) then return loadFromDisk(cacheKey, path) end
end

local function flushPending(cacheKey, material)
    local callbacks = pendingLoads[cacheKey]
    if !callbacks then return end

    pendingLoads[cacheKey] = nil

    for _, callback in ipairs(callbacks) do
        callback(material)
    end
end

local function ensureDataPath(path)
    local dir = getPathFromFilename(path)
    if dir != '' then
        fileCreateDir(dir)
    end
end

--[[
    Функция для скачивания материала по ссылке и его кэшированного использования
]]--
function http.DownloadMaterial(url, path, callback, retryCount)
    local cacheKey = getCacheKey(url, path)
    if pendingLoads[cacheKey] then
        pendingLoads[cacheKey][#pendingLoads[cacheKey] + 1] = callback
        return
    end

    local cachedMaterial = getCachedMaterial(cacheKey, path)
    if cachedMaterial then
        callback(cachedMaterial)
        return
    end

    pendingLoads[cacheKey] = {callback}

    local attemptsLeft = retryCount or 0

    local loadMaterial
    local function retry()
        if attemptsLeft <= 0 then
            flushPending(cacheKey, errorMat)
            return
        end

        attemptsLeft = attemptsLeft - 1
        loadMaterial()
    end

    local function onSuccess(body, _, _, code)
        if code < 200 or code >= 300 or !hasImageHeader(body) then
            retry()
            return
        end

        ensureDataPath(path)
        if !fileWrite(path, body) then
            flushPending(cacheKey, errorMat)
            return
        end

        local material = loadFromDisk(cacheKey, path)
        if !material then
            file.Delete(path)
            retry()
            return
        end

        flushPending(cacheKey, material)
    end

    loadMaterial = function()
        fetch(url, onSuccess, retry)
    end

    loadMaterial()
end
