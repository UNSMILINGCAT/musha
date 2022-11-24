require "brains/shadowmushabrain"
local brain = require "brains/shadowmushabrain"
require "stategraphs/SGshadowmusha"
local MUSHA_NEAR_LEADER_DISTANCE = 20
local assets = {
    Asset("ANIM", "anim/player_basic.zip"),
    Asset("ANIM", "anim/musha_h.zip"),
    Asset("SOUND", "sound/maxwell.fsb"),
    Asset("SOUND", "sound/willow.fsb"),
    Asset("ANIM", "anim/swap_pickaxe.zip"),
    Asset("ANIM", "anim/swap_axe.zip"),
    Asset("ANIM", "anim/swap_nightmaresword.zip"),
}

local prefabs = {

}

local items = {
    AXE = "swap_axe",
    PICK = "swap_pickaxe",
    SWORD = "swap_nightmaresword"

}

local function onkilll(inst, data)
    local smallllchance = 0.05
    local normalchance = 0.1

    local leader = inst.components.follower.leader
    if inst.components.follower:IsNearLeader(MUSHA_NEAR_LEADER_DISTANCE) then
        if leader and leader:HasTag("musha") and not leader:HasTag("playerghost") then

            local victim = data.victim
            if not victim:HasTag("smashable") and victim.components.combat then
                if not (victim:HasTag("prey") or
                        victim:HasTag("veggie") or
                        victim:HasTag("eyeplant") or
                        victim:HasTag("insect") or
                        victim:HasTag("structure")) then
                    local delta = victim.components.combat.defaultdamage * 0.25
                    if math.random() < normalchance then
                        leader.level = leader.level + 1
                        leader.components.talker:Say(STRINGS.MUSHA_TALK_EXP_EXTRA .. " \n" .. (leader.level))
                    end
                end
                if (victim:HasTag("prey") or
                        victim:HasTag("insect") or
                        victim:HasTag("frog")) then
                    local delta = victim.components.combat.defaultdamage * 0.1
                    if math.random() < smallllchance then
                        leader.level = leader.level + 1
                        leader.components.talker:Say(STRINGS.MUSHA_TALK_EXP_EXTRA .. " \n" .. (leader.level))

                    end
                end
            end
        end
    end
end

local function OnAttacked(inst, data)

    if data.attacker ~= nil then
        if data.attacker.components.petleash ~= nil and
                data.attacker.components.petleash:IsPet(inst) then
            if inst.despawnpetloot then
                if inst.components.lootdropper == nil then
                    inst:AddComponent("lootdropper")
                end
                inst.components.lootdropper:SpawnLootPrefab("nightmarefuel", inst:GetPosition())
            end
            data.attacker.components.petleash:DespawnPet(inst)
        elseif data.attacker.components.combat ~= nil then
            inst.components.combat:SuggestTarget(data.attacker)
            inst.components.combat:ShareTarget(data.attacker, 10, function(dude)
                return dude:HasTag("yamche") and not dude.components.health:IsDead()
            end, 5)
        end
    end
end
local function ondeath(inst)
    SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
end
local function die(inst)
    inst.components.health:Kill()
end
--[[local function dead(inst, data)
local leader = inst.components.follower.leader
if inst.components.follower:IsNearLeader(MUSHA_NEAR_LEADER_DISTANCE) then
if inst.components.hunger:GetPercent() <= 1 and inst.components.hunger:GetPercent() >= 0.9 then
    inst.Transform:SetScale(0.55, 0.55, 0.55)
	--inst.components.combat:SetDefaultDamage(60)
 elseif inst.components.hunger:GetPercent() < 0.9 and inst.components.hunger:GetPercent() >= 0.7 then
    inst.Transform:SetScale(0.51, 0.51, 0.51)
 elseif inst.components.hunger:GetPercent() < 0.8 and inst.components.hunger:GetPercent() >= 0.7 then
    inst.Transform:SetScale(0.46, 0.46, 0.46)
elseif inst.components.hunger:GetPercent() < 0.7 and inst.components.hunger:GetPercent() >= 0.6 then
    inst.Transform:SetScale(0.41, 0.41, 0.41)
 elseif inst.components.hunger:GetPercent() < 0.6 and inst.components.hunger:GetPercent() >= 0.5 then
    inst.Transform:SetScale(0.36, 0.36, 0.36)
elseif inst.components.hunger:GetPercent() < 0.5 and inst.components.hunger:GetPercent() >= 0.1 then
    inst.Transform:SetScale(0.31, 0.31, 0.31)
elseif inst.components.hunger:GetPercent() < 0.1 and inst.components.hunger.current > 0  then
    inst.Transform:SetScale(0.25, 0.25, 0.25)
elseif inst.components.hunger.current == 0 then
SpawnPrefab("splash").Transform:SetPosition(leader:GetPosition():Get())
leader.components.health:DoDelta(25)
            die(inst)
end
end
end]]

