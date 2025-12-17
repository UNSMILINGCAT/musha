local fns = {}
local assets = {
    Asset("ANIM", "anim/frosthammer.zip"),
    Asset("ANIM", "anim/swap_frosthammer.zip"),
    Asset("ANIM", "anim/swap_frosthammer2.zip"),
    Asset("ATLAS", "images/inventoryimages/frosthammer.xml"),
    Asset("IMAGE", "images/inventoryimages/frosthammer.tex"),
}

local prefabs = {
    "icespike_fx_1",
    "icespike_fx_2",
    "icespike_fx_3",
    "icespike_fx_4",
}
local function boostFX(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        local fx = SpawnPrefab("lantern_winter_fx_held2")
        local follower = fx.entity:AddFollower()
        follower:FollowSymbol(owner.GUID, "swap_object", 1, -350, 1)

        local fx2 = SpawnPrefab("weaponsparks")
        local follower2 = fx2.entity:AddFollower()
        follower2:FollowSymbol(owner.GUID, "swap_object", 1, -350, 1)
    end
end

local must_target = { cropgnat = true, cropgnat_infester = true, cookiecutter = true }
local AREAATTACK_MUST_TAGS = { "_combat" }
local must_one_oftags = { "hostile", "locomotor", "monster" }
local excludetags = { "INLIMBO", "musha", "player", "wall", "houndmound", "structure", "companion", "yamche", "yamcheb", "arongb", "rocky", "webber", "statue", "abigail", "smashable", "shadowminion", "catcoon", "raindonate", "lureplant", "warg" }
local function can_target(guy, attacker)
    if guy == nil or attacker == nil then
        return false
    end
    local canTarget = attacker.components.combat:CanTarget(guy)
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
    if (not guy:HasTag("hostile") or not targetfn and not guy.components.inventory) and (target == nil or target ~= attacker and not target:HasTag("player")) then
        return false
    end
    return canTarget
end

local function doAreaAttack(inst, attacker, target, range)
    local x, y, z = target.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, range, AREAATTACK_MUST_TAGS, excludetags, must_one_oftags)
    for _, ent in ipairs(ents) do
        if ent ~= target and ent ~= attacker and attacker.components.combat and attacker.components.combat:IsValidTarget(ent) and can_target(ent, attacker) then
            attacker:PushEvent("onareaattackother", { target = ent, weapon = inst, stimuli = nil })
            ent.components.combat:GetAttacked(attacker, attacker.components.combat:CalcDamage(ent, inst, attacker.components.combat.areahitdamagepercent), inst, nil)
        end
    end
end

---工作效率
local function work(inst)
    inst.components.tool:OnRemoveFromEntity()
    inst.components.tool:SetAction(ACTIONS.HAMMER, 1 + inst.lv * .3)
end

local function levelexp(inst, data)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while (inst.level >= cur and inst.lv < 30) do
        inst.lv = inst.lv + 1
        inst.components.fueled.rate = -inst.lv * .1
        cur = math.pow(inst.lv + 1, 2) * 5
        work(inst)
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. "] \n[MAX]")
    end
end

local function onpreload(inst, data)
    if data then
        if data.lv then
            inst.lv = data.lv
        end
        if data.level then
            inst.level = data.level
        end
    end
end

local function OnLoad(inst, data)
    fns.Upgradedamage(inst)
    inst.components.fueled.rate = -inst.lv * .1
    work(inst)
    --设置位面伤害
    if data and data.basedamage then
        if not inst.components.planardamage then
            inst:AddComponent("planardamage")
        end
        inst.components.planardamage:SetBaseDamage(data.basedamage)
    end
end

local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
    --保存位面伤害
    data.basedamage = inst.components.planardamage and inst.components.planardamage:GetBaseDamage()
end

function fns.Upgradedamage(inst, data)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end
    if inst.broken then
        inst.components.weapon:SetDamage(1)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    elseif not inst.broken then
        local strLv = inst.lv < 30 and inst.lv or "Max30"
        inst.components.weapon:SetDamage(50 + 5 * inst.lv)
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. "] \n(" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")")
    end
