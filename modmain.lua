GLOBAL.setmetatable(env, { __index = function(_, k)
    return GLOBAL.rawget(GLOBAL, k)
end })
-----------
local require = GLOBAL.require
Recipe = GLOBAL.Recipe
local STRINGS = GLOBAL.STRINGS
local ACTIONS = GLOBAL.ACTIONS
local Vector3 = GLOBAL.Vector3
TECH = GLOBAL.TECH
local IsServer = GLOBAL.TheNet:GetIsServer()

ACTIONS.ADDFUEL.priority = 4
ACTIONS.USEITEM.priority = 3

-----------
local TheInput = GLOBAL.TheInput
-----------sleep--------
local Badge_type = GetModConfigData("badge_type")
local DifficultHealth = GetModConfigData("difficulthealth")
local damageMultiplier = GetModConfigData("difficultdamage") or 1
local damagemultiplier_range = GetModConfigData("difficultdamage_range") or 1
local DifficultSanity = GetModConfigData("difficultsanity")
local death_penalty = GetModConfigData("deathPenalty")
local Loud_Lightning = GetModConfigData("loudlightning")
--local Difficult_Recipe = GetModConfigData("difficultrecipe")
--local Gem_Recipe = GetModConfigData("craftgems")
local avisual_Musha = GetModConfigData("avisual_musha")
local avisual_Princess = GetModConfigData("avisual_princess")
local avisual_Pirate = GetModConfigData("avisual_pirate")
local avisual_Pirate_Armor = GetModConfigData("avisual_pirate_armor")
local butterfly_shield = GetModConfigData("on_butterfly_shield")
local moontree_stop = GetModConfigData("stop_spawning")
local frostblade3rd = GetModConfigData("frostblade3rd")
--local extra_backpack = GetModConfigData("extrabackpack")
--local Smart = GetModConfigData("smartmusha")
local Diet = GetModConfigData("dietmusha")
local Dislike = GetModConfigData("favoritemusha")
local PuppyPrincess = GetModConfigData("princess_taste")
local Dtired = GetModConfigData("difficulttired")
local Dsleep = GetModConfigData("difficultsleep")
local Dmusic = GetModConfigData("difficultmusic")
local Dsniff = GetModConfigData("difficultysniff")
local Dmana = GetModConfigData("difficultmana")
local bodyguard_wilson = GetModConfigData("bodyguardwilson")
TUNING.MUSHA_LIGHTNING_SKILL_BUG = GetModConfigData("musha_lightning_skill_bug")

modimport("scripts/musha_debug")
modimport("scripts/musha_tuning.lua")
modimport("scripts/musha_utils.lua")
modimport("libs/env.lua")
modimport("scripts/API.lua")
-----------specific
--use "data/actions/pickup"
--use "data/components/inits"

modimport("scripts/prefabasset.lua")
modimport("scripts/musha_contact.lua")
modimport("scripts/musha_language.lua")
modimport("scripts/musha_adds_recipe.lua")
-----------
--translation

modimport("scripts/musha_adds_states.lua")

modimport("scripts/musha_adds_actions.lua")

modimport("scripts/musha_adds_container.lua")

modimport("scripts/musha_addPrefabPostInit.lua")
modimport("scripts/musha_addComponentPostInit.lua")

modimport("scripts/musha_rpc.lua")

modimport "scripts/musha_skins.lua"
modimport("scripts/arong_skins.lua")
modimport("scripts/musha_debug.lua")
modimport("scripts/musha_other_yamche.lua")
modimport "scripts/optimize"
modimport "scripts/yamache"

TUNING.MUSHA_PORTAL = GetModConfigData("musha_portal")
TUNING.MUSHA_PORTAL_CD = math.max(GetModConfigData("musha_portal_cd"), 9)

--bodyguard wilson
function bodyguardwilson(inst)
    if IsServer then
        if bodyguard_wilson == 1 then
            inst.no_bodyguard = true
        end
    end
end
AddPrefabPostInit("musha", bodyguardwilson)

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
end
if Dislike == "dis_veggie" then
    AddPrefabPostInit("musha", musha_dis_veggie)
end

if Diet == "normal" then
    AddPrefabPostInit("musha", musha_normal)
end
if Diet == "meat" then
    AddPrefabPostInit("musha", musha_meat)
    --AddPrefabPostInit("exp", exp_type_meat)
end
if Diet == "veggie" then
    AddPrefabPostInit("musha", musha_veggie)
    --AddPrefabPostInit("exp", exp_type_veggie)
end

function tentacle_arm(inst)
    if IsServer then
        inst:AddTag("no_exp")
    end
end
AddPrefabPostInit("tentacle_pillar_arm", tentacle_arm)

function yamche_blue(inst)
    if IsServer then
        inst:AddTag("icecream")
    end
end
AddPrefabPostInit("icecream", yamche_blue)
--end
--AddPrefabPostInit("musha", rockss)
--elemental

local function musha_wildness(inst)
    if inst:HasTag("musha") then
        if not inst.ghostenabled then
            inst.yamche_egg_hunted = true
        end
    end
end
AddPrefabPostInit("musha", musha_wildness)

modimport("scripts/mypower_musha_1.lua")
modimport("scripts/widgets/spellpower_statusdisplays.lua")
--modimport("scripts/widgets/fatigue_sleep_statusdisplays.lua")
--modimport("scripts/widgets/stamina_sleep_statusdisplays.lua")
modimport("scripts/difficulty_monster_dst.lua")
modimport("scripts/musha_ui.lua")
require("musha_consolecommands")
require("musha_fx")
--active key
-- Import the lib use.
modimport("libs/use.lua")

-- Import the mod environment as our environment.
use "libs/mod_env"(env)
-- Imports to keep the keyhandler from working while typing in chat.
use "data/widgets/controls"
use "data/screens/chatinputscreen"
use "data/screens/consolescreen"
local MushaCommands = GLOBAL.require("usercommands")

TUNING.MUSHA_IDLE = {
    willow = { customidleanim = "willow", overrideBuild = "player_idles_willow" },
    winona = { customidleanim = "idle_winona" },
    walter = { customidleanim = "idle_walter", overrideBuild = "player_idles_walter" },
    wanda = { customidleanim = "idle_wanda", overrideBuild = "player_idles_wanda" },
    warly = { customidleanim = "idle_warly", overrideBuild = "player_idles_warly" },
    webber = { customidleanim = "idle_webber", overrideBuild = "player_idles_webber" },
    wolfgang = { customidleanim = "idle_wolfgang" },
    wonkey = { customidleanim = "idle_wonkey" },
    woodie = { customidleanim = "woodie" },
    wortox = { customidleanim = "idle_wortox" },
    wurt = { customidleanim = "idle_wurt" },
    wendy = { customidleanim = "idle_wendy", overrideBuild = "player_idles_wendy" },
    wickerbottom = { customidleanim = "idle_wickerbottom", overrideBuild = "player_idles_wickerbottom" },
    wx78 = { customidlestate = "wx78_funnyidle", overrideBuild = "player_idles_wx" },
    wormwood = { customidleanim = "idle_wormwood", overrideBuild = "player_idles_wormwood" },
    waxwell = { customidleanim = "waxwell", overrideBuild = "player_idles_waxwell", customidlestate = "waxwell_funnyidle" },
    wes = { overrideBuild = "player_idles_wes", customidlestate = "wes_funnyidle" },
}

GLOBAL.TUNING.MUSHA = {}
function _G.updateMushaKey()
    GLOBAL.TUNING.MUSHA.KEY = GetModConfigData("key", true) or 108  --L
    GLOBAL.TUNING.MUSHA.KEY2 = GetModConfigData("key2", true) or 114  --R
    GLOBAL.TUNING.MUSHA.KEY3 = GetModConfigData("key3", true) or 99  --C
    GLOBAL.TUNING.MUSHA.KEY4 = GetModConfigData("key4", true) or 120  --X
    GLOBAL.TUNING.MUSHA.KEY5 = GetModConfigData("key5", true) or 107  --K
    GLOBAL.TUNING.MUSHA.KEY6 = GetModConfigData("key6", true) or 122  --Z
    GLOBAL.TUNING.MUSHA.KEY7 = GetModConfigData("key7", true) or 112  --P
    GLOBAL.TUNING.MUSHA.KEY15 = GetModConfigData("key15", true) or 111  --O
    GLOBAL.TUNING.MUSHA.KEY8 = GetModConfigData("key8", true) or 118  --V
    GLOBAL.TUNING.MUSHA.KEY9 = GetModConfigData("key9", true) or 98  --B
    TUNING.MUSHA.YAMCHE_WORKER = GetModConfigData("yamche_worker", true) or 110 --N
    --GLOBAL.TUNING.MUSHA.KEY10 = GetModConfigData("key10") or 110  --N
    GLOBAL.TUNING.MUSHA.KEY11 = GetModConfigData("key11", true) or 103  --G
    GLOBAL.TUNING.MUSHA.KEY12 = GetModConfigData("key12", true) or 116  --T
    GLOBAL.TUNING.MUSHA.KEY13 = GetModConfigData("key13", true) or 282  --F1
    GLOBAL.TUNING.MUSHA.KEY14 = GetModConfigData("key14", true) or 283  --F2
    GLOBAL.TUNING.MUSHA.KEY16 = GetModConfigData("key16", true) or 285  --F3
    TUNING.MUSHA_CURRENT_IDLE_ANIM = GetModConfigData("idleanim", true)
    local idle_anim = TUNING.MUSHA_IDLE[TUNING.MUSHA_CURRENT_IDLE_ANIM]
    if ThePlayer and idle_anim then
        SendModRPCToServer(MOD_RPC.musha_idle_anim.idle_anim, idle_anim["customidleanim"], idle_anim["overrideBuild"], idle_anim["customidlestate"])
    end
end
updateMushaKey()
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

function moontree_spawn(inst)

    if moontree_stop == 2 then
        inst.radius_spawning = true
    end
end
AddPrefabPostInit("moontree_musha", moontree_spawn)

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

