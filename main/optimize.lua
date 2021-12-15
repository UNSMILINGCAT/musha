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
local Damage = GetModConfigData("difficultdamage")
local Damage_Range = GetModConfigData("difficultdamage_range")
--Add seting
local Dtired = GetModConfigData("difficulttired")
local Dsleep = GetModConfigData("difficultsleep")
local Dmusic = GetModConfigData("difficultmusic")
local Dmana = GetModConfigData("difficultmana")
local Dsniff = GetModConfigData("difficultysniff")
--Musha food
local Diet = GetModConfigData("dietmusha")
local Dislike = GetModConfigData("favoritemusha")
local PuppyPrincess = GetModConfigData("princess_taste")
--other seting
local death_penalty = GetModConfigData("deathPenalty")
local Loud_Lightning = GetModConfigData("loudlightning")
local smart = GetModConfigData("smartmusha")--fix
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

--Musha sanity
function Msanity(inst)
    if IsServer then
        if sanity == "newbie" then
            inst.newbies = true
        elseif sanity == "easy" then
            inst.easys = true
        elseif sanity == "normal" then
            inst.normals = true
        elseif sanity == "hard" then
            inst.hards = true
        elseif sanity == "hardcore" then
            inst.hardcores = true
        end
    end
end
AddPrefabPostInit("musha", Msanity)

--Musha damage
function Mdamage(inst)
    if IsServer then
        if Damage == "newbie" then
            inst.newbied = true
            inst.components.combat.damagemultiplier = 1.5
        elseif Damage == "sveasy" then
            inst.sveasyd = true
            inst.components.combat.damagemultiplier = 1.25
        elseif Damage == "veasy" then
            inst.seasyd = true
            inst.components.combat.damagemultiplier = 1
        elseif Damage == "easy" then
            inst.easyd = true
            inst.components.combat.damagemultiplier = .75
        elseif Damage == "normal" then
            inst.normald = true
            inst.components.combat.damagemultiplier = .55
        elseif Damage == "hard" then
            inst.hardd = true
            inst.components.combat.damagemultiplier = .4
        elseif Damage == "hardcore" then
            inst.hardcored = true
            inst.components.combat.damagemultiplier = .25
        end
    end
end
AddPrefabPostInit("musha", Mdamage)

--Range weapon damage
function Mdamage_range(inst)
    if IsServer then
        if Damage_Range == "veasy" then
            inst.veasy = true
        elseif Damage_Range == "easy" then
            inst.easy = true
        elseif Damage_Range == "normal" then
            inst.normalr = true
        elseif Damage_Range == "hard" then
            inst.hardr = true
        elseif Damage_Range == "hardcore" then
            inst.hardcorer = true
        end
    end
end
AddPrefabPostInit("musha", Mdamage_range)

--Death_Penalty
function Death_Penalty(inst)
    if IsServer and death_penalty == "off" then
        inst.no_panalty = true
    end
end
AddPrefabPostInit("musha", Death_Penalty)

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

function musha_verysmart(inst)
    if IsServer then
        inst.components.builder.science_bonus = 2
    end
end
function musha_smart(inst)
    if IsServer then
        inst.components.builder.science_bonus = 1
    end
end
function musha_normalS(inst)
    --You already have the same name,sunnyyyyholic!
    if IsServer then
        inst.components.builder.science_bonus = 0
    end
end

if smart == "verysmart" then
    AddPrefabPostInit("musha", musha_verysmart)
elseif smart == "smart" then
    AddPrefabPostInit("musha", musha_smart)
elseif smart == "normal" then
    AddPrefabPostInit("musha", musha_normalS)
end

--Musha food
function exp_type_meat(inst)
    if IsServer then
        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.MEAT
    end
end

function exp_type_veggie(inst)
    if IsServer then
        inst:AddComponent("edible")
        inst.components.edible.foodtype = FOODTYPE.VEGGIE
    end
end

function musha_princess_taste(inst)
    if IsServer then
        inst.princess_taste = true
    end
end

if PuppyPrincess == "princess" then
    AddPrefabPostInit("musha", musha_princess_taste)
end

function musha_dis_meat(inst)
    if IsServer then
        inst.dis_meat_taste = true
    end
end

function musha_dis_veggie(inst)
    if IsServer then
        inst.dis_veggie_taste = true
    end
end