end

local function OnDurability(inst, data)
    inst.broken = true
    fns.Upgradedamage(inst)
end
local function forgelab(inst, data)
    inst._5 = false
    inst._4 = false
    inst._3 = false
    inst._2 = false
    inst._1 = false
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 5, { "forge_musha" })
        for k, v in pairs(ents) do
            if v ~= nil then
                v.active_forge = true
                if v._5 then
                    inst._5 = true
                elseif v._4 then
                    inst._4 = true
                elseif v._3 then
                    inst._3 = true
                elseif v._2 then
                    inst._2 = true
                elseif v._1 then
                    inst._1 = true
                end
                inst.active_forge = false

            end
        end
    end
end
-------- --------
local function TakeItem_effect(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.2, 0.2, 0.2)
        fx.Transform:SetPosition(owner:GetPosition():Get())
    end
end
local function TakeItem(inst, item, data)
    local expchance0 = 1
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    inst.components.fueled:DoDelta(500)
    TakeItem_effect(inst)
    inst.broken = false
    fns.Upgradedamage(inst)
    if not inst.forgelab_on then
        if math.random() < expchance1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4500 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance0 and inst.level <= 4500 then
            inst.level = inst.level + 1
            levelexp(inst)
        end
    elseif inst.forgelab_on then
        inst.active_forge = true
        forgelab(inst)
        if inst._5 and inst.level <= 4500 then
            inst.level = inst.level + 30
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(30)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._4 and inst.level <= 4500 then
            inst.level = inst.level + 20
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(20)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._3 and inst.level <= 4500 then
            inst.level = inst.level + 10
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(10)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif not inst._5 and not inst._4 and not inst._3 and not inst._2 and not inst._1 and inst.level <= 4500 then
            inst.level = inst.level + 1
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(1)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))

        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
    if inst.broken then
        inst.broken = false
    end
end
-------- --------
local function frosta_hammer(inst)
    local owner = inst.components.inventoryitem.owner
    if owner then
        local weapon = owner.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if weapon and (inst.power or owner.switch) then
            owner.AnimState:OverrideSymbol("swap_object", "swap_frosthammer2", "frosthammer")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_frosthammer", "frosthammer")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        end
    end
end

local function SpawnIceFx(inst, target)
    if not inst or not target then
        return
    end
    local numFX = math.random(3, 5)
    local pos = target:GetPosition()
    local targetPos = target:GetPosition()
    local vec = targetPos - pos
    vec = vec:Normalize()
    local dist = pos:Dist(targetPos)
    local angle = inst:GetAngleToPoint(targetPos:Get())

    for i = 1, numFX do
        inst:DoTaskInTime(math.random() * 0.1, function(inst)
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            if fx then
                local x = GetRandomWithVariance(0, 1)
                local z = GetRandomWithVariance(0, 1)
                local offset = (vec * math.random(dist * 0.1, dist)) + Vector3(x, 0, z)
                fx.Transform:SetPosition((offset + pos):Get())
            end
        end)
    end
end
local function mana_cost(inst, owner)
    owner = inst.components.inventoryitem.owner
    local consume = owner and (owner.components.spellpower or owner.components.sanity)
    if owner ~= nil and consume ~= nil and inst.boost then
        inst.power = true
        boostFX(inst)
        if not inst.winter then
            consume:DoDelta(-2, false)
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        owner.AnimState:OverrideSymbol("swap_object", "swap_frosthammer2", "frosthammer")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end
end

