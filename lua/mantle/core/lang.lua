function Mantle.lang.get(addon, key)
    local addonTable = Mantle.lang.list[addon]
    if !addonTable then
        print('Mantle.lang.get: addon "' .. addon .. '" not found!')
        return key
    end

    local lang = GetConVar('gmod_language'):GetString()
    local langTable = addonTable[lang]
    local translation = langTable and langTable[key]
    if translation then return translation end

    local defaultTable = addonTable[Mantle.lang.default]
    if langTable or defaultTable or addonTable.en then
        return (defaultTable and defaultTable[key]) or (addonTable.en and addonTable.en[key]) or key
    end

    for _, translations in pairs(addonTable) do
        return translations[key] or key
    end

    print('Mantle.lang.get: addon "' .. addon .. '" has no language tables!')
    return key
end