local function KeepTarget(inst, target)
    if target:HasTag("yamche") or target:HasTag("player") then
        return false
    end
    return inst.components.combat:CanTarget(target)
end

local function entitydeathfn(inst, data)
    if data.inst:HasTag("player") then
        inst:DoTaskInTime(math.random(), function()
            inst.components.health:Kill()
        end)
    end
end

local function ShouldWakeUp(inst)
    return not inst.stop
end

local function ShouldSleep(inst)
    return inst.stop
end

local function leader_yamche(inst, data)
    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 20, { "yamcheb" })
    for k, v in pairs(ents) do
        local leader = inst.components.follower.leader
        if inst.components.follower.leader and not v.sleep_on and v.active_hunt and not v.peace and not v.defense then
            inst.peace = false
            inst.active_hunt = true
            inst.defense = false
            if inst.yamche then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_OFFENSE)
                SpawnPrefab("dr_hot_loop").Transform:SetPosition(inst:GetPosition():Get())
                inst.yamche = false
            end

        elseif inst.components.follower.leader and not v.sleep_on and not v.active_hunt and v.peace and v.defense then
            inst.peace = true
            inst.active_hunt = false
            inst.defense = true
            if inst.yamche then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_AVOID)
                SpawnPrefab("dr_warm_loop_2").Transform:SetPosition(inst:GetPosition():Get())
                inst.yamche = false
            end

        elseif not v.sleep_on and not v.active_hunt and not v.peace and not v.defense then
            inst.peace = false
            inst.active_hunt = false
            inst.defense = false
            if inst.yamche then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_DEFFENSE)
                SpawnPrefab("dr_warmer_loop").Transform:SetPosition(inst:GetPosition():Get())
                inst.yamche = false
            end
        end
    end
end

local must_target = { cropgnat = true, cropgnat_infester = true, cookiecutter = true }
local must_one_oftags = { "hostile", "locomotor", "monster" }
local YH_CANT_TAGS = { "INLIMBO", "musha", "player", "wall", "houndmound", "structure", "companion", "yamche", "yamcheb", "arongb", "rocky", "webber", "statue", "abigail", "smashable", "shadowminion", "catcoon", "raindonate", "lureplant", "warg" }
local function musha_can_target(guy, inst)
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
    if (not guy:HasTag("hostile") or not targetfn and not guy.components.inventory) and guy.prefab ~= "butterfly" and (target == nil or target ~= inst and not target:HasTag("player") and not target:HasTag("shadowmusha")) then
        return false
    end
    return canTarget
end

local function musha_retargetfn(inst)
    local owner = inst.components.follower.leader
    if owner ~= nil and owner.f_attack then
        inst.components.health:SetAbsorptionAmount(1)
    else
        inst.components.health:SetAbsorptionAmount(0.5)
    end
    local target = FindEntity(inst, 20, musha_can_target, nil, YH_CANT_TAGS, must_one_oftags)
    return target
end

local function OnHitfreeze(inst, data)
    local other = data.target
    if not (other:HasTag("smashable")) then
        local pos = other:GetPosition()
        if other and other.components.freezable then
            other.components.freezable:AddColdness(0.1)
            other.components.freezable:SpawnShatterFX()
        elseif other and other:HasTag("musha") then
            inst.components.combat:SetTarget(nil)
            inst.components.combat:GiveUp()
        end
        if other.components.burnable and other.components.burnable:IsBurning() then
            other.components.burnable:Extinguish()
        end
    end
