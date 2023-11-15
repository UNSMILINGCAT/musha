--give sunnyyyyholic,
--You must to know, It's not good to write too much code.Because you have to optimize it, it's just too bad.
--Separating this code can help we deal with bugs.

--musha setting
--There is no need to indicate difficulty
--That gives me a headache

--The fixes failed, and I don't think I can simplify them
--State
require "musha_share"
local IsServer = GLOBAL.TheNet:GetIsServer()
local health = GetModConfigData("difficulthealth")
local sanity = GetModConfigData("difficultsanity")
--Add seting
local Dtired = GetModConfigData("difficulttired")
local Dsleep = GetModConfigData("difficultsleep")
local Dmusic = GetModConfigData("difficultmusic")
local Dmana = GetModConfigData("difficultmana")
local Dsniff = GetModConfigData("difficultysniff")
--Musha food
--other seting
local death_penalty = GetModConfigData("deathPenalty")
local Loud_Lightning = GetModConfigData("loudlightning")
local bodyguard_wilson = GetModConfigData("bodyguardwilson")--fix
local share_item = GetModConfigData("shareitems")
local in_container = GetModConfigData("incontainer")
local musha_in_container = GetModConfigData("musha_incontainer")
--Game effect
local avisual_Musha = GetModConfigData("avisual_musha")
local avisual_Princess = GetModConfigData("avisual_princess")
local avisual_Pirate = GetModConfigData("avisual_pirate")
local avisual_Pirate_Armor = GetModConfigData("avisual_pirate_armor")
local butterfly_shield = GetModConfigData("on_butterfly_shield")
local musha_moon_tree_stop = GetModConfigData("stop_spawning")
local frostblade3rd = GetModConfigData("frostblade3rd")
--UI
local Badge_type = GetModConfigData("badge_type")

--------------------------------------------------Musha Setting---------------------------------------
--Musha health
function Mhealth(inst)
    if IsServer then
        if health == "easy" then
            inst.easyh = true
        elseif health == "normal" then
            inst.normalh = true
        elseif health == "hard" then
            inst.hardh = true
        elseif health == "hardcore" then
            inst.hardcoreh = true
        end
    end
end
AddPrefabPostInit("musha", Mhealth)

--Musha Add setting
function Mtired(inst)
    if IsServer then
        if Dtired == "dtired_veasy" then
            inst.dtired_veasy = true
        elseif Dtired == "dtired_easy" then
            inst.dtired_easy = true
        elseif Dtired == "dtired_normal" then
            inst.dtired_normal = true
        elseif Dtired == "dtired_hard" then
            inst.dtired_hard = true
        elseif Dtired == "dtired_hardcore" then
            inst.dtired_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Mtired)

function Msleep(inst)
    if IsServer then
        if Dsleep == "dsleep_veasy" then
            inst.dsleep_veasy = true
        elseif Dsleep == "dsleep_easy" then
            inst.dsleep_easy = true
        elseif Dsleep == "dsleep_normal" then
            inst.dsleep_normal = true
        elseif Dsleep == "dsleep_hard" then
            inst.dsleep_hard = true
        elseif Dsleep == "dsleep_hardcore" then
            inst.dsleep_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Msleep)

function Mmusic(inst)
    if IsServer then
        if Dmusic == "dmusic_veasy" then
            inst.dmusic_veasy = true
        elseif Dmusic == "dmusic_easy" then
            inst.dmusic_easy = true
        elseif Dmusic == "dmusic_normal" then
            inst.dmusic_normal = true
        elseif Dmusic == "dmusic_hard" then
            inst.dmusic_hard = true
        elseif Dmusic == "dmusic_hardcore" then
            inst.dmusic_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Mmusic)

function Mmana(inst)
    if IsServer then
        if Dmana == "easy" then
            inst.dmana_veasy = true
        elseif Dmana == "normal" then
            inst.dmana_normal = true
        elseif Dmana == "hard" then
            inst.dmana_hard = true
        elseif Dmana == "hardcore" then
            inst.dmana_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Mmana)

function Msniff(inst)
    if IsServer then
        if Dsniff == "easy" then
            inst.dsniff_easy = true
        elseif Dsniff == "normal" then
            inst.dsniff_normal = true
        elseif Dsniff == "hard" then
            inst.dsniff_hard = true
        elseif Dsniff == "hardcore" then
            inst.dsniff_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Msniff)

--UI
function SleepnTired(inst)
    if IsServer then
        if Badge_type == 0 then
            inst.No_Sleep_Princess = true
        else
            inst.No_Sleep_Princess = false
        end
    end
end
AddPrefabPostInit("musha", SleepnTired)

--------------------------------------------------other setting---------------------------------------
--share
if share_item == 1 then
    setmushashare(true)
end
function share_items(inst)
    if IsServer then
        if share_item == 0 then
            inst:AddComponent("characterspecific_musha")
            inst.components.characterspecific_musha:SetOwner("musha")
            inst.components.characterspecific_musha:SetStorable(false)
        end
        if share_item == 1 then
            inst.share_item = true
        end
    end
end
AddPrefabPostInit("mushasword_base", share_items)
AddPrefabPostInit("mushasword", share_items)
AddPrefabPostInit("mushasword_frost", share_items)
AddPrefabPostInit("mushasword4", share_items)
AddPrefabPostInit("phoenixspear", share_items)
AddPrefabPostInit("bowm", share_items)
AddPrefabPostInit("frosthammer", share_items)

AddPrefabPostInit("hat_mbunny", share_items)
AddPrefabPostInit("hat_mbunnya", share_items)
AddPrefabPostInit("hat_mphoenix", share_items)
AddPrefabPostInit("hat_mprincess", share_items)
AddPrefabPostInit("hat_mwildcat", share_items)

AddPrefabPostInit("broken_frosthammer", share_items)
AddPrefabPostInit("armor_mushaa", share_items)
AddPrefabPostInit("armor_mushab", share_items)
AddPrefabPostInit("pirateback", share_items)

function backpack_incontainer(inst)
    if IsServer then
        if in_container == 1 then
            if inst.components.inventoryitem then
                inst.components.inventoryitem.cangoincontainer = true
            end
        end
    end
end
AddPrefabPostInit("backpack", backpack_incontainer)
AddPrefabPostInit("icepack", backpack_incontainer)

function musha_incontainer(inst)
    if IsServer then
        if musha_in_container == 0 then
            if inst.components.inventoryitem then
                inst.components.inventoryitem.cangoincontainer = false
            end
        elseif musha_in_container == 1 then
            if inst.components.inventoryitem then
                inst.components.inventoryitem.cangoincontainer = true
            end
        end
    end
end
AddPrefabPostInit("armor_mushaa", musha_incontainer)
AddPrefabPostInit("armor_mushab", musha_incontainer)
AddPrefabPostInit("broken_frosthammer", musha_incontainer)
AddPrefabPostInit("pirateback", musha_incontainer)


--patch
for _, moddir in ipairs(GLOBAL.KnownModIndex:GetModsToLoad()) do
    if not (GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Extra Equip Slots" or
            GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Extra Equip Slots API Edition" or
            GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Slots Tweak & UI optimizer - RoT Hotfix") then
        local function cold(inst)
            inst:AddTag("fridge")
        end
        AddPrefabPostInit("pirateback", cold)
    end
end