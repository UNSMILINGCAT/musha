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

local CFG = {
    LEVEL = {
        MAX = 30,
        EXP_BASE = 5,
        DAMAGE_PER_LEVEL = 5,
        BASE_DAMAGE = 50,
        WORK_EFFICIENCY = 0.3,
        FUEL_RATE = 0.1,
    },

    FREEZE = {
        { lv = 1, chance = 0.42, coldness = 0.7, scale = 1.2 },
        { lv = 10, chance = 0.52, coldness = 0.8, scale = 1.35 },
        { lv = 20, chance = 0.62, coldness = 0.9, scale = 1.5 },
    },
    --攻击召唤小冰霜触手对应的等级和概率
    TENTACLE = {
        { lv = 1, chance = 0.1 },
        { lv = 10, chance = 0.3 },
        { lv = 20, chance = 0.5 },
        { lv = 30, chance = 0.8 }
    },

    DURABILITY = {
        { 0.2, 15 }, { 0.5, 7 }, { 0.7, 3 }, { 1, 2 },
    },

    EXP = {
        NORMAL = { 1, 0.3, 0.2, 0.12 },
        FORGE = { 2, 5, 10, 20, 30 },
    },

    AREA = {
        BOOST = 5,
        NORMAL = 3,
    },

    ICE_SPIKE = {
        COUNT_MIN = 3,
        COUNT_MAX = 5,
    },

    SUMMON = {
        COST = TUNING.SANITY_HUGE,
        COUNT = 5,
        RADIUS_MIN = 3,
        RADIUS_MAX = 8,
        DELAY = 0.33,
    },
}

---通用通过比对下标获取配置函数，第一个参数等级，第二个参数配置表
local function GetIdxConfig(lvl, config)
    local current_cfg

    for _, cfg in pairs(config) do
        if lvl < cfg.lv then
            break
        end
        current_cfg = cfg
    end

    return current_cfg
end

--生成小的冰霜触手
local function SmallTenTacle(inst, pos, num, min, max)
    num = num or 5
    min = min or 3
    max = max or 8
    inst:StartThread(function()
        for _ = 1, num do
            local theta = math.random() * 2 * PI
            local radius = math.random(min, max)

            local result_offset = FindValidPositionByFan(theta, radius, 12, function(offset)
                local pos = pos + offset
                --NOTE: The first search includes invisible entities
                return #TheSim:FindEntities(pos.x, 0, pos.z, 1, nil, { "INLIMBO", "FX" }) <= 0
                        and TheWorld.Map:IsPassableAtPoint(pos:Get())
                        and TheWorld.Map:IsDeployPointClear(pos, nil, 1)
            end)

            if result_offset ~= nil then
                local x, z = pos.x + result_offset.x, pos.z + result_offset.z
                local tentacle = SpawnPrefab("musha_tentacle_frost_small")
                tentacle.Transform:SetPosition(x, 0, z)
                tentacle.sg:GoToState("attack_pre")

                SpawnPrefab("splash").Transform:SetPosition(x, 0, z)
                ShakeAllCameras(CAMERASHAKE.FULL, .2, .02, .25, inst, 40)
            end
            Sleep(.33)
        end
    end)
end

--============================================技能====================================================
--生成小的冰霜触手
local function SpawnSmallTenTacle(inst, pos)
    SmallTenTacle(inst, pos, 1, 1, 2)
end

local function boostFX(inst)
    local owner = inst.components.inventoryitem.owner
    if owner then
        --生成冒霜气的特效
        if not inst.lantern_winter_fx then
            inst.lantern_winter_fx = SpawnPrefab("musha_lantern_winter_fx_held")
            local follower = inst.lantern_winter_fx.entity:AddFollower()
            follower:FollowSymbol(owner.GUID, "swap_object", 1, -350, 1)
        end

        local fx2 = SpawnPrefab("weaponsparks")
        local follower2 = fx2.entity:AddFollower()
        follower2:FollowSymbol(owner.GUID, "swap_object", 1, -350, 1)
    end
end

