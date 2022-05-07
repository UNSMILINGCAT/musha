local fns = {} -- a table to store local functions in so that we don't hit the 60 upvalues limit
local brain = require "brains/mushasmallbrain"
require "stategraphs/SGmusha_small"
require "stategraphs/SGmusha_tall6"
require "stategraphs/SGmusha_yamche"
require "musha_debug"

local SLEEP_NEAR_LEADER_DISTANCE = 2
local CRY_NEAR_LEADER_DISTANCE = 20
local MONSTER_DISTANCE = 10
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

    for k, v in pairs(ents) do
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
    --print(string.format("-----musha_small %d-----RemovePhysicsColliders Physics =" .. tostring(inst.isRemovePhy), debug.getinfo(1).currentline))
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
        local cur = math.pow(2, inst.lv - 1) * 10
        local pre = inst.lv - 2 < 0 and 0 or cur * .5
        --print("-----cur = " .. tostring(cur) .. " pre = " .. tostring(pre))
        if inst.level > pre and inst.level < cur then
            inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. inst.lv .. "\n" .. STRINGS.MUSHA_LEVEL_EXP .. ": " .. (inst.level) .. "/" .. cur)
        elseif inst.level >= cur then
            stop_working(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GROWUP)
        end
    end
end

local function growup_check(inst)
    inst:ListenForEvent("levelup", levelexp)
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

local smallllchance = 0.45
local normalchance = 0.9
local largechance = 1

local function onkilll(inst, data)
    mushaprint("-----onkilll = " .. tostring(inst) .. " victim = " .. tostring(data.victim))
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

    if inst.components.health and not inst.open and not inst.campfire then
        if not inst.sleep_on and inst.components.health:GetPercent() > .3 then
            inst.components.health:StartRegen(1, 30)
        elseif not inst.sleep_on and inst.components.health:GetPercent() <= .3 then
            inst.components.health:StartRegen(2, 1)
        elseif inst.sleep_on then
            inst.components.health:StartRegen(5, 1)
        end
    elseif inst.components.health and not inst.open and inst.campfire then
        inst.components.health:StartRegen(5, 1)
    end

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
    --print(string.format("-----musha_small %d OnIsNight isnight = " .. tostring(isnight), debug.getinfo(1).currentline))
    yamchehatchange(inst)
end

local function OnIsDay(inst, isday)
    --print(string.format("-----musha_small %d OnIsDay isday = " .. tostring(isday), debug.getinfo(1).currentline))
    yamchehatchange(inst)
end

local function get_other_player_yamche(inst, other)
    if other.components.inventory ~= nil then
        return other.components.inventory:FindItem(function(item)
            return (item ~= inst) and (item.prefab == "musha_yamche")
        end)
    else
        return nil
    end
end

---------hat

local function Dropped_Yamche(inst)
    mushaprint("-----Dropped_Yamche = " .. tostring(inst))
    inst.house = false

    if inst.components.inventoryitem ~= nil and inst.components.follower.leader then
        inst:RemoveComponent("inventoryitem")
    end
    if not inst:HasTag("irreplaceable") then
        inst:AddTag("irreplaceable")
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

    inst.userfunctions.FollowPlayer(inst)

    if inst.components.burnable and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end
    Yamche_wing(inst)
end

local function OnPutInInventory_Yamche(inst)
    mushaprint("-----OnPutInInventory_Yamche = " .. tostring(inst))
    local grantowner = inst.components.inventoryitem:GetGrandOwner()
    --print("-----grantowner = " .. tostring(grantowner))
    if grantowner and not grantowner:HasTag("musha") and grantowner.components.inventory then
        grantowner:DoTaskInTime(0.5, function()
            grantowner.components.inventory:DropItem(inst)
        end
        )
    elseif grantowner and grantowner:HasTag("player") and not get_other_player_yamche(inst, grantowner) then
        print("----- (" .. tostring(grantowner.userid) .. ") " .. tostring(grantowner:GetDisplayName()) .. " 拾取凤凰")
        if inst:HasTag("irreplaceable") then
            inst:RemoveTag("irreplaceable")
        end
    elseif not inst:HasTag("irreplaceable") then
        inst:AddTag("irreplaceable")
    end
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
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.cangoincontainer = true
        local inv_name = inst.prefab
        inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. inv_name .. ".xml"
        inst.components.inventoryitem:SetOnDroppedFn(Dropped_Yamche)
        inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory_Yamche)
        if not inst.components.equippable then
            inst:AddComponent("equippable")
            inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
            inst.components.equippable:SetOnEquip(onyamche_house)
            inst.components.equippable:SetOnUnequip(offyamche_house)
            if inst.lv and inst.lv == 1 or inst.super_baby then
                inst.components.equippable.walkspeedmult = 1.25
                inst.components.equippable.runspeedmult = 1.25
                inst.components.inventoryitem:ChangeImageName("musha_small")
                inst.components.inventoryitem.atlasname = "images/inventoryimages/musha_small.xml"
                if not inst.components.insulator then
                    inst:AddComponent("insulator")
                    inst.components.insulator.insulation = TUNING.INSULATION_LARGE
                end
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