local function onattack_FROST(inst, attacker, target)
    local freezechance1 = 0.42
    local freezechance2 = 0.52
    local freezechance3 = 0.62
    local expchance = 0.1
    local damagedur1 = 0.2
    local damagedur2 = 0.5
    local damagedur3 = 0.7
    local damagedur4 = 1

    if not inst.boost then
        local fx = SpawnPrefab("groundpoundring_fx")
        local fx2 = SpawnPrefab("groundpoundring_fx")
        local pos = Vector3(target.Transform:GetWorldPosition())
        fx.Transform:SetScale(0.3, 0.3, 0.3)
        fx2.Transform:SetScale(0.45, 0.45, 0.45)
        fx.Transform:SetPosition(pos:Get())
        TheWorld:DoTaskInTime(0.2, function()
            fx2.Transform:SetPosition(pos:Get())
        end)

    elseif inst.boost then
        local fx = SpawnPrefab("groundpoundring_fx")
        local fx2 = SpawnPrefab("groundpoundring_fx")
        local pos = Vector3(target.Transform:GetWorldPosition())
        fx.Transform:SetScale(0.45, 0.45, 0.45)
        fx2.Transform:SetScale(0.6, 0.6, 0.6)
        fx.Transform:SetPosition(pos:Get())
        TheWorld:DoTaskInTime(0.2, function()
            fx2.Transform:SetPosition(pos:Get())
        end)
    end

    if math.random() < expchance and not inst.broken and inst.level <= 4000 then
        inst.level = inst.level + 1
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON .. ":GP+1")
        --levelexp(inst)
    end
    if target and not inst.broken and math.random() < damagedur1 then
        inst.components.fueled:DoDelta(-15)
    elseif target and not inst.broken and math.random() < damagedur2 then
        inst.components.fueled:DoDelta(-7)
    elseif target and not inst.broken and math.random() < damagedur3 then
        inst.components.fueled:DoDelta(-3)
    elseif target and not inst.broken and math.random() < damagedur4 then
        inst.components.fueled:DoDelta(-2)
    elseif target and inst.broken then
        TakeItem_effect(inst)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    end

    if target.components.freezable then
        if not inst.power then
            target.components.freezable:AddColdness(0.15)
            target.components.freezable:SpawnShatterFX()
        elseif inst.power then
            target.components.freezable:AddColdness(1.65)
            target.components.freezable:SpawnShatterFX()
            SpawnIceFx(inst, attacker.components.combat.target)
            inst.power = false
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1.0, 2, 1.0)
            fx.Transform:SetPosition(target:GetPosition():Get())
        end
    end

    if not inst.boost then
        if target ~= nil and not target:HasTag("smashable") and not target:HasTag("companion") and not target:HasTag("yamcheb") and not target:HasTag("yamche") and not target:HasTag("critter") then
            if math.random() < freezechance1 and target.components.freezable and inst.level < 250 then
                target.components.freezable:AddColdness(0.7)
                local prefab = "icespike_fx_" .. math.random(1, 4)
                local fx = SpawnPrefab(prefab)
                fx.Transform:SetScale(1, 1.2, 1)
                fx.Transform:SetPosition(target:GetPosition():Get())
                --target.components.health:DoDelta(-10)
                if target.components.locomotor and target.components.health and not target.components.health:IsDead() and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("slow_frozen") then
                    target:AddTag("slow_frozen")
                    local frozen = SpawnPrefab("debuff_frozen")
                    frozen.Transform:SetPosition(target:GetPosition():Get())
                    frozen.Transform:SetScale(0.5, 0.8, 0.5)
                    if frozen and target:HasTag("slow_frozen") then
                        local follower = frozen.entity:AddFollower()
                        follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
                    end
                    TheWorld:DoTaskInTime(4, function()
                        target.components.locomotor.groundspeedmultiplier = 1
                        target:RemoveTag("slow_frozen")
                        frozen:Remove()
                    end)
                end
            elseif math.random() < freezechance2 and target.components.freezable and inst.level >= 250 and inst.level < 1400 then
                target.components.freezable:AddColdness(0.8)
                local prefab = "icespike_fx_" .. math.random(1, 4)
                local fx = SpawnPrefab(prefab)
                fx.Transform:SetScale(1, 1.35, 1)
                fx.Transform:SetPosition(target:GetPosition():Get())
                --target.components.health:DoDelta(-20)
                if target.components.locomotor and target.components.health and not target.components.health:IsDead() and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("slow_frozen") then
                    target:AddTag("slow_frozen")
                    local frozen = SpawnPrefab("debuff_frozen")
                    frozen.Transform:SetPosition(target:GetPosition():Get())
                    frozen.Transform:SetScale(0.5, 0.8, 0.5)
                    if frozen and target:HasTag("slow_frozen") then
                        local follower = frozen.entity:AddFollower()
                        follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
                    end
                    TheWorld:DoTaskInTime(4, function()
                        target.components.locomotor.groundspeedmultiplier = 1
                        target:RemoveTag("slow_frozen")
                        frozen:Remove()
                    end)
                end
            elseif math.random() < freezechance3 and target.components.freezable and inst.level >= 1400 then
                target.components.freezable:AddColdness(0.9)
                local prefab = "icespike_fx_" .. math.random(1, 4)
                local fx = SpawnPrefab(prefab)
                fx.Transform:SetScale(1, 1.5, 1)
                fx.Transform:SetPosition(target:GetPosition():Get())
                --target.components.health:DoDelta(-30)
                if target.components.locomotor and target.components.health and not target.components.health:IsDead() and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("slow_frozen") then
                    target:AddTag("slow_frozen")
                    local frozen = SpawnPrefab("debuff_frozen")
                    frozen.Transform:SetPosition(target:GetPosition():Get())
                    frozen.Transform:SetScale(0.5, 0.8, 0.5)
                    if frozen and target:HasTag("slow_frozen") then
                        local follower = frozen.entity:AddFollower()
                        follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
                    end
                    TheWorld:DoTaskInTime(4, function()
                        target.components.locomotor.groundspeedmultiplier = 1
                        target:RemoveTag("slow_frozen")
                        frozen:Remove()
                    end)
                end
            end
        end
    end

    if target.components.sleeper and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end
    if target.components.burnable and target.components.burnable:IsBurning() then
        target.components.burnable:Extinguish()
    end

    inst.power = false

    if inst.boost then
        doAreaAttack(inst, attacker, target, 5)
    else
        doAreaAttack(inst, attacker, target, 3)
    end

    if inst.boost then
        inst:DoTaskInTime(3, function()
            mana_cost(inst)
        end)
    end
    frosta_hammer(inst)