end

local function OnHitvampire(inst, data)
    local other = data.target
    if not (other:HasTag("smashable")) then
        --local pos = other:GetPosition()
        if other and other.components.health then
            --SpawnPrefab("statue_transition").Transform:SetPosition(other:GetPosition():Get())
            inst.components.health:DoDelta(10)
        elseif other and other:HasTag("musha") then
            inst.components.combat:SetTarget(nil)
            inst.components.combat:GiveUp()
        end
    end
end
-------------

local function dead(inst, data)
    if inst.components.hunger:GetPercent() < 1 and inst.components.hunger:GetPercent() >= 0.9 then
        inst.Transform:SetScale(1, 1, 1)
        --  inst.components.combat:SetDefaultDamage(60)

    elseif inst.components.hunger:GetPercent() < 0.9 and inst.components.hunger:GetPercent() >= 0.8 then
        inst.Transform:SetScale(0.95, 0.95, 0.95)
        -- inst.components.combat:SetDefaultDamage(55)

    elseif inst.components.hunger:GetPercent() < 0.8 and inst.components.hunger:GetPercent() >= 0.7 then
        inst.Transform:SetScale(0.9, 0.9, 0.9)
        --inst.components.combat:SetDefaultDamage(50)

    elseif inst.components.hunger:GetPercent() < 0.7 and inst.components.hunger:GetPercent() >= 0.6 then
        inst.Transform:SetScale(0.85, 0.85, 0.85)
        --   inst.components.combat:SetDefaultDamage(45)

    elseif inst.components.hunger:GetPercent() < 0.6 and inst.components.hunger:GetPercent() >= 0.5 then
        inst.Transform:SetScale(0.8, 0.8, 0.8)
        --  inst.components.combat:SetDefaultDamage(40)

    elseif inst.components.hunger:GetPercent() < 0.5 and inst.components.hunger:GetPercent() >= 0.1 then
        inst.Transform:SetScale(0.75, 0.75, 0.75)
        --inst.components.combat:SetDefaultDamage(35)

    elseif inst.components.hunger:GetPercent() < 0.1 and inst.components.hunger.current > 0 then
        inst.Transform:SetScale(0.7, 0.7, 0.7)
        --inst.components.combat:SetDefaultDamage(30)

    elseif inst.components.hunger.current == 0 then
        die(inst)
    end
end
local function onclose(inst)
    local leader = inst.components.follower.leader
    if inst.components.follower:IsNearLeader(MUSHA_NEAR_LEADER_DISTANCE) then
        inst.components.locomotor.runspeed = TUNING.SHADOWWAXWELL_SPEED
    end
end

local function far(inst)
    local leader = inst.components.follower.leader
    if inst.components.follower:IsNearLeader(MUSHA_NEAR_LEADER_DISTANCE) then
        inst.components.locomotor.runspeed = (TUNING.SHADOWWAXWELL_SPEED * 1.5)
        inst.components.combat:GiveUp()
    end
end

local function musha_update(inst)
    --local x, y, z = inst.Transform:GetWorldPosition()
    --local ents = TheSim:FindEntities(x, y, z, 10, { "player" })
    --for k, v in pairs(ents) do
    --    if inst.gmusha and not inst.components.follower.leader then
    --        v.components.leader:AddFollower(inst)
    --        --inst.components.hunger:SetRate(100/TUNING.TEENBIRD_STARVE_TIME)
    --    elseif not inst.gmusha then
    --        inst.components.follower:SetLeader(nil)
    --        --inst.components.hunger:SetRate(0)
    --    end
    --end
end

local function onusemusha(inst, data)
    if not inst.gmusha then
        inst.Light:Enable(true)
        inst.gmusha = true
        inst.stop = false
        inst.sg:GoToState("hit")
        --inst.components.talker:Say("Follow\nSummon time(start)")
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        --inst.components.hunger:SetRate(100 / TUNING.TEENBIRD_STARVE_TIME)
        if inst.components.sleeper:IsAsleep() then
            inst.components.sleeper:WakeUp()
        end
    end
