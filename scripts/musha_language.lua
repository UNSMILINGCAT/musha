local MOD_Language = GetModConfigData("modlanguage")
if MOD_Language == "auto" then
    local loc = require "languages/loc"
    local lan
    if loc and loc.IsLocalized() then
        lan = loc.CurrentLocale.code
    end
    if lan and (lan == "zh" or lan == "zhr") then
        MOD_Language = "_cn"
    else
        MOD_Language = "_en"
    end
end
MOD_Language = "_cn"
STRINGS.CHARACTERS.MUSHA = require("speech_musha" .. MOD_Language)
modimport("scripts/strings_musha" .. MOD_Language)