end
--------

local TENTACLES_BLOCKED_CANT_TAGS = { "INLIMBO", "FX" }
local function summoning(staff, _, pos)
    local caster = staff.components.inventoryitem.owner
    local consume = caster.components.spellpower or caster.components.sanity
    if not consume then
        local fail1 = SpawnPrefab("small_puff")
        fail1.Transform:SetPosition(pos.x, pos.y, pos.z)
        caster.components.talker:Say(STRINGS.MUSHA_TALK_CANNOT2)
        return
    end
    if consume.current >= TUNING.SANITY_HUGE then
        local numtentacles = 5

        consume:DoDelta(-TUNING.SANITY_HUGE)

        caster:StartThread(function()
            for k = 1, numtentacles do
                local theta = math.random() * 2 * PI
                local radius = math.random(3, 8)

                local result_offset = FindValidPositionByFan(theta, radius, 12, function(offset)
                    local pos = pos + offset
                    --NOTE: The first search includes invisible entities
                    return #TheSim:FindEntities(pos.x, 0, pos.z, 1, nil, TENTACLES_BLOCKED_CANT_TAGS) <= 0
                            and TheWorld.Map:IsPassableAtPoint(pos:Get())
                            and TheWorld.Map:IsDeployPointClear(pos, nil, 1)
                end)

                if result_offset ~= nil then
                    local x, z = pos.x + result_offset.x, pos.z + result_offset.z
                    local tentacle = SpawnPrefab("tentacle_frost")
                    tentacle.Transform:SetPosition(x, 0, z)
                    tentacle.sg:GoToState("attack_pre")

                    --need a better effect
                    SpawnPrefab("splash_ocean").Transform:SetPosition(x, 0, z)
                    ShakeAllCameras(CAMERASHAKE.FULL, .2, .02, .25, caster, 40)
                end

                Sleep(.33)
            end
        end)
        local light1 = SpawnPrefab("splash")
        local monster = SpawnPrefab("tentacle_frost")
        local fail1 = SpawnPrefab("statue_transition")
        local fail2 = SpawnPrefab("statue_transition_2")

        fail1.Transform:SetPosition(pos.x, pos.y, pos.z)
        fail2.Transform:SetPosition(pos.x, pos.y, pos.z)
        light1.Transform:SetPosition(pos.x, pos.y, pos.z)
        monster.Transform:SetPosition(pos.x, pos.y, pos.z)
        monster.sg:GoToState("attack_pre")
    elseif consume.current < TUNING.SANITY_HUGE then
        local fail1 = SpawnPrefab("small_puff")
        fail1.Transform:SetPosition(pos.x, pos.y, pos.z)
        caster.components.talker:Say(STRINGS.MUSHA_TALK_CANNOT)
    end