---开启闪电攻击
local function hunting(inst)
    if inst.active_hunt then
        local random = 0.1
        if math.random() < random then
            inst.yamche_lightning = true
            if inst.hunt then
                inst.hunt:Cancel()
                inst.hunt = nil
            end
        end
    end
end
local must_target = { cropgnat = true, cropgnat_infester = true, cookiecutter = true }
local must_one_oftags = { "hostile", "locomotor", "monster" }
local YH_CANT_TAGS = { "INLIMBO", "musha", "player", "wall", "houndmound", "structure", "companion", "yamche", "yamcheb", "arongb", "rocky", "webber", "statue", "abigail", "smashable", "shadowminion", "catcoon", "raindonate", "lureplant", "warg" }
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
    local target = guy and guy.components.combat and guy.components.combat.target
    local targetfn = guy and guy.components.combat and guy.components.combat.targetfn
    if (not guy:HasTag("hostile") or not targetfn and not guy.components.inventory) and guy.prefab ~= "butterfly" and (target == nil or target ~= inst and not target:HasTag("player")) then
        return false
    end
    return canTarget
end

local function yamche_hunt(inst)

    if inst.active_hunt then
        --or inst.anti_monkey then
        local target = FindEntity(inst, 20, yh_can_target, nil, YH_CANT_TAGS, must_one_oftags)
        if target and inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
        end
        return target
    end
end

local function Onhunt(inst, target)
    if target:HasTag("yamche") or target:HasTag("player") or inst.peace then
        return false
    end
    return inst.components.combat:CanTarget(target)
end