--------------------------------------------------------------------------
-- 工具函数
--------------------------------------------------------------------------
local function SpawnFollowFx(inst, owner, prefab)
    if not (inst and owner) then
        return
    end
    local fx = SpawnPrefab(prefab)
    if fx then
        fx.entity:AddFollower():FollowSymbol(owner.GUID, "swap_object", 1, -350, 1)
    end
end

--------------------------------------------------------------------------
-- 等级与经验
--------------------------------------------------------------------------
local function CalcExpNeeded(lv)
    return math.pow(lv + 1, 2) * CFG.LEVEL.EXP_BASE
end

local function UpdateLevel(inst)
    local needed = CalcExpNeeded(inst.lv)
    while inst.level >= needed and inst.lv < CFG.LEVEL.MAX do
        inst.lv = inst.lv + 1
        inst.components.fueled.rate = -inst.lv * CFG.LEVEL.FUEL_RATE
        inst.components.tool:SetAction(ACTIONS.HAMMER, 1 + inst.lv * CFG.LEVEL.WORK_EFFICIENCY)
    end
end

local AREAATTACK_MUST_TAGS = { "_combat" }
local must_one_oftags = { "hostile", "locomotor", "monster" }
local excludetags = { "INLIMBO", "musha", "player", "wall", "structure", "companion" }
--------------------------------------------------------------------------
-- 攻击逻辑
--------------------------------------------------------------------------
local function IsValidTarget(guy, attacker)
    if not (guy and attacker and attacker.components.combat) then
        return false
    end
    if not attacker.components.combat:CanTarget(guy) then
        return false
    end
    local leader = guy.components.follower and guy.components.follower.leader
    return not (leader and leader:HasTag("player"))
end

local function DoAreaAttack(inst, attacker, target, range)
    local x, y, z = target.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, range, AREAATTACK_MUST_TAGS, excludetags, must_one_oftags)
    for _, ent in ipairs(ents) do
        if ent ~= target and ent ~= attacker and attacker.components.combat and attacker.components.combat:IsValidTarget(ent) and IsValidTarget(ent, attacker) then
            attacker:PushEvent("onareaattackother", { target = ent, weapon = inst })
            ent.components.combat:GetAttacked(attacker, attacker.components.combat:CalcDamage(ent, inst, attacker.components.combat.areahitdamagepercent), inst)
        end
    end
end

--------------------------------------------------------------------------
-- 装备动画
--------------------------------------------------------------------------
local function SetEquipAnim(inst, owner)
    if inst.components.equippable and inst.components.equippable:IsEquipped() then
        owner = owner or inst.components.inventoryitem.owner
        local bank = "swap_frosthammer"
        if inst.boost and inst.power then
            bank = "swap_frosthammer2"
        end
        owner.AnimState:OverrideSymbol("swap_object", bank, "frosthammer")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end
end

--------------------------------------------------------------------------
-- 锻造系统
--------------------------------------------------------------------------
local function ApplyForgeBonus(inst)
    local forge_levels = { "_5", "_4", "_3", "_2", "_1" }
    local bonuses = CFG.EXP.FORGE

    for i, tag in ipairs(forge_levels) do
        if inst[tag] and inst.level <= 4500 then
            inst.level = inst.level + bonuses[i]
            UpdateLevel(inst)
            break
        end
    end
end

---工作效率
local function SetWork(inst)
    inst.components.tool:OnRemoveFromEntity()
    inst.components.tool:SetAction(ACTIONS.HAMMER, 1 + inst.lv * .3)
end

local function levelexp(inst)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while (inst.level >= cur and inst.lv < 30) do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
        inst.components.fueled.rate = -inst.lv * .1
        SetWork(inst)
        fns:UpGradeGamage(inst)
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. "] \n[MAX]")
    end
end

local function onpreload(inst, data)
    inst.lv = data.lv or 0
    inst.level = data.level or 0
end

local function OnLoad(inst, data)
    fns:UpGradeGamage(inst)
    inst.components.fueled.rate = -inst.lv * .1
    SetWork(inst)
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

function fns:UpGradeGamage(inst)
    if inst.broken then
        inst.components.weapon:SetDamage(1)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    else
        local strLv = inst.lv < 30 and inst.lv or "Max30"
        inst.components.weapon:SetDamage(50 + 5 * inst.lv)
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROSTHAMMER .. "] \n(" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")")
    end
end

