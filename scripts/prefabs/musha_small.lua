local fns = {} -- a table to store local functions in so that we don't hit the 60 upvalues limit
local brain = require "brains/mushasmallbrain"
require "stategraphs/SGmusha_small"
require "stategraphs/SGmusha_tall6"
require "stategraphs/SGmusha_yamche"
require "musha_debug"

local CRY_NEAR_LEADER_DISTANCE = 20
--local BACK_DISTANCE = 9

local assets = {
    Asset("ANIM", "anim/musha_small.zip"),
    Asset("ANIM", "anim/musha_tall.zip"),
    Asset("ANIM", "anim/musha_tall2.zip"),
    Asset("ANIM", "anim/musha_tall3.zip"),
    Asset("ANIM", "anim/musha_tall4.zip"),
    Asset("ANIM", "anim/musha_tall5.zip"),
    Asset("ANIM", "anim/musha_ice.zip"),
    Asset("ANIM", "anim/hat_yamche.zip"),
    Asset("ANIM", "anim/hat_yamche_on.zip"),
    Asset("ANIM", "anim/musha_small_polly.zip"),
    Asset("ANIM", "anim/musha_polly.zip"),
    Asset("SOUND", "sound/tallbird.fsb"),


    Asset("IMAGE", "images/inventoryimages/musha_small.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_teen.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_tall.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_tall2.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_tall3.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_tall4.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_tall5.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_rpice.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_yamche.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_yamche.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_small.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_teen.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_tall.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_tall2.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_tall3.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_tall4.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_tall5.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_rpice.xml"),

    Asset("IMAGE", "images/inventoryimages/musha_small_super.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_small_super.xml")
}

local PLANT_DEFS = require("prefabs/farm_plant_defs").PLANT_DEFS
local plant_seed_prefabs = {}
for _, v in pairs(PLANT_DEFS) do
    if v and v.seed and not v.data_only then
        --allow mods to skip our prefab constructor.
        table.insert(plant_seed_prefabs, v.seed)
    end
end

---凤凰死亡
local function ondeath(inst)
    local dark2 = SpawnPrefab("statue_transition_2")
    local pos = Vector3(inst.Transform:GetWorldPosition())
    dark2.Transform:SetPosition(pos:Get())
    if inst.components.container then
        inst.components.container:DropEverything()
    end
    if inst.lv and not inst.ndie and not inst.super_baby then
        local cur = inst.lv - 2
        if cur < 1 then
            local poo = SpawnPrefab("musha_egg")
            poo.Transform:SetPosition(inst.Transform:GetWorldPosition()) --poo.Transform:SetScale(0.5, 0.5, 0.5)
        else
            local poo = SpawnPrefab("musha_egg" .. cur)
            poo.Transform:SetPosition(inst.Transform:GetWorldPosition()) --poo.Transform:SetScale(0.5, 0.5, 0.5)
        end
    end
    local leader = inst.components.follower.leader
    if leader and leader.musha_pet.yamche == inst then
        inst.components.follower.leader.musha_pet.yamche = nil
    end
    inst.isRemove = true
end

---杀死凤凰
local function ndie(inst)
    inst.ndie = true
    inst.components.health:Kill()
end
----------------

local function InShadow(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 8)

    for _, v in pairs(ents) do
        if v.components.health and not v.components.health:IsDead() and v.components.combat and v.components.combat.target == inst and not (v:HasTag("berrythief") or v:HasTag("prey") or v:HasTag("bird") or v:HasTag("butterfly")) then
            v.components.combat.target = nil
        end
    end
end

local function stop_working(inst)


    if inst.pick1 then
        inst.pick1 = false
        inst.drop = true
        inst.working_food = false

        inst.item_ready_drop = false
    end

    inst.stop_working = true
    InShadow(inst)
    inst.components.growable:StartGrowing()
    inst.components.health:SetInvincible(true)
end

---生成水花
local function DoRipple(inst)
    --print(string.format("-----musha_small %d-----DoRipple  inst = " .. tostring(inst), debug.getinfo(1).currentline))

    if inst.components.drownable ~= nil and inst.components.drownable:IsOverWater() then
        if inst.sg:HasStateTag("moving") then
            SpawnPrefab("weregoose_splash_less" .. tostring(math.random(2))).entity:SetParent(inst.entity)
        else
            SpawnPrefab("weregoose_ripple" .. tostring(math.random(2))).entity:SetParent(inst.entity)
        end
    end
end

----凤凰踏水
local function Yamche_wing(inst)
    if inst.yamche_moving_task == nil and not inst.house then
        inst.yamche_moving_task = inst:DoPeriodicTask(.7, DoRipple, FRAMES)
    elseif inst.yamche_moving_task ~= nil then
        inst.yamche_moving_task:Cancel()
        inst.yamche_moving_task = nil
    end

end

---------------------------
local function levelexp(inst)
    local max_exp = 999999999
    local exp = math.min(inst.level, max_exp)
    inst.components.talker:Say(STRINGS.MUSHA_TALK_GROWUP_NEXT)
    inst.components.health.maxhealth = math.ceil(inst.lv * 100 + exp)
    inst.components.talker:Say(STRINGS.MUSHA_HEALTH_MAX .. "\n" .. (inst.components.health.maxhealth))
    if inst.lv < 8 and not inst.super_baby then
        local cur = math.pow(2, inst.lv) * 10 + (inst.lv - 1) * 20
        local pre = inst.lv - 2 < 0 and 0 or (cur * 0.5 + 10 * inst.lv - 30)
        if inst.level > pre and inst.level < cur then
            inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. inst.lv .. "\n" .. STRINGS.MUSHA_LEVEL_EXP .. ": " .. (inst.level) .. "/" .. cur)
        elseif inst.level >= cur then
            stop_working(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GROWUP)
        end
    end
end

local function IsValidVictim(victim)
    return victim ~= nil
            and not ((victim:HasTag("prey") and not victim:HasTag("hostile")) or
            victim:HasTag("veggie") or
            victim:HasTag("structure") or
            victim:HasTag("wall") or
            victim:HasTag("balloon") or
            victim:HasTag("groundspike") or
            victim:HasTag("smashable") or
            victim:HasTag("companion") or
            victim:HasTag("no_exp") or
            victim:HasTag("fossil"))
            and victim.components.health ~= nil
            and victim.components.combat ~= nil
end

local normalchance = 0.9

