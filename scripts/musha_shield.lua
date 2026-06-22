local fns = {}
---护盾配置表
local MUSHA_SHIELD = {
    DURATION = 12, -- 护盾持续 12 秒
    CONF = {          -- 根据等级配置冷却，治疗，伤害
        [1] = { cd = 90, heal = 1, damage = 8 },
        [10] = { cd = 80, heal = 2, damage = 12 },
        [20] = { cd = 70, heal = 3, damage = 16 },
        [30] = { cd = 60, heal = 4, damage = 20 },
    },
    MANA_COST = 30, -- 消耗 30 法力
    RANGE = 10, -- AOE 范围
    DAMAGE = 20, -- AOE 伤害
    ABSORB_MOD = 1, -- 无敌吸收
}

-- 被攻击的反伤伤害配置表
local sparkShieldDamageConfig = {
    [1] = -8,
    [2] = -12,
    [3] = -16,
    [4] = -20
}

local function SparkShieldHeal(inst)
    if not inst.components.health:IsDead() then
        local instLevel = inst.lv
        local regen = 0
        for _, cfg in ipairs(MUSHA_SHIELD.CONF) do
            if instLevel < cfg.heal then
                break
            end
            regen = cfg.heal
        end
        inst.components.health:DoDelta(regen)
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
    end
end

local function OnSparkShield(inst, data, level)
    SparkShieldHeal(inst, data)
    local damage = MUSHA_SHIELD.CONF[level].damage
    if data.attacker and data.attacker.components.health and data.attacker.components.combat then
        data.attacker.components.health:DoDelta(-damage)
        SpawnPrefab("sparks").Transform:SetPosition(data.attacker:GetPosition():Get())
    end
end

-- 生成各个等级的函数
fns.on_sparkshield_1 = function(inst, data)
    OnSparkShield(inst, data, 1)
end
fns.on_sparkshield_2 = function(inst, data)
    OnSparkShield(inst, data, 10)
end
fns.on_sparkshield_3 = function(inst, data)
    OnSparkShield(inst, data, 20)
end
fns.on_sparkshield_4 = function(inst, data)
    OnSparkShield(inst, data, 30)
end

--------------------------------------------------------------------------
-- 工具函数
--------------------------------------------------------------------------
local function GetCooldown(inst)
    local cd = MUSHA_SHIELD.CONF[1].cd
    for lvl, cfg in pairs(MUSHA_SHIELD.CONF) do
        if inst.lv >= lvl then
            cd = cfg.cd
        end
    end
    return cd
end

local function SpawnShieldFx(inst)
    local fx = SpawnPrefab("forcefieldfxx")
    fx.entity:SetParent(inst.entity)

    inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/raise")
    inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")

    local scale = 0.8
    if inst.components.rider and inst.components.rider:IsRiding() then
        scale = 2
    end
    fx.Transform:SetScale(scale, scale, scale)
    fx.Transform:SetPosition(0, 0.2, 0)

    fx:ListenForEvent("blocked", function()
        fx.AnimState:PlayAnimation("hit")
        fx.AnimState:PushAnimation("idle_loop")
    end, inst)

    return fx
end

--------------------------------------------------------------------------
-- 护盾开始
--------------------------------------------------------------------------
local function ShieldStart(inst)
    if not TheWorld.ismastersim then
        return
    end

    if inst.musha_shield_on then
        return
    end

    -- 停止可能存在的旧 timer
    if inst.components.timer:TimerExists("shield_duration") then
        inst.components.timer:StopTimer("shield_duration")
    end

    -- 无敌
    inst.components.health.externalabsorbmodifiers:SetModifier(inst, MUSHA_SHIELD.ABSORB_MOD, "musha_shield")

    inst.musha_shield_on = true
    inst.on_sparkshield = true

    -- 护盾特效
    inst._shield_fx = SpawnShieldFx(inst)

    -- 启动护盾 timer
    inst.components.timer:StartTimer("shield_duration", MUSHA_SHIELD.DURATION)
end

--------------------------------------------------------------------------
-- 护盾结束
--------------------------------------------------------------------------
local function ShieldEnd(inst)
    if not TheWorld.ismastersim then
        return
    end

    -- 移除特效
    if inst._shield_fx and inst._shield_fx:IsValid() then
        inst._shield_fx:kill_fx()
        inst._shield_fx = nil
    end

    --移除周期伤害
    if inst.shield_aoe_attack_task then
        inst.shield_aoe_attack_task:Cancel()
        inst.shield_aoe_attack_task = nil
    end
    --移除被攻击监听
    if inst.shield_attacked_fn then
        inst:RemoveEventCallback("attacked", inst.shield_attacked_fn)
        inst.shield_attacked_fn = nil
    end

    -- 移除无敌
    inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, "musha_shield")

    inst.casting = false
    inst.musha_shield_on = false
    inst.on_sparkshield = false

    -- 启动冷却
    local cd = GetCooldown(inst)
    if inst.components.timer:TimerExists("shield_cooldown") then
        inst.components.timer:StopTimer("shield_cooldown")
    end
    inst.components.timer:StartTimer("shield_cooldown", cd)
    inst.components.talker:Say(string.format(STRINGS.MUSHA_TALK_SHIELD_COOL, cd))