---------------
function on_hitLightnings_9(inst, data)

    local other = data.target
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") and not other:HasTag("alignwall") then
        inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
        inst.lightning_spell_cost = false
        if other and other.components.health ~= nil and inst.level <= 430 then
            if inst.loud_1 or inst.loud_2 or inst.loud_3 then
                SpawnPrefab("lightning").Transform:SetPosition(other:GetPosition():Get())
            end
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())

            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            local fx = SpawnPrefab("firering_fx")
            fx.Transform:SetScale(0.6, 0.6, 0.6)
            fx.Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-40)
            --inst.components.sanity:DoDelta(-5)
            inst.components.combat:SetRange(2)
            other.burn = false
            if inst.wormlight == nil then
                inst.AnimState:SetBloomEffectHandle("")
            end
            if inst.in_shadow then
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                inst.in_shadow = false
            end
            inst.switch = false
            inst:RemoveEventCallback("onhitother", on_hitLightnings_9)
            if inst.frost and other.components.freezable then
                other.components.freezable:AddColdness(1.5)
                other.components.health:DoDelta(-5)
            elseif inst.fire and other.components.burnable then
                other.components.burnable:Ignite()
                other.components.health:DoDelta(-15)
            end
        elseif other and other.components.health ~= nil and inst.level > 430 and inst.level <= 1880 then
            if inst.loud_1 or inst.loud_2 or inst.loud_3 then
                SpawnPrefab("lightning").Transform:SetPosition(other:GetPosition():Get())
            end
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            local fx = SpawnPrefab("firering_fx")
            fx.Transform:SetScale(0.6, 0.6, 0.6)
            fx.Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-60)
            --inst.components.sanity:DoDelta(-5)
            inst.components.combat:SetRange(2)
            other.burn = false
            if inst.wormlight == nil then
                inst.AnimState:SetBloomEffectHandle("")
            end
            if inst.in_shadow then
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                inst.in_shadow = false
            end
            inst.switch = false
            inst:RemoveEventCallback("onhitother", on_hitLightnings_9)
            if inst.frost and other.components.freezable then
                other.components.freezable:AddColdness(2)
                other.components.health:DoDelta(-10)
            elseif inst.fire and other.components.burnable then
                other.components.burnable:Ignite()
                other.components.health:DoDelta(-30)
            end
        elseif other and other.components.health ~= nil and inst.level > 1880 and inst.level <= 6999 then
            if inst.loud_1 or inst.loud_2 or inst.loud_3 then
                SpawnPrefab("lightning").Transform:SetPosition(other:GetPosition():Get())
            end
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            local fx = SpawnPrefab("firering_fx")
            fx.Transform:SetScale(0.6, 0.6, 0.6)
            fx.Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-80)
            --inst.components.sanity:DoDelta(-5)
            inst.components.combat:SetRange(2)
            other.burn = false
            if inst.wormlight == nil then
                inst.AnimState:SetBloomEffectHandle("")
            end
            if inst.in_shadow then
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                inst.in_shadow = false
            end
            inst.switch = false
            inst:RemoveEventCallback("onhitother", on_hitLightnings_9)
            if inst.frost and other.components.freezable then
                other.components.freezable:AddColdness(2.5)
                other.components.health:DoDelta(-15)
            elseif inst.fire and other.components.burnable then
                other.components.burnable:Ignite()
                other.components.health:DoDelta(-45)
            end
        elseif other and other.components.health ~= nil and inst.level >= 7000 then
            if inst.loud_1 or inst.loud_2 or inst.loud_3 then
                SpawnPrefab("lightning").Transform:SetPosition(other:GetPosition():Get())
            end
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            local fx = SpawnPrefab("firering_fx")
            fx.Transform:SetScale(0.6, 0.6, 0.6)
            fx.Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-100)
            --inst.components.sanity:DoDelta(-5)
            inst.components.combat:SetRange(2)
            other.burn = false
            if inst.wormlight == nil then
                inst.AnimState:SetBloomEffectHandle("")
            end
            if inst.in_shadow then
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                inst.in_shadow = false
            end
            inst.switch = false
            inst:RemoveEventCallback("onhitother", on_hitLightnings_9)
            if inst.frost and other.components.freezable then
                other.components.freezable:AddColdness(3)
                other.components.health:DoDelta(-20)
            elseif inst.fire and other.components.burnable then
                other.components.burnable:Ignite()
                other.components.health:DoDelta(-60)
            end
        end

        --debuff with power lightning

        if other:HasTag("burn") then
            other:DoTaskInTime(0.3, function()
                SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
                SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
                other:DoTaskInTime(0.4, function()
                    SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
                    local fx_3 = SpawnPrefab("groundpoundring_fx")
                    fx_3.Transform:SetScale(0.3, 0.3, 0.3)
                    fx_3.Transform:SetPosition(other:GetPosition():Get())
                end)

                other.slow = true
                if not other:HasTag("slow") then
                    other:AddTag("slow")
                end

                other.burn = false
                other.bloom = false
                other:RemoveTag("burn")
                if not other:HasTag("lightninggoat") then
                    other.AnimState:SetBloomEffectHandle("")
                    other.bloom = false
                end

                if other:HasTag("slow") then

                    local shocking = SpawnPrefab("musha_spin_fx")
                    shocking.Transform:SetPosition(other:GetPosition():Get())
                    if shocking then
                        local follower = shocking.entity:AddFollower()
                        follower:FollowSymbol(other.GUID, other.components.combat.hiteffectsymbol, 0, 0, 0.5)
                    end

                    if not other.shocked then
                        other.components.health:DoDelta(-25)
                    elseif other.shocked then
                        SpawnPrefab("explode_small").Transform:SetPosition(other:GetPosition():Get())
                        other.components.health:DoDelta(-50)
                        other.shocked = false
                    end

                    local debuff = SpawnPrefab("debuff_short")
                    debuff.Transform:SetPosition(other:GetPosition():Get())
                    if debuff and other:HasTag("slow") then
                        local follower = debuff.entity:AddFollower()
                        if not other:HasTag("cavedweller") then
                            follower:FollowSymbol(other.GUID, other.components.combat.hiteffectsymbol, 0, -50, 0.5)
                        else
                            follower:FollowSymbol(other.GUID, "body", 0, -50, 0.5)
                        end
                        TheWorld:DoPeriodicTask(2, function()
                            if other:HasTag("slow") and not other.components.health:IsDead() then
                                other.components.health:DoDelta(-8)
                                --other.components.combat:GetAttacked(inst, 8)

                            end
                        end)
                    end
                    TheWorld:DoTaskInTime(15, function()
                        if other.components.locomotor ~= nil then
                            other.components.locomotor.groundspeedmultiplier = 1
                            other.slow = false
                            other:RemoveTag("slow")
                            debuff:Remove()
                        end
                    end)
                end
            end)
        end

        if other:HasTag("lightninggoat") and not other:HasTag("charged") then
            --other.charged = true
            --other:AddTag("charged")
        end
        --if other:HasTag("lightninggoat") then
        --	other.sg:GoToState("shocked")
        --end
        --[[if other.components.freezable and other.components.freezable:IsFrozen() and other:HasTag("dragonfly") then
      inst:DoTaskInTime( 1.5, function()  other.components.freezable:Unfreeze() end)
end]]
        if other.components.burnable and other.components.burnable:IsBurning() then
            other.components.burnable:Extinguish()
        end

        local weapon = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if weapon and weapon.components.weapon and weapon:HasTag("musha_items") then
            weapon.components.weapon.stimuli = nil
        end
        --[[local x,y,z = inst.Transform:GetWorldPosition()
local ents = TheSim:FindEntities(x,y,z, 2, {"musha_items"})
for k,v in pairs(ents) do
if v.components.weapon then
v.components.weapon.stimuli = nil end
end]]
        if inst.switch and inst.frosthammer2 then
            inst.AnimState:OverrideSymbol("swap_object", "swap_frosthammer2", "frosthammer")
            inst.AnimState:Show("ARM_carry")
            inst.AnimState:Hide("ARM_normal")
        elseif not inst.switch and inst.frosthammer2 then
            inst.AnimState:OverrideSymbol("swap_object", "swap_frosthammer", "frosthammer")
            inst.AnimState:Show("ARM_carry")
            inst.AnimState:Hide("ARM_normal")
        end
    end
end

function InShadow(inst, data)
    if inst.sneaka then
        if inst.active_valkyrie or inst.switch then
            inst.components.combat:SetRange(2)
            inst.switch = false
        end
        local player = GLOBAL.ThePlayer
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 12)
        for k, v in pairs(ents) do
            if v.components.health and not v.components.health:IsDead() and v.components.combat and v.components.combat.target == inst and not (v:HasTag("berrythief") or v:HasTag("prey") or v:HasTag("bird") or v:HasTag("butterfly")) then
                v.components.combat.target = nil
            end
        end
    end