---闪电攻击
local function OnPower(inst, data)
    mushaprint("=====OnPower inst = " .. tostring(inst) .. " target = " .. tostring(data.target) .. " damage = " .. tostring(data.damage) .. " damageresolved = " .. tostring(data.damageresolved))
    local other = data.target
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") then
        if inst.ranger2 then
            local shocking = SpawnPrefab("musha_spin_fx")
            shocking.Transform:SetScale(0.6, 0.6, 0.6)
            shocking.Transform:SetPosition(inst:GetPosition():Get())
            if shocking then
                local follower = shocking.entity:AddFollower()
                follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
            end
        end
        if other and inst.lv and inst.ranger2 then
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-data.damage)
            inst.components.health:DoDelta(inst.lv * -2)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_COST .. inst.lv * -2)
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
            if inst.lv and inst.lv < 8 then
                inst.ranger2 = false
                inst.yamche_lightning = false
                inst.components.combat:SetRange(2, 3)
                inst:DoTaskInTime((8 - inst.lv) * 2, function()
                    inst.yamche_lightning = true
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

    if inst.components.burnable and inst.components.burnable:IsBurning() and inst.components.fueled then
        inst.components.fueled:MakeEmpty()
        inst.components.burnable:Extinguish()
    end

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

        inst:DoTaskInTime(20, function(inst)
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
            inst.components.combat:SetRange(2, 3)
        elseif other and inst.super_baby and inst.ranger then
            SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
            other.components.health:DoDelta(-15)
            SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())

            inst.ranger = false
            inst.components.combat:SetRange(2, 3)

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

    if inst.ranger2 then
        inst.components.combat.damagemultiplier = 2
        inst.components.combat.damagemultiplieronattackother = 2
    else
        inst.components.combat.damagemultiplier = 1
        inst.components.combat.damagemultiplieronattackother = 1
    end
end

---吸血
local function OnHitvampire(inst, data)
    local other = data.target
    if not other:HasTag("smashable") and not other:HasTag("shadowminion") then
        --[[inst.darkyamche]]
        if other and inst.vampire and inst.vampire_on then
            SpawnPrefab("statue_transition").Transform:SetPosition(other:GetPosition():Get())
            inst.components.health:DoDelta(20)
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
            inst.components.health:SetAbsorptionAmount(0.7)
            if inst.peace then
                inst.components.health:SetAbsorptionAmount(0.95)
            elseif not inst.peace and not inst.fightn and not inst.active_hunt then
                inst.components.health:SetAbsorptionAmount(0.8)
            elseif not inst.peace and not inst.fightn and inst.active_hunt then
                inst.components.health:SetAbsorptionAmount(0.7)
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

        inst.components.locomotor.walkspeed = 8
    else
        if inst.super_baby then
            inst.components.locomotor.walkspeed = 8
        else
            inst.components.locomotor.walkspeed = 6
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
        inst.components.locomotor.walkspeed = 6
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

            if inst.campfire then
                inst.components.locomotor.walkspeed = 0
            end
            if not inst.components.cooker then
                inst:AddComponent("cooker")
            end
        end
    end
end

---凤凰营火苏醒
local function onextinguish(inst)
    if inst.campfire and inst.components.sleeper:IsAsleep() then
        inst.components.sleeper:WakeUp()
    end
    inst.components.locomotor.walkspeed = 8
    if inst.components.fueled then
        inst.components.fueled:InitializeFuelLevel(0)
    end
    if inst.components.cooker then
        inst:RemoveComponent("cooker")
    end

end

---火凤凰烤食物
local function cooked(inst)

    local container = inst.components.container

    if not inst.iceyamche then
        for i = 1, container:GetNumSlots() do
            local item = container:GetItemInSlot(i)
            if item then
                local replacement = nil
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
                    container:RemoveItemBySlot(i)
                    item:Remove()
                    container:GiveItem(newprefab, i)
                end
            end
        end
        return false
    end
end
-----------------------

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
    if inst.components.burnable and inst.components.fueled then
        inst.components.fueled:MakeEmpty()
        inst:RemoveComponent("burnable")
    end
    inst:AddComponent("burnable")
    if not inst.iceyamche then
        inst.components.burnable:AddBurnFX("campfirefire", Vector3(0, .9, 0))

        inst:ListenForEvent("onextinguish", onextinguish)
        inst:ListenForEvent("onignite", onignite)

    else
        inst.components.burnable:AddBurnFX("coldfirefire", Vector3(0, 0.5, 0))
        -------------------------
        inst:ListenForEvent("onextinguish", onextinguish)
        inst:ListenForEvent("onignite", onignite)

    end
    if not inst.components.fueled then
        inst:AddComponent("fueled")
        inst.components.fueled.maxfuel = TUNING.FIREPIT_FUEL_MAX
        inst.components.fueled.accepting = true
        inst.components.fueled.bonusmult = 2
        inst.components.fueled:SetSections(6)
        inst.components.fueled.ontakefuelfn = function()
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
    end
end

local function buttonInfoFn(inst, doer)
    if inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
        SendModRPCToServer(MOD_RPC.musha_yamche_pack.pack, inst)
    end
end

local function buttonInfosFn1(inst, doer)
    if inst.replica.container ~= nil and inst.replica.inventory ~= nil and not inst.replica.container:IsBusy() then
        SendModRPCToServer(MOD_RPC.musha_yamche_fetch.fetch, inst)
    end
end

local function buttonInfosFn2(inst, doer)
    if inst.replica.container ~= nil and inst.replica.inventory ~= nil and not inst.replica.container:IsBusy() then
        SendModRPCToServer(MOD_RPC.musha_yamche.toCheck, inst)
    end
end

local function buttonInfoValidFn(inst)
    return inst.replica.container ~= nil and not inst.replica.container:IsEmpty()
end

local function buttonInfosValidFn1(inst)
    return inst.replica.inventory and inst.replica.container
end

local function setyamchecontainer(inst)
    local numsolt = inst.yamchecheststate:value()
    if numsolt and numsolt > 1 and numsolt <= 8 then
        inst.replica.container:WidgetSetup("chest_yamche" .. numsolt)
    else
        inst.replica.container:WidgetSetup("chest_yamche" .. "_super")
    end
    local widget = inst.replica.container:GetWidget()
    local slotpos = widget.slotpos[#widget.slotpos].y
    local x = #widget.slotpos <= 8 and -30 or 0
    if numsolt and numsolt > 1 and numsolt < 8 then
        widget.buttoninfo = {
            text = "取出",
            position = Vector3(x, slotpos - 60, 0),
            fn = buttonInfosFn1,
            validfn = buttonInfosValidFn1
        }
    else
        widget.buttoninfo = {
            text = STRINGS.ACTIONS.WRAPBUNDLE,
            position = Vector3(50, slotpos - 60, 0),
            fn = buttonInfoFn,
            --validfn = buttonInfoValidFn
        }
        widget.buttoninfos = {
            {
                text = "取出",
                position = Vector3(-50, slotpos - 60, 0),
                fn = buttonInfosFn1,
                validfn = buttonInfosValidFn1

            }
        }
    end
    --widget.buttoninfo = {
    --    text = STRINGS.ACTIONS.WRAPBUNDLE,
    --    position = Vector3(0, -200, 0),
    --    fn = buttonInfoFn,
    --    validfn = buttonInfoValidFn
    --}
    --widget.buttoninfos = {
    --    {
    --        text = "取出",
    --        position = Vector3(-100, -200, 0),
    --        fn = buttonInfosFn1,
    --        validfn = buttonInfosValidFn1
    --    },
    --    {
    --        text = "查看",
    --        position = Vector3(100, -200, 0),
    --        fn = buttonInfosFn2,
    --    }
    --}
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
            inst.AnimState:SetBuild("musha_small")
            inst.doctor = true
        elseif math.random() < 0.5 then
            inst.AnimState:SetBuild("musha_teen")
            inst.doctor = false
        elseif math.random() < 0.5 then
            inst.AnimState:SetBuild("musha_tall2")
            inst.doctor = false
        elseif math.random() < 0.5 then
            inst.AnimState:SetBuild("musha_tall3")
            inst.doctor = false
        elseif math.random() < 0.25 then
            inst.AnimState:SetBuild("musha_tall4")
            inst.doctor = false
        elseif math.random() < 0.25 then
            inst.AnimState:SetBuild("musha_tall5")
            inst.doctor = false
        else
            inst.AnimState:SetBuild("musha_tall")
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
        inst.AnimState:SetBuild("musha_ice")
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

        if inst.iceyamche then

            local inv = inst.components.container
            for i = 1, inv:GetNumSlots() do
                local item = inv:GetItemInSlot(i)
                if item and not item:HasTag("nosteal") then
                    item:AddTag("nosteal")
                end
                if item and item.components.perishable then
                    item.components.perishable:StopPerishing()
                end
            end
        end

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

local function ShouldWakeUp(inst)
    --return DefaultWakeTest(inst)
end

local function ShouldSleep(inst)
    return (inst.fightn or inst.sleep_on) and not inst.components.hunger:IsStarving(inst) and StandardSleepChecks(inst)
end

local function abletoaccepttest(inst, item, giver)
    --判断凤凰是否可喂食
    if item.components.edible then
        return inst.components.eater:CanEat(item) and inst.components.hunger:GetPercent() <= 0.9
    end

    if item.components.equippable ~= nil and item.components.equippable.equipslot == EQUIPSLOTS.HANDS then
        return true
    end
end

local function ShouldAcceptItem(inst, item)
    --判断凤凰是否可喂食
    if item.components.edible then
        return inst.components.eater:CanEat(item) and inst.components.hunger:GetPercent() <= 0.9
    end

    if item.components.equippable ~= nil and item.components.equippable.equipslot == EQUIPSLOTS.HANDS then
        return true
    end

    if inst.components.sleeper:IsAsleep() then
        inst.components.sleeper:WakeUp()
        inst.sleep_on = false
        inst.fightn = false
        if inst.components.burnable:IsBurning() then
            inst.components.burnable:Extinguish()
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.campfire = false
        end
    end
end

local function yamche_newName(inst, newName)
    if not inst.components.named then
        return
    end
    local oldName = inst.components.named.name
    if not oldName or type(oldName) ~= "string" then
        return
    end
    oldName = string.gsub(oldName, "%(.+%)", "") .. "(" .. newName .. ")"
    inst.components.named:SetName(oldName)
end

local function OnGetItemFromPlayer(inst, giver, item)

    if inst.components.sleeper:IsAsleep() then
        if inst.components.burnable:IsBurning() then
            inst.components.burnable:Extinguish()
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.campfire = false
        end
    end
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
    if item.components.equippable ~= nil and item.components.equippable.equipslot == EQUIPSLOTS.HANDS then
        local current = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if current ~= nil then
            inst.components.inventory:DropItem(current, nil, nil, nil, true)
        end
        inst.components.inventory:Equip(item)
        --inst.AnimState:Show("hat")
    end
end

local function equip(inst, data)
    local item = data.item
    if not item then
        return
    end
    local name = item:GetDisplayName() or ""
    mushaprint("===== itemname = " .. tostring(name))
    if name and type(name) == "string" and name ~= "" then
        yamche_newName(inst, name)
    end
end

local poopchance = 0.45
local rebackchance = 0.25
local tynychance = 0.2
local tynyychance = 0.1
local eggchance = 1.0

local function OnEat(inst, food)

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
            inst.components.hunger:DoDelta(18)
        end

        if food.components.edible then
            inst.components.health:DoDelta(40)
        end

        inst.components.health:DoDelta(inst.components.health.maxhealth * .05, nil, food.prefab)
        inst.components.combat:SetTarget(nil)

        --if not inst.house then
        if food.prefab == "mandrakesoup" then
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
                    local poo = SpawnPrefab("seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("carrot_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("pumpkin_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("dragonfruit_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("watermelon_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("pomegranate_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("corn_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("eggplant_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
                elseif math.random() < poopchance then
                    local poo = SpawnPrefab("eggplant_seeds")
                    poo.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    poo.Transform:SetScale(0.5, 0.5, 0.5)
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
        --食用水晶糖果
        if food and food.components.edible and food.prefab == "cristal" then
            local dark2 = SpawnPrefab("statue_transition_2")
            dark2.Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("green_leaves").Transform:SetPosition(inst:GetPosition():Get())
            if food and food.components.edible and food.prefab == "cristal" and (inst.level1 or inst.super_baby) then
                local poo = SpawnPrefab("musha_egg")
                poo.Transform:SetPosition(inst.Transform:GetWorldPosition()) --poo.Transform:SetScale(0.5, 0.5, 0.5)
                ndie(inst)
                inst:Remove(true)
            elseif food and food.components.edible and food.prefab == "cristal" and inst.lv and inst.lv > 1 then
                if inst.components.container ~= nil then
                    inst.components.container:DropEverything()
                end
                local poo = SpawnPrefab("musha_egg" .. inst.lv - 1)
                poo.Transform:SetPosition(inst.Transform:GetWorldPosition()) --poo.Transform:SetScale(0.5, 0.5, 0.5)
                ndie(inst)
                inst:Remove(true)
            end
        end
    end
end

local function OnRefuseItem(inst)
    inst.sg:GoToState("refuse")
    if inst.components.sleeper:IsAsleep() then
        if inst.components.burnable:IsBurning() then
            inst.components.burnable:Extinguish()
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            inst.campfire = false
        end
    end
end

local function OnNewTarget(inst, data)
    --print("teenbird - OnNewTarget", data.target, inst.components.follower.leader)
    if data.target and data.target:HasTag("player") then
        return
    end
end

local function resist(inst)
    if inst.components.health:GetPercent() < 0.3 and not inst.vampire then
        inst.vampire = SpawnPrefab("debuff_bloodlp")
        inst.vampire.Transform:SetScale(0.3, 0.3, 0.3)
        local follower = inst.vampire.entity:AddFollower()
        follower:FollowSymbol(inst.GUID, "head", 0, -130, 2)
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

    if inst.components.health and not inst.open then
        if not inst.sleep_on and inst.components.health:GetPercent() >= .3 then
            inst.components.health:StartRegen(1, 10)
        elseif not inst.sleep_on and inst.components.health:GetPercent() < .3 then
            inst.components.health:StartRegen(1, 1)
        elseif inst.sleep_on then
            inst.components.health:StartRegen(10, 1)
        end
    end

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
        inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. " " .. inst.lv .. "\n" .. STRINGS.MUSHA_LEVEL_EXP .. ": " .. (inst.level) .. "/" .. math.pow(2, inst.lv - 1) * 10 .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV .. ": " .. inst.components.container.numslots)
        inst.yamcheinfo = false
    elseif inst.yamcheinfo and inst.lv and inst.lv == 8 then
        inst.components.talker:Say(STRINGS.MUSHA_LEVEL_LEVEL .. " 8\n" .. STRINGS.MUSHA_HEALTH_MAX .. "\n" .. (inst.level + 800) .. "\n" .. STRINGS.MUSHA_TALK_ORDER_YAMCHE_INV .. ": 20")
        inst.yamcheinfo = false
    end

    --anti monkey  -- Don't Touch Me
    if not inst.sleep_on and not inst.anti_monkey then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 2, { "monkey" })
        for k, v in pairs(ents) do
            if not v:HasTag("nightmare") then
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
    for k, v in pairs(ents) do
        if (v.sleep_on or v.tiny_sleep) and inst.components.follower and v.components.leader:IsFollower(inst) then
            inst.sleep_on = true
        elseif not (v.sleep_on and v.tiny_sleep) and inst.components.follower and v.components.leader:IsFollower(inst) then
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

local function updatestats(inst, data)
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

local function taunting(inst)
    local leader = inst.components.follower.leader
    if leader and not inst.peace and not inst.active_hunt and not inst.defense and inst.components.health:GetPercent() >= .25 then
        if leader.components.health:GetPercent() >= .5 and leader.components.health:GetPercent() < .95 then

            local x, y, z = inst.Transform:GetWorldPosition()
            local enemy = TheSim:FindEntities(x, y, z, 8)
            for k, v in pairs(enemy) do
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
            for k, v in pairs(enemy) do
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
        if inst.yamche and inst.active_hunt and not inst.peace and not inst.defense and not inst.sleepn then
            SpawnPrefab("dr_hot_loop").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.yamche and not inst.active_hunt and inst.peace and inst.defense and not inst.sleepn then
            SpawnPrefab("dr_warm_loop_2").Transform:SetPosition(inst:GetPosition():Get())
        elseif inst.yamche and not inst.active_hunt and not inst.peace and not inst.defense and not inst.sleepn then
            SpawnPrefab("dr_warmer_loop").Transform:SetPosition(inst:GetPosition():Get())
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

    if owner ~= nil and inst.follow and not inst.active_hunt then
        inst.components.combat:GiveUp()
    end

    if inst.resurrect_yamche and not inst.dead_yamche then
        inst.peace = false
        inst.dead_yamche = true
        inst.resurrect_yamche = false
        inst.components.health:SetAbsorptionAmount(0)
        inst.components.health:DoDelta(-5000)
    end
    --armor
    if owner ~= nil and not inst.resurrect_yamche then

        if owner.berserk and not inst.crazy_dist then
            inst.crazy_dist = true
        elseif not owner.berserk and inst.crazy_dist then
            inst.crazy_dist = false
        end

        if owner.berserk and not inst.peace then
            inst.peace = true
            inst.active_hunt = false
            inst.defense = true
        end

        if owner.berserk then
            inst.components.health:SetAbsorptionAmount(1)
        elseif owner ~= nil and not owner.berserk then

            if inst.shield_on or inst.forcefields then
                inst.components.health:SetAbsorptionAmount(1)
            end
            if inst.peace then
                inst.components.health:SetAbsorptionAmount(0.9)
            elseif not inst.peace and not inst.fightn and not inst.active_hunt then
                inst.components.health:SetAbsorptionAmount(0.8)
            elseif not inst.peace and not inst.fightn and inst.active_hunt then
                inst.components.health:SetAbsorptionAmount(0.7)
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

local function pack(inst)
    local inv = inst.components.container
    local foods = {}
    local noFoods = {}
    if inv ~= nil then
        for i = 1, inv:GetNumSlots() do
            local item = inv:GetItemInSlot(i)
            if item and item:IsValid() and not (item:HasTag("irreplaceable") or item:HasTag("_container")) then
                if inst.components.eater:CanEat(item) then
                    table.insert(foods, item)
                else
                    table.insert(noFoods, item)
                end
            end
        end
        if #foods > 0 and (#foods ~= 1 or #foods == 1 and not foods[1]:HasTag("bundle")) then
            local gift = SpawnPrefab("gift")
            gift.components.unwrappable:WrapItems(foods)
            for i, v in ipairs(foods) do
                v:Remove()
            end
            if inv then
                inv:GiveItem(gift)
            end
        end
        if #noFoods > 0 and (#noFoods ~= 1 or #noFoods == 1 and not noFoods[1]:HasTag("bundle")) then
            local gift = SpawnPrefab("gift")
            gift.components.unwrappable:WrapItems(noFoods)
            for i, v in ipairs(noFoods) do
                v:Remove()
            end
            if inv then
                inv:GiveItem(gift)
            end
        end
    end
    return #foods > 1 and #foods or #noFoods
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
                inv.ignoresound = true
                inv:GiveItem(item, i)
                inv.ignoresound = false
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
                    inst.pick1 = false
                    inst.droping = false
                    inst.working_food = false
                    inst.drop = true
                end
            end
        else
            if inst.item_max_full then
                inst.item_max_full = false
                --inst.item_ready_drop = false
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
            inst.components.locomotor.walkspeed = 0
            if inst.components.container and inst.lv ~= 1 then
                inst.components.container:DropEverything()
            end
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
    inst.components.container:WidgetSetup("chest_yamche" .. inst.lv)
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
        inst.components.health:SetMaxHealth(math.ceil(lv * 100 + inst.level))
        inst.components.hunger:SetMax(40 + lv * 10)
        inst.components.combat:SetDefaultDamage(lv * 5)
        growup_set(inst)
    end
end

local function GrowupYamche(inst)
    --print("-----成长 inst = " .. tostring(inst) .. " lv = " .. tostring(inst.lv))
    if inst.lv < 8 and not inst.super_baby then
        inst.lv = inst.lv + 1
        inst.level = 0
    end
    growup(inst, inst.lv)
end

--time
local function GetTeenGrowTime(inst)
    return 1
end

local function create_base(inst, physicscylinder)
    inst:AddTag("yamche")
    inst:AddTag("yamcheb")
    inst:AddTag("scarytoprey")
    inst:AddTag("NOBLOCK")
    inst:AddTag("companion")
    inst:AddTag("campfire")
    inst:AddTag("irreplaceable")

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
    inst.Physics:CollidesWith(COLLISION.GIANTS)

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

local function create_chester(inst)
    inst:AddComponent("container")
    inst.components.container:WidgetSetup("chester")
    inst.components.container.onopenfn = OnOpen
    inst.components.container.onclosefn = OnClose
    return inst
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
        if inst.skinname then
            inst.AnimState:SetBuild(inst.skinname)
        end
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
    --data.doctor = inst.doctor
end

local function GetTheWorldPlayerById(id)
    for _, v in pairs(AllPlayers) do
        if v.userid == id then
            return v
        end
    end
    return nil
end

---设置凤凰跟随
local function FollowPlayer(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 10, { "musha" })
    for k, v in pairs(ents) do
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

---通用
local function create_common(inst)
    inst:SetBrain(brain)

    inst.userfunctions = {
        pack = pack,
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

    inst:AddComponent("sanity")
    inst.components.sanity.ignore = true

    inst:AddComponent("hunger")

    --inst.components.hunger:SetRate(15/TUNING.TEENBIRD_STARVE_TIME)

    inst:AddComponent("combat")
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
    inst:AddTag("maprevealer")
    inst:AddComponent("maprevealer")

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
    --inst.growup_check = inst:DoPeriodicTask(5, growup_check)

    inst.Take_order = inst:DoPeriodicTask(1, Take_order)
    inst.Peaceful = inst:DoPeriodicTask(0, Peace)
    inst.on_follow = inst:DoPeriodicTask(0, on_follow)
    inst.hunt = inst:DoPeriodicTask(8, hunting)
    inst.icebox = inst:DoPeriodicTask(5, function()
        if inst.iceyamche and inst.components.container ~= nil then
            local inv = inst.components.container
            for i = 1, inv:GetNumSlots() do
                local item = inv:GetItemInSlot(i)
                if item and not item:HasTag("nosteal") then
                    item:AddTag("nosteal")
                end
                if item and item.components.perishable then
                    local percent = item.components.perishable:GetPercent()
                    item.components.perishable:SetPercent(percent + 0.5)
                    item.components.perishable:StopPerishing()
                end
            end
        end
    end)

    inst.components.combat:SetRetargetFunction(1, yamche_hunt)
    inst.components.combat:SetKeepTargetFunction(Onhunt)

    inst:AddComponent("follower")
    inst.components.follower:KeepLeaderOnAttacked()
    inst.components.follower.keepdeadleader = true
    inst.components.follower.keepleaderduringminigame = true

    inst:AddComponent("leader")
    inst.taunting = inst:DoPeriodicTask(8, taunting)
    --------------------------------------------------------------------------

    inst.on_shard_reflect = function(attacked, data)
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
    inst:AddComponent("equippable")

    if inst.components.inventoryitem ~= nil and inst.components.equippable then
        inst.components.inventoryitem.cangoincontainer = true
        inst.components.inventoryitem:SetOnDroppedFn(Dropped_Yamche)
        inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory_Yamche)
        inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
        inst.components.equippable:SetOnEquip(onyamche_house)
        inst.components.equippable:SetOnUnequip(offyamche_house)

        if inst.lv == 1 or inst.super_baby then
            inst.components.equippable.walkspeedmult = 1.25
            inst.components.equippable.runspeedmult = 1.25
            inst.components.inventoryitem:ChangeImageName("musha_yamche")
            inst.components.inventoryitem.atlasname = "images/inventoryimages/musha_yamche.xml"
            if not inst.components.insulator then
                inst:AddComponent("insulator")
                inst.components.insulator.insulation = TUNING.INSULATION_LARGE
            end
        else
            inst.components.inventoryitem:ChangeImageName("musha_yamche")
            inst.components.inventoryitem.atlasname = "images/inventoryimages/musha_yamche.xml"
        end

        inst:DoPeriodicTask(0, Yamche_Hat)

    end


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
    inst.components.locomotor.walkspeed = 8
    inst.components.locomotor.pathcaps = { allowocean = true }
    --inst.components.locomotor:SetAllowPlatformHopping(true)

    --inst:AddComponent("embarker")   --添加上船组件
    inst:AddComponent("drownable")  --添加水上组件

    inst:AddComponent("lootdropper")

    inst:AddComponent("sleeper")
    inst.components.sleeper:SetResistance(20)
    inst.components.sleeper.testperiod = GetRandomWithVariance(8, 4)
    inst.components.sleeper:SetSleepTest(ShouldSleep)
    inst.components.sleeper:SetWakeTest(ShouldWakeUp)

    --  inst:AddComponent("freezable")
    inst.components.freezable:SetResistance(8)

    inst:AddComponent("periodicspawner")
    inst.components.periodicspawner:SetPrefab("glowdust")
    inst.components.periodicspawner:SetOnSpawnFn(onspawnfn)
    inst.components.periodicspawner:SetRandomTimes(450, 900)

    inst.components.periodicspawner:Start()

    yamche_campfire(inst)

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

    inst:AddComponent("colourtweener")

    inst:WatchWorldState("isnight", OnIsNight)
    inst:WatchWorldState("isday", OnIsDay)

    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    local old_GetSaveRecord = inst.GetSaveRecord
    inst.GetSaveRecord = function(inst)
        mushaprint("=====凤凰 GetSaveRecord inst = " .. tostring(inst))
        local record, references = old_GetSaveRecord(inst)
        inst.record = record
        inst:DoTaskInTime(0, function()
            inst.record = nil
        end)
        return record, references
    end
    local old_Remove = inst.Remove
    inst.Remove = function(inst, isRemove)
        mushaprint("=====凤凰移除 inst = " .. tostring(inst) .. " isRemove = " .. tostring(isRemove or inst.isRemove))
        if isRemove or inst.isRemove or inst.components.health and inst.components.health:IsDead() then
            old_Remove(inst)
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
        old_SetLeader(self, new_leader)
        if new_leader and new_leader.musha_pet and new_leader.musha_pet.yamche == nil then
            new_leader.musha_pet.yamche = self.inst
        end
    end
    --print("-----创建凤凰实例 inst = " .. tostring(inst))
    Yamche_wing(inst)
    inst.active_hunt = true
    return inst
end

local function getNextAvailableSlot(self, item)
    local overflow = self:GetOverflowContainer()
    local prioritize_container = overflow and overflow:ShouldPrioritizeContainer(item)

    local prefabname = nil
    local prefabskinname = nil
    if item.components.stackable ~= nil then
        prefabname = item.prefab
        prefabskinname = item.skinname

        local inv_slot, inv_pref
        for k, v in pairs(self.itemslots) do
            if v.prefab == prefabname and v.skinname == prefabskinname and v.components.stackable and not v.components.stackable:IsFull() then
                if prioritize_container then
                    inv_slot, inv_pref = k, self.itemslots
                    break
                else
                    return k, self.itemslots
                end
            end
        end

        if not (item.components.inventoryitem ~= nil and item.components.inventoryitem.canonlygoinpocket) then
            if overflow ~= nil then
                for k, v in pairs(overflow.slots) do
                    if v.prefab == prefabname and v.skinname == prefabskinname and v.components.stackable and not v.components.stackable:IsFull() then
                        return k, overflow
                    end
                end
            end
        end

        if prioritize_container and inv_slot and inv_pref then
            return inv_slot, inv_pref
        end
    end

    if prioritize_container then
        for k = 1, overflow:GetNumSlots() do
            if overflow:CanTakeItemInSlot(item, k) and not overflow.slots[k] then
                return k, overflow
            end
        end
    end

    --check for empty space in the container
    for k = 21, self.maxslots do
        if self:CanTakeItemInSlot(item, k) and not self.itemslots[k] then
            return k, self.itemslots
        end
    end
    return nil, self.itemslots
end

local function OnStartBundling(inst, doer)
    if doer.components.bundler then
        doer.components.bundler.itemprefab = nil
    end
end
-----------super baby yamche
local function create_musha_yamche()
    --print("tallbird -  create_tall_teen")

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
    inst.yamchecheststate = net_smallbyte(inst.GUID, "yamchecheststate", "yamche_container_change")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup("chest_yamche1")
        end
        inst:ListenForEvent("yamche_container_change", setyamchecontainer)
        return inst
    end
    --	inst.entity:SetPristine()
    inst:AddComponent("inventory")
    inst.components.inventory.maxslots = 100
    local old_DropItem = inst.components.inventory.DropItem
    inst.components.inventory.DropItem = function(self, item, wholestack, randomdir, pos, isDrop)
        if isDrop or (inst.components.health and inst.components.health:IsDead()) or (item and item.components.equippable and not item.components.equippable:IsEquipped()) then
            return old_DropItem(self, item, wholestack, randomdir, pos)
        end
        return
    end
    inst.components.inventory.GetOverflowContainer = function(self)
        if self.ignoreoverflow then
            return
        end
        return (self.inst.components.container ~= nil and self.inst.components.container.canbeopened)
                and self.inst.components.container
                or nil
    end
    inst:ListenForEvent("equip", equip)
    inst.components.inventory.GetNextAvailableSlot = getNextAvailableSlot
    inst:AddComponent("container")
    inst.components.container:WidgetSetup("chest_yamche1")
    inst.components.container.canbeopened = false
    inst.components.container.onopenfn = OnOpen
    inst.components.container.onclosefn = OnClose
    inst.components.container.skipclosesnd = true
    inst.components.container.skipopensnd = true

    --inst:AddComponent("bundlemaker")
    --inst.components.bundlemaker:SetBundlingPrefabs("musha_bundle_container", "gift")
    --inst.components.bundlemaker:SetOnStartBundlingFn(OnStartBundling)

    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(-1)

    -----------------------

    -----------------------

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

    return inst
end

return Prefab("musha_yamche", create_musha_yamche, assets)