local function onkilll(inst, data)
    --mushaprint("-----onkilll = " .. tostring(inst) .. " victim = " .. tostring(data.victim))
    local victim = data.victim
    if IsValidVictim(victim) then
        if math.random() < normalchance then
            inst.level = inst.level + 1
            if victim:HasTag("monster1x") then
                --inst.level = inst.level + 1
            elseif victim:HasTag("monster2x") then
                inst.level = inst.level + 1
                if math.random() < 0.09 then
                    SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("monster3x") then
                inst.level = inst.level + 2
                if math.random() < 0.12 then
                    SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("monster4x") then
                inst.level = inst.level + 3
                if math.random() < 0.15 then
                    SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                end
            end
            levelexp(inst)
        end

        if (victim:HasTag("epic") or victim:HasTag("deerclops") or
                victim:HasTag("bearger") or victim:HasTag("moose") or
                victim:HasTag("dragonfly")) then
            if victim:HasTag("small_giant1x") then
                inst.level = inst.level + 5
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_EPIC .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 5 ")

            elseif victim:HasTag("small_giant2x") then
                inst.level = inst.level + 10
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_EPIC .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 10 ")
                if math.random() < 0.2 then
                    SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.02 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("small_giant3x") then
                inst.level = inst.level + 15
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_EPIC .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 15 ")
                if math.random() < 0.3 then
                    SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.05 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("small_giant4x") then
                inst.level = inst.level + 20
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_EPIC .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 20 ")
                if math.random() < 0.4 then
                    SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.1 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("amulet").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("giant1x") then
                inst.level = inst.level + 10
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_GIANT .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 10 ")
                SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                if math.random() < 0.2 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("amulet").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("giant2x") then
                inst.level = inst.level + 20
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_GIANT .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 20 ")
                SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("redgem").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                if math.random() < 0.5 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("bluegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.15 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("amulet").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.05 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("mandrake").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("giant3x") then
                inst.level = inst.level + 30
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_GIANT .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 30 ")
                SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("redgem").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("bluegem").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                if math.random() < 0.5 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("amulet").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.3 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("greengem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.2 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("mandrake").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                end
            elseif victim:HasTag("giant4x") then
                inst.level = inst.level + 40
                inst.components.talker:Say(STRINGS.MUSHA_TALK_KILL_GIANT .. "\n " .. STRINGS.MUSHA_LEVEL_EXP .. " + 40 ")
                SpawnPrefab("statue_transition_2").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("redgem").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("bluegem").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("amulet").Transform:SetPosition(victim:GetPosition():Get())
                SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                if math.random() < 0.7 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("amulet").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("greengem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.6 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("purplegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("yellowgem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                elseif math.random() < 0.5 then
                    SpawnPrefab("glowdust").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("orangegem").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("mandrake").Transform:SetPosition(victim:GetPosition():Get())
                    SpawnPrefab("goldnugget").Transform:SetPosition(victim:GetPosition():Get())
                end
            end
            levelexp(inst)
        end
        if (victim:HasTag("prey") or victim:HasTag("insect") or victim:HasTag("frog")) then
            if math.random() < normalchance then
                inst.level = inst.level + 1
                levelexp(inst)
            end
        end
    end
end

------------

local function GetStatus(inst)
    --print("smallbird - GetStatus")
    if inst.components.hunger then
        if inst.components.hunger:IsStarving(inst) then
            --print("STARVING")
            return "STARVING"
        elseif inst.components.hunger:GetPercent() < .2 then
            --print("HUNGRY")
            return "HUNGRY"
        end
    end
end

------------------

local function ystarve(inst)

    if not inst.house then
        if (inst.sleep_on or inst.fightn) then
            inst.components.hunger:SetRate(0)
        elseif not inst.sleep_on and not inst.fightn then
            if not inst.light_on and not inst.pick1 then
                --inst.components.hunger:SetRate(15/TUNING.TEENBIRD_STARVE_TIME)
                inst.components.hunger:SetRate(0.015)
            elseif inst.light_on and not inst.pick1 then
                --inst.components.hunger:SetRate(120/TUNING.TEENBIRD_STARVE_TIME)
                inst.components.hunger:SetRate(0.12)
            elseif inst.light_on and inst.pick1 then
                --inst.components.hunger:SetRate(210/TUNING.TEENBIRD_STARVE_TIME)
                inst.components.hunger:SetRate(0.21)
            elseif not inst.light_on and inst.pick1 then
                --inst.components.hunger:SetRate(90/TUNING.TEENBIRD_STARVE_TIME)
                inst.components.hunger:SetRate(0.075)
            end
        end
    elseif inst.house and not inst:IsInLimbo() then
        if not inst.baby_light_on then
            inst.components.hunger:SetRate(0.015)
        elseif inst.baby_light_on then
            inst.components.hunger:SetRate(0.03)
        end
    end

    fns.healthRegen(inst)

    if not inst.fightn and inst.light_on then
        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
        if not inst.level1 and inst.lv and inst.lv > 1 and inst.components.hunger:GetPercent() > .9 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(1.2 + inst.lv * .3)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        elseif not inst.level1 and inst.lv and inst.lv > 1 and inst.components.hunger:GetPercent() <= .9 and inst.components.health:GetPercent() > .75 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(0.8 + inst.lv * .3)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        elseif not inst.level1 and inst.lv and inst.lv > 1 and inst.components.hunger:GetPercent() <= .75 and inst.components.health:GetPercent() > .5 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(0.5 + inst.lv * .3)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        elseif not inst.level1 and inst.components.hunger:GetPercent() <= .5 and inst.components.health:GetPercent() > .35 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(1.1)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

        elseif not inst.level1 and inst.components.hunger:GetPercent() <= .35 and inst.components.health:GetPercent() > .25 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(0.75)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        elseif not inst.level1 and inst.components.hunger:GetPercent() <= .25 and inst.components.health:GetPercent() > .1 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(0.5)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        elseif not inst.level1 and inst.components.hunger:GetPercent() <= .1 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(0.25)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        end
    elseif inst.fightn and inst.light_on then
        inst.Light:SetRadius(inst.lv * 0.2)
        inst.Light:SetFalloff(.8)
        inst.Light:SetIntensity(.5)
        inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
    end

    if inst.house then
        local owner = inst.components.inventoryitem.owner
        if inst.components.inventoryitem and owner and TheWorld.state.isnight and inst.light_on then

            if inst.components.hunger.current >= 15 then
                --inst.entity:AddLight()
                inst.Light:SetRadius(3)
                inst.Light:SetFalloff(.8)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

            elseif inst.components.hunger.current < 15 and inst.components.hunger.current >= 7 then
                --inst.entity:AddLight()
                inst.Light:SetRadius(2.2)
                inst.Light:SetFalloff(.8)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

            elseif inst.components.hunger.current < 7 and inst.components.hunger.current > 3 then
                --inst.SoundEmitter:PlaySound("dontstarve/creatures/smallbird/chirp")
                --inst.entity:AddLight()
                inst.Light:SetRadius(2)
                inst.Light:SetFalloff(.8)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

            elseif inst.components.hunger.current <= 3 then
                inst.SoundEmitter:PlaySound("dontstarve/creatures/smallbird/chirp")
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_FOOOD)
                --inst.entity:AddLight()
                inst.Light:SetRadius(1)
                inst.Light:SetFalloff(.8)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
            end
        end
    elseif not inst.house and (inst.level1 or inst.super_baby) then
        if inst.components.hunger.current >= 15 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(2)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

        elseif inst.components.hunger.current < 15 and inst.components.hunger.current >= 7 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(1.5)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

        elseif inst.components.hunger.current < 7 and inst.components.hunger.current > 3 then
            --inst.SoundEmitter:PlaySound("dontstarve/creatures/smallbird/chirp")
            --inst.entity:AddLight()
            inst.Light:SetRadius(1)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)

        elseif inst.components.hunger.current <= 3 then
            --inst.entity:AddLight()
            inst.Light:SetRadius(0.5)
            inst.Light:SetFalloff(.8)
            inst.Light:SetIntensity(.5)
            inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
        end
    end
end

local function yamchehatchange(inst)
    if inst.house then
        local owner = inst.components.inventoryitem.owner
        if inst.components.inventoryitem and owner and TheWorld.state.isnight and inst.light_on then
            inst.Light:Enable(true)

            if not inst.baby_light_on then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x2)")
                inst.baby_light_on = true
            end
            owner.AnimState:OverrideSymbol("swap_hat", "hat_yamche_on", "swap_hat")
            owner.AnimState:Show("HAT")
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Show("HAIR")
        elseif owner and not TheWorld.state.isnight and inst.light_on then
            inst.Light:Enable(false)
            if inst.baby_light_on then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT_OFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
                inst.baby_light_on = false
            end
            owner.AnimState:OverrideSymbol("swap_hat", "hat_yamche", "swap_hat")
            owner.AnimState:Show("HAT")
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Show("HAIR")
        end
    end
end

local function OnIsNight(inst, isnight)
    yamchehatchange(inst, isnight)
end

local function OnIsDay(inst, isday)
    yamchehatchange(inst, isday)
end

---------hat

local function Dropped_Yamche(inst)
    --mushaprint("-----Dropped_Yamche = " .. tostring(inst))
    inst.house = false

    if inst.components.inventoryitem ~= nil and inst.components.follower.leader then
        inst:RemoveComponent("inventoryitem")
    end
    inst.light_on = false
    inst.Light:Enable(false)

    inst.picked = false
    inst.icon = false
    inst.sg:GoToState("walk")

    if inst.lv == 1 or inst.super_baby then
        inst.baby = false
        inst.house = false
        inst.baby_light_off = true
        ystarve(inst)
        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT_OFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
        inst.AnimState:SetBloomEffectHandle("")
        --inst.components.growable:StartGrowing()
    end

    inst.userfunctions.FollowPlayer(inst, inst.musha_owner)

    if inst.components.burnable and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end
    Yamche_wing(inst)

    if #inst.components.burnable.fxdata == 1 then
        inst.components.burnable.fxdata[1].follow = inst.components.combat.hiteffectsymbol
        inst.components.burnable:FixFX()
    end

    inst:SaveSpawnPoint()
end

local function OnPutInInventory_Yamche(inst)
    --mushaprint("-----OnPutInInventory_Yamche = " .. tostring(inst))
    local grantowner = inst.components.inventoryitem:GetGrandOwner()
    if grantowner and not grantowner:HasTag("musha") and grantowner.components.inventory then
        grantowner:DoTaskInTime(0.5, function()
            grantowner.components.inventory:DropItem(inst)
        end
        )
    end

    inst.musha_owner = grantowner

    inst.components.hunger:SetRate(0)
    inst.house = true

    if inst.pick1 then
        inst.pick1 = false
        inst.drop = true
        inst.working_food = false

        inst.item_ready_drop = false
    end

    inst.light_on = false
    inst.Light:Enable(false)

    inst.picked = true
    Yamche_wing(inst)

    if #inst.components.burnable.fxdata == 1 then
        inst.components.burnable.fxdata[1].follow = "hair"
        inst.components.burnable:FixFX()
    end
    inst:SaveSpawnPoint(nil, nil, true)
end

local function onyamche_house(inst, owner)
    inst.house = true
    if not getmushashare() and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(EQUIPSLOTS.HEAD, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end
    inst.components.hunger:SetRate(0.015)
    if inst.components.equippable then
        inst.components.equippable.dapperness = TUNING.DAPPERNESS_TINY
    end

    inst.pick1 = false
    inst.drop = true
    inst.working_food = false

    inst.item_ready_drop = false

    inst.components.follower:SetLeader(nil)
    if inst.lv ~= 1 and not inst.super_baby then

        inst.light_on = true
        inst.Light:Enable(true)
        yamchehatchange(inst)

    end
    if inst.lv == 1 then
        inst.components.growable:StopGrowing()

        inst.baby = true
        inst.light_on = true
        inst.Light:Enable(true)
        yamchehatchange(inst)
    end
    if inst.super_baby then

        inst.baby = true
        inst.light_on = true
        inst.Light:Enable(true)
        yamchehatchange(inst)
    end
end

local function offyamche_house(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAT_HAIR")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")
    inst.baby = false
    inst.light_on = false
    inst.Light:Enable(false)
end

local function Yamche_Hat(inst)
    local leader = inst.components.follower.leader

    if not leader and inst.components.inventoryitem == nil and not inst.picked then
        local inv_name = inst.prefab
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. inv_name .. ".xml"
        inst.components.inventoryitem.canonlygoinpocket = true
        inst.components.inventoryitem:SetOnDroppedFn(Dropped_Yamche)
        inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory_Yamche)
        if not inst.components.equippable then
            inst:AddComponent("equippable")
            inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
            inst.components.equippable:SetOnEquip(onyamche_house)
            inst.components.equippable:SetOnUnequip(offyamche_house)
            if inst.lv and inst.lv == 1 or inst.super_baby then
                inst.components.equippable.walkspeedmult = 1.25
            end
        end
    elseif leader ~= nil and not inst.house and inst.components.inventoryitem ~= nil and not inst.picked then
        inst:RemoveComponent("inventoryitem")
        inst:RemoveComponent("equippable")
        inst.pick_me_up = false
    end

end

local function GetReturnPos(inst)
    local rad = 2
    local pos = inst:GetPosition()
    --print("GetReturnPos", inst, pos)
    local angle = math.random() * 2 * PI
    pos = pos + Point(rad * math.cos(angle), 0, -rad * math.sin(angle))
    --print("    ", pos)
    return pos:Get()
end

local must_target = { cropgnat = true, cropgnat_infester = true, cookiecutter = true }
local must_one_oftags = { "hostile", "locomotor", "monster" }
local YH_CANT_TAGS = { "INLIMBO", "musha", "player", "wall", "houndmound", "structure", "companion", "yamche", "yamcheb", "arongb", "rocky", "webber", "statue", "abigail", "smashable", "shadowminion", "catcoon", "raindonate", "lureplant", "eyeplant", "warg" }
local function yh_can_target(guy, inst)
    local canTarget = inst.components.combat:CanTarget(guy)
    if not canTarget then
        return false
    end

    local leader = guy and guy.components.follower and guy.components.follower.leader or nil
    if leader and leader:HasTag("player") then
        return false
    end
    if must_target[guy.prefab] then
        return canTarget
    end

    if guy.components.health ~= nil and guy.components.health.minhealth and guy.components.health.currenthealth <= guy.components.health.minhealth then
        return false
    end

    local target = guy and guy.components.combat and guy.components.combat.target
    local targetfn = guy and guy.components.combat and guy.components.combat.targetfn
    if (not guy:HasTag("hostile") or not targetfn and not guy.components.inventory) and guy.prefab ~= "butterfly" and (target == nil or target ~= inst and not target:HasTag("player")) then
        return false
    end
    return canTarget
end

---寻敌
local function yamche_hunt(inst)

    if inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.active then
        --or inst.anti_monkey then
        local target = FindEntity(inst, 20, yh_can_target, nil, YH_CANT_TAGS, must_one_oftags)
        if target and inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
        end
        return target
    end
end

local function Onhunt(inst, target)
    if target:HasTag("yamche") or target:HasTag("player") or (inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace and not inst.crazyness) then
        return false
    end
    return inst.components.combat:CanTarget(target)
end

local function shouldAggro(inst)
    if inst.components.combat then

        local old_CalcDamage = inst.components.combat.CalcDamage
        function inst.components.combat:CalcDamage(target, weapon, multiplier, ...)
            local result = old_CalcDamage and old_CalcDamage(self, target, weapon, multiplier, ...) or 0
            if inst.super_baby and weapon and inst.components.health and inst.components.health.maxhealth < 2000 then
                local basedamage = weapon.components.weapon:GetDamage(self.inst, target) or 0
                if basedamage > 10 then
                    result = result * self.defaultdamage / basedamage
                end
            end
            return result
        end

        local old_ShouldAggro = inst.components.combat.ShouldAggro
        function inst.components.combat:ShouldAggro(target, ignore_forbidden, ...)
            local result = old_ShouldAggro(self, target, ignore_forbidden, ...)
            if not result and target ~= nil
                    and (self.shouldaggrofn == nil or self.shouldaggrofn(self.inst, target))
                    and (self.shouldavoidaggro == nil or not self.shouldavoidaggro[target])
                    and (target.components.combat == nil or target.components.combat.shouldavoidaggrofn == nil or target.components.combat.shouldavoidaggrofn(self.inst, target))
            then
                if not ignore_forbidden and self.forbiddenaggrotags ~= nil then
                    for _, tag in ipairs(self.forbiddenaggrotags) do
                        if target:HasTag(tag) then
                            return false
                        end
                    end
                end

                if target.components.health ~= nil and target.components.health.minhealth and target.components.health.currenthealth > target.components.health.minhealth then
                    return true
                end
            end
            return result
        end
    end
end

---闪电攻击
local function OnPower(inst, data)
    --mushaprint("=====OnPower inst = " .. tostring(inst) .. " target = " .. tostring(data.target) .. " damage = " .. tostring(data.damage) .. " damageresolved = " .. tostring(data.damageresolved))
    local other = data.target
    if other and other:IsValid() and not other:HasTag("smashable") and not other:HasTag("shadowminion") then
        local spin_fx_prefab = inst.iceyamche and "musha_spin_blue_fx" or "musha_spin_fx"
        if inst.ranger2 then
            local shocking = SpawnPrefab(spin_fx_prefab)
            shocking.Transform:SetScale(0.6, 0.6, 0.6)
            shocking.Transform:SetPosition(inst:GetPosition():Get())
            if shocking then
                local follower = shocking.entity:AddFollower()
                follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
            end

            local musha_spin_fx = SpawnPrefab(spin_fx_prefab)
            if musha_spin_fx then
                musha_spin_fx.Transform:SetPosition(other:GetPosition():Get())
                local follower = musha_spin_fx.entity:AddFollower()
                if not other:HasTag("cavedweller") then
                    follower:FollowSymbol(other.GUID, other.components.combat and other.components.combat.hiteffectsymbol, 0, -50, 0.5)
                else
                    follower:FollowSymbol(other.GUID, "body", 0, -50, 0.5)
                end
            end
            if inst:IsValid() then
                SpawnPrefab("electrichitsparks"):AlignToTarget(other, data.projectile ~= nil and data.projectile:IsValid() and data.projectile or inst, true)
            end
        end
        if other and inst.lv and inst.ranger2 then
            SpawnPrefab(inst.iceyamche and "lightning_blue" or "lightning2").Transform:SetPosition(other:GetPosition():Get())
            if other.components.health then
                local health_per = inst.components.health:GetPercent()
                local mult = (1 - health_per) * TUNING.MUSHA_YAMCHE_ATTACK_MULT
                other.components.health:DoDelta(-data.damage * math.min(mult, 1))
            end
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            if inst.lv and inst.lv < 8 and not inst.super_baby then
                inst.ranger2 = false
                inst.yamche_lightning = false
                inst.components.combat:SetRange(2, 3)
                if inst.components.electricattacks then
                    inst:RemoveComponent("electricattacks")
                end
                inst:DoTaskInTime((8 - inst.lv) * 2, function()
                    inst.yamche_lightning = true
                    if not inst.components.electricattacks then
                        inst:AddComponent("electricattacks")
                    end
                end)
            end
        end
    end
end

---检查是否开启闪电攻击
local function Power_check(inst)
    if inst.yamche_lightning and inst.components.health:GetPercent() >= 0.3 then
        inst.ranger2 = true
        inst.bloom2 = true
        inst.components.combat:SetRange(10, 13)
        if inst.bloom then
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHTNING)

            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            inst:DoTaskInTime(2, function()
                inst.AnimState:SetBloomEffectHandle("")
            end)
            inst.bloom = false
        end
    elseif not inst.yamche_lightning then
        inst.ranger2 = false
        inst.yamche_lightning = false
        inst.components.combat:SetRange(2, 3)
        inst.bloom = true
        if inst.bloom2 then
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            inst.bloom2 = false
        end
    elseif inst.yamche_lightning and inst.components.health:GetPercent() < 0.3 then
        --scheduler:ExecuteInTime(3, function() inst.components.talker:Say("[Not enough cost]")end)
    end
end

local function ForceFields(inst)
    if (inst.components.health ~= nil and not inst.components.health:IsDead()) then
        inst:AddDebuff("forcefield", "forcefield2")
    end
end