end

--------------------------------------------------------------------------
-- 冷却结束
--------------------------------------------------------------------------
local function ShieldCooldownEnd(inst)
    if not TheWorld.ismastersim then
        return
    end

    inst.musha_shield_on = false
    inst.components.talker:Say(STRINGS.MUSHA_TALK_SHIELD_FULL)
    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
end

--------------------------------------------------------------------------
-- AOE 伤害
--------------------------------------------------------------------------
local function ShieldAOEAttack(inst)
    if not TheWorld.ismastersim then
        return
    end

    -- 自特效
    local self_fx = SpawnPrefab("musha_spin_fx")
    self_fx.entity:AddFollower():FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, MUSHA_SHIELD.RANGE, nil, { "player", "companion", "structure" })

    for _, v in ipairs(ents) do
        if v:IsValid()
                and v.components.health
                and not v.components.health:IsDead()
                and v.components.combat
                and (v.components.combat.target == inst or v:HasTag("monster"))
        then
            -- 伤害
            v.components.combat:GetAttacked(inst, MUSHA_SHIELD.DAMAGE)
            -- 特效
            SpawnPrefab("sparks").Transform:SetPosition(v.Transform:GetWorldPosition())
            local fx = SpawnPrefab("musha_spin_fx")
            fx.entity:AddFollower():FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5
            )
        end
    end
end

--------------------------------------------------------------------------
-- 激活技能
--------------------------------------------------------------------------
local function ShieldActivate(inst)
    if not TheWorld.ismastersim then
        return
    end

    -- 检查状态
    if inst.casting then
        return
    end

    inst.casting = true
    inst.on_sparkshield = true

    -- 开护盾
    ShieldStart(inst)

    -- AOE
    ShieldAOEAttack(inst)
    if not inst.shield_aoe_attack_task then
        inst.shield_aoe_attack_task = inst:DoPeriodicTask(3, ShieldAOEAttack)
    end

    -- 等级映射配置
    local shield_fn
    if inst.lv < 10 then
        shield_fn = fns.on_sparkshield_1
    elseif inst.level < 20 then
        shield_fn = fns.on_sparkshield_2
    elseif inst.level < 30 then
        shield_fn = fns.on_sparkshield_3
    else
        shield_fn = fns.on_sparkshield_4
    end

    -- 开启监听
    if not inst.shield_attacked_fn then
        inst.shield_attacked_fn = shield_fn
        inst:ListenForEvent("attacked", inst.shield_attacked_fn)
    end

    -- 扣蓝
    inst.components.spellpower:DoDelta(-MUSHA_SHIELD.MANA_COST)
end

--------------------------------------------------------------------------
-- 入口函数
--------------------------------------------------------------------------
local function ShieldOnAct(inst)
    if not TheWorld.ismastersim then
        return
    end

    -- 护盾中
    if inst.musha_shield_on then
        return
    end

    if inst.components.health:IsDead() or inst:HasTag("playerghost") then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_OOOOH)
        return
    end

    -- 冷却中或者法力低于30
    local is_return
    if inst.components.timer:TimerExists("shield_cooldown") then
        inst.components.talker:Say(string.format("冷却: %d秒", inst.components.timer:GetTimeLeft("shield_cooldown")))
        is_return = true
    elseif inst.components.spellpower.current < MUSHA_SHIELD.MANA_COST then
        inst.components.talker:Say(string.format("%s\n(%d)", STRINGS.MUSHA_TALK_NEED_SPELLPOWER, MUSHA_SHIELD.MANA_COST))
        is_return = true
    end

    if is_return then
        inst.sg:GoToState(inst.components.rider and inst.components.rider:IsRiding() and "repelled" or "mindcontrolled_pst")
        return
    end

    ShieldActivate(inst)
end

local function TimerDone(inst, data)
    --护盾持续时间
    if data.name == "shield_duration" then
        ShieldEnd(inst)
        -- 护盾冷却时间
    elseif data.name == "shield_cooldown" then
        ShieldCooldownEnd(inst)
    end
end

local function MushaPostInit(inst)
    if not TheWorld.ismastersim then
        return
    end

    inst:ListenForEvent("shieldact", ShieldOnAct)
    inst:ListenForEvent("timerdone", TimerDone)
end
AddPrefabPostInit("musha", MushaPostInit)