function musha_normal(inst)
    if IsServer then
        inst.normal_taste = true
    end
end

function musha_meat(inst)
    if IsServer then
        inst.meat_taste = true
    end
end

function musha_veggie(inst)
    if IsServer then
        inst.veggie_taste = true
    end
end

if Dislike == "dis_meat" then
    AddPrefabPostInit("musha", musha_dis_meat)
elseif Dislike == "dis_veggie" then
    AddPrefabPostInit("musha", musha_dis_veggie)
end

if Diet == "normal" then
    AddPrefabPostInit("musha", musha_normal)
elseif Diet == "meat" then
    AddPrefabPostInit("musha", musha_meat)
elseif Diet == "veggie" then
    AddPrefabPostInit("musha", musha_veggie)
end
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
--bodyguard wilson
function bodyguardwilson(inst)
    if IsServer then
        if bodyguard_wilson == 1 then
            inst.no_bodyguard = true
        end
    end
end
AddPrefabPostInit("musha", bodyguardwilson)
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
            ACTIONS.RUMMAGE.priority = 1
            ACTIONS.MOUNT.priority = 2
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

function loud_Lightning_effect(inst)
    if IsServer then
        if Loud_Lightning == "loud1" then
            loud_1 = true
        elseif Loud_Lightning == "loud2" then
            loud_2 = true
        elseif Loud_Lightning == "loud3" then
            loud_3 = true
        end
    end
end
AddPrefabPostInit("musha", loud_Lightning_effect)

function visual_back_musha(inst)
    if avisual_Musha == "Bmm" then
        inst.Bmm = true
    elseif avisual_Musha == "BT" then
        inst.BT = true
    elseif avisual_Musha == "BS" then
        inst.BS = true
    elseif avisual_Musha == "BM" then
        inst.BL = true
    elseif avisual_Musha == "BL" then
        inst.BL = true
    elseif avisual_Musha == "WSP" then
        inst.WSP = true
    elseif avisual_Musha == "WSR" then
        inst.WSR = true
    elseif avisual_Musha == "WSB" then
        inst.WSB = true
    elseif avisual_Musha == "WSH" then
        inst.WSH = true
    elseif avisual_Musha == "WLR" then
        inst.WLR = true
    elseif avisual_Musha == "WLB" then
        inst.WLB = true
    end
end
AddPrefabPostInit("armor_mushaa", visual_back_musha)

function visual_back_princess(inst)
    if avisual_Princess == "Bmm" then
        inst.Bmm = true
    elseif avisual_Princess == "BT" then
        inst.BT = true
    elseif avisual_Princess == "BS" then
        inst.BS = true
    elseif avisual_Princess == "BM" then
        inst.BL = true
    elseif avisual_Princess == "BL" then
        inst.BL = true
    elseif avisual_Princess == "WSP" then
        inst.WSP = true
    elseif avisual_Princess == "WSR" then
        inst.WSR = true
    elseif avisual_Princess == "WSB" then
        inst.WSB = true
    elseif avisual_Princess == "WSH" then
        inst.WSH = true
    elseif avisual_Princess == "WLR" then
        inst.WLR = true
    elseif avisual_Princess == "WLB" then
        inst.WLB = true
    end
end
AddPrefabPostInit("armor_mushab", visual_back_princess)

function visual_back_pirate(inst)
    if avisual_Pirate == "Bmm" then
        inst.Bmm = true
    elseif avisual_Pirate == "BT" then
        inst.BT = true
    elseif avisual_Pirate == "BS" then
        inst.BS = true
    elseif avisual_Pirate == "BM" then
        inst.BL = true
    elseif avisual_Pirate == "BL" then
        inst.BL = true
    elseif avisual_Pirate == "WSP" then
        inst.WSP = true
    elseif avisual_Pirate == "WSR" then
        inst.WSR = true
    elseif avisual_Pirate == "WSB" then
        inst.WSB = true
    elseif avisual_Pirate == "WSH" then
        inst.WSH = true
    elseif avisual_Pirate == "WLR" then
        inst.WLR = true
    elseif avisual_Pirate == "WLB" then
        inst.WLB = true
    end
end
AddPrefabPostInit("pirateback", visual_back_pirate)