end
function Call_lightining_on(inst, data)

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 12)
    for k, v in pairs(ents) do
        if v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not (v:HasTag("berrythief") or v:HasTag("bird") or v:HasTag("butterfly")) and not v:HasTag("groundspike") and not v:HasTag("player") and not v:HasTag("stalkerminion") and not v:HasTag("yamche") and not v:HasTag("companion") and not inst.components.rider ~= nil and not inst.components.rider:IsRiding() and not inst.sg:HasStateTag("moving") and not inst.sg:HasStateTag("attack") and not v:HasTag("structure") and v.components.combat and (v.components.combat.target == inst or v:HasTag("monster") or v:HasTag("burn") or v:HasTag("werepig") or v:HasTag("frog")) then

            inst.components.locomotor:Stop()
            if --[[inst.switch and inst.active_valkyrie and]] not inst.casting then
                ----------------------------------------------------
                --[[local fx_1 = SpawnPrefab("stalker_shield_musha")
	  fx_1.Transform:SetScale(0.5, 0.5, 0.5)
  	  fx_1.Transform:SetPosition(inst:GetPosition():Get())]]
                if not inst.casting then
                    inst.casting = true
                    if inst.components.spellpower then
                        inst.components.spellpower:DoDelta(-10)
                    end
                    inst.sg:GoToState("musha_book")
                end

                if inst.level < 430 then


                    inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
                    if inst.loud_2 or inst.loud_3 then
                        SpawnPrefab("lightning").Transform:SetPosition(v:GetPosition():Get())
                    else
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                    end

                    if v.components.locomotor and not v:HasTag("ghost") then
                        if not v.components.health.invincible or (TUNING.MUSHA_LIGHTNING_SKILL_BUG and v.prefab == "dragonfly") then
                            v.components.locomotor:StopMoving()
                            if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                                v.sg:GoToState("hit_stunlock")
                            else
                                v.sg:GoToState("hit")
                            end
                        end
                    end
                    local fx_2 = SpawnPrefab("groundpoundring_fx")
                    fx_2.Transform:SetScale(0.4, 0.4, 0.4)
                    fx_2.Transform:SetPosition(inst:GetPosition():Get())

                    v:DoTaskInTime(0.3, function()
                        SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                        v:DoTaskInTime(0.4, function()
                            SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                            local fx_3 = SpawnPrefab("groundpoundring_fx")
                            fx_3.Transform:SetScale(0.3, 0.3, 0.3)
                            fx_3.Transform:SetPosition(v:GetPosition():Get())
                        end)
                        if v:HasTag("burn") then
                            v.slow = true
                            if not v:HasTag("slow") then
                                v:AddTag("slow")
                            end
                        else
                            v.components.health:DoDelta(-10)
                            --v.components.combat:GetAttacked(inst, 10)

                        end
                        if v.components.combat and not v:HasTag("companion") then
                            v.components.combat:SuggestTarget(inst)
                        end
                        v.burn = false
                        v.bloom = false
                        v:RemoveTag("burn")
                        if not v:HasTag("lightninggoat") then
                            v.AnimState:SetBloomEffectHandle("")
                            v.bloom = false
                        end

                        if v:HasTag("slow") then

                            --[[local shocking = SpawnPrefab("musha_spin_fx")
		shocking.Transform:SetPosition(v:GetPosition():Get())
		if shocking then
		local follower = shocking.entity:AddFollower()
		follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5 )
		end	]]

                            if not v.shocked then
                                v.components.health:DoDelta(-25)
                                --v.components.combat:GetAttacked(inst, 20)
                            elseif v.shocked then
                                SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                                v.components.health:DoDelta(-40)
                                --v.components.combat:GetAttacked(inst, 40)

                                local shocking = SpawnPrefab("musha_spin_fx")
                                shocking.Transform:SetPosition(v:GetPosition():Get())
                                if shocking then
                                    local follower = shocking.entity:AddFollower()
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                                end

                                v.shocked = false
                            end

                            local debuff = SpawnPrefab("debuff_short")
                            debuff.Transform:SetPosition(v:GetPosition():Get())
                            if debuff and v:HasTag("slow") then
                                local follower = debuff.entity:AddFollower()
                                if not v:HasTag("cavedweller") then
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, -50, 0.5)
                                else
                                    follower:FollowSymbol(v.GUID, "body", 0, -50, 0.5)
                                end
                                TheWorld:DoPeriodicTask(2, function()
                                    if v:HasTag("slow") and not v.components.health:IsDead() then
                                        v.components.health:DoDelta(-2)
                                        --
                                    end
                                end)
                            end
                            TheWorld:DoTaskInTime(15, function()
                                if v.components.locomotor then
                                    v.components.locomotor.groundspeedmultiplier = 1
                                    v.slow = false
                                    v:RemoveTag("slow")
                                    debuff:Remove()
                                end
                            end)
                        elseif not v:HasTag("slow") then
                            v:AddTag("burn")
                        end
                    end)

                elseif inst.level >= 430 and inst.level < 1880 then


                    inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
                    if inst.loud_2 or inst.loud_3 then

                        SpawnPrefab("lightning").Transform:SetPosition(v:GetPosition():Get())
                    else
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                    end

                    if v.components.locomotor and not v:HasTag("ghost") then
                        if not v.components.health.invincible or (TUNING.MUSHA_LIGHTNING_SKILL_BUG and v.prefab == "dragonfly") then
                            v.components.locomotor:StopMoving()
                            if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                                v.sg:GoToState("hit_stunlock")
                            else
                                v.sg:GoToState("hit")
                            end
                        end
                    end
                    local fx_2 = SpawnPrefab("groundpoundring_fx")
                    fx_2.Transform:SetScale(0.4, 0.4, 0.4)
                    fx_2.Transform:SetPosition(inst:GetPosition():Get())

                    v:DoTaskInTime(0.3, function()
                        SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                        v:DoTaskInTime(0.4, function()
                            SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                            local fx_3 = SpawnPrefab("groundpoundring_fx")
                            fx_3.Transform:SetScale(0.3, 0.3, 0.3)
                            fx_3.Transform:SetPosition(v:GetPosition():Get())
                        end)
                        if v:HasTag("burn") then
                            v.slow = true
                            if not v:HasTag("slow") then
                                v:AddTag("slow")
                            end
                        else

                            v.components.health:DoDelta(-15)
                            --v.components.combat:GetAttacked(inst, 15)
                        end
                        if v.components.combat and not v:HasTag("companion") then
                            v.components.combat:SuggestTarget(inst)
                        end
                        v.burn = false
                        v.bloom = false
                        v:RemoveTag("burn")
                        if not v:HasTag("lightninggoat") then
                            v.AnimState:SetBloomEffectHandle("")
                            v.bloom = false
                        end

                        if v:HasTag("slow") then

                            if not v.shocked then
                                v.components.health:DoDelta(-30)
                                --v.components.combat:GetAttacked(inst, 30)
                            elseif v.shocked then
                                SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                                v.components.health:DoDelta(-50)
                                --v.components.combat:GetAttacked(inst, 50)

                                local shocking = SpawnPrefab("musha_spin_fx")
                                shocking.Transform:SetPosition(v:GetPosition():Get())
                                if shocking then
                                    local follower = shocking.entity:AddFollower()
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                                end

                                v.shocked = false
                            end

                            local debuff = SpawnPrefab("debuff_short")
                            debuff.Transform:SetPosition(v:GetPosition():Get())
                            if debuff and v:HasTag("slow") then
                                local follower = debuff.entity:AddFollower()
                                if not v:HasTag("cavedweller") then
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, -50, 0.5)
                                else
                                    follower:FollowSymbol(v.GUID, "body", 0, -50, 0.5)
                                end
                                TheWorld:DoPeriodicTask(2, function()
                                    if v:HasTag("slow") and not v.components.health:IsDead() then
                                        v.components.health:DoDelta(-4)
                                        --
                                    end
                                end)
                            end
                            TheWorld:DoTaskInTime(15, function()
                                if v.components.locomotor then
                                    v.components.locomotor.groundspeedmultiplier = 1
                                    v.slow = false
                                    v:RemoveTag("slow")
                                    debuff:Remove()
                                end
                            end)
                        elseif not v:HasTag("slow") then
                            v:AddTag("burn")
                        end
                    end)

                elseif inst.level >= 1880 and inst.level < 7000 then


                    inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
                    if inst.loud_2 or inst.loud_3 then

                        SpawnPrefab("lightning").Transform:SetPosition(v:GetPosition():Get())
                    else
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                    end

                    if v.components.locomotor and not v:HasTag("ghost") then
                        if not v.components.health.invincible or (TUNING.MUSHA_LIGHTNING_SKILL_BUG and v.prefab == "dragonfly") then
                            v.components.locomotor:StopMoving()
                            if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                                v.sg:GoToState("hit_stunlock")
                            else
                                v.sg:GoToState("hit")
                            end
                        end
                    end
                    local fx_2 = SpawnPrefab("groundpoundring_fx")
                    fx_2.Transform:SetScale(0.4, 0.4, 0.4)
                    fx_2.Transform:SetPosition(inst:GetPosition():Get())

                    v:DoTaskInTime(0.3, function()
                        SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                        v:DoTaskInTime(0.4, function()
                            SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                            local fx_3 = SpawnPrefab("groundpoundring_fx")
                            fx_3.Transform:SetScale(0.3, 0.3, 0.3)
                            fx_3.Transform:SetPosition(v:GetPosition():Get())
                        end)
                        if v:HasTag("burn") then
                            v.slow = true
                            if not v:HasTag("slow") then
                                v:AddTag("slow")
                            end
                        else

                            v.components.health:DoDelta(-20)
                            --v.components.combat:GetAttacked(inst, 20)
                        end
                        if v.components.combat and not v:HasTag("companion") then
                            v.components.combat:SuggestTarget(inst)
                        end
                        v.burn = false
                        v.bloom = false
                        v:RemoveTag("burn")
                        if not v:HasTag("lightninggoat") then
                            v.AnimState:SetBloomEffectHandle("")
                            v.bloom = false
                        end

                        if v:HasTag("slow") then


                            if not v.shocked then
                                v.components.health:DoDelta(-35)
                                --v.components.combat:GetAttacked(inst, 35)
                            elseif v.shocked then
                                SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                                v.components.health:DoDelta(-60)
                                --v.components.combat:GetAttacked(inst, 60)

                                local shocking = SpawnPrefab("musha_spin_fx")
                                shocking.Transform:SetPosition(v:GetPosition():Get())
                                if shocking then
                                    local follower = shocking.entity:AddFollower()
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                                end

                                v.shocked = false
                            end

                            local debuff = SpawnPrefab("debuff_short")
                            debuff.Transform:SetPosition(v:GetPosition():Get())
                            if debuff and v:HasTag("slow") then
                                local follower = debuff.entity:AddFollower()
                                if not v:HasTag("cavedweller") then
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, -50, 0.5)
                                else
                                    follower:FollowSymbol(v.GUID, "body", 0, -50, 0.5)
                                end
                                TheWorld:DoPeriodicTask(2, function()
                                    if v:HasTag("slow") and not v.components.health:IsDead() then
                                        v.components.health:DoDelta(-6)
                                        --
                                    end
                                end)
                            end
                            TheWorld:DoTaskInTime(15, function()
                                if v.components.locomotor then
                                    v.components.locomotor.groundspeedmultiplier = 1
                                    v.slow = false
                                    v:RemoveTag("slow")
                                    debuff:Remove()
                                end
                            end)
                        elseif not v:HasTag("slow") then
                            v:AddTag("burn")

                        end
                    end)

                elseif inst.level >= 7000 then


                    inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
                    if inst.loud_2 or inst.loud_3 then

                        SpawnPrefab("lightning").Transform:SetPosition(v:GetPosition():Get())
                    else
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                    end

                    if v.components.locomotor and not v:HasTag("ghost") then
                        if not v.components.health.invincible or (TUNING.MUSHA_LIGHTNING_SKILL_BUG and v.prefab == "dragonfly") then
                            v.components.locomotor:StopMoving()
                            if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                                v.sg:GoToState("hit_stunlock")
                            else
                                v.sg:GoToState("hit")
                            end
                        end
                    end
                    local fx_2 = SpawnPrefab("groundpoundring_fx")
                    fx_2.Transform:SetScale(0.4, 0.4, 0.4)
                    fx_2.Transform:SetPosition(inst:GetPosition():Get())

                    v:DoTaskInTime(0.3, function()
                        SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                        v:DoTaskInTime(0.4, function()
                            SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                            local fx_3 = SpawnPrefab("groundpoundring_fx")
                            fx_3.Transform:SetScale(0.3, 0.3, 0.3)
                            fx_3.Transform:SetPosition(v:GetPosition():Get())
                        end)
                        if v:HasTag("burn") then
                            v.slow = true
                            if not v:HasTag("slow") then
                                v:AddTag("slow")
                            end
                        else

                            v.components.health:DoDelta(-25)
                            --v.components.combat:GetAttacked(inst, 25)
                        end
                        if v.components.combat and not v:HasTag("companion") then
                            v.components.combat:SuggestTarget(inst)
                        end
                        v.burn = false
                        v.bloom = false
                        v:RemoveTag("burn")
                        if not v:HasTag("lightninggoat") then
                            v.AnimState:SetBloomEffectHandle("")
                            v.bloom = false
                        end

                        if v:HasTag("slow") then


                            if not v.shocked then
                                v.components.health:DoDelta(-40)
                                --v.components.combat:GetAttacked(inst, 40)
                            elseif v.shocked then
                                SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                                v.components.health:DoDelta(-70)
                                --v.components.combat:GetAttacked(inst, 70)

                                local shocking = SpawnPrefab("musha_spin_fx")
                                shocking.Transform:SetPosition(v:GetPosition():Get())
                                if shocking then
                                    local follower = shocking.entity:AddFollower()
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                                end

                                v.shocked = false
                            end

                            local debuff = SpawnPrefab("debuff_short")
                            debuff.Transform:SetPosition(v:GetPosition():Get())
                            if debuff and v:HasTag("slow") then
                                local follower = debuff.entity:AddFollower()
                                if not v:HasTag("cavedweller") then
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, -50, 0.5)
                                else
                                    follower:FollowSymbol(v.GUID, "body", 0, -50, 0.5)
                                end
                                TheWorld:DoPeriodicTask(2, function()
                                    if v:HasTag("slow") and not v.components.health:IsDead() then
                                        v.components.health:DoDelta(-8)
                                        --
                                    end
                                end)
                            end
                            TheWorld:DoTaskInTime(15, function()
                                if v.components.locomotor then
                                    v.components.locomotor.groundspeedmultiplier = 1
                                    v.slow = false
                                    v:RemoveTag("slow")
                                    debuff:Remove()
                                end
                            end)
                        elseif not v:HasTag("slow") then
                            v:AddTag("burn")
                        end
                    end)

                end
            end
            if v.components.combat and not v:HasTag("companion") then
                v.components.combat:SuggestTarget(inst)
            end
        end
    end