---被攻击回调函数
local function OnAttacked(inst, data)
    local attacker = data.attacker

    if not inst.components.health:IsDead() then
        if inst.components.health:GetPercent() >= .7 then
            SpawnPrefab("green_leaves").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.components.health:GetPercent() < .7 and inst.components.health:GetPercent() >= .5 then
            SpawnPrefab("yellow_leaves").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.components.health:GetPercent() < .5 and inst.components.health:GetPercent() >= .3 then
            SpawnPrefab("orange_leaves").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.components.health:GetPercent() < .3 then
            SpawnPrefab("red_leaves").Transform:SetPosition(inst:GetPosition():Get())
        end
    end

    if inst.forcefields then

        if attacker ~= nil and attacker.components.health ~= nil and attacker.components.combat ~= nil and not attacker:HasTag("musha") then
            if attacker and not attacker:HasTag("thorny") and not attacker:HasTag("shadowcreature") and not attacker:HasTag("groundspike") and not attacker:HasTag("smashable") then

                if not inst.iceyamche and inst.components.health:GetPercent() < .3 then
                    if attacker and attacker.components.burnable and not attacker:HasTag("thorny") and not attacker:HasTag("shadowcreature") then
                        local fx = SpawnPrefab("firesplash_fx")
                        fx.Transform:SetScale(0.4, 0.4, 0.4)
                        fx.Transform:SetPosition(attacker:GetPosition():Get())
                        attacker.components.burnable:IsBurning()
                        attacker.components.health:DoDelta(-50)
                        attacker.components.burnable:Ignite(true)
                    end
                    if attacker and attacker.components.burnable and attacker.components.burnable:IsBurning() then
                        attacker.components.burnable:Extinguish()
                    end

                elseif not inst.iceyamche and inst.components.health:GetPercent() then
                    if attacker and not attacker:HasTag("thorny") and not attacker:HasTag("shadowcreature") then
                        local fx = SpawnPrefab("firesplash_fx")
                        fx.Transform:SetScale(0.4, 0.4, 0.4)
                        fx.Transform:SetPosition(attacker:GetPosition():Get())
                        attacker.components.health:DoDelta(-10)

                    end

                elseif inst.iceyamche and inst.components.health:GetPercent() < .3 then
                    if attacker and attacker.components.freezable then
                        local prefab = "icespike_fx_" .. math.random(1, 4)
                        local fx = SpawnPrefab(prefab)
                        local shards = math.random(0.7, 0.8)
                        fx.Transform:SetScale(shards, shards, shards)
                        fx.Transform:SetPosition(attacker:GetPosition():Get())

                        attacker.components.freezable:AddColdness(2)
                        attacker.components.freezable:SpawnShatterFX()
                    end
                elseif inst.iceyamche and inst.components.health:GetPercent() >= .3 then
                    if attacker and attacker.components.freezable then
                        local prefab = "icespike_fx_" .. math.random(1, 4)
                        local fx = SpawnPrefab(prefab)
                        local shards = math.random(0.7, 0.8)
                        fx.Transform:SetScale(shards, shards, shards)
                        fx.Transform:SetPosition(attacker:GetPosition():Get())

                        attacker.components.freezable:AddColdness(0.5)
                        attacker.components.freezable:SpawnShatterFX()
                    end
                end
            end
        end

        inst.SoundEmitter:PlaySound("dontstarve/characters/wendy/abigail/shield/on")
        ForceFields(inst)
        inst.forcefields = false

        if inst.field_check and not inst.field_check_on then
            inst.field_check_on = true
        end
        inst.field_check = true

        inst:DoTaskInTime(20, function()
            if not inst.forcefields then
                inst.forcefields = true
            end
        end)
    end

    if attacker and attacker:HasTag("musha") then
        inst.components.combat:SetTarget(nil)
        inst.components.combat:GiveUp()
    end

    if inst.sleep_on then
        InShadow(inst)
    end
    if not inst.fightn and attacker and not attacker:HasTag("player") then
        inst.components.combat:SuggestTarget(attacker)
        inst.components.combat:ShareTarget(attacker, 3, function(dude)
            return dude:HasTag("yamche") and not dude.components.health:IsDead()
        end, 5)
    end
end

---攻击命中之后回调函数，触发攻击特效
local function OnRanger(inst, data)
    local rangechance = 0.1
    local other = data.target
    if inst.ranger then
        local shocking = SpawnPrefab("musha_spin_fx")
        shocking.Transform:SetScale(0.6, 0.6, 0.6)
        shocking.Transform:SetPosition(inst:GetPosition():Get())
        if shocking then
            local follower = shocking.entity:AddFollower()
            follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
        end
    end
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") then
        if other and not inst.baby and not inst.ranger and math.random() < rangechance and not inst.ranger3 then
            inst.ranger = true
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            --inst.components.talker:Say("Full charged\n[Spark Strike]")
            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            inst.components.combat:SetRange(10, 13)

            inst:DoTaskInTime(2, function()
                if not inst.light_on then
                    inst.AnimState:SetBloomEffectHandle("")
                end
            end
            )
        elseif other and inst.lv and inst.ranger then
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(inst.lv * -5)
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())

            inst.ranger = false
            if not inst.ranger2 then
                inst.components.combat:SetRange(2, 3)
            end
        elseif other and inst.super_baby and inst.ranger then
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-15)
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())

            inst.ranger = false
            if not inst.ranger2 then
                inst.components.combat:SetRange(2, 3)
            end
        end
    end
end

local function hit_Ranger(inst, data)
    local other = data.target
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") then
        if other and not inst.baby and inst.lv and inst.components.health:GetPercent() < .3 and inst.ranger3 then
            other.components.health:DoDelta(inst.lv * -5)
            SpawnPrefab("sparks").Transform:SetPosition(other:GetPosition():Get())
            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            inst.ranger = false
            inst:DoTaskInTime(2, function()
                if not inst.light_on then
                    inst.AnimState:SetBloomEffectHandle("")
                end
            end)
        elseif other and inst.super_baby and inst.components.health:GetPercent() < .3 and inst.ranger3 then
            --    SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-15)
            SpawnPrefab("sparks").Transform:SetPosition(other:GetPosition():Get())
            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            inst.ranger = false
            inst:DoTaskInTime(2, function()
                if not inst.light_on then
                    inst.AnimState:SetBloomEffectHandle("")
                end
            end)
        end
    end
end

local function continue_Ranger(inst)
    if --[[not inst.baby and]] inst.components.health:GetPercent() < .3 and not inst.ranger2 then
        inst.ranger3 = true
        inst.components.combat:SetRange(10, 13)

    elseif --[[not inst.baby and]] inst.components.health:GetPercent() >= .3 and not inst.ranger2 then
        inst.ranger3 = false
        inst.components.combat:SetRange(2, 3)
    end
end

---火焰攻击
local function OnHitfire(inst, data)
    local other = data.target
    if not inst.iceyamche and not other:HasTag("smashable") and not other:HasTag("shadowminion") and not other:HasTag("alignwall") and other.components.health and not other.components.health:IsDead() then
        if math.random() < 0.3 then
            SpawnPrefab("deer_fire_burst").Transform:SetPosition(other:GetPosition():Get())
            if inst.lv then
                other.components.health:DoDelta(-3 * inst.lv)
            else
                other.components.health:DoDelta(-10)
            end
        else
            local fx = SpawnPrefab("firesplash_fx")
            fx.Transform:SetScale(0.4, 0.4, 0.4)
            fx.Transform:SetPosition(other:GetPosition():Get())

            --local pos = other:GetPosition()
            if other and other.components.burnable and not other:HasTag("structure") and inst.super_baby then
                if not other:HasTag("buzzard") then
                    other.components.burnable:Ignite()
                end
                if other:HasTag("buzzard") and not other.components.burnable:IsBurning() then
                    SpawnPrefab("small_puff").Transform:SetPosition(other:GetPosition():Get())
                end

                other.components.health:DoDelta(-5)
            elseif other and other.components.burnable and not other:HasTag("structure") and inst.lv and not inst.doctor then
                if not other:HasTag("buzzard") then
                    other.components.burnable:Ignite()
                end
                if other:HasTag("buzzard") and not other.components.burnable:IsBurning() then
                    SpawnPrefab("small_puff").Transform:SetPosition(other:GetPosition():Get())
                end
                other.components.health:DoDelta(-5 * inst.lv)
            elseif other and other.components.burnable and not other:HasTag("structure") and inst.lv and inst.doctor then
                if not other:HasTag("buzzard") then
                    other.components.burnable:Ignite()
                end
                if other:HasTag("buzzard") and not other.components.burnable:IsBurning() then
                    SpawnPrefab("small_puff").Transform:SetPosition(other:GetPosition():Get())
                end
                other.components.health:DoDelta(-4 * inst.lv)
            elseif other and other:HasTag("musha") then
                inst.components.combat:SetTarget(nil)
                inst.components.combat:GiveUp()
            end
            if other.components.burnable and other.components.burnable:IsBurning() and not other:HasTag("buzzard") then
                other.components.burnable:Extinguish()
            end
        end
    end
end

---冰属性攻击
local function OnHitfreeze(inst, data)
    local other = data.target
    if inst.iceyamche and not other:HasTag("smashable") and not other:HasTag("shadowminion") and not other:HasTag("alignwall") and other.components.health and not other.components.health:IsDead() then

        if other and other.components.freezable and not other:HasTag("structure") and inst.lv and inst.lv > 1 and not inst.ranger2 then
            local i = inst.lv / 10
            other.components.freezable:AddColdness(i)
            other.components.freezable:SpawnShatterFX()
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            local shards = math.random(i - 0.1, i)
            fx.Transform:SetScale(shards, shards, shards)
            fx.Transform:SetPosition(other:GetPosition():Get())
        elseif other and other.components.freezable and not other:HasTag("structure") and inst.ranger2 then
            other.components.freezable:AddColdness(2)
            other.components.freezable:SpawnShatterFX()
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1, 1.5, 1)
            fx.Transform:SetPosition(other:GetPosition():Get())
        elseif other and other:HasTag("musha") then
            inst.components.combat:SetTarget(nil)
            inst.components.combat:GiveUp()

        end
        if other.components.burnable and other.components.burnable:IsBurning() then
            other.components.burnable:Extinguish()
        end
    end
end

---防止棱镜的虫子无法冰冻
local function OnAttackOtherFreeze(inst, data)
    local other = data.target
    if inst.iceyamche and other and (other.prefab == "cropgnat" or other.prefab == "cropgnat_infester") and other.components.health and other.components.health.invincible then
        OnHitfreeze(inst, data)
    end

    if other and inst.lv and inst.ranger2 then
        inst.components.health:DoDelta(inst.lv * -2, nil, nil, nil, nil, true)
        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST .. inst.lv * -2)
    end
end

---吸血
local function OnHitvampire(inst, data)
    local other = data.target
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") then
        --[[inst.darkyamche]]
        if other and inst.vampire and inst.vampire_on and data.damageresolved and type(data.damageresolved) == "number" then
            SpawnPrefab("statue_transition").Transform:SetPosition(other:GetPosition():Get())
            inst.components.health:DoDelta(data.damageresolved * math.max(0.8 - inst.components.health:GetPercent(), 0))
        end
    end
end

local function flower_shield(inst)
    if not inst.components.health:IsDead() then
        if inst.components.health:GetPercent() >= .7 then
            SpawnPrefab("green_leaves").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.components.health:GetPercent() < .7 and inst.components.health:GetPercent() >= .5 then
            SpawnPrefab("yellow_leaves").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.components.health:GetPercent() < .5 and inst.components.health:GetPercent() >= .3 then
            SpawnPrefab("orange_leaves").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.components.health:GetPercent() < .3 then
            SpawnPrefab("red_leaves").Transform:SetPosition(inst:GetPosition():Get())
        end
    end
end

local function cure1_proc(inst)
    inst.components.health:SetAbsorptionAmount(1)
    inst.components.health:DoDelta(100)
    local fx = SpawnPrefab("forcefieldfxx")
    inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
    inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
    fx.entity:SetParent(inst.entity)
    fx.Transform:SetScale(0.7, 0.7, 0.7)
    fx.Transform:SetPosition(0, 0.2, 0)
    if inst.components.combat and inst.components.combat.hiteffectsymbol == "polly_head" then
        fx.Transform:SetPosition(0, 1, 0)
    end
    local fx_hitanim = function()
        fx.AnimState:PlayAnimation("hit")
        fx.AnimState:PushAnimation("idle_loop")
    end
    fx:ListenForEvent("blocked", fx_hitanim, inst)
    inst.shield_on = true
    inst:DoTaskInTime(12, function()
        fx:RemoveEventCallback("blocked", fx_hitanim, inst)
        if inst:IsValid() then
            fx.kill_fx(fx)
            inst.components.health:SetAbsorptionAmount(0.3)
            if inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace then
                inst.components.health:SetAbsorptionAmount(0.9)
            elseif inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.defense and not inst.fightn then
                inst.components.health:SetAbsorptionAmount(0.5)
            elseif inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.active and not inst.fightn then
                inst.components.health:SetAbsorptionAmount(0.3)
            end
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_SHIELD_COOL)
            inst:DoTaskInTime(300, function()
                inst.shield_on = false
            end)
        end
    end)
end

local function tryproc(inst)
    if not inst.shield_on and inst.components.health:GetPercent() < .2 then
        cure1_proc(inst)
    elseif inst.shield_on and inst.components.health:GetPercent() < .2 and inst.components.health:GetPercent() > .1 then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_HEALTH_WARN1)
    elseif inst.shield_on and inst.components.health:GetPercent() <= .1 then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_HEALTH_WARN2)
    end
end

local function on_close(inst)
    if inst.components.follower.leader then
        inst.follow = false
    end
    if inst.pick1 then

        inst.components.locomotor.walkspeed = 10
    else
        if inst.super_baby then
            inst.components.locomotor.walkspeed = 10
        else
            inst.components.locomotor.walkspeed = 10
        end
    end
end

local function on_far(inst)
    local owner = inst.components.follower.leader

    if owner ~= nil then
        inst.MiniMapEntity:SetIcon(inst.prefab .. ".tex")

        inst.follow = true

        inst.components.combat:GiveUp()
        if inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
        end

        if owner.riding_arong then
            inst.components.locomotor.walkspeed = 22
        else
            if inst.super_baby then
                inst.components.locomotor.walkspeed = 18
            else
                inst.components.locomotor.walkspeed = 12
            end
        end

    elseif owner == nil then
        inst.components.locomotor.walkspeed = 10
    end

end