local function forgelab(inst, data)
    inst.forge_level = 0
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 5, { "forge_musha" })
        for k, v in pairs(ents) do
            if v ~= nil then
                v.active_forge = true
                if v._5 then
                    inst.forge_level = 5
                elseif v._4 then
                    inst.forge_level = 4
                elseif v._3 then
                    inst.forge_level = 3
                elseif v._2 then
                    inst.forge_level = 2
                elseif v._1 then
                    inst.forge_level = 1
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
        if inst.level <= 4500 then
            local exp = CFG.EXP.FORGE[inst.forge_level] or 1
            inst.level = inst.level + exp
            levelexp(inst)
            inst.components.talker:Say(string.format("%s\n+(%d)\n[%s] %d", STRINGS.MUSHA_TALK_FORGE_LUCKY, exp, STRINGS.MUSHA_ITEM_GROWPOINTS, inst.level))
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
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

local function ManaCostOff(inst)
    inst.power = false
    if inst.lantern_winter_fx then
        inst.lantern_winter_fx:Remove()
        inst.lantern_winter_fx = nil
    end
    if inst.boost then
        inst.components.timer:StartTimer("mana_cost", 3)
    end
end

local function mana_cost(inst)
    local owner = inst.components.inventoryitem.owner

    if not owner then
        return
    end

    local consume = owner.components.spellpower or owner.components.sanity

    if not consume then
        return
    end
    local num = 0
    if owner.components.spellpower then
        num = 2
    else
        num = 10
    end
    if inst.boost and not inst.power and (inst.winter or consume.current and consume.current >= num) then
        inst.power = true
        boostFX(inst)
        if not inst.winter then
            consume:DoDelta(-num)
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    end
end
local TENTACLES_BLOCKED_CANT_TAGS = { "INLIMBO", "FX" }
local function Summoning(staff, _, pos)
    local caster = staff.components.inventoryitem.owner
    local spellpower = caster.components.spellpower
    local sanity = caster.components.sanity

    if spellpower and spellpower.current >= 20 or sanity and sanity.current >= 50 then
        if spellpower and spellpower.current >= 20 then
            spellpower:DoDelta(-20)
        elseif sanity and sanity.current >= 50 then
            sanity:DoDelta(-50)
        end

        caster:StartThread(function()
            for _ = 1, 5 do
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
                    local tentacle = SpawnPrefab("musha_tentacle_frost")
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
    else
        local fail1 = SpawnPrefab("small_puff")
        fail1.Transform:SetPosition(pos.x, pos.y, pos.z)
        caster.components.talker:Say(STRINGS.MUSHA_TALK_CANNOT)
    end
end

local function onattack_FROST(inst, attacker, target)
    local expchance = 0.1

    local fx_scale = inst.boost and 0.45 or 0.3
    local fx2_scale = inst.boost and 0.6 or 0.45
    --生成扩散的范围特效
    local fx = SpawnPrefab("groundpoundring_fx")
    local fx2 = SpawnPrefab("groundpoundring_fx")
    local pos = Vector3(target.Transform:GetWorldPosition())
    fx.Transform:SetScale(fx_scale, fx_scale, fx_scale)
    fx2.Transform:SetScale(fx2_scale, fx2_scale, fx2_scale)
    fx.Transform:SetPosition(pos:Get())
    inst:DoTaskInTime(0.2, function()
        fx2.Transform:SetPosition(pos:Get())
    end)

    if math.random() < expchance and not inst.broken and inst.level <= 4000 then
        inst.level = inst.level + 1
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON .. ":GP+1")
    end

    if inst.broken then
        TakeItem_effect(inst)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    else
        inst.components.fueled:DoDelta(-5)
    end

    if inst.boost then
        if target.components.freezable then
            local coldness = inst.power and 1.65 or 0.15
            target.components.freezable:AddColdness(coldness)
            target.components.freezable:SpawnShatterFX()
        end
        if inst.power then
            SpawnIceFx(inst, target)
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1.0, 2, 1.0)
            fx.Transform:SetPosition(target:GetPosition():Get())
        end
    else
        local cfg = GetIdxConfig(inst.lv, CFG.FREEZE)
        if cfg and target then
            if math.random() < cfg.chance then
                if target.components.freezable then
                    target.components.freezable:AddColdness(cfg.coldness)
                end
                local prefab = "icespike_fx_" .. math.random(1, 4)
                local fx = SpawnPrefab(prefab)
                fx.Transform:SetScale(1, cfg.scale, 1)
                fx.Transform:SetPosition(target:GetPosition():Get())
                if target.components.locomotor and not target:HasTag("structure") then
                    target:AddDebuff("buff_musha_debuff_frozen", "buff_musha_debuff_frozen")
                end
            end
        end
    end

    if inst.power then
        local cfg = GetIdxConfig(inst.lv, CFG.TENTACLE)
        if math.random() <= cfg.chance then
            SpawnSmallTenTacle(inst, pos)
        end
    end

    if inst.boost then
        DoAreaAttack(inst, attacker, target, 5)
    else
        DoAreaAttack(inst, attacker, target, 3)
    end
    ManaCostOff(inst)