end
function Lightning_a(inst)
    inst.writing = false
    if inst.sneaka then
        --inst.components.talker:Say("Be quiet..")
        if not inst.poison_sneaka then
            if inst.components.sanity.current > 10 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_READY_POISON)
                inst.components.sanity:DoDelta(-25)
                inst.poison_sneaka = true
                local poison_sneaka = SpawnPrefab("shadowbomb_r")
                if poison_sneaka then
                    poison_sneaka.entity:SetParent(inst.entity)
                    poison_sneaka.Follower:FollowSymbol(inst.GUID, "headbase", -5, -225, 0.5)
                end
            elseif inst.components.sanity.current <= 25 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SANITY)
            end
        elseif inst.poison_sneaka then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_CANCEL_POISON)
            inst.poison_sneaka = false
            inst.components.sanity:DoDelta(25)
        end

    else

        if not inst.writing and inst.berserk then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GRRR)
            local fx = SpawnPrefab("stalker_shield_musha")
            fx.Transform:SetScale(0.5, 0.5, 0.5)
            fx.Transform:SetPosition(inst:GetPosition():Get())
            local shocking = SpawnPrefab("musha_spin_fx")
            shocking.Transform:SetPosition(inst:GetPosition():Get())
            if shocking then
                local follower = shocking.entity:AddFollower()
                --inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)
            end
            local x, y, z = inst.Transform:GetWorldPosition()
            local ents = TheSim:FindEntities(x, y, z, 10)
            for _, v in pairs(ents) do
                if inst.components.spellpower.current > 1 and v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not v.components.health:IsDead() and not (v:HasTag("berrythief") or v:HasTag("bird") or v:HasTag("butterfly")) and not v:HasTag("groundspike") and not v:HasTag("player") and not v:HasTag("stalkerminion") and not v:HasTag("structure") and not v:HasTag("groundspike") and not v:HasTag("stalkerminion") and v.components.locomotor and not v.ghost_spark and v.components.combat and (v.components.combat.target == inst or v:HasTag("monster") or v:HasTag("burn") or v:HasTag("werepig") or v:HasTag("frog")) then
                    --cost
                    inst.components.spellpower:DoDelta(-1)

                    v.ghost_spark = true
                    if inst.loud_1 or inst.loud_2 then
                        SpawnPrefab("lightning").Transform:SetPosition(v:GetPosition():Get())
                    else
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                    end
                    inst:DoTaskInTime(0.6, function()
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                    end)

                    -- lightning skill cost
                    --inst.components.sanity:DoDelta(-3)
                    if v:HasTag("burn") and v.components.combat ~= nil then

                        SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                        if not v:HasTag("slow") then
                            v:AddTag("slow")
                        end
                        if v:HasTag("slow") then

                            --[[local shocking = SpawnPrefab("musha_spin_fx")
		shocking.Transform:SetPosition(v:GetPosition():Get())
		if shocking then
		local follower = shocking.entity:AddFollower()
		follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5 )
		end	]]

                            if not v.shocked then
                                v.components.health:DoDelta(-30)
                                --v.components.combat:GetAttacked(inst, 40)
                            elseif v.shocked then
                                SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                                v.components.health:DoDelta(-45)
                                --v.components.combat:GetAttacked(inst, 65)

                                local shocking = SpawnPrefab("musha_spin_fx")
                                shocking.Transform:SetPosition(v:GetPosition():Get())
                                if shocking then
                                    local follower = shocking.entity:AddFollower()
                                    --inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                                end

                                v.shocked = false

                            end

                            local debuff = SpawnPrefab("debuff_short")
                            debuff.Transform:SetPosition(v:GetPosition():Get())
                            if debuff and v:HasTag("slow") then
                                local follower = debuff.entity:AddFollower()
                                if not v:HasTag("cavedweller") then
                                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, -50, 0.5)
                                else
                                    follower:FollowSymbol(v.GUID, "body", 0, -50, 0.5)
                                end
                                TheWorld:DoPeriodicTask(2, function()
                                    if v:HasTag("slow") and not v.components.health:IsDead() then
                                        v.components.health:DoDelta(-2)
                                        --
                                    end
                                end)
                            end
                            TheWorld:DoTaskInTime(15, function()
                                if v.components.locomotor then
                                    v.components.locomotor.groundspeedmultiplier = 1
                                    v.slow = false
                                    v:RemoveTag("slow")
                                    debuff:Remove()
                                end
                            end)
                        end
                    else
                        v.components.health:DoDelta(-25)
                        --v.components.combat:GetAttacked(inst, 30)
                    end
                    --[[if v.ghost_spark and v:HasTag("spider") then
					v.sg:GoToState("hit_stunlock")
				else
					v.sg:GoToState("hit")
				end]]
                    if v.components.locomotor and not v:HasTag("ghost") then
                        if not v.components.health.invincible or (TUNING.MUSHA_LIGHTNING_SKILL_BUG and v.prefab == "dragonfly") then
                            v.components.locomotor:StopMoving()
                            if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                                v.sg:GoToState("hit_stunlock")
                            else
                                v.sg:GoToState("hit")
                            end
                        end
                    end

                    if v.components.combat and not v:HasTag("companion") then
                        v.components.combat:SuggestTarget(inst)
                    end
                    v:DoTaskInTime(3, function()
                        v.ghost_spark = false
                    end)
                end
            end

        elseif not inst.writing and not inst.berserk then

            if inst.components.stamina_sleep.current >= 20 and inst.components.sanity.current >= 0 and not inst.components.health:IsDead() and not inst.active_valkyrie and not inst.switch and inst.valkyrie_on then
                inst.active_valkyrie = true

                --inst:DoTaskInTime( 60, function() inst.active_valkyrie = false SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get()) end)
            elseif (inst.components.stamina_sleep.current < 20 or inst.components.sanity.current <= 0) and not inst.active_valkyrie and inst.valkyrie_on then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_GRRR)
                if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
                    inst.sg:GoToState("repelled")
                else
                    inst.sg:GoToState("mindcontrolled_pst")
                end
                inst.components.combat:SetRange(2)
                if inst.wormlight == nil then
                    inst.AnimState:SetBloomEffectHandle("")
                end
                if inst.in_shadow then
                    inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                    inst.in_shadow = false
                end
                inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
                inst.switch = false
                inst.active_valkyrie = false

            elseif inst.components.sanity.current <= 0 and inst.active_valkyrie and inst.valkyrie_on then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SANITY)
                if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
                    inst.sg:GoToState("repelled")
                else
                    inst.sg:GoToState("mindcontrolled_pst")
                end
                inst.components.combat:SetRange(2)
                inst:RemoveEventCallback("onhitother", on_hitLightnings_9)

                if inst.wormlight == nil then
                    inst.AnimState:SetBloomEffectHandle("")
                end
                if inst.in_shadow then
                    inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                    inst.in_shadow = false
                end
                inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
                SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                inst.switch = false
                inst.active_valkyrie = false
                --inst.components.sanity:DoDelta(4)
            end
            if inst.components.stamina_sleep.current >= 20 and not inst.switch and inst.components.sanity.current > 0 and inst.level < 430 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") and not (inst.vl1 or inst.vl2 or inst.vl3 or inst.vl4 or inst.vl5 or inst.vl6 or inst.vl7 or inst.vl8) and inst.valkyrie_on then
                if inst.components.spellpower.current >= 9 then
                    inst.components.spellpower:DoDelta(-9)
                    inst.lightning_spell_cost = true
                    inst.components.combat:SetRange(10, 12)
                    inst:ListenForEvent("onhitother", on_hitLightnings_9)

                    inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                    local fx = SpawnPrefab("groundpoundring_fx")
                    fx.Transform:SetScale(0.3, 0.3, 0.3)
                    fx.Transform:SetPosition(inst:GetPosition():Get())
                    if not inst.sneak_pang then
                        inst:DoTaskInTime(2, function()
                            if inst.switch then
                                inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
                            end
                        end)
                    end
                end
                inst.switch = true

                local shocking = SpawnPrefab("musha_spin_fx")
                shocking.Transform:SetPosition(inst:GetPosition():Get())
                if shocking then
                    local follower = shocking.entity:AddFollower()
                    follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)

                end
                --Call_lightining_on(inst)
                --inst.components.sanity:DoDelta(-2)
            elseif inst.components.stamina_sleep.current >= 20 and not inst.switch and inst.components.sanity.current > 0 and inst.level >= 430 and inst.level < 1880 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") and not (inst.vl1 or inst.vl2 or inst.vl3 or inst.vl4 or inst.vl5 or inst.vl6 or inst.vl7 or inst.vl8) and inst.valkyrie_on then
                if inst.components.spellpower.current >= 9 then
                    inst.components.spellpower:DoDelta(-9)
                    inst.lightning_spell_cost = true
                    inst.components.combat:SetRange(10, 12)
                    inst:ListenForEvent("onhitother", on_hitLightnings_9)

                    inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                    local fx = SpawnPrefab("groundpoundring_fx")
                    fx.Transform:SetScale(0.3, 0.3, 0.3)
                    fx.Transform:SetPosition(inst:GetPosition():Get())
                    if not inst.sneak_pang then
                        inst:DoTaskInTime(2, function()
                            if inst.switch then
                                inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
                            end
                        end)
                    end
                end
                inst.switch = true

                local shocking = SpawnPrefab("musha_spin_fx")
                shocking.Transform:SetPosition(inst:GetPosition():Get())
                if shocking then
                    local follower = shocking.entity:AddFollower()
                    follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)

                end
                --Call_lightining_on(inst)
                --inst.components.sanity:DoDelta(-2)
                if not inst.berserk then
                    --inst.components.talker:Say("Valkyrie!")
                end
            elseif inst.components.stamina_sleep.current >= 20 and not inst.switch and inst.components.sanity.current > 0 and inst.level >= 1880 and inst.level < 7000 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") and not (inst.vl1 or inst.vl2 or inst.vl3 or inst.vl4 or inst.vl5 or inst.vl6 or inst.vl7 or inst.vl8) and inst.valkyrie_on then
                if inst.components.spellpower.current >= 9 then
                    inst.components.spellpower:DoDelta(-9)
                    inst.lightning_spell_cost = true
                    inst.components.combat:SetRange(10, 12)
                    inst:ListenForEvent("onhitother", on_hitLightnings_9)

                    inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                    local fx = SpawnPrefab("groundpoundring_fx")
                    fx.Transform:SetScale(0.3, 0.3, 0.3)
                    fx.Transform:SetPosition(inst:GetPosition():Get())
                    if not inst.sneak_pang then
                        inst:DoTaskInTime(2, function()
                            if inst.switch then
                                inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
                            end
                        end)
                    end
                end
                inst.switch = true

                local shocking = SpawnPrefab("musha_spin_fx")
                shocking.Transform:SetPosition(inst:GetPosition():Get())
                if shocking then
                    local follower = shocking.entity:AddFollower()
                    follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)

                end
                --Call_lightining_on(inst)
                --inst.components.sanity:DoDelta(-2)
                if not inst.berserk then
                    --inst.components.talker:Say("Valkyrie!")
                end
            elseif inst.components.stamina_sleep.current >= 20 and not inst.switch and inst.components.sanity.current > 0 and inst.level >= 7000 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") and not (inst.vl1 or inst.vl2 or inst.vl3 or inst.vl4 or inst.vl5 or inst.vl6 or inst.vl7 or inst.vl8) and inst.valkyrie_on then
                if inst.components.spellpower.current >= 9 then
                    inst.components.spellpower:DoDelta(-9)
                    inst.lightning_spell_cost = true
                    inst.components.combat:SetRange(10, 12)
                    inst:ListenForEvent("onhitother", on_hitLightnings_9)

                    inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                    local fx = SpawnPrefab("groundpoundring_fx")
                    fx.Transform:SetScale(0.3, 0.3, 0.3)
                    fx.Transform:SetPosition(inst:GetPosition():Get())
                    if not inst.sneak_pang then
                        inst:DoTaskInTime(2, function()
                            if inst.switch then
                                inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
                            end
                        end)
                    end
                end
                inst.switch = true

                local shocking = SpawnPrefab("musha_spin_fx")
                shocking.Transform:SetPosition(inst:GetPosition():Get())
                if shocking then
                    local follower = shocking.entity:AddFollower()
                    follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)

                end
                --Call_lightining_on(inst)
                --inst.components.sanity:DoDelta(-2)

            elseif not inst.switch and not inst.components.health:IsDead() and (inst.vl1 or inst.vl2 or inst.vl3 or inst.vl4 or inst.vl5 or inst.vl6 or inst.vl7 or inst.vl8) and inst.valkyrie_on then
                inst.components.combat:SetRange(2)
                inst:RemoveEventCallback("onhitother", on_hitLightnings_9)

                if inst.wormlight == nil then
                    inst.AnimState:SetBloomEffectHandle("")
                end
                if inst.in_shadow then
                    inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                    inst.in_shadow = false
                end
                inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
                SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                inst.switch = false
                inst.active_valkyrie = false
                --inst.components.sanity:DoDelta(6)
                if inst.lightning_spell_cost then
                    inst.components.spellpower:DoDelta(6)
                end
            elseif inst.switch and not inst.components.health:IsDead() and inst.valkyrie_on then
                inst.components.combat:SetRange(2)
                inst:RemoveEventCallback("onhitother", on_hitLightnings_9)

                if inst.wormlight == nil then
                    inst.AnimState:SetBloomEffectHandle("")
                end
                if inst.in_shadow then
                    inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                    inst.in_shadow = false
                end
                inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
                SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
                inst.switch = false
                inst.active_valkyrie = false
                --inst.components.sanity:DoDelta(1)
                if inst.lightning_spell_cost then
                    inst.components.spellpower:DoDelta(6)
                end
            elseif not inst.switch and inst.components.sanity.current <= 0 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") and inst.valkyrie_on then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SANITY)
            elseif inst:HasTag("playerghost") then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_REVENGE)

                local x, y, z = inst.Transform:GetWorldPosition()
                local ents = TheSim:FindEntities(x, y, z, 10)
                for k, v in pairs(ents) do
                    if v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not v.ghost_spark and not (v:HasTag("berrythief") or v:HasTag("bird") or v:HasTag("butterfly")) and not v:HasTag("groundspike") and not v:HasTag("player") and not v:HasTag("stalkerminion") and not inst.components.rider ~= nil and not inst.components.rider:IsRiding() and not inst.sg:HasStateTag("moving") and not inst.sg:HasStateTag("attack") and not v:HasTag("structure") and v.components.combat and (v.components.combat.target == inst or v:HasTag("monster") or v:HasTag("burn") or v:HasTag("werepig") or v:HasTag("frog")) then
                        v.ghost_spark = true
                        SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                        if v.ghost_spark then
                            local shocking = SpawnPrefab("musha_spin_fx")
                            shocking.Transform:SetPosition(v:GetPosition():Get())
                            if shocking then
                                local follower = shocking.entity:AddFollower()
                                inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                                follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                            end
                        end
                        v.components.health:DoDelta(-10)
                        if v.ghost_spark and v:HasTag("spider") and not v:HasTag("spiderqueen") then
                            v.sg:GoToState("hit_stunlock")
                        elseif v.ghost_spark and v:HasTag("hound") then
                            v.sg:GoToState("hit")
                        end
                        v:DoTaskInTime(3, function()
                            v.ghost_spark = false
                        end)

                    end
                end

            end
            --inst:ListenForEvent("killed", onkilll)
            if not inst.valkyrie_on and not inst:HasTag("playerghost") then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_EXP .. "\n[REQUIRE]: level 3")
            end
            local x, y, z = inst.Transform:GetWorldPosition()
            local ents = TheSim:FindEntities(x, y, z, 40, { "yamcheb" })
            for k, v in pairs(ents) do
                if inst.components.leader:IsFollower(v) and not inst.switch then
                    --v.yamche_lightning = false
                elseif inst.components.leader:IsFollower(v) and inst.switch then
                    v.yamche_lightning = true
                end
            end

            local weapon = inst.components.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS)
            if inst.switch and weapon and weapon.components.weapon then
                weapon.components.weapon.stimuli = "electric"
            elseif not inst.switch and weapon and weapon.components.weapon and not weapon:HasTag("electric_weapon") then
                weapon.components.weapon.stimuli = nil
            end

            ----inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
        end
    end
    if inst.switch and inst.frosthammer2 then
        inst.AnimState:OverrideSymbol("swap_object", "swap_frosthammer2", "frosthammer")
        inst.AnimState:Show("ARM_carry")
        inst.AnimState:Hide("ARM_normal")
    elseif not inst.switch and inst.frosthammer2 then
        inst.AnimState:OverrideSymbol("swap_object", "swap_frosthammer", "frosthammer")
        inst.AnimState:Show("ARM_carry")
        inst.AnimState:Hide("ARM_normal")
    end