-----------------------
local function onignite(inst)
    local danger = FindEntity(inst, 3, function(target)
        return target:HasTag("monster") or (target.components.combat and target.components.combat.target == inst)
    end)
    if danger then
        if inst.components.burnable:IsBurning() and not inst.components.health:IsDead() then
            inst.components.burnable:Extinguish()
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_DANGER .. " \n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_CAMPFIRE_OFF)
            inst.components.health:DoDelta(30)
        end
    else
        if inst.house then
            local owner = inst.components.follower.leader
            if owner and inst.components.burnable:IsBurning() then
                --inst.components.burnable:Extinguish() inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
                --inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_CAMPFIRE_OFF)
                owner.components.health.fire_damage_scale = 0
            elseif owner and not inst.components.burnable:IsBurning() then
                if not owner.active_valkyrie and not owner.berserks then
                    owner.components.health.fire_damage_scale = 1
                end
            end
        elseif not inst.house then
            InShadow(inst)
            inst.sg:GoToState("sleep")
            inst.campfire = true
            if not inst.iceyamche then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_CAMPFIRE_ON .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_FIRE_WARM)
            elseif inst.iceyamche then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_CAMPFIRE_ON .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_FIRE_COLD)
            end
        end
    end
end

---凤凰营火苏醒
local function onextinguish(inst)
    if inst.campfire and inst.components.sleeper:IsAsleep() then
        inst.components.sleeper:WakeUp()
    end
    inst.components.locomotor.walkspeed = 10
    if inst.components.fueled then
        inst.components.fueled:InitializeFuelLevel(0)
    end
end

---火凤凰烤食物
local function cooked(inst)

    local container = inst.components.container

    if not inst.iceyamche then
        local numSlot = container:GetNumSlots()
        local item = container:GetItemInSlot(numSlot)
        if item then
            local replacement
            if item.components.cookable or item.prefab == "log" then
                inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
                local fx = SpawnPrefab("collapse_small")
                local pos = Vector3(inst.Transform:GetWorldPosition())
                fx.Transform:SetScale(0.5, 0.5, 0.5)
                fx.Transform:SetPosition(pos:Get())
            end

            if item.components.cookable then
                replacement = item.components.cookable:GetProduct()
            elseif item.prefab == "log" then
                replacement = "charcoal"
            end
            if replacement then
                local stacksize = 1
                if item.components.stackable then
                    stacksize = item.components.stackable:StackSize()
                end
                local newprefab = SpawnPrefab(replacement)
                if newprefab.components.stackable then
                    newprefab.components.stackable:SetStackSize(stacksize)
                end
                container:RemoveItemBySlot(numSlot)
                item:Remove()
                container:GiveItem(newprefab, numSlot)
            end
        end
    end
end
-----------------------

---打开container回调函数
local function OnOpen(inst)
    if not inst.components.health:IsDead() then
        inst.open = true
        inst.sg:GoToState("open")
        if not inst.iceyamche then
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_OVEN)
        else
            inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_FREEZER)
        end

        if inst.components.burnable:IsBurning() and inst.components.fueled then
            inst.components.fueled:MakeEmpty()
        end

        if inst.components.freezable:IsFrozen() then
            inst.components.freezable:Unfreeze()
        end
    end
end

---凤凰冰火切换添加对应营火组件
local function yamche_campfire(inst)
    if inst.components.burnable then
        if #inst.components.burnable.fxdata == 1 then
            if not inst.iceyamche then
                inst.components.burnable.fxdata[1].prefab = "campfirefire"
                if inst.components.combat and inst.components.combat.hiteffectsymbol == "polly_head" then
                    inst.components.burnable:SetFXOffset(15, -80, 0)
                else
                    inst.components.burnable:SetFXOffset(15, -230, 0)
                end
            else
                inst.components.burnable.fxdata[1].prefab = "coldfirefire"
                if inst.components.combat and inst.components.combat.hiteffectsymbol == "polly_head" then
                    inst.components.burnable:SetFXOffset(15, -35, 0)
                else
                    inst.components.burnable:SetFXOffset(15, -160, 0)
                end
            end
            if inst.components.fueled and not inst.components.fueled:IsEmpty() and inst.components.burnable:IsBurning() then
                inst.components.burnable:SpawnFX()
            end
        end
    end
end

--local function buttonInfosFn1(inst)
--    if inst.replica.container ~= nil and inst.replica.inventory ~= nil and not inst.replica.container:IsBusy() then
--        SendModRPCToServer(MOD_RPC.musha_yamche_fetch.fetch, inst)
--    end
--end