end

local function yellow_reticuletargetfn()
    return Vector3(ThePlayer.entity:LocalToWorldSpace(5, 0, 0))
end

local function Release_Frost(inst)

    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    if TheWorld.state.iswinter then
        inst.winter = true
        if inst.lv <= 20 then
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROST_RELEASE .. "] \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_AREA .. "\n" .. STRINGS.MUSHA_WEAPON_FROZENSHARD .. "\n" .. STRINGS.MUSHA_WEAPON_WINTERCOST)
        else
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROST_RELEASE .. "] \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_AREA .. "\n" .. STRINGS.MUSHA_WEAPON_FROZENSHARD .. "\n" .. STRINGS.MUSHA_WEAPON_TENTACLE_FROST .. "\n" .. STRINGS.MUSHA_WEAPON_WINTERCOST)
        end
    else
        inst.winter = false
        if inst.lv <= 20 then
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROST_RELEASE .. "] \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_AREA .. "\n" .. STRINGS.MUSHA_WEAPON_FROZENSHARD)
        else
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROST_RELEASE .. "] \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_AREA .. "\n" .. STRINGS.MUSHA_WEAPON_FROZENSHARD .. "\n" .. STRINGS.MUSHA_WEAPON_TENTACLE_FROST)
        end
    end

    if inst.lv > 20 then
        if not inst.components.spellcaster then
            inst:AddComponent("spellcaster")
            inst.components.spellcaster:SetSpellFn(summoning)
            inst.components.spellcaster.canuseonpoint = true
        end
    end

    MakeHauntableLaunch(inst)
    AddHauntableCustomReaction(inst, function(inst)
        if math.random() <= TUNING.HAUNT_CHANCE_RARE then
            inst.components.hauntable.hauntvalue = TUNING.HAUNT_LARGE
            return true
        end
        return false
    end, true, false, true)
end

local function Preserved_Frost(inst, data)
    inst.power = false
    inst.boost = false

    if inst.components.heater then
        inst:RemoveComponent("heater")
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    if inst.components.reticule then

    end
    if inst.components.spellcaster then
        inst:RemoveComponent("spellcaster")
    end
end

local function OnDropped(inst, data)
end
local function OnPutInInventory(inst)
    fns.Upgradedamage(inst)
end

function fns.changeAnim(inst, owner)
    owner = owner or inst.components.inventoryitem and inst.components.inventoryitem.owner
    if inst == nil or owner == nil then
        return
    end
    if inst.components.equippable and inst.components.equippable:IsEquipped() then
        if inst.boost then
            owner.AnimState:OverrideSymbol("swap_object", "swap_frosthammer2", "frosthammer")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_frosthammer", "frosthammer")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        end
    end