end
AddModRPCHandler("musha", "Lightning_a", Lightning_a)

--shield
--active shield
function shield_go(inst, attacked, data)

    if not inst.components.health:IsDead() and inst.level < 430 and not inst.activec0 and inst.shield_level1 then
        --inst.components.talker:Say("Shield on!!")
        --inst.components.health:SetAbsorptionAmount(1)
        local fx = SpawnPrefab("forcefieldfxx")
        inst.on_sparkshield = true

        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
        fx.entity:SetParent(inst.entity)
        if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
            fx.Transform:SetScale(2, 2, 2)
        else
            fx.Transform:SetScale(0.8, 0.8, 0.8)
        end
        fx.Transform:SetPosition(0, 0.2, 0)
        local fx_hitanim = function()
            fx.AnimState:PlayAnimation("hit")
            fx.AnimState:PushAnimation("idle_loop")
        end
        fx:ListenForEvent("blocked", fx_hitanim, inst)
        inst.activec0 = true
        inst.timec1 = true
        inst:DoTaskInTime(--[[Duration]] 12, function()
            fx:RemoveEventCallback("blocked", fx_hitanim, inst)

            if inst:IsValid() then
                fx.kill_fx(fx)

                inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_COOL_90)
                inst.on_sparkshield = false

                inst:DoTaskInTime(--[[Cooldown]] 90, function()
                    inst.activec0 = false
                    inst.timec1 = false
                    inst.casting = false
                end)
            end
        end)
    end
    if not inst.components.health:IsDead() and inst.level >= 430 and inst.level < 1880 and not inst.activec0 and inst.shield_level2 then
        --inst.components.talker:Say("Shield on!!")
        --inst.components.health:SetAbsorptionAmount(1)
        local fx = SpawnPrefab("forcefieldfxx")
        inst.on_sparkshield = true

        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
        fx.entity:SetParent(inst.entity)
        if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
            fx.Transform:SetScale(2, 2, 2)
        else
            fx.Transform:SetScale(0.8, 0.8, 0.8)
        end
        fx.Transform:SetPosition(0, 0.2, 0)
        local fx_hitanim = function()
            fx.AnimState:PlayAnimation("hit")
            fx.AnimState:PushAnimation("idle_loop")
        end
        fx:ListenForEvent("blocked", fx_hitanim, inst)
        inst.activec0 = true
        inst.timec2 = true
        inst:DoTaskInTime(--[[Duration]] 12, function()
            fx:RemoveEventCallback("blocked", fx_hitanim, inst)
            if inst:IsValid() then
                fx.kill_fx(fx)

                inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_COOL_80)
                inst.on_sparkshield = false
                inst:DoTaskInTime(--[[Cooldown]] 80, function()
                    inst.activec0 = false
                    inst.timec2 = false
                end)
            end
        end)
    end
    if not inst.components.health:IsDead() and inst.level >= 1880 and inst.level < 7000 and not inst.activec0 and inst.shield_level3 then
        --inst.components.talker:Say("Shield on!!")
        --inst.components.health:SetAbsorptionAmount(1)
        local fx = SpawnPrefab("forcefieldfxx")
        inst.on_sparkshield = true

        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
        fx.entity:SetParent(inst.entity)
        if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
            fx.Transform:SetScale(2, 2, 2)
        else
            fx.Transform:SetScale(0.8, 0.8, 0.8)
        end
        fx.Transform:SetPosition(0, 0.2, 0)
        local fx_hitanim = function()
            fx.AnimState:PlayAnimation("hit")
            fx.AnimState:PushAnimation("idle_loop")
        end
        fx:ListenForEvent("blocked", fx_hitanim, inst)
        inst.activec0 = true
        inst.timec3 = true
        inst:DoTaskInTime(--[[Duration]] 12, function()
            fx:RemoveEventCallback("blocked", fx_hitanim, inst)
            if inst:IsValid() then
                fx.kill_fx(fx)

                inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_COOL_70)
                inst.on_sparkshield = false
                inst:DoTaskInTime(--[[Cooldown]] 70, function()
                    inst.activec0 = false
                    inst.timec3 = false
                end)
            end
        end)
    end
    if not inst.components.health:IsDead() and inst.level >= 7000 and not inst.activec0 and inst.shield_level4 then
        --inst.components.talker:Say("Shield on!!")
        --inst.components.health:SetAbsorptionAmount(1)
        local fx = SpawnPrefab("forcefieldfxx")
        inst.on_sparkshield = true

        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
        inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
        fx.entity:SetParent(inst.entity)
        if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
            fx.Transform:SetScale(2, 2, 2)
        else
            fx.Transform:SetScale(0.8, 0.8, 0.8)
        end
        fx.Transform:SetPosition(0, 0.2, 0)
        local fx_hitanim = function()
            fx.AnimState:PlayAnimation("hit")
            fx.AnimState:PushAnimation("idle_loop")
        end
        fx:ListenForEvent("blocked", fx_hitanim, inst)
        inst.activec0 = true
        inst.timec4 = true
        inst:DoTaskInTime(--[[Duration]] 12, function()
            fx:RemoveEventCallback("blocked", fx_hitanim, inst)
            if inst:IsValid() then
                fx.kill_fx(fx)

                inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_COOL_60)
                inst.on_sparkshield = false

                --[[if  inst.berserk and inst.berserk_armor_1 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.15)
	elseif  inst.berserk and inst.berserk_armor_2 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.3)
	elseif  inst.berserk and inst.berserk_armor_3 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.45)
	elseif  inst.valkyrie and not (inst.valkyrie_armor_1 or inst.valkyrie_armor_2 or inst.valkyrie_armor_3 or inst.valkyrie_armor_4) and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.1)
	elseif  inst.valkyrie and inst.valkyrie_armor_1 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.1)
	elseif  inst.valkyrie and inst.valkyrie_armor_2 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.2)
	elseif  inst.valkyrie and inst.valkyrie_armor_3 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.25)
	elseif  inst.valkyrie and inst.valkyrie_armor_4 and not inst.music_armor then
	inst.components.health:SetAbsorptionAmount(0.3)
	else
	inst.components.health:SetAbsorptionAmount(0)
	end	]]

                --inst.components.health:SetAbsorptionAmount(0)
                inst:DoTaskInTime(--[[Cooldown]] 60, function()
                    inst.activec0 = false
                    inst.timec4 = false
                end)
            end
        end)
    end
    ----inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
end

---
function shieldgo(inst)
    if not inst.activec0 and not inst.timec1 and inst.level < 430 then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_FULL)
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
        inst.timec1 = true
    elseif not inst.activec0 and not inst.timec2 and inst.level >= 430 and inst.level < 1880 then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_FULL)
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
        inst.timec2 = true
    elseif not inst.activec0 and not inst.timec3 and inst.level >= 1880 and inst.level < 7000 then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_FULL)
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
        inst.timec3 = true
    elseif not inst.activec0 and not inst.timec4 and inst.level >= 7000 then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_FULL)
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
        inst.timec4 = true
    end
    ----inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
end
function on_shield_act(inst)

    inst.writing = false
    if not inst.writing then
        if inst.components.health ~= nil and not inst.components.health:IsDead() and not inst:HasTag("playerghost") then
            inst:ListenForEvent("hungerdelta", shieldgo)
            --inst:ListenForEvent("attacked", Sparkshield_1)
            if inst.level < 430 then
                inst.shield_level1 = true
            elseif inst.level >= 430 and inst.level < 1880 then
                inst.shield_level2 = true
                inst.shield_level1 = false
            elseif inst.level >= 1880 and inst.level < 7000 then
                inst.shield_level3 = true
                inst.shield_level2 = false
                inst.shield_level1 = false
            elseif inst.level >= 7000 then
                inst.shield_level4 = true
                inst.shield_level3 = false
                inst.shield_level2 = false
                inst.shield_level1 = false
            end

            if not inst.activec0 and inst.components.spellpower.current >= 30 then
                --[[local fx_1 = SpawnPrefab("stalker_shield_musha")
	  fx_1.Transform:SetScale(0.4, 0.4, 0.4)
  	  fx_1.Transform:SetPosition(inst:GetPosition():Get())]]
                --inst.components.locomotor:Stop()
                if not inst.casting and not inst.components.rider:IsRiding() and not inst.sg:HasStateTag("moving") and not inst.sg:HasStateTag("attack") then
                    inst.casting = true
                    --inst.sg:GoToState("book2")
                    --inst.AnimState:PlayAnimation("sing")
                    inst.on_sparkshield = true
                end

                local shocking_self = SpawnPrefab("musha_spin_fx")
                shocking_self.Transform:SetPosition(inst:GetPosition():Get())
                if shocking_self then
                    local follower = shocking_self.entity:AddFollower()
                    follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)
                end

                local x, y, z = inst.Transform:GetWorldPosition()
                local ents = TheSim:FindEntities(x, y, z, 10)
                for k, v in pairs(ents) do
                    if inst.components.sanity and v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not (v:HasTag("berrythief") or v:HasTag("bird") or v:HasTag("butterfly")) and not v:HasTag("groundspike") and not v:HasTag("player") and not v:HasTag("companion") and not v:HasTag("stalkerminion") and not v:HasTag("structure") and v.components.combat ~= nil and (v.components.combat.target == inst or v:HasTag("monster") or v:HasTag("burn")) then

                        SpawnPrefab("sparks").Transform:SetPosition(v:GetPosition():Get())
                        --SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                        local shocking = SpawnPrefab("musha_spin_fx")
                        shocking.Transform:SetPosition(v:GetPosition():Get())
                        if shocking then
                            local follower = shocking.entity:AddFollower()
                            follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                        end

                        if v.components.locomotor and not v:HasTag("ghost") then
                            if not v.components.health.invincible or (TUNING.MUSHA_LIGHTNING_SKILL_BUG and v.prefab == "dragonfly") then
                                v.components.locomotor:StopMoving()
                                if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                                    v.sg:GoToState("hit_stunlock")
                                else
                                    v.sg:GoToState("hit")
                                end
                            end
                        end
                        v.components.health:DoDelta(-20)
                        --v.components.combat:GetAttacked(inst, 10)

                        if v.components.combat and not v:HasTag("companion") then
                            v.components.combat:SuggestTarget(inst)
                        end
                    end
                end

            elseif inst.activec0 or inst.components.spellpower.current < 30 then
                if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
                    inst.sg:GoToState("repelled")
                else
                    inst.sg:GoToState("mindcontrolled_pst")
                end
            end

            if inst.level < 430 and not inst.activec0 and inst.components.spellpower.current >= 30 then

                shield_go(inst)
                if inst.components.spellpower then
                    inst.components.spellpower:DoDelta(-30)
                end
            elseif inst.level >= 430 and inst.level < 1880 and not inst.activec0 and inst.components.spellpower.current >= 30 then

                shield_go(inst)
                if inst.components.spellpower then
                    inst.components.spellpower:DoDelta(-30)
                end
            elseif inst.level >= 1880 and inst.level < 7000 and not inst.activec0 and inst.components.spellpower.current >= 30 then

                shield_go(inst)
                if inst.components.spellpower then
                    inst.components.spellpower:DoDelta(-30)
                end
            elseif inst.level >= 7000 and not inst.activec0 and inst.components.spellpower.current >= 30 then

                shield_go(inst)
                if inst.components.spellpower then
                    inst.components.spellpower:DoDelta(-30)
                end
            elseif inst.components.spellpower.current < 30 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SPELLPOWER .. "\n(30)")
                --inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SLEEPY)

            elseif inst.activec0 then

                inst.shield_level1 = false
                inst.shield_level2 = false
                inst.shield_level3 = false
                inst.shield_level4 = false

            end
            ----inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
        elseif inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_OOOOH)
        end
    end
end

AddModRPCHandler("musha", "on_shield_act", on_shield_act)

---------------------moon tree