local function setyamchecontainer(inst)
    local numsolt = inst.yamchecheststate:value()
    if numsolt and numsolt > 1 and numsolt <= 8 then
        inst.replica.container:WidgetSetup("chest_yamche" .. numsolt)
    else
        inst.replica.container:WidgetSetup("chest_yamche" .. "_super")
    end
    --local widget = inst.replica.container:GetWidget()
    --local slotpos = widget.slotpos[#widget.slotpos].y
    --widget.buttoninfo = {
    --    text = "取出",
    --    position = Vector3(0, slotpos - 60, 0),
    --    fn = buttonInfosFn1,
    --    validfn = buttonInfosValidFn1
    --}
end

local function OnEquipsDirty(inst, eslot, netitem)
    inst.equiped[eslot] = netitem:value()
end

local function setSlotEquip(inst, eslot, item)
    if inst._equips[eslot] ~= nil then
        inst._equips[eslot]:set(item and item.name or "")
        if not TheNet:IsDedicated() then
            OnEquipsDirty(inst, eslot, inst._equips[eslot])
        end
    end
end

local function registerNetListeners(inst)
    for k, v in pairs(inst._equips) do
        inst:ListenForEvent("equips[" .. k .. "]dirty", function()
            OnEquipsDirty(inst, k, v)
        end)
    end
end

function fns.ArmorBroke(inst, data)
    if data.armor ~= nil then
        local sameArmor = inst.components.inventory:FindItem(function(item)
            return item.prefab == data.armor.prefab
        end)
        if sameArmor ~= nil then
            inst.components.inventory:Equip(sameArmor)
        end
    end
end

---凤凰自动回血
function fns.healthRegen(inst)
    local health = inst.components.health
    if health and not inst.open then
        if (inst.sleep_on or inst.campfire) then
            if inst.health_regen ~= 2 then
                health:StartRegen(health.maxhealth * .01, 1)
                inst.health_regen = 2
            end
        elseif health:GetPercent() > .3 and inst.health_regen ~= 3 then
            health:StartRegen(health.maxhealth * .002, 10)
            inst.health_regen = 3
        elseif health:GetPercent() <= .3 and inst.health_regen ~= 2 then
            health:StartRegen(health.maxhealth * .01, 1)
            inst.health_regen = 2
        end
    end
end

---监听获得的新物品
function fns.itemGet(inst, data)
    --mushaprint("=====itemGet inst = " .. tostring(inst) .. " item = " .. tostring(data.item))
    if data.item == nil then
        return
    end
    local item = data.item
    if inst.iceyamche then
        if item and not item:HasTag("nosteal") then
            item:AddTag("nosteal")
        end
        if item and item.components.perishable and item.components.perishable:IsPerishing() then
            item.components.perishable:StopPerishing()
        end
    end
end

function fns.itemLose(inst, data)
    --mushaprint("=====itemLose inst = " .. tostring(inst) .. " item = " .. tostring(data.prev_item))
    if data.prev_item == nil then
        return
    end
    local item = data.prev_item
    if item and item.components.perishable and not item.components.perishable:IsPerishing() then
        item.components.perishable:StartPerishing()
    end
end

local function SetOwner(self, owner)
    if self == nil then
        return
    end
    self.inst:ForceOutOfLimbo(false)
    if self.inst.Network ~= nil then
        self.inst.Network:SetClassifiedTarget(owner)
    end
    if self.classified ~= nil then
        self.classified.Network:SetClassifiedTarget(owner or self.inst)
    end
end

function fns.equip(inst, data)
    mushaprint("=====equip inst = " .. tostring(inst) .. " item = " .. tostring(data.item))
    local item = data.item

    if item == nil then
        return
    end

    item:AddTag("yamche_equipped")

    if item then
        local leader = inst.components.follower.leader
        SetOwner(item.replica.inventoryitem, leader)
        setSlotEquip(inst, data.eslot, data.item)
        --SetOwner(item.components.inventoryitem)
    end

    if item and not item:HasTag("nosteal") then
        item:AddTag("nosteal")
    end
    if item and item.components.perishable and item.components.perishable:IsPerishing() then
        item.components.perishable:StopPerishing()
    end
end

function fns.unequip(inst, data)
    local item = data.item
    setSlotEquip(inst, data.eslot)
    if item == nil then
        return
    end
    item:RemoveTag("yamche_equipped")
end

---凤凰冰火形态切换
local function yamche_firecoldchange(inst)
    if inst.iceyamche then
        inst.changed = true
        inst.iceyamche = false
        yamche_campfire(inst)
        --inst:RemoveTag("fridge")
        if inst.changed then
            inst.changed = false
            SpawnPrefab("lightning_blue").Transform:SetPosition(inst.Transform:GetWorldPosition())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("green_leaves").Transform:SetPosition(inst.Transform:GetWorldPosition())
        end

        if math.random() < 0.25 then
            inst.doctor = true
        else
            inst.doctor = false
        end
    else
        inst.changed = true
        inst.iceyamche = true
        yamche_campfire(inst)
        inst.doctor = false
        if inst.changed then
            inst.changed = false
            SpawnPrefab("lightning_blue").Transform:SetPosition(inst.Transform:GetWorldPosition())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("green_leaves").Transform:SetPosition(inst.Transform:GetWorldPosition())
        end
    end
end

local function OnClose(inst)
    if not inst.components.health:IsDead() then
        inst.open = false
        --inst.opening = true
        inst.opening = false

        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")

        inst.sg:GoToState("close")
        if not inst.light_on then
            inst.AnimState:SetBloomEffectHandle("")
        end
        cooked(inst)

        if inst.components.container ~= nil then
            local item = inst.components.container:GetItemInSlot(1)
            if item == nil then
                return false, false
            end

            if item.prefab == "cristal" then
                yamche_firecoldchange(inst)
                --yamche_container(inst)
            end
        end
    end
end

----------
local function PhoenixSanityAura(inst, observer)
    if inst.components.hunger:GetPercent() < .5 then
        return TUNING.SANITYAURA_TINY
    elseif inst.components.hunger:GetPercent() >= .5 then
        return TUNING.SANITYAURA_SMALL_TINY
    end

    if inst.components.follower and inst.components.follower.leader == observer then
        --return TUNING.SANITYAURA_TINY
        return 0
    end
    return 0
end

local function ShouldSleep(inst)
    local homepos = inst:GetSpawnPoint()
    if homepos and distsq(homepos, inst:GetPosition()) > 10 * 10 then
        return
    end
    return (inst.fightn or inst.sleep_on) and not inst.components.hunger:IsStarving(inst) and StandardSleepChecks(inst)
end

local function ShouldWake(inst)
    return not inst.sg:HasStateTag("sleeping")
end

local function abletoaccepttest(inst, item)
    if item.components.edible and inst.components.eater:CanEat(item) or (item.components.equippable ~= nil and (item.components.equippable.equipslot == EQUIPSLOTS.HANDS or item.components.equippable.equipslot == EQUIPSLOTS.HEAD)) then
        if inst.components.sleeper ~= nil and inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
            inst.sleep_on = false
            inst.fightn = false
        end
        if inst.components.burnable:IsBurning() then
            inst.components.burnable:Extinguish()
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.campfire = false
        end
        return true
    end
end

local function ShouldAcceptItem(inst, item, giver)
    --判断凤凰是否可喂食
    local leader = inst.components.follower and inst.components.follower.leader
    if item.components.edible then
        if item.prefab == "cristal" and leader then
            return false
        end
        inst.components.trader.deleteitemonaccept = true
        return inst.components.eater:CanEat(item) and inst.components.hunger:GetPercent() <= 0.9
    end

    if item.components.equippable ~= nil and (item.components.equippable.equipslot == EQUIPSLOTS.HANDS or item.components.equippable.equipslot == EQUIPSLOTS.HEAD) then
        if leader and leader ~= giver then
            return false
        end
        inst.components.trader.deleteitemonaccept = false
        return true
    end
end

local function OnGetItemFromPlayer(inst, giver, item)
    --I eat food
    if item.components.edible then
        if inst.components.combat.target and inst.components.combat.target == giver then
            inst.components.combat:SetTarget(nil)
        elseif giver.components.leader then
            --inst.SoundEmitter:PlaySound("dontstarve/creatures/smallbird/scratch_ground")
            --giver.components.leader:AddFollower(inst)
        end
        if inst.components.eater:Eat(item) then
            inst.sg:GoToState("eating")
        end
    end

    --I wear hats
    if item.components.equippable ~= nil and (item.components.equippable.equipslot == EQUIPSLOTS.HANDS or item.components.equippable.equipslot == EQUIPSLOTS.HEAD) then
        local current = inst.components.inventory:GetEquippedItem(item.components.equippable.equipslot)
        if current ~= nil then
            inst.components.inventory:DropItem(current, nil, nil, nil, true)
        end
        inst.components.inventory:Equip(item)
        --inst.AnimState:Show("hat")
    end
end

local poopchance = 0.45
local rebackchance = 0.25
local tynychance = 0.2
local tynyychance = 0.1

local function OnEat(inst, food)

    --食用水晶糖果
    if food and food.components.edible and food.prefab == "cristal" then
        local dark2 = SpawnPrefab("statue_transition_2")
        dark2.Transform:SetPosition(inst:GetPosition():Get())
        SpawnPrefab("green_leaves").Transform:SetPosition(inst:GetPosition():Get())
        if inst.lv and inst.lv == 1 or inst.super_baby then
            local poo = SpawnPrefab("musha_egg")
            poo.Transform:SetPosition(inst.Transform:GetWorldPosition()) --poo.Transform:SetScale(0.5, 0.5, 0.5)
            ndie(inst)
            inst:Remove(true)
        elseif inst.lv and inst.lv > 1 then
            if inst.components.container ~= nil then
                inst.components.container:DropEverything()
            end
            local poo = SpawnPrefab("musha_egg" .. inst.lv - 1)
            poo.Transform:SetPosition(inst.Transform:GetWorldPosition()) --poo.Transform:SetScale(0.5, 0.5, 0.5)
            ndie(inst)
            inst:Remove(true)
        end
        return
    end

    --冰凤凰吃光尘回复容器中食物保鲜
    if inst.iceyamche then
        if food.prefab == "glowdust" then
            local inv = inst.components.container
            for i = 1, inv:GetNumSlots() do
                local item = inv:GetItemInSlot(i)
                if item and item.components.perishable then
                    item.components.perishable:SetPercent(1)
                    inst.components.talker:Say(" ※ ")
                end
            end
        end
    end
    --食用冰淇淋或者西瓜冰，火凤凰变冰凤凰
    if (food.prefab == "icecream" or food.prefab == "watermelonicle") and not inst.iceyamche then
        yamche_firecoldchange(inst)
    elseif food.prefab == "hotchili" and inst.iceyamche then
        yamche_firecoldchange(inst)
    end

    if not inst.changed then

        if not inst.house and food.components.edible and food.components.edible.hungervalue <= 0 then
            --inst.sg:GoToState("refuse")
            inst.components.talker:Say("foo? food?")
        end

        if food.components.edible then
            inst.components.health:DoDelta(40)
        end

        inst.components.health:DoDelta(inst.components.health.maxhealth * .05, nil, food.prefab)
        inst.components.combat:SetTarget(nil)

        --if not inst.house then
        if food.prefab == "mandrakesoup" or food.nameoverride == "mandrakesoup" then
            inst.level = inst.level + 80
            levelexp(inst)
            inst.components.hunger:DoDelta(150)
            inst.components.talker:Say(" ★ \n" .. STRINGS.MUSHA_LEVEL_EXP .. " + 80 ")

        else
            if food.components.edible then
                local maxnum = math.ceil(math.max(food.components.edible.hungervalue, food.components.edible.healthvalue) * 0.02)
                inst.level = inst.level + maxnum
                levelexp(inst)
            end
        end
        --end

        inst:DoTaskInTime(1, function()
            if food.components.edible and (food.components.edible.hungervalue >= 140 and food.components.edible.healthvalue >= 90) then
                inst.components.health:DoDelta(300)

                if math.random() < poopchance then
                    local poo = SpawnPrefab("orangegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("greengem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("yellowgem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("purplegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("redgem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("bluegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("purplegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("purplegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                end


            elseif food.components.edible and (food.components.edible.hungervalue >= 140 or food.components.edible.healthvalue >= 30) then
                inst.components.health:DoDelta(400)

                if math.random() < rebackchance then
                    local poo = SpawnPrefab("goldnugget")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("redgem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("bluegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("purplegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynyychance then
                    local poo = SpawnPrefab("greengem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynyychance then
                    local poo = SpawnPrefab("yellowgem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynyychance then
                    local poo = SpawnPrefab("orangegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("wormlight_lesser")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)

                end

            elseif food.components.edible and (food.components.edible.hungervalue >= 50 or food.components.edible.healthvalue >= 20) then
                inst.components.health:DoDelta(200)

                if math.random() < rebackchance then
                    local poo = SpawnPrefab("goldnugget")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("nitre")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("lightbulb")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("wormlight_lesser")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("purplegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynyychance then
                    local poo = SpawnPrefab("redgem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynyychance then
                    local poo = SpawnPrefab("bluegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("purplegem")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                end
            end

            if food.components.edible and food.components.edible.foodtype == "MEAT" then
                local fx = SpawnPrefab("poopcloud")
                fx.Transform:SetScale(0.7, 0.7, 0.7)
                fx.Transform:SetPosition(inst:GetPosition():Get())

                if math.random() < poopchance then
                    local poo = SpawnPrefab("guano")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < rebackchance then
                    local poo = SpawnPrefab("poop")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("spoiled_food")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif inst.iceyamche and math.random() < poopchance then
                    local poo = SpawnPrefab("ice")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("ash")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < tynyychance then
                    local poo = SpawnPrefab("wormlight_lesser")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                end

            elseif food.components.edible and food.components.edible.foodtype == "VEGGIE" then
                local fx = SpawnPrefab("poopcloud")
                fx.Transform:SetScale(0.5, 0.5, 0.5)
                fx.Transform:SetPosition(inst:GetPosition():Get())
                if math.random() < poopchance then
                    local prefab = plant_seed_prefabs[math.random(#plant_seed_prefabs)]
                    local seed = SpawnPrefab(prefab)
                    if seed == nil then
                        seed = SpawnPrefab(string.sub(prefab, 1, string.len(prefab) - 1))
                    end
                    if seed then
                        seed.Transform:SetPosition(inst:GetPosition():Get())
                        seed.Transform:SetScale(0.5, 0.5, 0.5)
                    end
                elseif math.random() < tynychance then
                    local poo = SpawnPrefab("lightbulb")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("ash")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                end
            elseif food.components.edible and food.components.edible.foodtype == "SEEDS" then
                local fx = SpawnPrefab("poopcloud")
                fx.Transform:SetScale(0.2, 0.2, 0.2)
                fx.Transform:SetPosition(inst:GetPosition():Get())
                if math.random() < poopchance then
                    local poo = SpawnPrefab("ash")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                end
            end
        end)
    end
end

local function OnRefuseItem(inst, giver, item)
    local leader = inst.components.follower and inst.components.follower.leader
    if item.prefab == "cristal" and leader and leader ~= giver then
        inst.components.talker:Say("主人，有人要毒害你的小鸡了！！！")
        giver.components.talker:Say("不可以给别人的小鸡喂毒糖果")
        inst.sg:GoToState("command")
    elseif item.prefab ~= "cristal" and inst.components.eater:CanEat(item) then
        inst.components.talker:Say("凤凰不饿，你是要撑死凤凰吗？？？")
        inst.sg:GoToState("command")
    elseif item.components.equippable then
        inst.components.talker:Say("本鸟不接受非主人给的装备")
        inst.sg:GoToState("command")
    else
        inst.sg:GoToState("refuse")
    end
end

local function OnNewTarget(inst, data)
    if data.target and data.target:HasTag("player") then
        inst.components.combat:SetTarget(nil)
        inst.components.combat:GiveUp()
    end
end

local function resist(inst)
    if inst.components.health:GetPercent() < 0.5 and not inst.vampire then
        inst.vampire = SpawnPrefab("debuff_bloodlp")
        inst.vampire.Transform:SetScale(0.3, 0.3, 0.3)
        local follower = inst.vampire.entity:AddFollower()
        follower:FollowSymbol(inst.GUID, inst.components.combat and inst.components.combat.hiteffectsymbol, 0, -130, 2)
        inst.vampire_on = true
        inst:DoTaskInTime(30, function()
            if inst.vampire then
                inst.vampire_on = false
                inst.vampire:Remove()
                inst.vampire = nil
            end
        end)
    end
    if inst.components.health:GetPercent() >= 1 and inst.vampire then
        inst.vampire:Remove()
        inst.vampire = nil
        inst.vampire_on = false
    end

    fns.healthRegen(inst)

    if inst.components.health:GetPercent() <= 1 and inst.components.health:GetPercent() > 0.7 then
        inst.components.freezable.wearofftime = 1.5

    elseif inst.components.health:GetPercent() <= 0.7 and inst.components.health:GetPercent() > 0.5 then
        inst.components.freezable.wearofftime = 0.5

    elseif inst.components.health:GetPercent() <= 0.5 and inst.components.health:GetPercent() > 0.2 then
        inst.components.freezable.wearofftime = 0.25

    elseif inst.components.health:GetPercent() <= 0.2 then
        inst.components.freezable.wearofftime = 0
    end
end

---判断洞穴猴子，关闭容器
local function anti_monkey(inst)
    if inst.components.follower.leader and inst.components.container and not inst.picked then
        inst.components.container.canbeopened = false
        inst:DoTaskInTime(9, function()
            inst.anti_monkey = false
            if (inst.lv and inst.lv ~= 1 or inst.super_baby) then
                inst.components.container.canbeopened = true
            end
        end)
    end
end

local function on_follow(inst)
    --Checklevel
    if inst.yamcheinfo and inst.super_baby then
        inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. " Super Baby\n" .. STRINGS.MUSHA_HEALTH_MAX .. "\n" .. (inst.level + 300) .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV .. ": 9")
        inst.yamcheinfo = false
    elseif inst.yamcheinfo and inst.lv and inst.lv < 8 then
        inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. " " .. inst.lv .. "\n" .. STRINGS.MUSHA_LEVEL_EXP .. ": " .. (inst.level) .. "/" .. math.pow(2, inst.lv) * 10 + (inst.lv - 1) * 20 .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV .. ": " .. inst.components.container.numslots)
        inst.yamcheinfo = false
    elseif inst.yamcheinfo and inst.lv and inst.lv == 8 then
        inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. " 8\n" .. STRINGS.MUSHA_HEALTH_MAX .. "\n" .. (inst.level + 800) .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV .. ": 20")
        inst.yamcheinfo = false
    end

    --anti monkey  -- Don't Touch Me
    if not inst.sleep_on and not inst.anti_monkey then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 2, { "monkey" })
        for _, v in pairs(ents) do
            if not v:HasTag("nightmare") and not v:HasTag("player") then
                inst.anti_monkey = true
                local random = 0.2
                if math.random() < random then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_THIEF_1)
                elseif math.random() < random then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_THIEF_2)
                elseif math.random() < random then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_THIEF_3)
                elseif math.random() < random then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_THIEF_4)
                end
                inst.yamche = true
                anti_monkey(inst)
            end
        end
    end
    --close with sleep
    if inst.components.container ~= nil then

        if not inst.house then
            if not inst.components.follower.leader and not inst.picked then
                inst.components.container.canbeopened = false
                inst.anti_monkey = false
            elseif inst.components.follower.leader and not inst.sleep_on and not inst.anti_monkey and not inst.picked and (inst.lv and inst.lv ~= 1 or inst.super_baby) then
                inst.components.container.canbeopened = true
            end
        elseif inst.house and (inst.lv and inst.lv ~= 1 or inst.super_baby) then
            inst.components.container.canbeopened = true
        end
    end
end

local function on_wakeup(inst)
    --light
    if TheWorld.state.isnight and not inst.light_on and not inst.house then
        inst.Light:Enable(true)
        inst.light_on = true
        inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
        inst.SoundEmitter:PlaySound("dontstarve/common/minerhatAddFuel")
        if not inst.campfire then
            if not inst.fightn and not inst.pick1 then
                ystarve(inst)
                if not inst.components.sleeper:IsAsleep() then
                    inst.sg:GoToState("taunt")
                end
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x5)")
            elseif not inst.fightn and inst.pick1 then
                ystarve(inst)
                if not inst.components.sleeper:IsAsleep() then
                    inst.sg:GoToState("taunt")
                end
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_WORKING .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x14)")
            elseif inst.fightn then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_REST .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(0)")
                inst.sg:GoToState("close")
            end
            local leader = inst.components.follower.leader
            if leader == nil then
                inst.sleep_on = true
            end
        end
    elseif not TheWorld.state.isnight and inst.light_on and not inst.house then
        inst.Light:Enable(false)
        inst.light_on = false
        inst.AnimState:SetBloomEffectHandle("")
        inst.SoundEmitter:PlaySound("dontstarve/common/minerhatOut")
        if not inst.fightn and not inst.pick1 then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT_OFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
        elseif not inst.fightn and inst.pick1 then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT_OFF .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_WORKING .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x6)")
            if not inst.baby then
                inst.sg:GoToState("close")
            end
        end
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 4, { "musha" })
    for _, v in pairs(ents) do
        if (v.sleep_on or v.tiny_sleep) and v.components.leader and v.components.leader:IsFollower(inst) then
            inst.sleep_on = true
        elseif not (v.sleep_on and v.tiny_sleep) and v.components.leader and v.components.leader:IsFollower(inst) then
            inst.sleep_on = false
            inst.fightn = false
            if not inst.campfire and inst.components.sleeper:IsAsleep() then
                inst.components.sleeper:WakeUp()
            end
        end

    end

    --[[if not inst.components.follower:IsNearLeader(6) then
        if inst.campfire and inst.components.sleeper:IsAsleep() then
        inst.components.sleeper:WakeUp()
        inst.campfire = false
            if inst.components.burnable:IsBurning() then
            inst.components.burnable:Extinguish() inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_CAMPFIRE_OFF)
            end
        end
    end]]
end

local function updatestats(inst)
    if inst.components.health:GetPercent() >= .3 and not inst.iceyamche and not inst.open then
        inst.components.combat:SetAttackPeriod(0.8)

    elseif inst.components.health:GetPercent() >= .3 and inst.iceyamche and not inst.open then
        inst.components.combat:SetAttackPeriod(0.8)

    elseif inst.components.health:GetPercent() < .3 and not inst.iceyamche and not inst.open then
        inst.components.combat:SetAttackPeriod(2.4)

    elseif inst.components.health:GetPercent() < .3 and inst.iceyamche and not inst.open then
        inst.components.combat:SetAttackPeriod(2.4)
    end
end

---凤凰嘲讽
local function taunting(inst)
    local leader = inst.components.follower.leader
    if leader and inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.defense and inst.components.health:GetPercent() >= .25 then
        if leader.components.health:GetPercent() >= .5 and leader.components.health:GetPercent() < .95 then

            local x, y, z = inst.Transform:GetWorldPosition()
            local enemy = TheSim:FindEntities(x, y, z, 8)
            for _, v in pairs(enemy) do
                if v and v.components.combat and v.components.health and not v.components.health:IsDead() and v.entity:IsVisible() and leader.components.combat.target == v then
                    if not (v:HasTag("shadowcreature") or v:HasTag("butterfly") or v:HasTag("bird") or v:HasTag("prey") or v:HasTag("structure")) then
                        v.components.combat.target = inst
                        inst.components.combat.target = v
                        --inst.taunting = true
                        SpawnPrefab("dr_warmer_loop").Transform:SetPosition(inst:GetPosition():Get())
                        SpawnPrefab("dr_hot_loop").Transform:SetPosition(v:GetPosition():Get())
                        inst.sg:GoToState("command")
                        if not inst.components.health:IsDead() then
                            inst.components.health:DoDelta(1)
                        end
                    end
                end
            end

        elseif leader.components.health:GetPercent() <= .5 then
            local x, y, z = inst.Transform:GetWorldPosition()
            local enemy = TheSim:FindEntities(x, y, z, 8)
            for _, v in pairs(enemy) do
                if v and v.components.combat and v.components.combat.target == leader then
                    if not (v:HasTag("shadowcreature") or v:HasTag("butterfly") or v:HasTag("bird") or v:HasTag("prey") or v:HasTag("companion") or v:HasTag("player") or v:HasTag("character") or v:HasTag("structure")) then
                        v.components.combat.target = inst
                        --inst.taunting = true
                        SpawnPrefab("dr_warmer_loop").Transform:SetPosition(inst:GetPosition():Get())
                        SpawnPrefab("dr_hot_loop").Transform:SetPosition(v:GetPosition():Get())
                        inst.sg:GoToState("taunt")
                        if not inst.components.health:IsDead() then
                            inst.components.health:DoDelta(5)
                        end
                    end
                end
            end
        end
    end
end

local function Peace(inst)

    local owner = inst.components.follower.leader

    if owner ~= nil and owner:HasTag("beefalo") and not inst:HasTag("beefalo") then
        inst:AddTag("beefalo")
    elseif owner ~= nil and not owner:HasTag("beefalo") and inst:HasTag("beefalo") then
        inst:RemoveTag("beefalo")
    end

    if owner and owner:HasTag("notarget") and not inst:HasTag("notarget") and not inst.components.combat.target then
        inst:AddTag("notarget")
    elseif (owner and not owner:HasTag("notarget") or inst.components.combat.target) and inst:HasTag("notarget") then
        inst:RemoveTag("notarget")
    end

    if owner ~= nil and owner.no_growup and not inst.no_growup then
        inst.no_growup = true
    end

    --command
    if inst.yamche then
        inst.sg:GoToState("command")

        if inst.components.burnable:IsBurning() then
            inst.components.burnable:Extinguish()
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_CAMPFIRE_OFF)
            inst.campfire = false
        end
        if inst.yamche and inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.active and not inst.sleepn then
            local hot_loop = SpawnPrefab("dr_hot_loop")
            if hot_loop then
                hot_loop.Transform:SetPosition(inst:GetPosition():Get())
                local follower = hot_loop.entity:AddFollower()
                follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
            end
        elseif inst.yamche and inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace and not inst.sleepn then
            local hot_loop = SpawnPrefab("dr_warm_loop_2")
            if hot_loop then
                hot_loop.Transform:SetPosition(inst:GetPosition():Get())
                local follower = hot_loop.entity:AddFollower()
                follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
            end
        elseif inst.yamche and inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.defense and not inst.sleepn then
            local hot_loop = SpawnPrefab("dr_warmer_loop")
            if hot_loop then
                hot_loop.Transform:SetPosition(inst:GetPosition():Get())
                local follower = hot_loop.entity:AddFollower()
                follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
            end
        end

        inst.yamche = false
        if inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
            inst.sleep_on = false
            inst.fightn = false
            inst.campfire = false
            if inst.onsleep then
                local random2 = 0.2
                if math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_1)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_2)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_3)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_4)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_5)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_6)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_7)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_8)
                elseif math.random() < random2 then
                    inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_9)
                end
                inst.onsleep = false
            end
        end
    end
    ---

    if owner == nil then

        --if inst.components.hunger.current == 0 then
        --inst.components.hunger:DoDelta(5)
        --end
        if inst.sleepn then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_SLEEPY .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(0)")
            inst.sleepn = false
        end
        inst.fightn = true
        --inst.components.hunger:SetRate(0)
        if inst.components.sleeper:IsAsleep() and not inst.level1 then
            inst.onsleep = true
        end
    end

    if owner ~= nil and inst.follow and inst.attack_mode ~= MUSHA_YAMCHE_ATTACKMODE.active then
        inst.components.combat:GiveUp()
    end

    if inst.resurrect_yamche and not inst.dead_yamche then
        inst.dead_yamche = true
        inst.resurrect_yamche = false
        inst.components.health:SetAbsorptionAmount(0)
        inst.components.health:DoDelta(-5000)
    end
    --armor
    if owner ~= nil and not inst.resurrect_yamche then

        --不知道干嘛的一段代码
        if owner.berserk and not inst.crazy_dist then
            inst.crazy_dist = true
        elseif not owner.berserk and inst.crazy_dist then
            inst.crazy_dist = false
        end

        --检测musha是否狂暴，狂暴强制改成回避
        if owner.berserk and inst.attack_mode ~= MUSHA_YAMCHE_ATTACKMODE.peace then
            inst.pre_berserk_attack_mode = inst.attack_mode
            if not TheWorld.state.isfullmoon then
                inst.attack_mode = MUSHA_YAMCHE_ATTACKMODE.peace
            end
        elseif not owner.berserk and inst.pre_berserk_attack_mode then
            inst.attack_mode = inst.pre_berserk_attack_mode
            inst.pre_berserk_attack_mode = nil
        end

        if owner.berserk and not TheWorld.state.isfullmoon then
            inst.components.health:SetAbsorptionAmount(1)
        elseif owner ~= nil and (not owner.berserk or TheWorld.state.isfullmoon) then

            if inst.shield_on or inst.forcefields then
                inst.components.health:SetAbsorptionAmount(1)
            end
            if inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace then
                inst.components.health:SetAbsorptionAmount(0.9)
            elseif inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.defense and not inst.fightn then
                inst.components.health:SetAbsorptionAmount(0.5)
            elseif inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.active and not inst.fightn then
                inst.components.health:SetAbsorptionAmount(0.3)
            elseif inst.fightn then
                inst.components.health:SetAbsorptionAmount(0.9)
                inst.components.combat:GiveUp()
                GetReturnPos(inst)
                inst.pick1 = false
                inst.working_food = false
                inst.drop = true
            end
        end
    elseif owner == nil and not inst.resurrect_yamche then
        inst.components.health:SetAbsorptionAmount(0.9)
    end