end
--------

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
            inst.components.spellcaster:SetSpellFn(Summoning)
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

    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")

    if inst.components.spellcaster then
        inst:RemoveComponent("spellcaster")
    end
end

local function onunequip(inst, owner)
    owner.frost = false
    owner.frosthammer2 = false
    inst.cost_on = false
    fns:UpGradeGamage(inst)

    --取消特效跟随
    if inst.lantern_winter_fx and inst.lantern_winter_fx.Follower then
        inst.lantern_winter_fx.Follower:FollowSymbol(inst.GUID, "frosthammer", 1, -350, 1)
    end

    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

local function onequip(inst, owner)
    owner.frost = true
    owner.frosthammer2 = true
    fns:UpGradeGamage(inst)
    SetEquipAnim(inst, owner)

    if inst.lantern_winter_fx and inst.lantern_winter_fx.Follower then
        inst.lantern_winter_fx.Follower:FollowSymbol(owner.GUID, "swap_object", 1, -350, 1)
    end
end

--关闭
function fns:BoostOff(inst)
    if not inst.boost then
        return
    end
    --改变状态
    inst.boost = false
    ManaCostOff(inst)
    --播放音效
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    --显示装备相关信息
    local musha_weapon_frost = inst.lv <= 10 and "(40C)" or (inst.lv > 10 and inst.lv <= 20 and "(50C)") or "(60C)"
    inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_FROST_PRESERVED .. "] \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_FROST .. musha_weapon_frost .. "\n(" .. STRINGS.MUSHA_WEAPON_FREEZESLOW .. ")")
    SetEquipAnim(inst)
end

local function off_boost(inst, data)
    fns:BoostOff(inst)
    Preserved_Frost(inst)
end

function fns:BoostOn(inst)
    if inst.boost then
        return
    end
    --改变状态
    inst.boost = true
    SetEquipAnim(inst)
    mana_cost(inst)
    SetEquipAnim(inst)
end

local function on_boost(inst)
    fns:BoostOn(inst)
    Release_Frost(inst)
end

local function PercentUsedChange(inst, data)
    local percent = data.percent
    local broken = false
    if percent <= 0 then
        broken = true
    end
    if inst.broken ~= broken then
        inst.broken = broken
        fns:UpGradeGamage(inst)
    end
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

local function TimerDone(inst, data)
    if data.name == "mana_cost" then
        mana_cost(inst)
    end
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

    inst.lv = 1
    inst.level = 0
    inst.boost = false

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/frosthammer.xml"

    inst:AddComponent("tool")
    inst.components.tool:SetAction(ACTIONS.HAMMER)

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("reticule")
    inst.components.reticule.targetfn = yellow_reticuletargetfn
    inst.components.reticule.ease = true

    inst:AddComponent("weapon")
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
    inst.components.fueled.ontakefuelfn = TakeItem
    inst.components.fueled.accepting = true
    inst.components.fueled:StartConsuming()

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader:SetOnAccept(OnAccept)

    inst:AddComponent("timer")

    inst:ListenForEvent("percentusedchange", PercentUsedChange)
    inst:ListenForEvent("levelup", levelexp)
    inst:ListenForEvent("timerdone", TimerDone)

    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("common/inventory/frosthammer", fn, assets, prefabs)