function dall_update(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 25, { "dall" })
    for _, v in pairs(ents) do
        if inst.follow_dall and v.components.follower and not v.components.follower.leader and not inst.components.leader:IsFollower(v) and inst.components.leader:CountFollowers("dall") == 0 then
            if not v.onsleep then
                inst.components.leader:AddFollower(v)
                v.yamche = true
                v.sleep_on = false
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_DALL_FOLLOW)
                local emote = "happy"
                if emote ~= nil then
                    MushaCommands.RunTextUserCommand(emote, inst, true)
                end
            elseif v.onsleep then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_DALL_SLEEPY)

            end
        elseif not inst.follow_dall and v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and inst.components.leader:CountFollowers("dall") == 1 then
            if not v.onsleep then
                v.yamche = true
                v.sleep_on = true
                inst.components.leader:RemoveFollowersByTag("dall")
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_DALL_STAY)

            elseif v.onsleep then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_DALL_SLEEPY)

            end
        end
    end
end

function order_dall(inst)
    inst.writing = false
    if not inst.writing then

        if inst.dall_follow and not inst.follow_dall and not inst.components.health:IsDead() and not inst:HasTag("playerghost") then

            inst.follow_dall = true
            dall_update(inst)
        elseif inst.dall_follow and inst.follow_dall and not inst.components.health:IsDead() and not inst:HasTag("playerghost") then

            inst.follow_dall = false
            inst.dall_follow = false
            dall_update(inst)
        elseif not inst.dall_follow and not inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_DALL_LOST)
        elseif inst.dall_follow and not inst.follow_dall and inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_FOLLOW)
            inst.follow_dall = true
            dall_update(inst)
        elseif inst.dall_follow and inst.follow_dall and inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_STAY)
            inst.follow_dall = false
            inst.dall_follow = false
            dall_update(inst)
        elseif not inst.dall_follow and inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_OOOOH)
        end
    end
end

AddModRPCHandler("musha", "dall", order_dall)
-----pet


---------------------arong

function order_arong(inst)
    if inst.musha_pet.arong then
        if inst:HasTag("playerghost") then

            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_STAY)
        else
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_ARONG_STAY)
        end
        inst.musha_pet.arong.yamche = true
        inst.musha_pet.arong.active_hunt = false
        inst.musha_pet.arong.mount = false
        inst.musha_pet.arong.sleep_on = true
        inst.musha_pet.arong.follow = false
        inst.components.leader:RemoveFollowersByTag("Arongb")
        inst.musha_pet.arong.persists = true
        inst.musha_pet.arong = nil
        return
    else
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 25, { "Arongb" })
        for _, v in pairs(ents) do
            if v.components.follower and not v.components.follower.leader then
                if inst:HasTag("playerghost") then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_FOLLOW)
                else
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_ARONG_FOLLOW)
                end
                local emote = "happy"
                if emote ~= nil then
                    MushaCommands.RunTextUserCommand(emote, inst, true)
                end
                inst.components.leader:AddFollower(v)
                inst.musha_pet.arong = v
                v.persists = false
                v.yamche = true
                v.mount = true
                v.sleep_on = false
                v.follow = true
                return
            end
        end
        if inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_OOOOH)
        else
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_ARONG_LOST)
        end
    end
end

AddModRPCHandler("musha", "arong", order_arong)

-----------------------------
--sneak attack --hide in shadow

function on_Sneak_pang(inst, data)
    local other = data.target
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") and not other:HasTag("alignwall") then
        if not inst.sneaka and inst.sneak_pang then
            inst.components.sanity:DoDelta(50)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_UNHIDE)
            inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)

            inst:RemoveTag("notarget")
            inst.sneaka = false
            if inst.poison_sneaka then
                inst.poison_sneaka = false
                inst.components.sanity:DoDelta(10)
            end
            inst.sneak_pang = false
        elseif inst.sneaka and inst.sneak_pang and (other:HasTag("no_target") or other:HasTag("structure") or other:HasTag("wall") or other:HasTag("pillarretracting") or other:HasTag("tentacle_pillar") or other:HasTag("arm") or other:HasTag("shadow")) and other.components.locomotor ~= nil then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_NO_TARGET)
            inst.components.sanity:DoDelta(50)
            --inst.components.talker:Say("Unhide !")
            inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)

            inst:RemoveTag("notarget")
            inst.sneaka = false
            if inst.poison_sneaka then
                inst.poison_sneaka = false
                inst.components.sanity:DoDelta(10)
            end
            inst.sneak_pang = false
        elseif inst.sneaka and inst.sneak_pang and not (other:HasTag("no_target") or other:HasTag("structure") or other:HasTag("wall") or other:HasTag("pillarretracting") or other:HasTag("tentacle_pillar") or other:HasTag("arm") or other:HasTag("shadow")) and other.components.locomotor ~= nil then

            if not (other.sg:HasStateTag("attack") and other.sg:HasStateTag("shield") and other.sg:HasStateTag("moving")) and not other.sg:HasStateTag("frozen") then
                inst.components.sanity:DoDelta(50)
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)

                if inst.level >= 50 and inst.level < 429 then
                    --5
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\nLV(1)")
                    other.components.health:DoDelta(-300)
                elseif inst.level >= 430 and inst.level < 1029 then
                    --10
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\nLV(2)")
                    other.components.health:DoDelta(-400)
                elseif inst.level >= 1030 and inst.level < 1879 then
                    --15
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\nLV(3)")
                    other.components.health:DoDelta(-500)
                elseif inst.level >= 1880 and inst.level < 3199 then
                    --20
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\nLV(4)")
                    other.components.health:DoDelta(-600)
                elseif inst.level >= 3200 and inst.level < 6999 then
                    --25
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\nLV(5)")
                    other.components.health:DoDelta(-700)
                elseif inst.level >= 7000 then
                    --30
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\nLV(6)")
                    other.components.health:DoDelta(-800)
                end

                inst.switch = false
                inst.components.combat:SetRange(2)

                local dark1 = SpawnPrefab("statue_transition")
                local pos = Vector3(other.Transform:GetWorldPosition())
                dark1.Transform:SetPosition(pos:Get())
                dark1.Transform:SetScale(0.5, 4, 0.5)
                local fx = SpawnPrefab("explode_small")
                local pos = Vector3(other.Transform:GetWorldPosition())
                fx.Transform:SetPosition(pos:Get())
                inst:RemoveTag("notarget")
                inst.sneak_pang = false
                inst.sneaka = false
                inst:RemoveEventCallback("onhitother", on_Sneak_pang)

            elseif other.sg:HasStateTag("frozen") then
                inst.components.sanity:DoDelta(50)
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SUCCESS .. "\n" .. STRINGS.MUSHA_TALK_SNEAK_FROZEN)
                if inst.level >= 50 and inst.level < 429 then
                    --5
                    other.components.health:DoDelta(-150)
                elseif inst.level >= 430 and inst.level < 1029 then
                    --10
                    other.components.health:DoDelta(-200)
                elseif inst.level >= 1030 and inst.level < 1879 then
                    --15
                    other.components.health:DoDelta(-250)
                elseif inst.level >= 1880 and inst.level < 3199 then
                    --20
                    other.components.health:DoDelta(-300)
                elseif inst.level >= 3200 and inst.level < 6999 then
                    --25
                    other.components.health:DoDelta(-350)
                elseif inst.level >= 7000 then
                    --30
                    other.components.health:DoDelta(-400)
                end
                local dark1 = SpawnPrefab("statue_transition")
                local pos = Vector3(other.Transform:GetWorldPosition())
                dark1.Transform:SetPosition(pos:Get())
                dark1.Transform:SetScale(0.5, 4, 0.5)
                local fx = SpawnPrefab("explode_small")
                local pos = Vector3(other.Transform:GetWorldPosition())
                fx.Transform:SetPosition(pos:Get())
                inst:RemoveTag("notarget")
                inst.sneak_pang = false
                inst.sneaka = false
                inst:RemoveEventCallback("onhitother", on_Sneak_pang)

            elseif (other.sg:HasStateTag("attack") or other.sg:HasStateTag("shield") or other.sg:HasStateTag("moving")) and not other.sg:HasStateTag("frozen") then
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_FAILED)
                local fx = SpawnPrefab("splash")
                local pos = Vector3(other.Transform:GetWorldPosition())
                fx.Transform:SetPosition(pos:Get())
                inst:RemoveTag("notarget")
                inst.sneak_pang = false
                inst.sneaka = false
                inst:RemoveEventCallback("onhitother", on_Sneak_pang)
                --inst:DoTaskInTime(0.5, function() on_tiny_sleep(inst) end)
            end
            if inst.poison_sneaka then
                inst.poison_sneaka = false
                if other.components.health ~= nil and not other.components.health:IsDead() and other.components.combat ~= nil then
                    local shadowbomb = SpawnPrefab("shadowbomb")
                    if shadowbomb then
                        shadowbomb.entity:SetParent(other.entity)
                        local follower = shadowbomb.entity:AddFollower()
                        if not other:HasTag("cavedweller") then
                            follower:FollowSymbol(other.GUID, other.components.combat.hiteffectsymbol, 0, -200, 0.5)
                        else
                            follower:FollowSymbol(other.GUID, "body", 0, -200, 0.5)
                        end
                    end
                else
                    local cloud = SpawnPrefab("sporecloud2")
                    cloud.Transform:SetPosition(other:GetPosition():Get())
                    cloud:FadeInImmediately()
                end
            end
        end
    end
end

function hide_discorved(inst, data)
    if inst.sneak_pang then
        inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
        inst.sneak_pang = false
        inst.sneaka = false
        inst.poison_sneaka = false
        inst:RemoveTag("notarget")
        local fx = SpawnPrefab("statue_transition_2")
        fx.entity:SetParent(inst.entity)
        fx.Transform:SetScale(1.2, 1.2, 1.2)
        fx.Transform:SetPosition(0, 0, 0.5)
        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_ATTACKED)
        inst:RemoveEventCallback("onhitother", on_Sneak_pang)
        inst:RemoveEventCallback("attacked", hide_discorved)
    end
end

function HideIn(inst)
    inst.writing = false
    if not inst.writing then

        if not (inst.tiny_sleep or inst.sleep_on) then
            if inst.level < 50 then
                if inst.sg and not inst.sg:HasStateTag("dead") and inst.components.health and not inst.components.health:IsDead() then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_NEED_EXP)
                    if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
                        inst.sg:GoToState("repelled")
                    else
                        --inst.sg:GoToState("mindcontrolled")
                        inst.sg:GoToState("mindcontrolled_pst")
                    end
                end
            elseif inst.level >= 50 then
                if not inst.sneak_pang and inst.components.sanity.current >= 50 and inst.components.stamina_sleep.current >= 30 then
                    if inst.level >= 50 and inst.level < 429 then
                        --5
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_HIDE .. "(LV1)")
                    elseif inst.level >= 430 and inst.level < 1029 then
                        --10
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_HIDE .. "(LV2)")
                    elseif inst.level >= 1030 and inst.level < 1879 then
                        --15
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_HIDE .. "(LV3)")
                    elseif inst.level >= 1880 and inst.level < 3199 then
                        --20
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_HIDE .. "(LV4)")
                    elseif inst.level >= 3200 and inst.level < 6999 then
                        --25
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_HIDE .. "(LV5)")
                    elseif inst.level >= 7000 then
                        --30
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_HIDE .. "(LV6)")
                    end
                    inst.components.sanity:DoDelta(-50)
                    inst.sneak_pang = true
                    inst.components.colourtweener:StartTween({ 0.3, 0.3, 0.3, 1 }, 0)
                    local fx = SpawnPrefab("statue_transition_2")
                    fx.entity:SetParent(inst.entity)
                    fx.Transform:SetScale(1.2, 1.2, 1.2)
                    fx.Transform:SetPosition(0, 0, 0.5)

                    inst:DoTaskInTime(4, function()
                        if inst.sneak_pang then
                            inst.sneaka = true
                            inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_SHADOW)
                            local fx = SpawnPrefab("stalker_shield_musha")
                            fx.Transform:SetScale(0.5, 0.5, 0.5)
                            fx.Transform:SetPosition(inst:GetPosition():Get())
                            if not inst:HasTag("notarget") then
                                inst:AddTag("notarget")
                            end
                            SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
                            inst.components.colourtweener:StartTween({ 0.1, 0.1, 0.1, 1 }, 0)
                            inst.in_shadow = true
                            InShadow(inst)
                        end
                    end)

                    inst:ListenForEvent("onhitother", on_Sneak_pang)
                    inst:ListenForEvent("attacked", hide_discorved)

                elseif not inst.sneak_pang and inst.components.sanity.current < 50 or inst.components.stamina_sleep.current < 30 then
                    if inst.sg and not inst.sg:HasStateTag("dead") and inst.components.health and not inst.components.health:IsDead() then
                        local say = inst.components.sanity.current < 50 and STRINGS.MUSHA_TALK_NEED_SANITY or STRINGS.MUSHA_TALK_NEED_SLEEPY
                        inst.components.talker:Say(say)
                        if inst.components.rider ~= nil and inst.components.rider:IsRiding() then
                            inst.sg:GoToState("repelled")
                        else
                            inst.sg:GoToState("mindcontrolled_pst")
                        end
                    end
                elseif inst.sneak_pang then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_UNHIDE)
                    inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                    local fx = SpawnPrefab("statue_transition_2")
                    fx.entity:SetParent(inst.entity)
                    fx.Transform:SetScale(1.2, 1.2, 1.2)
                    fx.Transform:SetPosition(0, 0, 0.5)
                    inst.components.sanity:DoDelta(50)
                    inst.sneak_pang = false
                    inst.sneaka = false
                    inst.poison_sneaka = false
                    inst:RemoveTag("notarget")
                    inst:RemoveEventCallback("onhitother", on_Sneak_pang)
                    inst:RemoveEventCallback("attacked", hide_discorved)
                end
            end
        end
    end