end

local function fetch(inst)
    local inv = inst.components.inventory
    local container = inst.components.container
    --if inv == nil or container == nil then
    --    return
    --end
    inv.ignoreoverflow = true
    for i = 1, inv:GetNumSlots() do
        local item = inv:GetItemInSlot(i)
        if item ~= nil then
            item = inv:RemoveItem(item, true)
            if not container:GiveItem(item, nil, nil, false) then
                if item.components.inventoryitem.canonlygoinpocket then
                    inv:DropItem(item)
                else
                    inv.ignoresound = true
                    inv:GiveItem(item, i)
                    inv.ignoresound = false
                end

            end
        end
    end
    inv.ignoreoverflow = false
    --if inv then
    --    inv:DropEverything()
    --end
end

local function toCheck(inst)
    local inv = inst.components.inventory
    if inv == nil then
        return
    end
    for i = 1, inv:GetNumSlots() do
        local item = inv:GetItemInSlot(i)
        if item ~= nil then
            mushaprint(" inventory items =" .. tostring(item) .. " 格子 : " .. tostring(i))
        end
    end
end

local function Take_order(inst)
    local inv = inst.components.container
    if inst.components.follower and inst.components.follower.leader then
        if inst.components.follower:IsNearLeader(3) then
            if not inst.focus_leader then
                inst.focus_leader = true
            end
        else
            if inst.focus_leader then
                inst.focus_leader = false
            end
        end
    end

    if inv ~= nil and not inst.sg:HasStateTag("open") then

        if inv:IsFull() then
            if not inst.item_max_full then
                inst.item_max_full = true
                --inst.item_ready_drop = true
                if inst.pick1 then
                    if not inst.item_1 then
                        inst.sg:GoToState("command")
                        inst.item_1 = true
                    end
                    if not inst.light_on then
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV_FULL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x1)")
                    elseif inst.light_on then
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV_FULL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_LIGHT .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_HUNGRY .. "(x5)")
                    end
                end
            end
        else
            if inst.item_max_full then
                inst.item_max_full = false
            end
        end
    end

end

---凤凰饿了的叫声
local function GetPeepChance(inst)
    local peep_percent = 0
    if inst.components.hunger:IsStarving() then
        peep_percent = 0.5
        inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_FOOOOD)
    elseif inst.components.hunger:GetPercent() <= .1 then
        peep_percent = 0.5
        inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_FOOOD)
    elseif inst.components.hunger:GetPercent() < .5 then
        inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_FOO)
        peep_percent = 0.25
    end
    return peep_percent
end

local function GetCryChance(inst)
    local cry_percent = 0
    local leader = inst.components.follower.leader
    if inst.components.follower:IsNearLeader(CRY_NEAR_LEADER_DISTANCE) then
        if inst.components.health:GetPercent() < .15 then
            cry_percent = 0.5
            inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)
            leader.components.health:DoDelta(50)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            SpawnPrefab("green_leaves").Transform:SetPosition(leader.Transform:GetWorldPosition())
            SpawnPrefab("green_leaves").Transform:SetPosition(inst.Transform:GetWorldPosition())
        end
        if leader.components.health:GetPercent() <= 0.7 and inst.components.hunger:GetPercent() >= .9 then
            cry_percent = 0.05
            leader.components.health:DoDelta(15)
            leader.components.sanity:DoDelta(2)
            inst.components.health:DoDelta(20)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            SpawnPrefab("green_leaves").Transform:SetPosition(leader.Transform:GetWorldPosition())
            SpawnPrefab("green_leaves").Transform:SetPosition(inst.Transform:GetWorldPosition())
            if not inst.doctor then
                inst.components.hunger:DoDelta(-5)
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST_HUNGER)
            elseif inst.doctor then
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)
            end
        elseif leader.components.health:GetPercent() <= 0.6 and inst.components.hunger:GetPercent() >= .7 then
            cry_percent = 0.1
            leader.components.health:DoDelta(15)
            leader.components.sanity:DoDelta(2)
            inst.components.health:DoDelta(20)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            SpawnPrefab("green_leaves").Transform:SetPosition(leader.Transform:GetWorldPosition())
            SpawnPrefab("green_leaves").Transform:SetPosition(inst.Transform:GetWorldPosition())
            if not inst.doctor then
                inst.components.hunger:DoDelta(-5)
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST_HUNGER)
            elseif inst.doctor then
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)
            end
        elseif leader.components.health:GetPercent() <= 0.5 and inst.components.hunger.current >= 30 then
            cry_percent = 0.4
            leader.components.health:DoDelta(15)
            leader.components.sanity:DoDelta(2)
            inst.components.health:DoDelta(20)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            if not inst.doctor then
                inst.components.hunger:DoDelta(-5)
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST_HUNGER)
            elseif inst.doctor then
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)
            end
        elseif leader.components.health:GetPercent() <= 0.2 and inst.components.hunger.current >= 20 then
            cry_percent = 0.6
            leader.components.health:DoDelta(15)
            leader.components.sanity:DoDelta(2)
            inst.components.health:DoDelta(20)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            if not inst.doctor then
                inst.components.hunger:DoDelta(-5)
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST_HUNGER)
            elseif inst.doctor then
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)
            end
        elseif leader.components.health:GetPercent() <= 0.1 and inst.components.hunger:GetPercent() >= 10 then
            cry_percent = 1
            leader.components.health:DoDelta(15)
            leader.components.sanity:DoDelta(2)
            inst.components.health:DoDelta(20)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            if not inst.doctor then
                inst.components.hunger:DoDelta(-5)
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST_HUNGER)
            elseif inst.doctor then
                inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)
            end
        elseif leader.components.health:GetPercent() <= 0.4 and inst.doctor then
            cry_percent = 0.5
            leader.components.health:DoDelta(15)
            leader.components.sanity:DoDelta(2)
            inst.components.health:DoDelta(20)
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
            inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
            SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("sparks").Transform:SetPosition(leader:GetPosition():Get())
            inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_HEAL)

        end
    end
    return cry_percent
end

---作祟
local function OnHaunt(inst, haunter)
    local owner = inst.components.follower.leader
    if owner == nil or inst.dead_yamche or inst.components.health.currenthealth > 5000 then
        if haunter:HasTag("musha") and inst.lv == 1 then
            haunter.components.talker:Say(STRINGS.MUSHA_TALK_YAMCHE_REVIVE_D)
            inst.sg:GoToState("command")
        elseif haunter:HasTag("musha") and inst.lv ~= 1 then
            inst.sg:GoToState("command")
            inst.components.talker:Say(STRINGS.MUSHA_YAMCHE_GREETING_7)
            inst:DoTaskInTime(1.8, function()
                inst.components.talker:Say(STRINGS.MUSHA_TALK_WILSON_BYE_2)
            end)
            inst:DoTaskInTime(2.8, function()
                inst.resurrect_yamche = true
            end)
            return true
        end
    end
