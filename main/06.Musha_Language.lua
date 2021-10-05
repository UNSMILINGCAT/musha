
--[[
local MOD_Language = GetModConfigData("modlanguage")
if MOD_Language == "auto" then
    MOD_Language = "_en"
end

if MOD_Language == "_en" then
    -- local KnownModIndex = GLOBAL.KnownModIndex
    print(".. Loading Language:Find MOD")
    for _, moddir in ipairs(KnownModIndex:GetModsToLoad()) do
        local language = KnownModIndex:GetModInfo(moddir).name
        if language == "한글 모드 서버 버전" or language == "한글 모드 클라이언트 버전" or language == "Korean Language Pack Ver.Server" then
            MOD_Language = "_ko"
            print("Language .. Korean")
        elseif language == "Chinese Language Pack" or language == "Chinese Plus" or language == "[DST]雪儿的外置汉化模组" or language == "中文语言包" then
            MOD_Language = "_cn"
            print("Language .. Chinese")
        elseif language == "Russian Language Pack" or language == "Russification Pack for DST" or language == "Rus To Latin (Client)" then
            MOD_Language = "_ru"
            print("Language .. Russian")
        end
    end
elseif MOD_Language == "chinese" or MOD_Language == "english" or MOD_Language == "russian" or MOD_Language == "korean" then
    print(".. Loading Language:Error")
    MOD_Language = "_en"
elseif not MOD_Language then
    print(".. Loading Language:Nil value")
    MOD_Language = "_en"
end

print("Musha Re:Loading Language" .. MOD_Language)
STRINGS.CHARACTERS.MUSHA = require("speech_musha" .. MOD_Language)
modimport("scripts/strings_musha" .. MOD_Language)
]]
local MOD_Language = GetModConfigData("modlanguage")
if MOD_Language == "auto" then -- for olc configuration setting
    local loc= require "languages/loc"
    local lan
    if loc and loc.IsLocalized() then
         lan= loc.CurrentLocale.code
        print("-------- Musha_Language 40 -------  " .. tostring(loc.CurrentLocale.code))
    end
    if lan and (lan == "zh" or lan == "zhr") then
        MOD_Language = "_cn"
    else
        MOD_Language = "_en"
    end

end

print("-------- Musha Re:Loading Language -------  " .. MOD_Language)

STRINGS.CHARACTERS.MUSHA = require("speech_musha" .. MOD_Language)
modimport("scripts/strings_musha" .. MOD_Language)