end

AddModRPCHandler("musha", "shadows", HideIn)

-----------------------------------------------
function hiteffectsymbol_hound(inst)
    if IsServer then
        inst.components.combat.hiteffectsymbol = "hound_body"
    end
end
function hiteffectsymbol_frog(inst)
    if IsServer then
        inst.components.combat.hiteffectsymbol = "frogsack"
    end
end
function hiteffectsymbol_body(inst)
    if IsServer then
        inst.components.combat.hiteffectsymbol = "body"
    end
end
AddPrefabPostInit("hound", hiteffectsymbol_hound)
AddPrefabPostInit("firehound", hiteffectsymbol_hound)
AddPrefabPostInit("icehound", hiteffectsymbol_hound)
AddPrefabPostInit("frog", hiteffectsymbol_frog)
AddPrefabPostInit("hound", hiteffectsymbol_body)

function electric_weapon(inst)
    if IsServer then
        inst:AddTag("electric_weapon")
    end
end
AddPrefabPostInit("nightstick", electric_weapon)
function no_target(inst)
    if IsServer then
        inst:AddTag("no_target")
    end
end
AddPrefabPostInit("slurtlehole", no_target)

function arms(inst)
    if IsServer then
        inst:AddTag("arm")
    end
end
AddPrefabPostInit("tentacle_pillar_arm", arms)

function green_mush(inst)
    inst:AddTag("mushrooms")
    if IsServer and not inst.components.follower then
        inst:AddComponent("follower")
    end
end
function veggie(inst)
    inst:AddTag("wild_veggie")
    if IsServer and not inst.components.follower then
        inst:AddComponent("follower")
    end
end
AddPrefabPostInit("farm_plant_randomseed", veggie)
AddPrefabPostInit("green_mushroom", green_mush)

-----------------------------------------------
AddModRPCHandler("musha", "visual_human", visual_human)

-----------------------------------------------
---凤凰切换攻击命令
local function yamche2(inst)
    local v = inst.musha_pet.yamche
    if v and v:IsValid() then
        if not inst:HasTag("playerghost") and (not inst.berserks and not inst.fberserk or TheWorld.state.isfullmoon) then
            v.yamche = true
            if v:HasTag("yamcheb") then
                v.attack_mode = MUSHA_YAMCHE_ATTACKMODE[v.attack_mode]

                if v.attack_mode == MUSHA_YAMCHE_ATTACKMODE.active then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNT)
                    v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_OFFENSE)
                elseif v.attack_mode == MUSHA_YAMCHE_ATTACKMODE.defense then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_PROTECT)
                    v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_DEFFENSE)
                else
                    if v.GetSpawnPoint and v:GetSpawnPoint() then
                        v:SaveSpawnPoint(nil, nil, true)
                    end
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_RETREAT)
                    v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_AVOID)
                end

                if v.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace then
                    v.components.follower.canaccepttarget = false
                else
                    v.components.follower.canaccepttarget = true
                end
            end
        elseif not inst:HasTag("playerghost") and (inst.berserks or inst.fberserk) then
            --musha狂暴模式
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_BERSERK)
            v.yamche = true
            if v:HasTag("yamcheb") then
                v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_AVOID)
                v.attack_mode = MUSHA_YAMCHE_ATTACKMODE.crazyness
            end
        elseif inst:HasTag("playerghost") and not inst.berserks and not inst.fberserk then
            v.yamche = true
            if v:HasTag("yamcheb") then
                v.attack_mode = v.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace and MUSHA_YAMCHE_ATTACKMODE.defense or MUSHA_YAMCHE_ATTACKMODE.peace
                if v.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_GHOST)
                    v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_AVOID)
                else
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_OOOOHHHH)
                    v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_DEFFENSE)
                end
            end
        end
    else
        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_ARONG_SLEEPY)
    end
end
AddModRPCHandler("musha", "yamche2", yamche2)

local function yamche3(inst)
    inst.writing = false
    if inst.prefab ~= "musha" and inst.sg:HasStateTag("busy") then
        return
    end
    if not inst.writing then
        local v = inst.musha_pet.yamche
        if v and v:IsValid() then
            if not v.removinv then
                if v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and not inst:HasTag("playerghost") and v.lv == 1 then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LEVEL1)
                    v.yamche = true

                elseif not v.level1 and v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and not inst:HasTag("playerghost") and v.components.container and v.components.container:IsFull() then
                    v.collection_item = not v.collection_item
                    v.working_food = false
                    v.pick1 = false
                    v.drop = true
                    v.item_1 = false
                    v.item_ready_drop = false
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_SHOWME)
                    v.yamche = true

                    SpawnPrefab("dr_warm_loop_2").Transform:SetPosition(v:GetPosition():Get())
                    if v.collection_item and not v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_STUFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x6)")
                    elseif not v.collection_item and not v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_REST .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
                    elseif v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x8)")
                    end

                elseif not v.level1 and v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and not v.pick1 and not inst:HasTag("playerghost") and not v.collection_item then

                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_GATHER)
                    local emote = "cheer"
                    if emote ~= nil then
                        MushaCommands.RunTextUserCommand(emote, inst, true)
                    end
                    v.collection_item = true
                    v.working_food = true
                    v.pick1 = true
                    v.drop = false
                    v.yamche = true

                    if not v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_STUFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x6)")
                    elseif v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "+" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_STUFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x14)")
                    end

                elseif not v.level1 and v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and v.collection_item and not inst:HasTag("playerghost") then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_GATHER_STOP)
                    v.collection_item = false
                    v.working_food = false
                    v.pick1 = false
                    v.drop = true
                    v.yamche = true
                    if not v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_REST .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
                    elseif v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x8)")
                    end


                elseif not v.level1 and not inst.components.leader:IsFollower(v) and not inst:HasTag("playerghost") and inst.components.leader:CountFollowers("yamcheb") == 0 then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_EGG)
                elseif v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and not v.collection_item and inst:HasTag("playerghost") then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_GATHER)
                    v.collection_item = true
                    v.working_food = true
                    v.pick1 = true
                    v.drop = false
                    v.yamche = true

                    if not v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_STUFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x6)")
                    elseif v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "+" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_STUFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x14)")
                    end
                elseif not v.level1 and v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) and v.collection_item and inst:HasTag("playerghost") then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_STOP)
                    v.collection_item = false
                    v.working_food = false
                    v.pick1 = false
                    v.drop = true
                    if not v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_REST .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
                    elseif v.light_on then
                        v.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x8)")
                    end
                end
                ----inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
            end
        end
        --
        local x, y, z = inst.Transform:GetWorldPosition()
        local critter = TheSim:FindEntities(x, y, z, 25, { "critter" })
        for _, v in pairs(critter) do
            if v.components.follower.leader and inst.components.leader:IsFollower(v) and v.components.container ~= nil and v.critter_musha and inst.components.leader:CountFollowers("yamcheb") == 0 then

                --v.pet_mood_check = true
                if v.components.container:IsFull() then
                    if v.components.locomotor ~= nil then
                        v.components.locomotor:StopMoving()
                    end
                    local emote = "annoyed"
                    if emote ~= nil then
                        MushaCommands.RunTextUserCommand(emote, inst, true)
                    end
                    v.AnimState:PlayAnimation("distress")
                    v.components.machine:TurnOff()
                    v.working_on = false
                    v.item_ready_drop = false
                    v.working_food = false
                    v.pick1 = false
                    v.collect_off = true
                else

                    if not v.pick1 and not v.working_food then

                        if v.components.container ~= nil then
                            v.components.container:Close()
                            v.collect_work = true
                        end

                        inst.components.talker:Say(STRINGS.CRITTER_GATHERING)
                        local emote = "cheer"
                        if emote ~= nil then
                            MushaCommands.RunTextUserCommand(emote, inst, true)
                        end
                        v.components.machine:TurnOn()
                        v.working_on = true
                        v.item_ready_drop = true
                        if v.components.locomotor ~= nil then
                            v.components.locomotor:StopMoving()
                        end
                        local random_ani = math.random(1, 2)
                        if random_ani == 1 then
                            v.sg:GoToState("playful")
                        else
                            v.AnimState:PlayAnimation("emote_nuzzle")
                        end

                        v.item_ready_drop = true
                        v.working_food = true
                        v.pick1 = true

                    elseif v.pick1 or v.working_food then

                        if v.components.container ~= nil then
                            v.collect_work = false
                        end

                        inst.components.talker:Say(STRINGS.CRITTER_STOP_GATHER)
                        v.components.machine:TurnOff()
                        v.working_on = false

                        if v.components.locomotor ~= nil then
                            v.components.locomotor:StopMoving()
                        end
                        if v.prefab == "critter_lamb" then
                            v.AnimState:PlayAnimation("distress")
                            v.SoundEmitter:PlaySound("dontstarve/creatures/together/sheepington/yell")
                        else
                            v.sg:GoToState("emote_cute")
                        end

                        v.item_ready_drop = false
                        v.working_food = false
                        v.pick1 = false

                    end

                end
            elseif v.components.follower.leader and inst.components.leader:IsFollower(v) and v.components.container ~= nil and v.critter_musha and inst.components.leader:CountFollowers("yamcheb") >= 1 then
                v.follow_yamche = true
            end
        end
    end
end

AddModRPCHandler("musha", "yamche3", yamche3)

------------------------------------------------
-------------comfortable health info
local healthinfoActive = 0
for _, moddir in ipairs(GLOBAL.KnownModIndex:GetModsToLoad()) do
    if GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Health Info" then
        healthinfoActive = 1
    end
end

-------------------------------------------------
--yamche health/hunger info (thx health info)

if healthinfoActive == 0 or healthinfoActive == 1 then
    AddClassPostConstruct("components/health_replica", function(self)
        self.SetCurrent = function(self, current)
            if self.inst.components and self.inst.components.health and self.inst.components.healthinfo_copy and self.inst.components.hungerinfo and (self.inst:HasTag("yamche") or self.inst:HasTag("arongbaby")) then
                ---------
                local str = self.inst.components.healthinfo_copy.text
                if str ~= nil then
                    local h = self.inst.components.health
                    local mx = math.floor(h.maxhealth - h.minhealth)
                    local cur = math.floor(h.currenthealth - h.minhealth)
                    local h2 = self.inst.components.hunger
                    local mx2 = math.floor(h2.max - h2.hungerrate)
                    local cur2 = math.floor(h2.current - h2.hungerrate)
                    local i, j = string.find(str, " [", nil, true)
                    if i ~= nil and i > 1 then
                        str = string.sub(str, 1, (i - 1))
                    end
                    str = "[" .. math.floor(cur * 100 / mx) .. "%/" .. math.floor(cur2 * 100 / mx2) .. "%]"
                    if self.inst.components.healthinfo_copy and (self.inst:HasTag("yamche") or self.inst:HasTag("arongbaby")) then
                        self.inst.components.healthinfo_copy:SetText(str)
                    end
                end
            end
            if self.classified ~= nil then
                self.classified:SetValue("currenthealth", current)
            end
        end
    end)
    --hover text
    AddClassPostConstruct('widgets/hoverer', function(self)
        local old_SetString = self.text.SetString
        self.text.SetString = function(text, str)
            local target = TheInput:GetHUDEntityUnderMouse()
            target = (target and target.widget and target.widget.parent ~= nil and target.widget.parent.item) or TheInput:GetWorldEntityUnderMouse() or nil

            if target and target.components and target.components.healthinfo_copy and target.components.healthinfo_copy.text ~= '' then
                if not string.find(str, "\n") then
                    str = str .. " " .. target.components.healthinfo_copy.text
                end
                if target.prefab == "musha_yamche" and target.equiped then
                    local count = 0
                    for k, v in pairs(target.equiped) do
                        repeat
                            if v == "" then
                                break
                            end
                            if count == 0 then
                                str = str .. "\n"
                                count = 1
                            end
                            str = str .. v .. " "
                        until true
                    end
                end
            end
            old_SetString(text, str)
        end
    end)