function visual_armor_pirate(inst)
    if avisual_Pirate_Armor == "pirate" then
        inst.Pirate = true
    elseif avisual_Pirate_Armor == "green" then
        inst.Green = true
    elseif avisual_Pirate_Armor == "pink" then
        inst.Pink = true
    elseif avisual_Pirate_Armor == "blue" then
        inst.Blue = true
    elseif avisual_Pirate_Armor == "chest" then
        inst.Chest = true
    end
end
AddPrefabPostInit("pirateback", visual_armor_pirate)

function frostarmor_shield(inst)
    if butterfly_shield == 2 then
        inst.no_butterfly_shield = true

    end
end
AddPrefabPostInit("broken_frosthammer", frostarmor_shield)

function musha_moon_tree_spawn(inst)

    if musha_moon_tree_stop == 2 then
        inst.radius_spawning = true
    end
    if musha_moon_tree_stop == 3 then
        inst.stop_spawning = true

    end
end
AddPrefabPostInit("musha_moon_tree", musha_moon_tree_spawn)

function frostblade_3rdbooster(inst)
    if frostblade3rd == 2 then
        inst.frostblade3rd_spear = true
    end
    if frostblade3rd == 3 then
        inst.frostblade3rd_spear = true
        inst.frostblade3rd_spear_range = true
    end
end
AddPrefabPostInit("mushasword_frost", frostblade_3rdbooster)
-------------------------------------------------------------other function
function never_eat(inst)
    if IsServer then
        inst:AddTag("no_edible")
    end
end
AddPrefabPostInit("powcake", never_eat)
AddPrefabPostInit("mandrake", never_eat)
AddPrefabPostInit("cookedmandrake", never_eat)
AddPrefabPostInit("spoiled_food", never_eat)

function musha_font(inst)
    inst.components.talker.fontsize = 26
    inst.components.talker.colour = Vector3(0.75, 0.9, 1, 1)
end
AddPrefabPostInit("musha", musha_font)

function Range_Weapon(inst)
    if IsServer then
        inst:AddTag("range_weapon")
    end
end
AddPrefabPostInit("boomerang", Range_Weapon)
AddPrefabPostInit("blowdart_sleep", Range_Weapon)
AddPrefabPostInit("blowdart_fire", Range_Weapon)
AddPrefabPostInit("blowdart_pipe", Range_Weapon)
AddPrefabPostInit("blowdart_walrus", Range_Weapon)
AddPrefabPostInit("blowdart_poison", Range_Weapon)
AddPrefabPostInit("blowdart_yellow", Range_Weapon)

function tentacle_arm(inst)
    if IsServer then
        inst:AddTag("no_exp")
    end
end
AddPrefabPostInit("tentacle_pillar_arm", tentacle_arm)

--Set fuel
local function elemental(inst)
    if not inst.components.fuel then
        inst:AddComponent("fuel")
    end
    inst.components.fuel.fuelvalue = TUNING.SMALL_FUEL
    --inst.components.fuel.fuelvalue = TUNING.MED_LARGE_FUEL
    inst.components.fuel.fueltype = "CHEMICAL"
    inst:AddTag("elements")
end
local function elemental_ore(inst)
    inst:AddComponent("fuel")
    inst.components.fuel.fuelvalue = TUNING.MED_LARGE_FUEL
    inst.components.fuel.fueltype = "CHEMICAL"
    inst:AddTag("elements")
end
local function elemental_gold(inst)
    inst:AddComponent("fuel")
    inst.components.fuel.fuelvalue = TUNING.LARGE_FUEL
    inst.components.fuel.fueltype = "CHEMICAL"
    inst:AddTag("elements")
end
AddPrefabPostInit("goldnugget", elemental_gold)
AddPrefabPostInit("thulecite", elemental_gold)
AddPrefabPostInit("rocks", elemental_ore)
AddPrefabPostInit("flint", elemental_ore)
AddPrefabPostInit("marble", elemental_ore)
AddPrefabPostInit("moonrocknugget", elemental_ore)
AddPrefabPostInit("thulecite_pieces", elemental_ore)
AddPrefabPostInit("boneshard", elemental_ore)
AddPrefabPostInit("stinger", elemental)
AddPrefabPostInit("spidergland", elemental)
AddPrefabPostInit("houndstooth", elemental)
AddPrefabPostInit("snakeskin", elemental)
AddPrefabPostInit("slurtle_shellpieces", elemental)
AddPrefabPostInit("silk", elemental)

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