end
local function offusemusha(inst, data)
    if inst.gmusha then
        inst.components.locomotor.runspeed = 3
        inst.sg:GoToState("stunned")
        inst.Light:Enable(false)
        inst.gmusha = false
        inst.stop = true
        inst.peace = false
        inst.active_hunt = false
        inst.defense = false
        --inst.components.talker:Say("Stop\nSummon time(stop)")
        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
        inst.components.hunger:SetRate(0 / TUNING.TEENBIRD_STARVE_TIME)
    end
end

local function OnRippleAnimOver(inst)
    if inst.pool.invalid then
        inst:Remove()
    else
        inst:Hide()
        table.insert(inst.pool, inst)
    end
end

local function CreateRipple(pool)
    local inst
    if #pool > 0 then
        inst = table.remove(pool)
        inst:Show()
    else
        inst = CreateEntity()

        inst:AddTag("FX")
        inst:AddTag("NOCLICK")
        --[[Non-networked entity]]
        inst.entity:SetCanSleep(false)
        inst.persists = false

        inst.entity:AddTransform()
        inst.entity:AddAnimState()

        inst.AnimState:SetBank("splash_weregoose_fx")
        inst.AnimState:SetBuild("splash_water_drop")
        inst.AnimState:SetLayer(LAYER_WORLD_BACKGROUND)
        inst.AnimState:SetOceanBlendParams(TUNING.OCEAN_SHADER.EFFECT_TINT_AMOUNT)

        inst.pool = pool
        inst:ListenForEvent("animover", OnRippleAnimOver)
    end

    inst.AnimState:PlayAnimation(math.random() < .5 and "no_splash" or "no_splash2")
    local scale = .6 + math.random() * .2
    inst.AnimState:SetScale(math.random() < .5 and -scale or scale, scale)

    return inst
end

local function TryRipple(inst, map)
    if not (inst:HasTag("moving") or
            inst.AnimState:IsCurrentAnimation("appear") or
            inst.AnimState:IsCurrentAnimation("disappear") or
            inst.AnimState:IsCurrentAnimation("lunge_pst")
    ) then
        local x, y, z = inst.Transform:GetWorldPosition()
        if map:IsOceanAtPoint(x, 0, z) then
            CreateRipple(inst.ripple_pool).Transform:SetPosition(x, 0, z)
        end
    end
end

local function OnRemoveEntity(inst)
    for i, v in ipairs(inst.ripple_pool) do
        v:Remove()
    end
    inst.ripple_pool.invalid = true
end

local function setJob(inst, job)
    inst.job = job
    inst:RestartBrain()
    if job == "musha_protector" then
        inst.AnimState:AddOverrideBuild("lavaarena_shadow_lunge")
        inst.AnimState:OverrideSymbol("swap_object", "swap_nightmaresword_shadow", "swap_nightmaresword_shadow")
        inst.AnimState:Show("ARM_carry")
        inst.AnimState:Hide("ARM_normal")
    end
end

local function SaveSpawnPoint(inst, dont_overwrite, pt)
    if not dont_overwrite or inst.components.knownlocations:GetLocation("worker_location") == nil and inst.components.knownlocations:GetLocation("spawnplatform") == nil then
        if pt then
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

local function onSave(inst, data)
    data.job = inst.job
end

local function onPreLoad(inst, data)
    inst:SetJob(data.job)
end