end

--------------------------------
AddPrefabPostInitAny(function(inst)
    if inst.components.healthinfo_copy == nil and inst:HasTag("yamche") then
        if not inst.components.healthinfo_copy then
            inst:AddComponent("healthinfo_copy")
        end
        if not inst.components.healthinfo_copy then
            inst:AddComponent("hungerinfo")
        end
        Updateyamche = inst:DoPeriodicTask(0.2, function()
            if inst.components.health and inst.components.hunger then
                str = ""
                local h = inst.components.health
                local mx = math.floor(h.maxhealth - h.minhealth)
                local cur = math.floor(h.currenthealth - h.minhealth)
                local h2 = inst.components.hunger
                local mx2 = math.floor(h2.max - h2.hungerrate)
                local cur2 = math.floor(h2.current - h2.hungerrate)
                str = "[" .. math.floor(cur * 100 / mx) .. "%/" .. math.floor(cur2 * 100 / mx2) .. "%]"
                --str = "\nHealth: "..math.floor(cur*100/mx).."%\nHunger: "..math.floor(cur2*100/mx2).."%"
                inst.components.healthinfo_copy:SetText(str)
            end
        end)
    end
end)

AddPrefabPostInitAny(function(inst)
    if inst.components.healthinfo_copy == nil and inst:HasTag("arongbaby") then
        if not inst.components.healthinfo_copy then
            inst:AddComponent("healthinfo_copy")
        end
        if inst.components.health then
            str = ""
            local h = inst.components.health
            local mx = math.floor(h.maxhealth - h.minhealth)
            local cur = math.floor(h.currenthealth - h.minhealth)

            str = "[" .. math.floor(cur * 100 / mx) .. "%]"
            --str = "\nHealth: "..math.floor(cur*100/mx).."%\nHunger: "..math.floor(cur2*100/mx2).."%"
            inst.components.healthinfo_copy:SetText(str)
        end
    end
end)

-------------------------------------------------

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

function Death_Penalty(inst)
    if IsServer and death_penalty == "off" then
        inst.no_panalty = true
    end
end
AddPrefabPostInit("musha", Death_Penalty)

---------------------------------------------------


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

function never_eat(inst)
    if IsServer then
        inst:AddTag("no_edible")
    end
end
AddPrefabPostInit("powcake", never_eat)
AddPrefabPostInit("mandrake", never_eat)
AddPrefabPostInit("cookedmandrake", never_eat)
AddPrefabPostInit("spoiled_food", never_eat)
-----------------------------difficulty test
--
function musha_font(inst)
    inst.components.talker.fontsize = 26
    inst.components.talker.colour = Vector3(0.75, 0.9, 1, 1)
end
AddPrefabPostInit("musha", musha_font)

function Difficulty_health(inst)
    if IsServer then
        if DifficultHealth == "easy" then
            inst.easyh = true
        elseif DifficultHealth == "normal" then
            inst.normalh = true
        elseif DifficultHealth == "hard" then
            inst.hardh = true
        elseif DifficultHealth == "hardcore" then
            inst.hardcoreh = true
        end
    end
end
AddPrefabPostInit("musha", Difficulty_health)

local function Difficulty_damage(inst)
    if IsServer then
        inst._damagemultiplier = damageMultiplier or 1
        inst.components.combat.damagemultiplier = inst._damagemultiplier
    end
end
AddPrefabPostInit("musha", Difficulty_damage)

---远程武器伤害加成
local function Difficulty_damage_range(inst)
    if IsServer then
        ---设置远程伤害倍率
        inst._damagemultiplier_range = damagemultiplier_range or 1
    end
end
AddPrefabPostInit("musha", Difficulty_damage_range)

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

function Difficulty_tired(inst)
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
AddPrefabPostInit("musha", Difficulty_tired)

function Difficulty_sleep(inst)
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
AddPrefabPostInit("musha", Difficulty_sleep)

function Difficulty_music(inst)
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
AddPrefabPostInit("musha", Difficulty_music)

function Difficulty_mana(inst)
    if IsServer then
        if Dmana == "dmana_veasy" then
            inst.dmana_veasy = true
        elseif Dmana == "dmana_easy" then
            inst.dmana_easy = true
        elseif Dmana == "dmana_normal" then
            inst.dmana_normal = true
        elseif Dmana == "dmana_hard" then
            inst.dmana_hard = true
        elseif Dmana == "dmana_hardcore" then
            inst.dmana_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Difficulty_mana)

function Difficulty_sniff(inst)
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
AddPrefabPostInit("musha", Difficulty_sniff)

function Difficulty_sanity(inst)
    if IsServer then
        if DifficultSanity == "newbie" then
            inst.newbies = true
        elseif DifficultSanity == "easy" then
            inst.easys = true
        elseif DifficultSanity == "normal" then
            inst.normals = true
        elseif DifficultSanity == "hard" then
            inst.hards = true
        elseif DifficultSanity == "hardcore" then
            inst.hardcores = true
        end
    end
end
AddPrefabPostInit("musha", Difficulty_sanity)

--bodyguard wilson
function bodyguardwilson(inst)
    if IsServer then
        if bodyguard_wilson == 1 then
            inst.no_bodyguard = true
        end
    end
end
AddPrefabPostInit("musha", bodyguardwilson)

-------
AddModCharacter("musha", "FEMALE")
--table.insert(GLOBAL.CHARACTER_GENDERS.FEMALE, "musha")

---代码参考神话书说mod
AddComponentPostInit("playeractionpicker", function(self)

    local old_GetUseItemActions = self.GetUseItemActions
    function self:GetUseItemActions(target, useitem, right)
        local result = old_GetUseItemActions(self, target, useitem, right)
        --mushaprint("=====GetUseItemActions target = " .. tostring(target) .. " useitem = " .. tostring(useitem))
        --for i, v in ipairs(result) do
        --    mushaprint("=====i = " .. tostring(i) .. " v = " .. tostring(v))
        --end
        if target and target.prefab == "musha_yamche" then
            local ret = {}
            if useitem and useitem.replica.equippable and (useitem.replica.equippable:EquipSlot() == EQUIPSLOTS.HANDS or useitem.replica.equippable:EquipSlot() == EQUIPSLOTS.HEAD) then
                --mushaprint("=====useitem EQUIPSLOTS = " .. tostring(useitem.replica.equippable:EquipSlot()))
                table.insert(ret, BufferedAction(self.inst, target, ACTIONS.GIVE, useitem, nil, nil, nil, nil, nil))
            end
            if useitem then
                for _, v in ipairs(FOODGROUP.OMNI.types) do
                    if useitem:HasTag("edible_" .. v) and (not useitem:HasTag("cookable") or target:HasTag("fueldepleted")) then
                        table.insert(ret, BufferedAction(self.inst, target, ACTIONS.GIVE, useitem, nil, nil, nil, nil, nil))
                        break
                    end
                end
            end
            for i, v in ipairs(result) do
                if v.action ~= ACTIONS.GIVE then
                    table.insert(ret, v)
                end
            end
            return ret
        end
        if target and (target.prefab == "arong" or target.prefab == "moontree_musha") then
            local ret = {}
            if useitem then
                if useitem:HasTag("edible_" .. FOODTYPE.VEGGIE) or useitem:HasTag("edible_" .. FOODTYPE.ROUGHAGE) then
                    table.insert(ret, BufferedAction(self.inst, target, ACTIONS.GIVE, useitem, nil, nil, nil, nil, nil))
                end
            end
            for i, v in ipairs(result) do
                if v.action ~= ACTIONS.GIVE then
                    table.insert(ret, v)
                end
            end
            return ret
        end
        return result
    end

    local old_GetInventoryActions = self.GetInventoryActions
    function self:GetInventoryActions(item, ...)
        local result = old_GetInventoryActions(self, item, ...)
        if item and (item.prefab == 'pirateback' or item.prefab == "musha_yamche") then
            local equipslot = item.replica.equippable and item.replica.equippable:EquipSlot()
            local equipitem = self.inst.replica.inventory:GetEquippedItem(equipslot)
            if equipitem then
                local ret = {}
                for _, v in ipairs(result) do
                    if v.action ~= ACTIONS.EQUIP then
                        table.insert(ret, v)
                    end
                end
                return ret
            end
        end
        return result
    end

    local old_GetRightClickActions = self.GetRightClickActions
    function self:GetRightClickActions(position, target, ...)
        local result = old_GetRightClickActions(self, position, target, ...)
        if target and (target.prefab == "musha_yamche" or target.prefab == "arong" or target.prefab == "moontree_musha") then
            local ret = {}
            for k, v in ipairs(result) do
                if k ~= 1 and v.action == ACTIONS.STORE then
                    table.insert(ret, v)
                    return ret
                end
            end
            local useitem = self.inst.replica.inventory:GetActiveItem()
            local container = target.replica.container
            if useitem and container and container:GetNumSlots() > 0 then
                table.remove(result, 1)
                if #result == 0 then
                    table.insert(result, BufferedAction(self.inst, target, ACTIONS.STORE, useitem, nil, nil, nil, nil, nil))
                end
            end
        end
        return result
    end
end)

--动作兼容行为排队论
local actionqueuer_status, actionqueuer_data = pcall(require, "components/actionqueuer")
if actionqueuer_status then
    if AddActionQueuerAction then
        AddActionQueuerAction("rightclick", "MUSHA_DISMANTLE", true)
    end
end

local function pack(player, inst)
    local target = SpawnPrefab("musha_giftwrap")
    local x, y, z = player.Transform:GetWorldPosition()
    target.Transform:SetPosition(player.Transform:GetWorldPosition())
    player.components.playercontroller:DoAction(BufferedAction(player, target, ACTIONS.BUNDLE, nil, nil, nil, nil, nil, nil))
end
AddModRPCHandler("musha_yamche_pack", "pack", pack)

local function fetch(player, inst)
    --if inst.userfunctions and type(inst.userfunctions.fetch) == "function" then
    inst.userfunctions.fetch(inst)
    --end
end
AddModRPCHandler("musha_yamche_fetch", "fetch", fetch)

local function toCheck(player, inst)
    if inst.userfunctions and type(inst.userfunctions.toCheck) == "function" then
        inst.userfunctions.toCheck(inst)
    end
end
AddModRPCHandler("musha_yamche", "toCheck", toCheck)

local CUSTOM_COLOURCUBES = {
    day = "images/colour_cubes/spring_day_cc.tex",
    dusk = "images/colour_cubes/spring_day_cc.tex",
    night = "images/colour_cubes/spring_day_cc.tex",
    full_moon = "images/colour_cubes/purple_moon_cc.tex",
}

local function mushaVisionChange(inst)
    local isOpen = inst.musha_vision:value()
    local self = inst.components.playervision
    local hud = inst.HUD
    if isOpen then
        if inst.components.playervision then
            ---免疫沙尘暴
            if not self.gogglevision then
                self.gogglevision = true
                if not self.forcegogglevision then
                    inst:PushEvent("gogglevision", { enabled = self.gogglevision })
                end
            end
            if hud and hud.storm_overlays and hud.gogglesover then
                ---隐藏防尘帽黑边和风沙效果
                inst.HUD.gogglesover:Hide()
            end
            inst.components.playervision:ForceNightVision(true)
            inst.components.playervision:SetCustomCCTable(CUSTOM_COLOURCUBES)
        end
    else
        if inst.components.playervision then
            if self.gogglevision then
                self.gogglevision = false
                if not self.forcegogglevision then
                    inst:PushEvent("gogglevision", { enabled = self.gogglevision })
                end
            end
            if hud and hud.storm_overlays and hud.gogglesover then
                ---显示风沙
                inst.HUD.gogglesover.storm_root:AddChild(inst.HUD.gogglesover.storm_overlays)
            end
            inst.components.playervision:ForceNightVision(false)
            inst.components.playervision:SetCustomCCTable(nil)
        end
    end
end

AddPlayerPostInit(function(inst)
    inst.musha_vision = net_bool(inst.GUID, "musha_vision", "musha_vision_change")
    inst:ListenForEvent("musha_vision_change", mushaVisionChange)
end)