end

local function onspawnfn(inst)
    if not inst.campfire and not inst.sleep_on then
        inst.sg:GoToState("command")
    end
    -- inst.SoundEmitter:PlaySound("dontstarve/cave/mushtree_tall_spore_fart")
    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
    SpawnPrefab("musha_spore").Transform:SetPosition(inst:GetPosition():Get())
end

local function Resurrection_yamche(inst)
    TheWorld:PushEvent("ms_sendlightningstrike", inst:GetPosition())
    inst.SoundEmitter:PlaySound("dontstarve/common/resurrectionstone_break")

end

local function SetTeen(inst)
    --print("smallbird - SetTeen")
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    if inst.pick1 then
        inst.pick1 = false
        inst.drop = true
        inst.working_food = false
    end
    inst.sg:GoToState("growup") -- calls back to SpawnTeen
end

local function growup_set(inst)
    inst.components.growable:SetStage(1)
    inst.components.growable:StopGrowing()
    local dark2 = SpawnPrefab("statue_transition_2")
    local pos = Vector3(inst.Transform:GetWorldPosition())
    dark2.Transform:SetPosition(pos:Get())
    inst.components.health:SetInvincible(false)
    if inst.components.container and inst.components.container:IsOpen() then
        inst.components.container:Close()
    end
    inst.components.container:WidgetSetup("chest_yamche" .. (inst.super_baby and "_super" or inst.lv))
    inst.components.container.canbeopened = true
    if inst.super_baby then
        inst.yamchecheststate:set(9)
    else
        inst.yamchecheststate:set(inst.lv)
    end
end

local function growup(inst, lv)
    if not lv then
        return
    elseif lv > 1 then
        if not inst.super_baby then
            inst.Transform:SetScale(0.35 + lv * .05, 0.35 + lv * .05, 0.35 + lv * .05)
            inst.DynamicShadow:SetSize(0.9 + lv * .05, .2 + lv * .1)
        end
        if inst.super_baby then
            inst.components.health:SetMaxHealth(math.ceil(lv * 100 + inst.level))
            inst.components.hunger:SetMax(300)
            inst.components.combat:SetDefaultDamage(10)
        else
            inst.components.health:SetMaxHealth(math.ceil(lv * 100 + inst.level))
            inst.components.hunger:SetMax(60 + lv * 30)
            inst.components.combat:SetDefaultDamage(lv * 5)
        end
        growup_set(inst)
    end
end

local function GrowupYamche(inst)
    --print("-----成长 inst = " .. tostring(inst) .. " lv = " .. tostring(inst.lv))
    if inst.lv < 8 and not inst.super_baby then
        inst.lv = inst.lv + 1
    end
    growup(inst, inst.lv)
end

--time
local function GetTeenGrowTime()
    return 1
end

local function physics(inst)
    local leader = inst.components.follower.leader
    if leader then
        inst.Physics:ClearCollisionMask()
        inst.Physics:CollidesWith((TheWorld.has_ocean and COLLISION.GROUND) or COLLISION.WORLD)
        inst.Physics:CollidesWith(COLLISION.CHARACTERS)
    else
        inst.Physics:ClearCollisionMask()
        inst.Physics:CollidesWith((TheWorld.has_ocean and COLLISION.GROUND) or COLLISION.WORLD)
        inst.Physics:CollidesWith(COLLISION.CHARACTERS)
        inst.Physics:CollidesWith(COLLISION.OBSTACLES)
    end
end

local function onwakeup(inst)
    if inst.components.burnable:IsBurning() and inst.components.fueled then
        inst.components.fueled:MakeEmpty()
    end
end

local function create_base(inst, physicscylinder)
    inst:AddTag("yamche")
    inst:AddTag("yamcheb")
    --inst:AddTag("scarytoprey")
    inst:AddTag("NOBLOCK")
    inst:AddTag("companion")
    inst:AddTag("campfire")
    inst:AddTag("cooker")
    inst:AddTag("stronggrip")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("musha_small.tex")
    inst.MiniMapEntity:SetCanUseCache(false)
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()

    MakeCharacterPhysics(inst, 10, .5)

    inst.Physics:SetDontRemoveOnSleep(true)

    inst.Physics:ClearCollisionMask()
    inst.Physics:CollidesWith((TheWorld.has_ocean and COLLISION.GROUND) or COLLISION.WORLD)
    inst.Physics:CollidesWith(COLLISION.CHARACTERS)
    inst.Physics:CollidesWith(COLLISION.OBSTACLES)

    if physicscylinder then
        inst.Physics:SetCylinder(.5, 1)
    end
    inst.Transform:SetFourFaced()

    inst.entity:AddLight()
    inst.entity:AddDynamicShadow()
    inst.Light:SetRadius(4)
    inst.Light:SetFalloff(.8)
    inst.Light:SetIntensity(.5)
    inst.Light:SetColour(180 / 255, 180 / 255, 180 / 255)
    inst.DynamicShadow:SetSize(.8, .5)

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 22
    inst.components.talker.colour = Vector3(1, 0.85, 0.75, 1)

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("trader")
    inst.components.trader:SetAbleToAcceptTest(abletoaccepttest)
    inst.components.trader:SetAcceptTest(ShouldAcceptItem)
    inst.components.trader.onaccept = OnGetItemFromPlayer
    inst.components.trader.onrefuse = OnRefuseItem
    inst.components.trader.deleteitemonaccept = false

    inst:AddComponent("eater")
    inst.components.eater:SetDiet({ FOODGROUP.OMNI }, { FOODGROUP.OMNI })
    inst.components.eater.strongstomach = true
    inst.components.eater:SetOnEatFn(OnEat)  --设置喂食回调函数
end

local function onpreload(inst, data)
    if data then
        if data.super_baby then
            inst.super_baby = data.super_baby
        end
        if data.lv then
            --print(" 凤凰加载-----inst = " .. tostring(inst) .. " data.lv = " .. tostring(data.lv))
            inst.lv = data.lv
            growup(inst, inst.lv)
        end

        if data.level then
            inst.level = data.level
            levelexp(inst)
        end

        if data.picked then
            inst.picked = data.picked
        end

        if data.iceyamche ~= nil then
            if inst.iceyamche ~= data.iceyamche then
                inst.iceyamche = data.iceyamche
                yamche_campfire(inst)
                if inst.level8 then
                    --yamche_container(inst)
                end
            end
        end

        inst.attack_mode = data.attack_mode or inst.attack_mode
    end
end

local function OnLoad(inst)
    if (inst.lv and inst.lv == 1 or inst.super_baby) and inst.components.equippable then
        inst.components.equippable.walkspeedmult = 1.25
    end
end

local function isRemove(inst)
    inst:Remove(true)
end

local TWEEN_TARGET = { 0, 0, 0, 1 }
local TWEEN_TIME = 13 * FRAMES
fns.OnDespawnRequest = function(inst)
    --print("-----凤凰人物消失监听事件")
    if inst.components.container ~= nil then
        inst.components.container:Close()
        inst.components.container.canbeopened = false

        if GetGameModeProperty("drop_everything_on_despawn") then
            inst.components.container:DropEverything()
        else
            inst.components.container:DropEverythingWithTag("irreplaceable")
        end
    end
    inst:PushEvent("player_despawn")
    inst.components.colourtweener:StartTween(TWEEN_TARGET, TWEEN_TIME, isRemove)
end

local function on_player_despawned(inst)
    inst.isRemove = true
end

local function onsave(inst, data)
    mushaprint("-----凤凰 OnSave inst = " .. tostring(inst))
    data.super_baby = inst.super_baby
    data.lv = inst.lv
    data.level = inst.level
    data.picked = inst.picked
    data.iceyamche = inst.iceyamche
    data.attack_mode = inst.attack_mode
    --data.doctor = inst.doctor
end

---设置凤凰跟随
local function FollowPlayer(inst, player)

    if player and player:HasTag("player") and player:HasTag("musha") and player.components.leader:CountFollowers("yamcheb") == 0 then
        inst.components.follower:SetLeader(player)
        player.musha_pet.yamche = inst
        inst.persists = false
        inst.sleepn = false
        inst.fightn = false
        inst.slave = true
        player.follow = true
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 10, { "musha" })
    for _, v in pairs(ents) do
        if v.components.leader:CountFollowers("yamcheb") == 0 then
            inst.components.follower:SetLeader(v)
            v.musha_pet.yamche = inst
            inst.persists = false
            inst.sleepn = false
            inst.fightn = false
            inst.slave = true
            v.follow = true
            break
        end
    end
end

local function SaveSpawnPoint(inst, dont_overwrite, pt, clear_location)
    if not dont_overwrite or inst.components.knownlocations:GetLocation("worker_location") == nil and inst.components.knownlocations:GetLocation("spawnplatform") == nil then
        if pt or clear_location then
            inst.components.entitytracker:ForgetEntity("spawnplatform")
            inst.components.knownlocations:ForgetLocation("spawnplatform")
            inst.components.knownlocations:RememberLocation("worker_location", pt)
        else
            local x, y, z = inst.Transform:GetWorldPosition()
            local platform = TheWorld.Map:GetPlatformAtPoint(x, z)
            if platform ~= nil then
                x, y, z = platform.entity:WorldToLocalSpace(x, 0, z)
                inst.components.knownlocations:ForgetLocation("worker_location")
                inst.components.knownlocations:RememberLocation("spawnplatform", Vector3(x, 0, z))
                inst.components.entitytracker:TrackEntity("spawnplatform", platform)
            else
                inst.components.entitytracker:ForgetEntity("spawnplatform")
                inst.components.knownlocations:ForgetLocation("spawnplatform")
                inst.components.knownlocations:RememberLocation("worker_location", Vector3(x, 0, z))
            end

        end
    end
end

local function GetSpawnPoint(inst)
    local pt = inst.components.knownlocations:GetLocation("worker_location")
    if pt ~= nil then
        return pt
    end
    pt = inst.components.knownlocations:GetLocation("spawnplatform")
    if pt ~= nil then
        local platform = inst.components.entitytracker:GetEntity("spawnplatform")
        if platform ~= nil then
            local x, y, z = platform.entity:LocalToWorldSpace(pt:Get())
            return Vector3(x, 0, z)
        end
    end
end