local function onLoad(inst)
    dead(inst)
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddDynamicShadow()
    inst.entity:AddNetwork()

    inst:SetPhysicsRadiusOverride(.5)
    MakeGhostPhysics(inst, 1, .5)

    inst.Transform:SetFourFaced(inst)

    RemovePhysicsColliders(inst)

    inst.AnimState:SetBank("wilson")
    inst.AnimState:SetBuild("musha_h")
    inst.AnimState:PlayAnimation("minion_spawn")

    inst.AnimState:AddOverrideBuild("waxwell_minion_spawn")
    inst.AnimState:AddOverrideBuild("waxwell_minion_appear")

    inst.AnimState:Hide("ARM_carry")
    inst.AnimState:Hide("hat")
    inst.AnimState:Hide("hat_hair")

    inst:AddTag("shadowmusha")
    inst:AddTag("shadowminion")
    inst:AddTag("scarytoprey")
    inst:AddTag("NOBLOCK")
    inst:AddTag("companion")
    inst:AddTag("yamche")
    inst:AddTag("musha_s2")
    inst:AddTag("soulless")
    inst:AddTag("crazy")

    if inst.DLC2_fly then
        MakeAmphibiousCharacterPhysics(inst, 2, .5)
    end
    inst.entity:AddLight()
    inst.Light:SetRadius(.3)
    inst.Light:SetFalloff(.5)
    inst.Light:SetIntensity(.3)
    inst.Light:SetColour(50 / 255, 50 / 255, 50 / 255)

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 22
    inst.components.talker.colour = Vector3(0.7, 0.75, 0.95, 1)

    if not TheNet:IsDedicated() then
        inst.ripple_pool = {}
        inst:DoPeriodicTask(.6, TryRipple, math.random() * .6, TheWorld.Map)
        inst.OnRemoveEntity = OnRemoveEntity
    end

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("locomotor")
    inst.components.locomotor.pathcaps = { ignorecreep = true }
    inst.components.locomotor.runspeed = TUNING.SHADOWWAXWELL_SPEED

    inst:AddComponent("combat")
    inst.components.combat.playerdamagepercent = 0
    inst.components.combat.hiteffectsymbol = "torso"
    inst.components.combat:SetKeepTargetFunction(KeepTarget)
    inst.components.combat:SetAttackPeriod(TUNING.SHADOWWAXWELL_ATTACK_PERIOD)
    inst.components.combat:SetRange(5, 10)
    inst.components.combat:SetDefaultDamage(TUNING.SHADOWWAXWELL_PROTECTOR_DAMAGE)
    inst.components.combat:SetRetargetFunction(1, musha_retargetfn)

    --40
    inst:AddComponent("health")
    inst.components.health:SetMaxHealth(150)
    inst.components.health:SetAbsorptionAmount(0.5)
    inst.components.health:StartRegen(1, 3)
    inst.components.health.nofadeout = true

    inst:ListenForEvent("attacked", OnAttacked)

    inst:AddComponent("hunger")
    inst.components.hunger:SetMax(1000)
    inst.components.hunger:SetRate(1)

    inst:AddComponent("sleeper")
    inst.components.sleeper:SetResistance(0)
    inst.components.sleeper:SetSleepTest(ShouldSleep)
    inst.components.sleeper:SetWakeTest(ShouldWakeUp)

    --------------------
    inst:AddComponent("playerprox")
    inst.components.playerprox:SetDist(7, 7)
    inst.components.playerprox:SetOnPlayerNear(onclose)
    inst.components.playerprox:SetOnPlayerFar(far)
    -------------------

    inst:AddComponent("inventory")
    inst.components.inventory.maxslots = 1

    inst:AddComponent("follower")
    inst.components.follower:KeepLeaderOnAttacked()
    inst.components.follower.keepdeadleader = true
    inst.components.follower.keepleaderduringminigame = true

    inst:AddComponent("knownlocations")

    inst:AddComponent("entitytracker")

    --inst:DoPeriodicTask(0, leader_yamche)
    inst:ListenForEvent("death", ondeath)
    inst:ListenForEvent("hungerdelta", dead)
    inst:ListenForEvent("onhitother", OnHitfreeze)
    inst:ListenForEvent("killed", onkilll)
    inst:ListenForEvent("onhitother", OnHitvampire)
    inst:ListenForEvent("hungerdelta", musha_update)

    inst:ListenForEvent("entity_death", function(world, data)
        entitydeathfn(inst, data)
    end, TheWorld)

    inst:SetBrain(brain)
    inst:SetStateGraph("SGshadowmusha")

    inst.SetJob = setJob

    inst.SaveSpawnPoint = SaveSpawnPoint
    inst.GetSpawnPoint = GetSpawnPoint

    inst.OnSave = onSave
    inst.OnPreLoad = onPreLoad
    inst.OnLoad = onLoad

    return inst
end

return Prefab("common/shadowmusha", fn, assets, prefabs)