end

local function onunequip(inst, owner)
    inst.boost = false
    inst.power = false
    owner.frost = false
    owner.frosthammer2 = false
    inst.cost_on = false
    --if inst.task2 then inst.task2:Cancel() inst.task2 = nil end
    fns.Upgradedamage(inst)
    if inst.components.heater then
        inst:RemoveComponent("heater")
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    if inst.components.reticule then
        inst:RemoveComponent("reticule")
    end
    if inst.components.spellcaster then
        inst:RemoveComponent("spellcaster")
    end
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

local function onequip(inst, owner)
    inst.boost = false
    owner.frost = true
    owner.frosthammer2 = true
    fns.Upgradedamage(inst)
    owner.AnimState:OverrideSymbol("swap_object", "swap_frosthammer", "frosthammer")
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
end

local function off_boost(inst, data)
    local owner = inst.components.inventoryitem.owner
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    if owner ~= nil then
        onequip(inst, owner)
    end
    inst.boost = false
    local musha_weapon_frost = inst.lv <= 10 and "(40C)" or (inst.lv > 10 and inst.lv <= 20 and "(50C)") or "(60C)"
    inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROST_PRESERVED .. "] \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_FROST .. musha_weapon_frost .. "\n(" .. STRINGS.MUSHA_WEAPON_FREEZESLOW .. ")")
    Preserved_Frost(inst)
    frosta_hammer(inst)
end

local function on_boost(inst)
    inst.boost = true
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    Release_Frost(inst)
    mana_cost(inst)
    fns.changeAnim(inst)
end

local function AcceptTest(inst, item)
    --判断给与的物品是否带有位面伤害
    if item and item.components.planardamage then
        local basedamage = inst.components.planardamage and inst.components.planardamage:GetBaseDamage() or 0
        return item.components.planardamage:GetBaseDamage() > basedamage
    end
end

local function OnAccept(inst, giver, item, count)
    if not inst.components.planardamage then
        inst:AddComponent("planardamage")
    end
    inst.components.planardamage:SetBaseDamage(item.components.planardamage:GetBaseDamage())
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("frosthammer")
    inst.AnimState:SetBuild("frosthammer")
    inst.AnimState:PlayAnimation("idle")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("frosthammer.tex")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
    inst.components.talker.offset = Vector3(200, -250, 0)
    inst.components.talker.symbol = "swap_object"

    inst:AddTag("musha_items")
    inst:AddTag("waterproofer")
    inst:AddTag("frost_hammer")
    inst:AddTag("musha_useitem")
    inst:AddTag("musha_planardamage")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst.boost = false

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem.atlasname = "images/inventoryimages/frosthammer.xml"

    inst:AddComponent("tool")
    inst.components.tool:SetAction(ACTIONS.HAMMER)

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("reticule")
    inst.components.reticule.targetfn = yellow_reticuletargetfn
    inst.components.reticule.ease = true

    inst:AddComponent("weapon")
    inst.components.weapon:SetOnAttack(fns.Upgradedamage)
    inst.components.weapon:SetOnAttack(onattack_FROST)
    inst.components.weapon:SetRange(1.6)

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = not getmushashare() and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(on_boost)
    inst.components.useableitem.mushaOnStopUseFn = off_boost
    inst.components.useableitem.inuse = true
    ------------------------

    inst:AddComponent("fueled")
    inst.components.fueled.rate = -.1
    inst.components.fueled.fueltype = "CHEMICAL"
    inst.components.fueled:InitializeFuelLevel(2000)
    inst.components.fueled:SetDepletedFn(OnDurability)
    inst.components.fueled.ontakefuelfn = TakeItem
    inst.components.fueled.accepting = true
    inst.components.fueled:StartConsuming()

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader:SetOnAccept(OnAccept)

    inst.lv = 1
    inst.level = 0

    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("common/inventory/frosthammer", fn, assets, prefabs)