---通用
local function create_common(inst)
    inst:SetBrain(brain)

    inst.userfunctions = {
        fetch = fetch,
        toCheck = toCheck,
        FollowPlayer = FollowPlayer,
        GetPeepChance = GetPeepChance,
        GetCryChance = GetCryChance,
        GrowupYamche = GrowupYamche,
        updatestats = updatestats
    }

    inst:AddComponent("maprevealable")
    inst.components.maprevealable:SetIconPrefab("globalmapiconunderfog")

    inst:AddComponent("characterspecific_musha")
    inst.components.characterspecific_musha:SetOwner("musha")
    inst.components.characterspecific_musha:SetStorable(false)

    inst:AddComponent("named")
    inst.components.named.possiblenames = STRINGS.PHOENIXS
    inst.components.named:PickNewName()

    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aurafn = PhoenixSanityAura

    inst:AddComponent("playerprox")
    inst.components.playerprox:SetDist(9, 9)
    inst.components.playerprox:SetOnPlayerNear(on_close)
    inst.components.playerprox:SetOnPlayerFar(on_far)

    inst:AddComponent("health")
    inst.components.health.fire_damage_scale = 0
    inst.components.health.canmurder = false
    local old_healthKill = inst.components.health.Kill
    inst.components.health.Kill = function(self)
        if self.inst and self.inst.ndie then
            old_healthKill(self)
        end
    end

    if TheWorld.shard then
        inst:AddComponent("sanity")
        inst.components.sanity.ignore = true
        inst.components.sanity:SetPlayerGhostImmunity(true)
    end

    inst:AddComponent("hunger")

    inst:AddComponent("electricattacks")

    inst:AddComponent("combat")
    shouldAggro(inst)

    inst.forcefields = true

    local old_GetAttacked = inst.components.combat.GetAttacked
    function inst.components.combat:GetAttacked(attacker, damage, weapon, stimuli)
        attacker = attacker or inst.components.combat.lastattacker
        if attacker and attacker:HasTag("player") then
            return
        end
        old_GetAttacked(self, attacker, damage, weapon, stimuli)
    end

    inst:ListenForEvent("attacked", OnAttacked)
    inst.procfn = function()
        tryproc(inst)
    end
    inst:ListenForEvent("attacked", inst.procfn)
    inst:ListenForEvent("onattackother", OnAttackOtherFreeze)
    --inst:ListenForEvent("hungerdelta", Checklevel)
    inst:ListenForEvent("healthdelta", resist)
    inst.ystarve = inst:DoPeriodicTask(1, ystarve)
    inst.on_wakeup = inst:DoPeriodicTask(2, on_wakeup)
    --inst:ListenForEvent("hungerdelta", on_wakeup)

    inst:ListenForEvent("onhitother", OnHitfire)
    inst:ListenForEvent("onhitother", OnHitfreeze)
    inst:ListenForEvent("onhitother", OnHitvampire)
    inst:ListenForEvent("onhitother", OnRanger)
    inst:ListenForEvent("onhitother", hit_Ranger)
    inst:ListenForEvent("healthdelta", continue_Ranger)
    inst:ListenForEvent("hungerdelta", Power_check)
    inst:ListenForEvent("onhitother", OnPower)
    inst:ListenForEvent("death", ondeath)
    inst:ListenForEvent("attacked", flower_shield)

    inst.Take_order = inst:DoPeriodicTask(1, Take_order)
    inst.Peaceful = inst:DoPeriodicTask(0, Peace)
    inst.on_follow = inst:DoPeriodicTask(0, on_follow)

    inst.components.combat:SetRetargetFunction(1, yamche_hunt)
    inst.components.combat:SetKeepTargetFunction(Onhunt)

    inst:AddComponent("follower")
    inst.components.follower:KeepLeaderOnAttacked()
    inst.components.follower.keepdeadleader = true
    inst.components.follower.keepleaderduringminigame = true

    inst:AddComponent("leader")

    inst.taunting = inst:DoPeriodicTask(8, taunting)
    --------------------------------------------------------------------------

    inst.on_shard_reflect = function(_, data)
        if data.attacker and not data.attacker:HasTag("musha") then
            if data.attacker and not data.attacker:HasTag("thorny") and not data.attacker:HasTag("shadowcreature") and data.attacker.components.health then
                if inst.components.health:GetPercent() <= .5 and not inst.components.health:IsDead() and math.random() < 0.35 then
                    SpawnPrefab("shock_fx").Transform:SetPosition(inst:GetPosition():Get())
                    inst.SoundEmitter:PlaySound("dontstarve/common/lightningrod")
                    inst.components.health:DoDelta(5)
                end

                if not inst.iceyamche and inst.components.health:GetPercent() < .3 then
                    if data.attacker and data.attacker.components.freezable then
                        local prefab = "icespike_fx_" .. math.random(1, 4)
                        local fx = SpawnPrefab(prefab)
                        local shards = math.random(0.7, 0.8)
                        fx.Transform:SetScale(shards, shards, shards)
                        fx.Transform:SetPosition(data.attacker:GetPosition():Get())

                        data.attacker.components.freezable:AddColdness(0.4)
                        data.attacker.components.freezable:SpawnShatterFX()
                    end
                elseif not inst.iceyamche and inst.components.health:GetPercent() >= .3 then
                    if data.attacker and data.attacker.components.burnable and not data.attacker:HasTag("thorny") and not data.attacker:HasTag("shadowcreature") and math.random() < 0.25 then
                        data.attacker.components.burnable:IsBurning()
                        data.attacker.components.health:DoDelta(-10)
                        data.attacker.components.burnable:Ignite(true)
                    end
                elseif inst.iceyamche and inst.components.health:GetPercent() < .3 then
                    if data.attacker and data.attacker.components.freezable then
                        local prefab = "icespike_fx_" .. math.random(1, 4)
                        local fx = SpawnPrefab(prefab)
                        local shards = math.random(0.7, 0.8)
                        fx.Transform:SetScale(shards, shards, shards)
                        fx.Transform:SetPosition(data.attacker:GetPosition():Get())

                        data.attacker.components.freezable:AddColdness(0.6)
                        data.attacker.components.freezable:SpawnShatterFX()
                    end
                elseif inst.iceyamche and inst.components.health:GetPercent() >= .3 then
                    if data.attacker and data.attacker.components.freezable then
                        local prefab = "icespike_fx_" .. math.random(1, 4)
                        local fx = SpawnPrefab(prefab)
                        local shards = math.random(0.7, 0.8)
                        fx.Transform:SetScale(shards, shards, shards)
                        fx.Transform:SetPosition(data.attacker:GetPosition():Get())

                        data.attacker.components.freezable:AddColdness(0.5)
                        data.attacker.components.freezable:SpawnShatterFX()
                    end
                end

                if data.attacker and data.attacker.components.burnable and data.attacker.components.burnable:IsBurning() then
                    data.attacker.components.burnable:Extinguish()
                end
            end
        end
    end

    inst:ListenForEvent("attacked", inst.on_shard_reflect, inst)
    --------------------------------------------------------------------------
    inst:AddComponent("sharekilled")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/musha_yamche.xml"
    inst.components.inventoryitem.canonlygoinpocket = true
    inst.components.inventoryitem:SetOnDroppedFn(Dropped_Yamche)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory_Yamche)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(onyamche_house)
    inst.components.equippable:SetOnUnequip(offyamche_house)

    inst:AddComponent("insulator")
    inst.components.insulator.insulation = TUNING.INSULATION_LARGE

    --------------------------------------------------------------------------

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = GetStatus
    --inst:AddComponent("thief")
    ----------resurrect
    inst:AddComponent("hauntable")
    inst.components.hauntable:SetHauntValue(TUNING.HAUNT_INSTANT_REZ)
    inst.components.hauntable:SetOnHauntFn(OnHaunt)
    inst:ListenForEvent("activateresurrection", Resurrection_yamche)
    ------------
    MakeSmallFreezableCharacter(inst, "head")

    inst:AddComponent("locomotor") -- locomotor must be constructed before the stategraph
    inst.components.locomotor.walkspeed = 10
    inst.components.locomotor.pathcaps = { allowocean = true }
    --inst.components.locomotor:SetAllowPlatformHopping(true)

    --inst:AddComponent("embarker")   --添加上船组件
    inst:AddComponent("drownable")  --添加水上组件

    inst:AddComponent("lootdropper")

    inst:AddComponent("sleeper")
    inst.components.sleeper:SetResistance(20)
    inst.components.sleeper.testperiod = GetRandomWithVariance(8, 4)
    inst.components.sleeper:SetSleepTest(ShouldSleep)
    inst.components.sleeper:SetWakeTest(ShouldWake)
    inst:ListenForEvent("onwakeup", onwakeup)

    --  inst:AddComponent("freezable")
    inst.components.freezable:SetResistance(8)

    inst:AddComponent("periodicspawner")
    inst.components.periodicspawner:SetPrefab("glowdust")
    inst.components.periodicspawner:SetOnSpawnFn(onspawnfn)
    inst.components.periodicspawner:SetRandomTimes(450, 900)

    inst.components.periodicspawner:Start()

    inst:AddComponent("burnable")
    inst.components.burnable:AddBurnFX("coldfirefire", Vector3(0, 0, 0), "head")
    inst.components.burnable:SetFXOffset(15, -160, 0)

    inst:ListenForEvent("onignite", onignite)
    inst:ListenForEvent("onextinguish", onextinguish)

    inst:AddComponent("fueled")
    inst.components.fueled.maxfuel = TUNING.FIREPIT_FUEL_MAX
    inst.components.fueled.accepting = true
    inst.components.fueled.bonusmult = 2
    inst.components.fueled:SetSections(6)
    inst.components.fueled.ontakefuelfn = function()
        local fx = SpawnPrefab(inst.iceyamche and "firepit_firebird_puff_blue_fx" or "firepit_firebird_puff_fx")
        if fx then
            fx.entity:SetParent(inst.entity)
            if fx.level and fx.level.set then
                fx.level:set(3)
            end
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
    inst.components.fueled:SetUpdateFn(
            function()
                local fueled = inst.components.fueled

                fueled.rate = TheWorld.state.israining and 1 + TUNING.FIREPIT_RAIN_RATE * TheWorld.state.precipitationrate or 1

                if inst.components.burnable ~= nil then
                    inst.components.burnable:SetFXLevel(fueled:GetCurrentSection(), fueled:GetSectionPercent())
                end
            end
    )

    inst.components.fueled:SetSectionCallback(
            function(section)
                if inst.components.burnable then
                    if section == 0 then
                        inst.components.burnable:Extinguish()
                        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
                        inst.campfire = false
                    else
                        if not inst.components.burnable:IsBurning() then
                            inst.components.burnable:Ignite()
                        end

                        inst.components.burnable:SetFXLevel(section, inst.components.fueled:GetSectionPercent())
                    end

                end
            end
    )

    inst:AddComponent("cooker")

    inst:AddComponent("knownlocations")

    inst:AddComponent("entitytracker")

    ----------------------------------------------------
    inst.Light:Enable(false)
    inst.light_on = false

    inst:ListenForEvent("healthdelta", updatestats)

    inst.level = 0
    --inst:ListenForEvent("entity_death", function(wrld, data) onkilll(inst, data) end, TheWorld)
    inst:ListenForEvent("killed", onkilll)
    inst:ListenForEvent("levelup", levelexp)
    inst:ListenForEvent("despawn", fns.OnDespawnRequest)
    inst:ListenForEvent("player_despawn", on_player_despawned)
    inst:ListenForEvent("itemget", fns.itemGet)
    inst:ListenForEvent("itemlose", fns.itemLose)

    inst:AddComponent("colourtweener")

    inst:WatchWorldState("isnight", OnIsNight)
    inst:WatchWorldState("isday", OnIsDay)

    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = OnLoad
    local old_GetSaveRecord = inst.GetSaveRecord
    inst.GetSaveRecord = function(self)
        mushaprint("=====凤凰 GetSaveRecord inst = " .. tostring(inst))
        local record, references = old_GetSaveRecord(self)
        inst.record = record
        inst:DoTaskInTime(0, function()
            inst.record = nil
        end)
        return record, references
    end
    local old_Remove = inst.Remove
    inst.Remove = function(self, is_remove)
        if is_remove or inst.isRemove or inst.components.health and inst.components.health:IsDead() or inst.components.inventoryitem then
            local leader = self.components.follower and self.components.follower.leader
            if leader then
                inst.replica.inventory:Musha_RemoveOpener(leader)
                if leader.HUD then
                    leader.HUD:Musha_CloseInv(inst)
                end
            end
            old_Remove(self)
        else
            if inst.components.inventoryitem then
                inst.components.inventoryitem:OnDropped()
            end
            --if inst.record then
            --    inst.record.prefab = ""
            --    inst.record.data = nil
            --    inst.record = nil
            --end
        end
    end
    local old_SetLeader = inst.components.follower.SetLeader
    function inst.components.follower:SetLeader(new_leader)
        mushaprint("-----yamche_SetLeader  inst = " .. tostring(self.inst) .. "  new_leader = " .. tostring(new_leader))
        local prev_leader = self.leader
        local changed_leader = prev_leader ~= new_leader
        old_SetLeader(self, new_leader)
        if new_leader and new_leader.musha_pet and new_leader.musha_pet.yamche == nil then
            new_leader.musha_pet.yamche = self.inst
        end

        if changed_leader then
            if new_leader then
                inst:SaveSpawnPoint(nil, nil, true)
                inst.replica.inventory:Musha_AddOpener(new_leader)
                if new_leader.HUD then
                    new_leader.HUD:Musha_OpenIvn(inst)
                end
            else
                inst.replica.inventory:Musha_RemoveOpener(prev_leader)
                if prev_leader and prev_leader.HUD then
                    prev_leader.HUD:Musha_CloseInv()
                end
                inst:SaveSpawnPoint()
            end
        end
        Yamche_Hat(self.inst)
        physics(self.inst)
    end
    --print("-----创建凤凰实例 inst = " .. tostring(inst))
    Yamche_wing(inst)

    inst.yamche_lightning = true
    inst.attack_mode = MUSHA_YAMCHE_ATTACKMODE.active
    return inst
end

local function getOverflowContainer(self)
    if self.ignoreoverflow then
        return
    end
    return (self.inst.components.container ~= nil and self.inst.components.container.canbeopened)
            and self.inst.components.container
            or nil
end

-----------super baby yamche
local function create_musha_yamche()

    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("smallbird")
    inst.AnimState:SetBuild("musha_small")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:Hide("beakfull")

    -------------------------------------
    --inst:AddTag("fridge")
    create_base(inst)




    --inst.entity:AddLight()
    --inst.Light:SetRadius(3)
    --inst.Light:SetFalloff(.7)
    --inst.Light:SetIntensity(.5)
    --inst.Light:SetColour(225/255,200/255,75/255)
    --inst.Light:Enable(true)
    inst.equiped = {}
    inst._equips = {}
    inst.yamchecheststate = net_smallbyte(inst.GUID, "yamchecheststate", "yamche_container_change")
    for _, v in pairs(EQUIPSLOTS) do
        inst._equips[v] = net_string(inst.GUID, "inventory._equips[" .. v .. "]", "equips[" .. v .. "]dirty")
    end
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        inst:ListenForEvent("yamche_container_change", setyamchecontainer)
        registerNetListeners(inst)
        return inst
    end
    inst:AddComponent("inventory")
    removesetter(inst.components.inventory, "maxslots")
    inst.components.inventory.maxslots = 0
    inst.components.inventory.GetOverflowContainer = getOverflowContainer

    inst:ListenForEvent("equip", fns.equip)
    inst:ListenForEvent("unequip", fns.unequip)
    inst:ListenForEvent("armorbroke", fns.ArmorBroke)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("chest_yamche1")
    inst.components.container.canbeopened = false
    inst.components.container.onopenfn = OnOpen
    inst.components.container.onclosefn = OnClose
    inst.components.container.skipclosesnd = true
    inst.components.container.skipopensnd = true

    -------------------------------------

    inst.lv = 1

    inst.baby = false

    inst.iceyamche = true

    inst.darkyamche = false

    create_common(inst)
    inst:SetStateGraph("SGmusha_yamche")

    inst.Transform:SetScale(.4, 0.4, 0.4)

    -- inst.Physics:SetCylinder(.5, 1)

    inst.DynamicShadow:SetSize(.8, .3)

    inst.components.health:SetMaxHealth(100)

    inst.components.hunger:SetMax(30)

    inst.components.combat.hiteffectsymbol = "head"
    inst.components.combat:SetRange(2, 3)
    inst.components.combat:SetDefaultDamage(TUNING.SMALLBIRD_DAMAGE)

    inst:ListenForEvent("newcombattarget", OnNewTarget)
    local growth_stages = {
        { name = "small", time = GetTeenGrowTime, fn = function()
        end },
        { name = "tall", fn = SetTeen }
    }

    inst:AddComponent("growable")
    inst.components.growable.stages = growth_stages
    inst.components.growable:SetStage(1)
    inst.components.growable:StopGrowing()

    inst.SaveSpawnPoint = SaveSpawnPoint
    inst.GetSpawnPoint = GetSpawnPoint

    return inst
end

return Prefab("musha_yamche", create_musha_yamche, assets)