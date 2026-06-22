local MakePlayerCharacter = require("prefabs/player_common")
local MushaCommands = require("usercommands")
local fns = {}
local assets = {
    Asset("SCRIPT", "scripts/prefabs/player_common.lua"),
    Asset("ANIM", "anim/player_basic.zip"),
    Asset("ANIM", "anim/player_idles_shiver.zip"),
    Asset("ANIM", "anim/player_actions.zip"),
    Asset("ANIM", "anim/player_actions_axe.zip"),
    Asset("ANIM", "anim/player_actions_pickaxe.zip"),
    Asset("ANIM", "anim/player_actions_shovel.zip"),
    Asset("ANIM", "anim/player_actions_blowdart.zip"),
    Asset("ANIM", "anim/player_actions_eat.zip"),
    Asset("ANIM", "anim/player_actions_item.zip"),
    Asset("ANIM", "anim/player_actions_uniqueitem.zip"),
    Asset("ANIM", "anim/player_actions_uniqueitem_2.zip"),
    Asset("ANIM", "anim/player_actions_speargun.zip"),
    Asset("ANIM", "anim/player_actions_telescope.zip"),
    Asset("ANIM", "anim/player_actions_bugnet.zip"),
    Asset("ANIM", "anim/player_actions_fishing.zip"),
    Asset("ANIM", "anim/player_actions_boomerang.zip"),
    Asset("ANIM", "anim/player_bush_hat.zip"),
    Asset("ANIM", "anim/player_attacks.zip"),
    Asset("ANIM", "anim/player_idles.zip"),
    Asset("ANIM", "anim/player_rebirth.zip"),
    Asset("ANIM", "anim/player_jump.zip"),
    Asset("ANIM", "anim/player_amulet_resurrect.zip"),
    Asset("ANIM", "anim/player_teleport.zip"),
    Asset("ANIM", "anim/wilson_fx.zip"),
    Asset("ANIM", "anim/player_one_man_band.zip"),
    Asset("ANIM", "anim/shadow_hands.zip"),

    Asset("SOUND", "sound/sfx.fsb"),
    Asset("SOUND", "sound/wilson.fsb"),
    Asset("ANIM", "anim/beard.zip"),

    Asset("ANIM", "anim/musha_battle.zip"),
    Asset("ANIM", "anim/musha.zip"),
    Asset("ANIM", "anim/musha_normal.zip"),
    Asset("ANIM", "anim/musha_hunger.zip"),
    Asset("ANIM", "anim/ghost_musha_build.zip"),
    Asset("ANIM", "anim/musha_qiya.zip"),
    Asset("ANIM", "anim/musha_qiya_battle.zip"),
    Asset("ANIM", "anim/musha_qiya_berserk.zip"),
}

--- 通用延迟参数0.7
local DELAY_TALK = 0.7  -- 原代码统一的0.7秒延迟

local prefabs = {
}

local start_inv = {
    "glowdust",
    "glowdust",
}

--- 状态枚举
local MUSHA_STRENGTH = {
    --- 饱食度高（≥160），满状态
    FULL = "full",
    ---饱食度低（<160），普通状态
    NORMAL = "normal",
    ---女武神激活状态
    VALKYRIE = "valkyrie",
    ---狂暴状态
    BERSERK = "berserk",
}

--- 各状态基础战斗属性配置（和原代码数值完全一致，没改玩法）
--- 满状态和普通状态的移速则由疲劳值来控制
--- 威尔逊默认攻速0.4
local STRENGTH_STATS_CFG = {
    [MUSHA_STRENGTH.FULL] = {
        walkspeed_mult = 1.2, --移速
        runspeed_mult = 1.2,
        attack_period_base = 0.1, -- 攻速
        fire_resist = 0.75, --火焰抗性，只受75%火焰伤害
        ---区域伤害半径0
        area_damage_range = 0, -- 区域伤害半径
        area_damage_range_frost_hammer = 2, -- 装备冰霜锤区域伤害半径
        area_damage_mult = 0.5, -- 区域伤害倍率
        damage_mult_melee = 1, -- 近战伤害倍率
        damage_mult_ranged = 1, -- 远程伤害倍率
    },
    [MUSHA_STRENGTH.NORMAL] = {
        walkspeed_mult = 1.1, --移速
        runspeed_mult = 1.1,
        attack_period_base = 0.2,
        fire_resist = 0.75,
        area_damage_range = 0,
        area_damage_range_frost_hammer = 2, -- 装备冰霜锤区域伤害半径
        area_damage_mult = 0.5,
        damage_mult_melee = 1,
        damage_mult_ranged = 1,
    },
    [MUSHA_STRENGTH.VALKYRIE] = {
        walkspeed_mult = 1.3, -- 女武神移速
        runspeed_mult = 1.3,
        attack_period_base = 0.05, --女武神攻速
        fire_resist = 0, -- 女武神免疫火焰伤害
        area_damage_range = 0,
        area_damage_range_frost_hammer = 2, -- 装备冰霜锤区域伤害半径
        area_damage_mult = 0.5,
        damage_mult_melee = 1,
        damage_mult_ranged = 1,
    },
    [MUSHA_STRENGTH.BERSERK] = {
        walkspeed_mult = 1.25, -- 狂暴移速
        runspeed_mult = 1.25,
        attack_range = 2, --攻击距离
        attack_period_base = 0.01, --狂暴攻速
        fire_resist = 0, -- 狂暴免疫火焰伤害
        area_damage_range = 2.5, -- 原逻辑：狂暴区域伤害半径
        area_damage_range_frost_hammer = 4, -- 装备冰霜锤区域伤害半径
        area_damage_mult = 0.5,
        damage_mult_melee = 1, -- 这个会被后面的等级伤害倍率覆盖，不影响原逻辑
        damage_mult_ranged = 1,
    },
}
-- 清醒值影响的攻速/移速等修正
local FATIGUE_MOD = {
    [10] = { walkspeed_mult = 0.3, runspeed_mult = 0.3 }, -- 清醒值<10
    [30] = { walkspeed_mult = 0.4, runspeed_mult = 0.4 }, -- 清醒值<30
}
-- Sanity速率配置（把原代码里重复了4遍的五层难度×三时段×温暖状态的逻辑抽成配置）
-- Sanity 速率配置：难度 × 时段 × 温暖状态 × Musha自身状态
local SANITY_DAPPERNESS_CFG = {
    -- =========================
    -- 满饱食状态（FULL）
    -- =========================
    [MUSHA_STRENGTH.FULL] = {
        easy = {
            day = { warm = TUNING.DAPPERNESS_LARGE, cold = TUNING.DAPPERNESS_MED_LARGE },
            dusk = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_TINY },
            night = { warm = 0, cold = -TUNING.DAPPERNESS_TINY },
        },
        normal = {
            day = { warm = TUNING.DAPPERNESS_LARGE, cold = TUNING.DAPPERNESS_MED },
            dusk = { warm = TUNING.DAPPERNESS_TINY, cold = 0 },
            night = { warm = 0, cold = -TUNING.DAPPERNESS_SMALL },
        },
        hard = {
            day = { warm = TUNING.DAPPERNESS_LARGE, cold = TUNING.DAPPERNESS_SMALL },
            dusk = { warm = TUNING.DAPPERNESS_TINY, cold = 0 },
            night = { warm = 0, cold = -TUNING.DAPPERNESS_MED },
        },
    },
    -- =========================
    -- 普通状态（NORMAL）
    -- =========================
    [MUSHA_STRENGTH.NORMAL] = {
        easy = {
            day = { warm = TUNING.DAPPERNESS_MED_LARGE, cold = TUNING.DAPPERNESS_TINY },
            dusk = { warm = TUNING.DAPPERNESS_TINY, cold = 0 },
            night = { warm = 0, cold = -TUNING.DAPPERNESS_SMALL },
        },
        normal = {
            day = { warm = TUNING.DAPPERNESS_MED, cold = 0 },
            dusk = { warm = 0, cold = -TUNING.DAPPERNESS_TINY },
            night = { warm = -TUNING.DAPPERNESS_TINY, cold = -TUNING.DAPPERNESS_MED },
        },
        hard = {
            day = { warm = TUNING.DAPPERNESS_SMALL, cold = 0 },
            dusk = { warm = 0, cold = -TUNING.DAPPERNESS_TINY },
            night = { warm = -TUNING.DAPPERNESS_TINY, cold = -TUNING.DAPPERNESS_MED_LARGE },
        },
    },

    -- =========================
    -- 女武神状态（VALKYRIE）
    -- 原逻辑：女武神状态下 Sanity 基本不波动
    -- =========================
    [MUSHA_STRENGTH.VALKYRIE] = {
        easy = {
            day = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_MED },
            dusk = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_MED },
            night = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_TINY },
        },
        normal = {
            day = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_TINY },
            dusk = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_TINY },
            night = { warm = TUNING.DAPPERNESS_MED, cold = TUNING.DAPPERNESS_TINY },
        },
        hard = {
            day = { warm = TUNING.DAPPERNESS_TINY, cold = 0 },
            dusk = { warm = TUNING.DAPPERNESS_TINY, cold = 0 },
            night = { warm = 0, cold = 0 },
        },
    },

    -- =========================
    -- 狂暴状态（BERSERK）
    -- 原逻辑：狂暴状态下 Sanity 疯狂回复，难度越高回复越慢
    -- =========================
    [MUSHA_STRENGTH.BERSERK] = {
        easy = {
            day = { warm = TUNING.DAPPERNESS_HUGE * 1.3, cold = TUNING.DAPPERNESS_HUGE * 1.3 },
            dusk = { warm = TUNING.DAPPERNESS_HUGE * 1.3, cold = TUNING.DAPPERNESS_HUGE * 1.3 },
            night = { warm = TUNING.DAPPERNESS_HUGE * 1.3, cold = TUNING.DAPPERNESS_HUGE * 1.3 },
        },
        normal = {
            day = { warm = TUNING.DAPPERNESS_HUGE * 1.1, cold = TUNING.DAPPERNESS_HUGE * 1.1 },
            dusk = { warm = TUNING.DAPPERNESS_HUGE * 1.1, cold = TUNING.DAPPERNESS_HUGE * 1.1 },
            night = { warm = TUNING.DAPPERNESS_HUGE * 1.1, cold = TUNING.DAPPERNESS_HUGE * 1.1 },
        },
        hard = {
            day = { warm = TUNING.DAPPERNESS_HUGE, cold = TUNING.DAPPERNESS_HUGE },
            dusk = { warm = TUNING.DAPPERNESS_HUGE, cold = TUNING.DAPPERNESS_HUGE },
            night = { warm = TUNING.DAPPERNESS_HUGE, cold = TUNING.DAPPERNESS_HUGE },
        },
    },
}

---食物经验概率配置
local FOOD_EXP_PROB = {
    LARGE = 0.85, -- 优质食物经验概率（原foodlargechance）
    GOOD = 0.65, -- 良好食物经验概率（原foodgoodchance）
    NORMAL = 0.45, -- 普通食物经验概率（原foodnormalchance）
    TINY = 0.1, -- 劣质食物经验概率（原tynychance）
}

--- 三围回复配置（对应原疲劳/清醒/法力回复数值）
local FOOD_STAT_RECOVER = {
    ---优质食物（原hunger>140/health>35）
    LARGE = {  -- 优质食物（原hunger>140/health>35）
        fatigue = -30, -- 疲劳回复（对接musha_fatigue）
        wakefulness = 50, -- 清醒回复（对接musha_wakefulness）
        spellpower = 5, -- 法力回复（对接musha_spellpower）
    },
    ---良好食物（原hunger>55/health>29/sanity>19）
    GOOD = {
        fatigue = -2,
        wakefulness = 20,
        spellpower = 2,
    },
    ---普通食物（原hunger>24/health>19/sanity>14）
    NORMAL = {  -- 普通食物（原hunger>24/health>19/sanity>14）
        fatigue = -1,
        wakefulness = 10,
        spellpower = 1,
    },
    ---劣质食物
    TINY = {  -- 劣质食物
        spellpower = 1,
    },
}
-- 特殊食物配置（替代原字符串匹配，用标签识别更稳定）
local SPECIAL_FOOD = {
    COFFEE = {  -- 咖啡类（所有带coffee_food标签的食物都生效）
        wakefulness = 8,
        exp = 1,
        talks = {  -- 对应原3条咖啡语音
            STRINGS.MUSHA_TALK_COFFEE_1,
            STRINGS.MUSHA_TALK_COFFEE_2,
            STRINGS.MUSHA_TALK_COFFEE_3,
        },
    },
    MANDRAKE_SOUP = {  -- 曼德拉汤（带mandrakesoup_food标签）
        fatigue = -50,
        wakefulness = 50,
        spellpower = 50,
        exp = 25,
        talk = STRINGS.MUSHA_TALK_FOOD_EXP,
    },
    WORMLIGHT = {  -- 发光浆果（带wormlight_food标签）
        spellpower = 15,
    },
}
-- 口味惩罚配置（对应原厌肉/厌素/公主口味）
local TASTE_PENALTY = {
    MEAT = {  -- 厌肉口味
        sanity = -20,
        health = -3,
        min_health = 5, -- 扣血不低于5点，避免扣死
        talks = {
            unpack(STRINGS.MUSHA_TALK_FOOD_BAD_RANDOM),
            STRINGS.MUSHA_TALK_FOOD_BAD_MEAT,
            GetString("musha", "ANNOUNCE_HATEFOOD"),
        },
    },
    VEGGIE = {  -- 厌素口味
        sanity = -20,
        health = -3,
        min_health = 5,
        talks = {
            unpack(STRINGS.MUSHA_TALK_FOOD_BAD_RANDOM),
            STRINGS.MUSHA_TALK_FOOD_BAD_VEGGIE,
            GetString("musha", "ANNOUNCE_HATEFOOD"),
        },
    },
    PRINCESS_STALE = {  -- 公主口味-变质食物
        talks = {
            STRINGS.MUSHA_TALK_FOOD_OLD_1,
            STRINGS.MUSHA_TALK_FOOD_OLD_2,
            STRINGS.MUSHA_TALK_FOOD_OLD_3,
            GetString("musha", "ANNOUNCE_HATEFOOD"),
        },
    },
    PRINCESS_BUG = {  -- 公主口味-虫类食物（蝴蝶翅膀）
        sanity = -10,
        delay = 0.5, --延迟时间
        talks = {
            STRINGS.MUSHA_TALK_FOOD_BUG_1,
            STRINGS.MUSHA_TALK_FOOD_BUG_2,
            STRINGS.MUSHA_TALK_FOOD_BUG_3,
            GetString("musha", "ANNOUNCE_HATEFOOD"),
        },
    },
    MONSTER = {  -- 怪物食物
        sanity = -5,
        berserk_chance = 0.5, -- 50%概率触发狂暴（原逻辑）
        talks = {
            STRINGS.MUSHA_TALK_FOOD_BAD_2,
            STRINGS.MUSHA_TALK_FOOD_MONSTER_1,
            STRINGS.MUSHA_TALK_FOOD_MONSTER_2,
            GetString("musha", "ANNOUNCE_HATEFOOD"),
        },
    },
}

-- 回血配置表（amount, period）
local REGEN_CFG = {
    NONE = { 0, 0 },
    SPARK = { 1, 1 },
    SLEEP = { 1, 5 },
    TINY = { 1, 12 },
    VALKYRIE = {
        [1] = { 1, 8 },
        [2] = { 1, 8 },
        [3] = { 1, 7 },
        [4] = { 1, 7 },
        [5] = { 1, 6 },
        [6] = { 1, 6 },
        [7] = { 1, 6 },
        [8] = { 1, 6 },
        [9] = { 1, 5 },
        [10] = { 1, 5 },
        [11] = { 1, 5 },
        [12] = { 1, 5 },
        [13] = { 1, 5 },
        [14] = { 1, 4 },
    },
    BERSERK = {
        [1] = { 1, 3 },
        [2] = { 1, 2 },
        [3] = { 1, 1 },
    },
}

-- 法力恢复配置表
local MANA_REGEN_CFG = {
    very_easy = 5,
    easy = 3,
    normal = 2,
    hard = 1,
    hardcore = 1,
    default = 1
}

--------------------------------------------------------------------------
-- 疲劳 debuff 配置表（核心）
--------------------------------------------------------------------------
local TIRED_DEBUFFS = {
    { threshold = 0, prefab = "tired_debuff_90" },
    { threshold = 30, prefab = "tired_debuff_70" },
    { threshold = 60, prefab = "tired_debuff_50" },
    { threshold = 80, prefab = "tired_debuff_30" }, -- >80
}

local function StartTimer(inst, name, time)
    if inst.components.timer:TimerExists(name) then
        return
    end
    inst.components.timer:StartTimer("call_lightning_on", time)
end

---通用通过比对下标获取配置函数，第一个参数等级，第二个参数配置表
local function GetIdxConfig(lvl, config)
    local idx, crt_cfg

    for i, cfg in ipairs(config) do
        if lvl < cfg.lv then
            break
        end
        idx = i
        crt_cfg = cfg
    end

    return idx, crt_cfg
end

--- 获取当前时段：day/dusk/night
local function GetCurrentPhase(inst)
    if TheWorld.state.isday or TheWorld.state.iscaveday then
        return "day"
    elseif TheWorld.state.isdusk or TheWorld.state.iscavedusk then
        return "dusk"
    else
        return "night"
    end
end
--- 更新Musha外观：统一处理皮肤
local function UpdateAnimState(inst, strength_state)

    if inst:HasTag("playerghost") or inst.components.health:IsDead() or inst.AnimState:GetBuild() == "ghost_musha_build" then
        return
    end

    strength_state = strength_state or inst.strength or MUSHA_STRENGTH.FULL
    -- 切皮肤Build
    local skin_map = {
        [MUSHA_STRENGTH.FULL] = musha_skin_state.musha_full,
        [MUSHA_STRENGTH.NORMAL] = musha_skin_state.musha_normal,
        [MUSHA_STRENGTH.VALKYRIE] = musha_skin_state.musha_battle,
        [MUSHA_STRENGTH.BERSERK] = musha_skin_state.musha_berserk,
    }

    local current_build = inst.AnimState:GetBuild()
    local build_name = inst.musha_cos_name or (inst.components.skinner and inst.components.skinner.skin_name)
    local target_build = skin_map[strength_state][build_name]
    if target_build and current_build ~= target_build then
        inst.AnimState:SetBuild(target_build)
    end

    if inst.musha_cos_name and not musha_skin_state.musha_berserk[inst.musha_cos_name] and inst.musha_cos_name ~= inst.AnimState:GetBuild() then
        inst.AnimState:SetBuild(string.gsub(inst.musha_cos_name, "_none", ""))
    end
end
--- 更新Musha音效：统一处理音效
local function UpdateMushaAppearance(inst, strength_state)
    -- 切人物音效
    local sound_map = {
        [MUSHA_STRENGTH.FULL] = "willow",
        [MUSHA_STRENGTH.NORMAL] = "willow",
        [MUSHA_STRENGTH.VALKYRIE] = "willow",
        [MUSHA_STRENGTH.BERSERK] = "wendy",
    }
    inst.soundsname = sound_map[strength_state]
end

--- 计算当前状态以及时段的Sanity速率（核心！原来600行的重复逻辑全在这里）
local function CalcSanityDapperness(inst, strength_state)
    -- 先拿基础难度配置
    local difficulty = "normal"
    if inst.easys then
        difficulty = "easy"
    elseif inst.hards then
        difficulty = "hard"
    end
    --确定当前时段
    local phase = GetCurrentPhase(inst)
    -- 判断是否在温暖状态（篝火/火坑旁）
    local is_warm = inst.warm_on or false
    -- 从配置表取值
    local state_cfg = SANITY_DAPPERNESS_CFG[strength_state]
    if not state_cfg then
        state_cfg = SANITY_DAPPERNESS_CFG[MUSHA_STRENGTH.NORMAL]
    end
    local difficulty_cfg = state_cfg[difficulty]
    local phase_cfg = difficulty_cfg[phase]
    -- 返回最终值
    return is_warm and phase_cfg.warm or phase_cfg.cold
end

--- 统一封装随机说话函数
local function SayRandomLine(inst, str_table)
    if not str_table or #str_table == 0 then
        return -- 静默兜底，不报错
    end
    local line = str_table[math.random(#str_table)]
    inst.components.talker:Say(line)
end

--- 判断是自然满月（排除天体祭坛）
local function IsNaturalFullMoon()
    return TheWorld.state.isfullmoon and not TheWorld.state.isalterawake
end

local function OnNewSGState(inst)
    if not inst.sg:HasStateTag("nomorph") then
        inst:UpdateBloomStage()
    end
end

local YH_CANT_TAGS = { "INLIMBO", "musha", "player", "wall", "houndmound", "structure", "companion" }
local function AreaHitCheck(guy, inst)

    if guy:HasOneOfTags(YH_CANT_TAGS) then
        return
    end

    local leader = guy and guy.components.follower and guy.components.follower.leader or nil
    if leader and leader:HasTag("player") then
        return false
    end

    return true
end

local function UpdateBloomStage(inst, stage)
    --The setters will all check for dirty values, since refreshing bloom
    --stage can potentially get triggered quite often with state changes.

    stage = stage or inst.components.bloomness:GetLevel()
    local is_blooming = inst.components.bloomness.is_blooming

    local isghost = inst:HasTag("playerghost") or inst.sg:HasStateTag("ghostbuild")

    if not isghost and inst.sg:HasStateTag("nomorph") then
        inst._queued_morph = true
        inst:ListenForEvent("newstate", OnNewSGState)
        return
    else
        EnableBeeBeacon(inst, stage > 0)
        EnableFullBloom(inst, stage >= 3)
        SetStatsLevel(inst, stage)
        SetUserFlagLevel(inst, stage)
    end

    if inst._queued_morph then
        inst._queued_morph = false
        inst:RemoveEventCallback("newstate", OnNewSGState)
    end

    local silent = inst._loading or inst.components.health:IsDead() or not inst.entity:IsVisible() or inst.sg:HasStateTag("silentmorph")

    if stage <= 0 then
        inst:RemoveEventCallback("stopghostbuildinstate", OnStopGhostBuildInState)
        inst.overrideskinmode = nil
        if isghost then
            SetSkinType(inst, "ghost_skin", "ghost_wilson_build")
        elseif SetSkinType(inst, "normal_skin", "wilson") and not silent then
            SpawnBloomFX(inst)
        end
    else
        if inst.overrideskinmode == nil and not silent and not isghost then
            inst.components.talker:Say(GetString(inst, "ANNOUNCE_BLOOMING"))
        end
        inst.overrideskinmode = "stage_" .. tostring(stage + 1)
        inst:ListenForEvent("stopghostbuildinstate", OnStopGhostBuildInState)
        if isghost then
            SetSkinType(inst, "ghost_skin", "ghost_wilson_build")
        elseif SetSkinType(inst, inst.overrideskinmode, "wilson") and not silent then
            SpawnBloomFX(inst)
        end
    end
end
local function CalcBloomRateFn(inst, level, is_blooming, fertilizer)
    local season_mult = 1
    if TheWorld.state.season == "spring" then
        if is_blooming then
            season_mult = TUNING.WORMWOOD_SPRING_BLOOM_MOD
        else
            return TUNING.WORMWOOD_SPRING_BLOOMDRAIN_RATE
        end
    elseif TheWorld.state.season == "winter" then
        if is_blooming then
            season_mult = TUNING.WORMWOOD_WINTER_BLOOM_MOD
        else
            return TUNING.WORMWOOD_WINTER_BLOOMDRAIN_RATE
        end
    end

    local rate = (is_blooming and fertilizer > 0) and (season_mult * (1 + fertilizer * TUNING.WORMWOOD_FERTILIZER_RATE_MOD)) or 1
    return rate
end

local function CalcFullBloomDurationFn(inst, value, remaining, full_bloom_duration)
    value = value * TUNING.WORMWOOD_FERTILIZER_BLOOM_TIME_MOD
    return math.min(remaining + value, TUNING.WORMWOOD_BLOOM_FULL_MAX_DURATION)
end

-----------------------------
local function guardian_proc(inst, data)
    if inst.guardian_pop and not inst.components.health:IsDead() and not (inst.sg:HasStateTag("rowing") or inst.sg:HasStateTag("sailing") or inst.sg:HasStateTag("sail") or inst.sg:HasStateTag("row") or inst.sg:HasStateTag("boating") or inst:HasTag("aquatic")) then
        inst.guard_on = true
        inst.count_w = inst.count_w * 0
        local assasin = SpawnPrefab("assasin_wilson")
        local pop = SpawnPrefab("explode_small")
        local drakeangle = math.random(1, 360)
        local offset = FindWalkableOffset(inst:GetPosition(), drakeangle * DEGREES, math.random(2, 8), 30, false, false)
        local x, y, z = inst.Transform:GetWorldPosition()
        pop.Transform:SetScale(1.25, 1.25, 1.25)
        if offset ~= nil then
            assasin.Transform:SetPosition(x + offset.x, y + offset.y, z + offset.z)
        else
            assasin.Transform:SetPosition(inst:GetPosition():Get())
        end
        pop.Transform:SetPosition(assasin:GetPosition():Get())
        SpawnPrefab("statue_transition_2").Transform:SetPosition(assasin:GetPosition():Get())
        if inst.loud_3 then
            SpawnPrefab("lightning").Transform:SetPosition(assasin:GetPosition():Get())
        end
        SpawnPrefab("lightning_blue").Transform:SetPosition(assasin.Transform:GetWorldPosition())
        assasin.components.follower:SetLeader(inst)
        inst:DoTaskInTime(0.5, function()
            SpawnPrefab("lightning2").Transform:SetPosition(assasin:GetPosition():Get())
            inst:DoTaskInTime(0.25, function()
                SpawnPrefab("lightning2").Transform:SetPosition(assasin:GetPosition():Get())
            end)
        end)
        SayRandomLine(inst, STRINGS.MUSHA_TALK_WILSON_RANDOM)
    end

    if not inst.components.health:IsDead() then
        inst.components.health:DoDelta(20)
    end

    local fx = SpawnPrefab("forcefieldfxx")
    inst.SoundEmitter:PlaySound("dontstarve/creatures/chester/pop")
    fx.entity:SetParent(inst.entity)
    fx.Transform:SetScale(0.7, 0.7, 0.7)
    fx.Transform:SetPosition(0, 0.2, 0)
    inst.components.health.externalabsorbmodifiers:SetModifier(inst, 1, "forcefieldfxx")
    local fx_hitanim = function()
        fx.AnimState:PlayAnimation("hit")
        fx.AnimState:PushAnimation("idle_loop")
    end
    fx:ListenForEvent("blocked", fx_hitanim, inst)
    inst:DoTaskInTime(3, function()
        inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, 1, "forcefieldfxx")
        fx:RemoveEventCallback("blocked", fx_hitanim, inst)
        SayRandomLine(inst, STRINGS.MUSHA_TALK_WILSON_MUSHA)
        if inst:IsValid() then
            fx:kill_fx()
            inst:DoTaskInTime(600, function()
                inst.guard_on = false
                inst.guardian_pop = false
            end)
        end
    end)
end

local function guard(inst)
    if inst.components.drownable ~= nil and not inst.components.drownable:IsOverWater() then
        if not inst.no_bodyguard then
            inst.count_w = inst.count_w + 1
            if not inst.berserk and not inst.guard_on and inst.components.health:GetPercent() < .3 and inst.count_w >= 90 and math.random() < .1 then
                inst.guardian_pop = true
                guardian_proc(inst)
            end
        end
    end
end

local function summon_drake(inst, data)

    -- moondrake
    if inst.moondrake_on then
        local drake = SpawnPrefab("moonnutdrake2")
        local drakeangle = math.random(1, 360)
        local offset = FindWalkableOffset(inst:GetPosition(), drakeangle * DEGREES, math.random(2, 8), 30, false, false)
        local x, y, z = inst.Transform:GetWorldPosition()
        if offset ~= nil then
            drake.Transform:SetPosition(x + offset.x, y + offset.y, z + offset.z)
            drake.components.follower:SetLeader(inst)
            inst.components.leader:AddFollower(drake)
            drake.slave = true
            drake.sg:GoToState("enter")
            drake.AnimState:PlayAnimation("enter")
            if drake.components.combat then
                drake.components.combat:SuggestTarget(drake.target)
            end
        end
    end
end

local function light_call(inst, data)

    local x, y, z = inst.Transform:GetWorldPosition()
    local bodyguard = TheSim:FindEntities(x, y, z, 20, { "bodyguard_w" })
    for k, v in pairs(bodyguard) do
        if v.components.follower and not v.components.follower.leader and not inst.components.leader:IsFollower(v) and inst.components.leader:CountFollowers("bodyguard") < 1 then
            inst.components.leader:AddFollower(v)
        end
    end
    local x, y, z = inst.Transform:GetWorldPosition()
    local light1 = TheSim:FindEntities(x, y, z, 20, { "musha_light" })
    for k, v in pairs(light1) do
        if v.components.follower and not v.components.follower.leader and not inst.components.leader:IsFollower(v) and inst.components.leader:CountFollowers("musha_light") < 3 then
            inst.components.leader:AddFollower(v)
        end
    end
    local x, y, z = inst.Transform:GetWorldPosition()
    local light2 = TheSim:FindEntities(x, y, z, 20, { "musha_light2" })
    for k, v in pairs(light2) do
        if v.components.follower and not v.components.follower.leader and not inst.components.leader:IsFollower(v) and inst.components.leader:CountFollowers("musha_light2") < 1 then
            inst.components.leader:AddFollower(v)
        end
    end
end

--------------------------------------------------------------------------

local MAX_TRAIL_VARIATIONS = 7

local function DoTrail(inst)
    if inst._trailtask ~= nil then
        inst._trailtask:Cancel()
    end
end

local BLOOM_CHOICES = {
    ["musha_bulb"] = 0.22,
    ["musha_bulb_double"] = 0.05,
    ["musha_berry"] = 0.03,
    ["apple_berry"] = 0.4,
    ["musha_fern"] = 3,
    ["light_fern"] = 0.6,
    ["green_fern"] = 5.2,

}

local function DoPlantBloom(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    local map = TheWorld.Map
    local offset = FindValidPositionByFan(math.random() * 1 * PI, math.random() * 2, 4, function(offset)
        local x1 = x + offset.x
        local z1 = z + offset.z
        return map:IsPassableAtPoint(x1, 0, z1)
                and map:IsDeployPointClear(Vector3(x1, 0, z1), nil, 1)
                and #TheSim:FindEntities(x1, 0, z1, 2.5, { "stalkerbloom" }) < 4
    end
    )

    if offset ~= nil then
        SpawnPrefab(weighted_random_choice(BLOOM_CHOICES)).Transform:SetPosition(x + offset.x, 0, z + offset.z)
    end
end

local function OnStartBlooming(inst)
    DoTrail(inst)
    inst._bloomtask = inst:DoPeriodicTask(9 * FRAMES, DoPlantBloom, 6 * FRAMES)
end

local function _StartBlooming(inst)
    if inst._bloomtask == nil then
        inst._bloomtask = inst:DoTaskInTime(0, OnStartBlooming)
    end
end

local function ForestOnEntityWake(inst)
    if inst._blooming then
        _StartBlooming(inst)
    end
end

local function ForestOnEntitySleep(inst)
    if inst._bloomtask ~= nil then
        inst._bloomtask:Cancel()
        inst._bloomtask = nil
    end
    if inst._trailtask ~= nil then
        inst._trailtask:Cancel()
        inst._trailtask = nil
    end
end

local function StartBlooming(inst)
    if not inst._blooming then
        inst._blooming = true
        if not inst:IsAsleep() then
            _StartBlooming(inst)
        end
    end
end

local function StopBlooming(inst)
    if inst._blooming then
        inst._blooming = false
        ForestOnEntitySleep(inst)
    end
end

--------------------------------------------------------------------------

local function summon_lighting(inst, data)

    if inst.small_light then
        local spore = SpawnPrefab("musha_spore")
        local drakeangle = math.random(1, 360)
        local offset = FindWalkableOffset(inst:GetPosition(), drakeangle * DEGREES, math.random(2, 8), 30, false, false)
        local x, y, z = inst.Transform:GetWorldPosition()
        if offset ~= nil then
            spore.Transform:SetPosition(x + offset.x, y + offset.y, z + offset.z)
        else
            spore.Transform:SetPosition(inst:GetPosition():Get())
        end
    end
end

local function consume_stamina(inst, data)

    if inst.components.rider:IsRiding() then
        inst.riding_arong = true
    else
        inst.riding_arong = false
    end

    if inst.components.fatigue_sleep.current < 0 then
        inst.components.fatigue_sleep:SetPercent(0)
    end

    if inst.lightaura then
        if TheWorld.state.isday or TheWorld.state.iscaveday then
            inst.components.sanity.dapperness = (TUNING.DAPPERNESS_HUGE * 2)
        elseif TheWorld.state.isdusk or TheWorld.state.iscavedusk then
            inst.components.sanity.dapperness = (TUNING.DAPPERNESS_HUGE)
        elseif TheWorld.state.isnight or TheWorld.state.iscavenight then
            inst.components.sanity.dapperness = (TUNING.DAPPERNESS_LARGE)
        end
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 15, { "moondrake2" })
    for k, v in pairs(ents) do
        if inst.moondrake_on then
            v.inst_in = false
            if v.components.follower and not v.components.follower.leader and not inst.components.leader:IsFollower(v) then
                inst.components.leader:AddFollower(v)
            end
        elseif not inst.moondrake_on and not v.inst_in and not v.slave and inst.components.leader:IsFollower(v) then
            v.inst_in = true
            v.sg:GoToState("exit")
            v.components.follower:SetLeader(nil)
        end
    end
    --sniff
    if inst.treasure < 100 and inst.sg:HasStateTag("moving") then
        if not inst.dsniff then
            inst.dsniff = 0.05
        end
        inst.treasure = math.min(inst.treasure + inst.dsniff, 100)
    end

    if not inst.No_Sleep_Princess then
        --sleep
        if not inst.sleep_on and not inst.tiny_sleep and not inst:HasTag("playerghost") then
            if TheWorld.state.isday and inst.components.stamina_sleep.current > 0 then
                --inst.components.stamina_sleep:DoDelta(-0.01)
            elseif TheWorld.state.isdusk and inst.components.stamina_sleep.current > 0 then
                if not inst.warm_on then
                    inst.components.stamina_sleep:DoDelta(-0.02)
                end
            elseif TheWorld.state.isnight and inst.components.stamina_sleep.current > 0 then
                if inst.warm_on then
                    inst.components.stamina_sleep:DoDelta(-0.01)
                else
                    inst.components.stamina_sleep:DoDelta(-0.05)
                end
            elseif TheWorld.state.iscaveday and inst.components.stamina_sleep.current > 0 then
                --inst.components.stamina_sleep:DoDelta(-0.01)
            elseif TheWorld.state.iscavedusk and inst.components.stamina_sleep.current > 0 then
                if not inst.warm_on then
                    inst.components.stamina_sleep:DoDelta(-0.01)
                end
            elseif TheWorld.state.iscavenight and inst.components.stamina_sleep.current > 0 then
                if not inst.warm_on then
                    inst.components.stamina_sleep:DoDelta(-0.02)
                end
            end
        end
        if not (inst.tiny_sleep or inst.sleep_on) and inst.components.fatigue_sleep.current <= 100 and inst.sg:HasStateTag("attack") then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.05)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.1)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(0.2)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(0.4)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(0.8)
            end
        end
        if not (inst.tiny_sleep or inst.sleep_on) and inst.components.fatigue_sleep.current <= 100 and inst.sg:HasStateTag("moving") and not inst:HasTag("playerghost") then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.01)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.025)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(0.05)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(0.1)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(0.2)
            end
        end
        if not (inst.tiny_sleep or inst.sleep_on) and inst.components.fatigue_sleep.current <= 100 and (inst.sg:HasStateTag("chopping") or inst.sg:HasStateTag("mining") or inst.sg:HasStateTag("hammering") or inst.sg:HasStateTag("digging") or inst.sg:HasStateTag("netting") or inst.sg:HasStateTag("fishing") or inst.sg:HasStateTag("read")) and not inst:HasTag("playerghost") then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.05)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.1)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(0.2)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(0.4)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(0.8)
            end
            if inst.sneak_pang then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SNEAK_UNHIDE)
                inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
                local fx = SpawnPrefab("statue_transition_2")
                fx.entity:SetParent(inst.entity)
                fx.Transform:SetScale(1.2, 1.2, 1.2)
                fx.Transform:SetPosition(0, 0, 0)
                inst.components.sanity:DoDelta(50)
                inst.sneak_pang = false
                inst.sneaka = false
                inst:RemoveTag("notarget")
            end
        end

        if not (inst.tiny_sleep or inst.sleep_on) and inst.components.fatigue_sleep.current > 30 and not inst.sg:HasStateTag("walking") and not inst.sg:HasStateTag("running") and not inst.sg:HasStateTag("moving") and not inst.sg:HasStateTag("attack") and not inst.sg:HasStateTag("chopping") and not inst.sg:HasStateTag("mining") and not inst.sg:HasStateTag("hammering") and not inst.sg:HasStateTag("digging") and not inst.sg:HasStateTag("netting") and not inst.sg:HasStateTag("fishing") and not inst:HasTag("playerghost") then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(-0.2)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(-0.1)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(-0.05)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(-0.025)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(-0.01)
            end
        end
        if not inst.tiny_sleep and not inst.sleep_on then
            if inst.components.fatigue_sleep.current < 25 then
                inst.warnning_tired = false
            elseif inst.components.fatigue_sleep.current >= 100 then
                if not inst.warnning_tired then
                    if math.random() < 0.2 then
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_0)
                    elseif math.random() < 0.2 then
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_2)
                    elseif math.random() < 0.2 then
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_5)
                    elseif math.random() < 0.2 then
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_4)
                    else
                        inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_2)
                    end
                    inst.warnning_tired = true
                    inst:DoTaskInTime(60, function()
                        inst.warnning_tired = false
                    end)
                end
            end
        end

        --[[if inst.tiny_sleep and inst.components.stamina_sleep.current < 100 then
if inst.dsleep_veasy then
inst.components.stamina_sleep:DoDelta(2)
  elseif inst.dsleep_easy then
inst.components.stamina_sleep:DoDelta(1)
  elseif inst.dsleep_normal then
inst.components.stamina_sleep:DoDelta(0.5)
  elseif inst.dsleep_hard then
inst.components.stamina_sleep:DoDelta(0.2)
  elseif inst.dsleep_hardcore then
inst.components.stamina_sleep:DoDelta(0.12)
end
end
if inst.tiny_sleep and inst.components.fatigue_sleep.current > 0 then
inst.components.fatigue_sleep:DoDelta(-1.5)
end ]]
    end

end

local function TreasureSmelling(inst, data)
    if inst.components.playercontroller then
        inst.components.playercontroller:Enable(false)
        inst.components.locomotor:Stop()
        --inst.sg:GoToState("talk")
        --inst.components.health:SetInvincible(true)
        local emote = "cheer"
        if emote ~= nil then
            MushaCommands.RunTextUserCommand(emote, inst, true)
        end
        inst.components.talker:Say(STRINGS.MUSHA_TALK_TREASURE_SMELL .. "\n[(X)]")
        inst:DoTaskInTime(1, function()
            inst.components.playercontroller:Enable(true)
            inst.smelling = true
            inst:DoTaskInTime(2, function()
                --inst.components.health:SetInvincible(false)
            end)
        end)
    end
end

---查找周围6范围内的热源（包括营火、加热器和燃烧的随从）
---@param inst table 玩家实体
---@return boolean 是否存在热源
local function CheckHeatSources(inst)
    local heat_source = FindEntity(inst, 6, function(ent)
        -- 检查是否为营火或加热器（没有燃烧组件或正在燃烧）
        if ent:HasTag("campfire") or ent:HasTag("HASHEATER") or ent:HasTag("yamche") then
            return not ent.components.burnable or ent.components.burnable:IsBurning()
        end
        return false
    end, nil, nil, { "campfire", "HASHEATER", "yamche" })

    return heat_source ~= nil
end

---睡眠与状态综合检测系统（Musha 核心状态机）绑定的周期性任务（0秒执行一次）
local function sleep_test(inst)
    -- ============================================
    --         环境温度检测（热源判定）
    -- ============================================
    --查找周围6范围内的热源（营火或加热器）
    inst.warm_on = CheckHeatSources(inst)
    ---------------- ---------------- -------------
    -- ============================================
    --           睡眠状态强制中断逻辑
    -- ============================================
    if inst.sleep_on or inst.tiny_sleep and not inst:HasTag("playerghost") then
        -- 狂暴状态强制退出
        if inst.fberserk or inst.berserks then
            inst.berserks = false
            inst.fberserk = false
            -- 播放状态转换特效
            SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
        end
        -- 特殊状态清理（女武神/潜行/狂暴等）
        if inst.switch or inst.active_valkyrie or inst.sneaka or inst.sneak_pang then
            inst:RemoveTag("notarget")
            inst.sneaka = false
            inst.sneak_pang = false
            -- 重置发光效果
            if inst.wormlight == nil then
                inst.AnimState:SetBloomEffectHandle("")
            end
            inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
            inst.switch = false
            inst.active_valkyrie = false
        end
    end

    -- ============================================
    --                 移动中断睡眠
    -- ============================================
    if inst.sg:HasStateTag("moving") then
        if inst.sleep_on or inst.tiny_sleep then
            inst.sleep_on = false
            inst.tiny_sleep = false
        end
    end

    -- ============================================
    --          进入睡眠状态处理
    -- ============================================
    if inst.sleep_on then
        inst.sleepcheck = true
        inst.active_valkyrie = false
        inst.components.combat:SetRange(2) -- 睡眠时攻击距离缩短

        if inst.AnimState:AnimDone() then
            inst.sg:AddStateTag("sleeping")
            inst.sg:AddStateTag("busy")
            if inst.warm_on or inst.warm_tent then
                inst.AnimState:PushAnimation("bedroll_sleep_loop", true)
                inst.AnimState:PlayAnimation("bedroll_sleep_loop", true)
            elseif not inst.warm_on then
                if inst.sg:HasStateTag("bedroll") then
                    inst.AnimState:PushAnimation("bedroll_sleep_loop", true)
                    inst.AnimState:PlayAnimation("bedroll_sleep_loop", true)
                else
                    inst.AnimState:PushAnimation("sleep_loop", true)
                    inst.AnimState:PlayAnimation("sleep_loop", true)
                end
            end
            inst.components.inventory:Show()
        end
    end

    if not inst.sleep_on and inst.sleepcheck then
        inst.sleepcheck = false
    end

    --危险判断
    local danger = FindEntity(inst, 10, function(target)
        return (target:HasTag("monster") and not target:HasTag("player") and not inst:HasTag("spiderwhisperer"))
                or (target:HasTag("monster") and not target:HasTag("player") and inst:HasTag("spiderwhisperer") and not target:HasTag("spider"))
                or (target:HasTag("pig") and not target:HasTag("player") and inst:HasTag("spiderwhisperer"))
                or (target.components.combat ~= nil and target.components.combat.target == inst)
    end)

    local hounded = TheWorld.components.hounded
    if hounded ~= nil and (hounded:GetWarning() or hounded:GetAttacking()) then
        danger = true
    end
    if danger then
        inst.sleep_no = true
        inst.danger = true
    elseif not danger then
        inst.sleep_no = false
        inst.danger = false
    end

    if inst.sleep_on and inst.music >= 100 then
        inst.music_check = true
    elseif inst.music < 100 then
        inst.music_check = false
    end

    --smell
    if inst.treasure >= 100 then
        inst.treasure_sniffs = true
        if not inst.smelling and not inst.smelltalking then
            inst.smelltalking = true
            TreasureSmelling(inst)
        end
    elseif inst.treasure < 100 then
        inst.treasure_sniffs = false
        inst.smelling = false
        inst.smelltalking = false
    end
end

local function onsleepheal(inst)

    if inst.AnimState:IsCurrentAnimation("bedroll_sleep_loop") or inst.sg:HasStateTag("tent") then
        if not inst.sleep_on then
            inst.sleep_on = true
            inst.musha_press = false
        end
    elseif inst.AnimState:IsCurrentAnimation("sleep_loop") then
        if not inst.tiny_sleep then
            inst.tiny_sleep = true
            inst.musha_press = false
        end
    end

    if inst.tiny_sleep then
        inst.components.sanity:DoDelta(1)
    end
    if inst.sleep_on then
        inst.components.sanity:DoDelta(2)
        inst.components.health:DoDelta(1)
        if inst.components.temperature ~= nil then
            if inst.sleep_temp_min ~= nil and inst.components.temperature:GetCurrent() < inst.sleep_temp_min then
                inst.components.temperature:SetTemperature(inst.components.temperature:GetCurrent() + 1)
            elseif inst.sleep_temp_max ~= nil and inst.components.temperature:GetCurrent() > inst.sleep_temp_max then
                inst.components.temperature:SetTemperature(inst.components.temperature:GetCurrent() - 1)
            end
        end

    end

    if TheWorld.state.isnight and (inst.sleep_on or inst.tiny_sleep) and inst.LightWatcher:IsInLight() and inst.components.hunger.current <= 0 then
        local random1 = 0.2
        local last = 1
        inst.sleep_on = false
        inst.tiny_sleep = false

        if inst.sg.currentstate.name ~= "death" then
            inst.sg:GoToState("wakeup")
        end

        inst.musha_press = false
        inst.components.talker:Say(STRINGS.MUSHA_TALK_HUNGRY)

    elseif TheWorld.state.isnight and (inst.sleep_on or inst.tiny_sleep) and not inst.LightWatcher:IsInLight() and inst.components.hunger.current > 0 then
        local random1 = 0.2
        local last = 1
        inst.sleep_on = false
        inst.tiny_sleep = false
        inst.sg:GoToState("wakeup")
        inst.musha_press = false
        if math.random() < random1 then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_NEED_LIGHT_1)
        elseif math.random() < random1 then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_NEED_LIGHT_2)
        elseif math.random() < random1 then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_NEED_LIGHT_3)
        elseif math.random() < random1 then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_NEED_LIGHT_4)
        elseif math.random() <= last then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_NEED_LIGHT_5)
        end
        if TheWorld.state.isnight and (inst.sleep_on or inst.tiny_sleep) and inst.sleep_no and not inst.sg:HasStateTag("tent") and inst.components.hunger.current > 0 then
            local random1 = 0.2
            inst.sleep_on = false
            inst.tiny_sleep = false
            inst.sg:GoToState("wakeup")
            inst.musha_press = false
            if math.random() < random1 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DANGER_1)
            elseif math.random() < random1 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DANGER_2)
            elseif math.random() < random1 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DANGER_3)
            elseif math.random() < random1 then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DANGER_4)
            else
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DANGER_5)
            end
        end
    end
end

local function on_fatigue(inst)

    if not inst.No_Sleep_Princess then
        if inst.sleep_no then
            inst:DoTaskInTime(10, function()
                inst.sleep_no = false
            end)
        end

        if (inst.strength == "valkyrie" or inst.active_valkyrie) and not inst.sleep_on and not inst.tiny_sleep then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.1)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.2)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(0.3)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(0.6)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(1.2)
            end
        end
        if (inst.strength == "berserk" or inst.berserk) and not inst.sleep_on and not inst.tiny_sleep then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.1)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.2)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(0.3)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(0.6)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(1.2)
            end
        end
        if inst.sneak_pang then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.1)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.2)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(0.3)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(0.6)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(1.2)
            end
        end
        if inst.on_sparkshield and inst.components.fatigue_sleep.current then
            if inst.dtired_veasy then
                inst.components.fatigue_sleep:DoDelta(0.2)
            elseif inst.dtired_easy then
                inst.components.fatigue_sleep:DoDelta(0.5)
            elseif inst.dtired_normal then
                inst.components.fatigue_sleep:DoDelta(1)
            elseif inst.dtired_hard then
                inst.components.fatigue_sleep:DoDelta(2)
            elseif inst.dtired_hardcore then
                inst.components.fatigue_sleep:DoDelta(3)
            end
        end
        if not (inst.sleep_on or inst.tiny_sleep) then
            --inst.components.sleeper:WakeUp()
        end

        --dizzy
        local dizzy = 0.1
        if inst.components.stamina_sleep.current <= 0 and not inst.dizzy and math.random() < dizzy and not inst:HasTag("playerghost") and not inst.components.health:IsDead() and not (inst.sg:HasStateTag("moving") or inst.sg:HasStateTag("attack")) and not inst.sleep_on and not inst.tiny_sleep then
            inst.dizzy = true
            if math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_0)
            elseif math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_2)
            elseif math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_3)
            elseif math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_5)
            end
            inst:DoTaskInTime(0, function()
                inst:DoTaskInTime(1, function()
                    if not (inst.tiny_sleep or inst.sleep_on) then
                        inst.sg:GoToState("knockout")
                    end
                    inst.tiny_sleep = true
                end)
                inst.sg:AddStateTag("busy")
                inst:DoTaskInTime(60, function()
                    inst.dizzy = false
                end)
            end)
        end
        if inst.components.stamina_sleep.current > 0 and inst.components.stamina_sleep.current <= 25 and not inst.dizzy2 and math.random() < dizzy and not inst:HasTag("playerghost") and not inst.components.health:IsDead() and not (inst.sg:HasStateTag("moving") or inst.sg:HasStateTag("attack")) then
            inst.dizzy2 = true
            if math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_1)
            elseif math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_2)
            elseif math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_5)
            elseif math.random() < dizzy then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_6)
            end
            inst:DoTaskInTime(0, function()
                inst:DoTaskInTime(1, function()
                    if not (inst.tiny_sleep or inst.sleep_on) then
                        if math.random() < 0.5 then
                            inst.sg:GoToState("yawn")
                        else
                            inst.sg:GoToState("powerdown")
                        end
                    end
                end)
                inst.sg:AddStateTag("busy")
                inst:DoTaskInTime(150, function()
                    inst.dizzy2 = false
                end)
            end)
        end
    end
end

--=============================================致命一击======================================================

local CRITICAL_DATA = {
    { lv = 4, skill_lv = 1, prob = 0.1, damage = -8 },
    { lv = 11, skill_lv = 2, prob = 0.12, damage = -12 },
    { lv = 12, skill_lv = 3, prob = 0.14, damage = -16 },
    { lv = 16, skill_lv = 4, prob = 0.14, damage = -20 },
    { lv = 20, skill_lv = 5, prob = 0.16, damage = -24 },
    { lv = 25, skill_lv = 6, prob = 0.18, damage = -28 },
    { lv = 27, skill_lv = 7, prob = 0.2, damage = -32 }
}

function fns:CriticalLevel(inst)
    local idx = GetIdxConfig(inst.lv, CRITICAL_DATA)
    inst.skill_t.critical_level = idx
end

local function OnCritical(inst, data)
    if not (inst.valkyrie or inst.berserk) then
        return
    end
    local critical_data = inst.skill_t.critical_level and CRITICAL_DATA[inst.skill_t.critical_level]
    if critical_data then
        local hitcriticalchance1 = critical_data.prob
        local other = data.target
        if math.random() < hitcriticalchance1 and inst.components.hunger.current > 30 and not other:HasTag("structure") and not other:HasTag("stalkerminion") and not other:HasTag("smashable") and not other:HasTag("alignwall") and not other:HasTag("shadowminion") and other.components.health ~= nil and not other.components.health:IsDead() then
            SpawnPrefab("explode_small").Transform:SetPosition(other:GetPosition():Get())
            inst.SoundEmitter:PlaySound("dontstarve/tentacle/tentacle_emerge")
            other.components.health:DoDelta(critical_data.damage)
        end
    end
end

---致命一击，女武神和狂暴模式启用
local function Critical(inst)
    inst:ListenForEvent("onhitother", OnCritical)
end
--================================================================================================================

--=============================带电护盾，不太理解为什么叫这个名字======================================
--护盾期间被攻击后回血
local SHIELD_DATA = {
    { lv = 2, skill_lv = 1, prob = 0.20, heal = 5 },
    { lv = 6, skill_lv = 2, prob = 0.24, heal = 7 },
    { lv = 10, skill_lv = 3, prob = 0.28, heal = 9 },
    { lv = 15, skill_lv = 4, prob = 0.32, heal = 12 },
    { lv = 21, skill_lv = 5, prob = 0.36, heal = 15 }
}

function fns:ShieldLevel(inst)
    local idx = GetIdxConfig(inst.lv, SHIELD_DATA)
    inst.skill_t.electra_shield_level = idx
end

---带电护盾
local function OnShield(inst)
    local shield_data = inst.skill_t.electra_shield_level and SHIELD_DATA[inst.skill_t.electra_shield_level]
    if shield_data then
        if math.random() < shield_data.prob and inst.components.spellpower.current >= 2 and not inst.components.health:IsDead() then
            local heal_fx = SpawnPrefab("spider_heal_fx")
            heal_fx.Transform:SetScale(.4, .4, .4)
            heal_fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
            local fx2 = SpawnPrefab("mighty_gym_bell_succeed_fx")
            fx2.entity:SetParent(inst.entity)
            fx2.Transform:SetPosition(0, 2.5, 0)
            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            inst:DoTaskInTime(1.8, function()
                if inst.wormlight == nil and not inst.switch then
                    inst.AnimState:ClearBloomEffectHandle()
                end
            end)
            inst.components.health:DoDelta(shield_data.heal)
            inst.components.spellpower:DoDelta(-2)
        end
    end
end

---带电护盾
local function ShieldOn(inst)
    inst:ListenForEvent("attacked", OnShield)
end
--============================================================================
-- 配置表：概率、延时、对应标记、绑定回调
local lightning_activate_cfg = {
    { lv = 5, prob = 0.05, duration = 12, var = "vl1", damage = 5 },
    { lv = 9, prob = 0.05, duration = 11, var = "vl2", damage = 10 },
    { lv = 14, prob = 0.10, duration = 10, var = "vl3", damage = 15, },
    { lv = 18, prob = 0.15, duration = 9, var = "vl4", damage = 20, },
    { lv = 23, prob = 0.10, duration = 8, var = "vl5", damage = 25, },
    { lv = 26, prob = 0.20, duration = 7, var = "vl6", damage = 30, },
    { lv = 28, prob = 0.25, duration = 6, var = "vl7", damage = 35, },
    { lv = 29, prob = 0.30, duration = 5, var = "vl8", damage = 40, },
    { lv = 30, prob = 0.30, duration = 3, var = "vl8", damage = 45, },
}

local CALL_LIGHTINING_DATA = {
    { lv = 1, duration = 10, damage = 10 },
    { lv = 10, duration = 9, damage = 15 },
    { lv = 20, duration = 8, damage = 20 },
    { lv = 30, duration = 7, damage = 25 }
}

local YH_CANT_TAGS = { "INLIMBO", "musha", "player", "wall", "houndmound", "structure", "companion", "rocky", "statue", "smashable", "catcoon", "raindonate", "warg", "FX", "NOCLICK", "NOBLOCK", "CLASSIFIED" }

local FIRST_DELAY = 0.08   -- 第一道最早落地
local INTERVAL = 0.30   -- 两道之间的基本间距（秒）=> 0.20更快/更密，0.40更庄严
local JITTER = 0.12   -- 少量随机浮动，但不打乱顺序（调到0就是严格等距）
--开启女武神时，间歇性随机对附近敌人降下闪电
local function CallLightningOn(inst)

    local _, cfg = GetIdxConfig(inst.lv, CALL_LIGHTINING_DATA)

    if not cfg then
        return
    end

    StartTimer(inst, "call_lightning_on", cfg.duration)

    local x, y, z = inst.Transform:GetWorldPosition()
    local ents = TheSim:FindEntities(x, y, z, 12, nil, YH_CANT_TAGS)

    local targets = {}
    for _, v in ipairs(ents) do
        if v and v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not inst.components.health:IsInvincible() and inst.components.combat then
            table.insert(targets, v)
        end
    end
    --打乱顺序
    for i = #targets, 2, -1 do
        local j = math.random(i)
        targets[i], targets[j] = targets[j], targets[i]
    end

    for k, v in ipairs(targets) do
        -- 第 i 个必然晚于第 i-1 个（最多被 jitter 稍微拉近，但不会翻车）
        local delay = FIRST_DELAY + (k - 1) * INTERVAL + math.random() * JITTER
        inst:DoTaskInTime(delay, function()
            -- 延迟回调里一定要二次校验（目标可能已经无效/死了/离开）
            if not (v and v:IsValid() and v.components.health and not v.components.health:IsDead() and not inst.components.health:IsInvincible()) then
                return
            end

            -- 闪电预制体（建议只用 SetPosition(x,y,z)，别用 Get():Get()）
            SpawnPrefab("lightning").Transform:SetPosition(v:GetPosition():Get())

            v.components.health:DoDelta(-cfg.damage)
            v.components.combat:SuggestTarget(inst)

            if v.sg then
                if v.sg:HasState("electrocute") then
                    v.sg:GoToState("electrocute", { noburn = true })
                elseif v:HasTag("spider") and not v:HasTag("spiderqueen") then
                    v.sg:GoToState("hit_stunlock")
                else
                    v.sg:GoToState("hit")
                end
            end

            v:DoTaskInTime(0.3, function()
                SpawnPrefab("shock_fx").Transform:SetPosition(v:GetPosition():Get())
                v:DoTaskInTime(0.4, function()
                    SpawnPrefab("sparks").Transform:SetPosition(v:GetPosition():Get())
                    local fx_3 = SpawnPrefab("groundpoundring_fx")
                    fx_3.Transform:SetScale(0.3, 0.3, 0.3)
                    fx_3.Transform:SetPosition(v:GetPosition():Get())
                end)

                if v:HasTag("burn") then
                    v.slow = true
                    if not v:HasTag("slow") then
                        v:AddTag("slow")
                    end
                end

                v.burn = false
                v.bloom = false
                if not v:HasTag("lightninggoat") then
                    v.AnimState:ClearBloomEffectHandle()
                end
            end)
        end)
    end
end
--auto shadow lightning strike

-- 等级配置：对应标记名 + 伤害
local hit_lightning_cfg = {
    { var = "vl1", dmg = 5 },
    { var = "vl2", dmg = 10 },
    { var = "vl3", dmg = 15 },
    { var = "vl4", dmg = 20 },
    { var = "vl5", dmg = 25 },
    { var = "vl6", dmg = 30 },
    { var = "vl7", dmg = 35 },
    { var = "vl8", dmg = 40 },
    { var = "vl8", dmg = 45 },
}

-- 通用生成函数
local function CreateHitLightningFunc(idx)
    local cfg = hit_lightning_cfg[idx]
    return function(inst, data)
        local other = data.target
        if not other
                or other:HasTag("stalkerminion")
                or other:HasTag("smashable")
                or other:HasTag("alignwall")
                or other:HasTag("shadowminion")
                or not other.components.health then
            return
        end

        inst[cfg.var] = false
        inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
        local pos = other:GetPosition()

        if not other:HasTag("structure") and not other:HasTag("alignwall") then
            SpawnPrefab("lightning_blue").Transform:SetPosition(pos:Get())
            inst:DoTaskInTime(0.5, function()
                if inst.loud_3 then
                    SpawnPrefab("lightning").Transform:SetPosition(pos:Get())
                end
            end)
            SpawnPrefab("shock_fx").Transform:SetPosition(pos:Get())

            if not other.components.health:IsDead() then
                other.components.health:DoDelta(-cfg.dmg)
            end

            local shocking = SpawnPrefab("musha_spin_fx")
            if shocking then
                shocking.Transform:SetPosition(pos:Get())
                local follower = shocking.entity:AddFollower()
                inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                follower:FollowSymbol(other.GUID, other.components.combat and other.components.combat.hiteffectsymbol, 0, 0, 0)
            end

        elseif other:HasTag("structure") and not other:HasTag("alignwall") then
            SpawnPrefab("lightning_blue").Transform:SetPosition(pos:Get())
            inst:DoTaskInTime(0.5, function()
                if inst.loud_3 then
                    SpawnPrefab("lightning").Transform:SetPosition(pos:Get())
                end
            end)
            SpawnPrefab("shock_fx").Transform:SetPosition(pos:Get())
            SpawnPrefab("collapse_small").Transform:SetPosition(pos:Get())

            if not other.components.health:IsDead() then
                other.components.health:DoDelta(-cfg.dmg)
            end
        end

        inst.components.combat:SetRange(2)
        inst:RemoveEventCallback("onhitother", CreateHitLightningFunc(idx))
    end
end

local function OnHitLightning(inst, data)
    local _, cfg = GetIdxConfig(inst.lv, lightning_activate_cfg)
    if not cfg then
        return
    end

    if not inst.active_valkyrie then
        return
    end

    local other = data.target
    if other and not other:HasTag("stalkerminion") and not other:HasTag("smashable") and not other:HasTag("alignwall") and not other:HasTag("shadowminion") and other.components.health then
        --雷声
        SpawnPrefab("lightning").Transform:SetPosition(other:GetPosition():Get())
        SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())
        other.components.health:DoDelta(-cfg.damage)
        if inst:HasTag("structure") then
            SpawnPrefab("collapse_small").Transform:SetPosition(other:GetPosition():Get())
        else
            local shocking = SpawnPrefab("musha_spin_fx")
            shocking.Transform:SetPosition(other:GetPosition():Get())
            if shocking then
                shocking.entity:AddFollower()
                shocking.Follower:FollowSymbol(other.GUID, other.components.combat.hiteffectsymbol, 0, 0, 0)
            end
        end

        inst.components.combat:SetRange(2)
        inst.on_hitLightnings = false
        inst:RemoveEventCallback("onhitother", OnHitLightning)
    end
end
--远程伤害附带闪电特效特效，但不带有电击伤害
local function Lightnings_level(inst)
    local cond = inst.components.spellpower.current > 0
            and inst.active_valkyrie
            and inst.components.stamina_sleep.current > 0
            and not inst.sneaka

    if not cond then
        return
    end
    -- 消耗魔力 + 打标记
    inst.components.spellpower:DoDelta(-1)
    inst.on_hitLightnings = true

    -- 生成跟随特效
    inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
    local shocking = SpawnPrefab("musha_spin_fx")
    shocking.Transform:SetPosition(inst:GetPosition():Get())
    if shocking then
        shocking.entity:AddFollower()
        shocking.Follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0)
    end
    -- 电火花
    SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())

    -- 挂载事件 + 限时解锁
    inst:ListenForEvent("onhitother", OnHitLightning)
    --设置攻击距离
    inst.components.combat:SetRange(9, 11)
end

--adds on shield

local function Call_lightining_attack(inst, data)
    local other = data.target
    if other and not other:HasTag("stalkerminion") and not other:HasTag("smashable") and not other:HasTag("alignwall") and not other:HasTag("shadowminion") and other.components.health then
        local hitcall = 0.06

        if other and math.random() < hitcall and other and other.components.health ~= nil and not other.components.health:IsDead() and not other:HasTag("burn") and not other:HasTag("structure") and not other:HasTag("groundspike") and not other:HasTag("stalkerminion") and other.components.locomotor and inst.components.sanity.current >= 10 then
            other:AddTag("burn")
            SpawnPrefab("sparks").Transform:SetPosition(other:GetPosition():Get())
        end
    end
end

local function Call_lightining_check(inst, data)
    if inst.level >= 10 then
        local x, y, z = inst.Transform:GetWorldPosition()
        local burn = TheSim:FindEntities(x, y, z, 40, { "burn" })
        for i, v in ipairs(burn) do
            if v.components.health ~= nil and not v.components.health:IsDead() then
                if not v.bloom then
                    if not v.shocked then
                        v.shocked = true
                        local debuff_0 = SpawnPrefab("debuff_short_0")
                        debuff_0.Transform:SetPosition(v:GetPosition():Get())
                        if debuff_0 then
                            local follower = debuff_0.entity:AddFollower()
                            if not v:HasTag("cavedweller") then
                                follower:FollowSymbol(v.GUID, v.components.combat and v.components.combat.hiteffectsymbol, 0, -50, 0.5)
                            else
                                follower:FollowSymbol(v.GUID, "body", 0, -50, 0.5)
                            end
                        end
                        v:DoTaskInTime(7, function()
                            debuff_0:Remove()
                            v.shocked = false
                        end)
                    end

                    local shocking = SpawnPrefab("musha_spin_fx")
                    shocking.Transform:SetPosition(v:GetPosition():Get())
                    if shocking and not v.bloom then
                        local follower = shocking.entity:AddFollower()
                        follower:FollowSymbol(v.GUID, v.components.combat and v.components.combat.hiteffectsymbol, 0, 0, 0)
                    end
                    v.bloom = true
                    --v:DoTaskInTime(1, function() if v.bloom then v.AnimState:SetBloomEffectHandle( "shaders/anim.ksh" ) end end)
                    --v:DoTaskInTime(3, function() if v.bloom then v.AnimState:SetBloomEffectHandle( "" ) end end)
                    v:DoTaskInTime(15, function()
                        if v.bloom then
                            v:RemoveTag("burn")
                            v.bloom = false
                        end
                    end)
                end
            end
        end
    end

end

local function Call_lightining_debuff(inst, data)
    local x, y, z = inst.Transform:GetWorldPosition()
    local slow = TheSim:FindEntities(x, y, z, 25, { "slow" })
    for i, v in ipairs(slow) do
        if v.bloom then
            v.AnimState:SetBloomEffectHandle("")
            v.bloom = false
        end
        if v.components.health ~= nil and not v.components.health:IsDead() and v.components.locomotor and not v:HasTag("wet") then
            if v:HasTag("giant") or v:HasTag("epic") then
                v.components.locomotor.groundspeedmultiplier = 0.2
            else
                v.components.locomotor.groundspeedmultiplier = 0.05
            end
        end
    end
    local x, y, z = inst.Transform:GetWorldPosition()
    local slow_poison = TheSim:FindEntities(x, y, z, 25, { "slow_poison" })
    for i, v in ipairs(slow_poison) do
        if v.components.health ~= nil and not v.components.health:IsDead() and v.components.locomotor and not v:HasTag("wet") and not v:HasTag("slow") then
            if v:HasTag("giant") or v:HasTag("epic") then
                v.components.locomotor.groundspeedmultiplier = 0.45
            else
                v.components.locomotor.groundspeedmultiplier = 0.15
            end
        end
    end
    local x, y, z = inst.Transform:GetWorldPosition()
    local slow_frozen = TheSim:FindEntities(x, y, z, 15, { "slow_frozen" })
    for i, v in ipairs(slow_frozen) do
        if v.components.health ~= nil and not v.components.health:IsDead() and v.components.locomotor and not v:HasTag("wet") and not v:HasTag("slow") and not v:HasTag("slow_poison") then
            if v:HasTag("giant") or v:HasTag("epic") then
                v.components.locomotor.groundspeedmultiplier = 0.45
            else
                v.components.locomotor.groundspeedmultiplier = 0.15
            end
        end
    end

end

------------------
local ONFRAMESHIELDCFG = {
    { lv = 8, damage = 10 },
    { lv = 13, damage = 20 },
    { lv = 17, damage = 30 },
    { lv = 22, damage = 40 }
}
local function On_frameshield(inst, data)
    local _, cfg = GetIdxConfig(inst.lv, ONFRAMESHIELDCFG)
    if not cfg then
        return
    end

    if data.attacker and data.attacker.components.burnable and data.attacker.components.health ~= nil and data.attacker.components.burnable and not data.attacker:HasTag("thorny") and not data.attacker:HasTag("shadowcreature") and not data.attacker:HasTag("antlion") and not data.attacker.burn then
        data.attacker.components.health:DoDelta(-cfg.damage)
        data.attacker.components.burnable:Ignite()
    end
    if data.attacker and data.attacker.components.burnable and data.attacker.components.burnable:IsBurning() and not data.attacker:HasTag("buzzard") then
        data.attacker.components.burnable:Extinguish()
    end
    if data.attacker then
        data.attacker.burn = true
    end
end

local function frameshield_1(inst)
    if not inst.valkyrie_armor_1 then
        inst.valkyrie_armor_1 = true
    end
end
local function frameshield_2(inst)
    if not inst.valkyrie_armor_2 then
        inst.valkyrie_armor_1 = false
        inst.valkyrie_armor_2 = true
    end
end
local function frameshield_3(inst)
    if not inst.valkyrie_armor_3 then
        inst.valkyrie_armor_2 = false
        inst.valkyrie_armor_3 = true
    end
end
local function frameshield_4(inst)
    if not inst.valkyrie_armor_4 then
        inst.valkyrie_armor_3 = false
        inst.valkyrie_armor_4 = true
    end
end

local function flameshield_active(inst)
    if inst.valkyrie_turn and inst.valkyrie_armor_1 then
        inst:ListenForEvent("attacked", On_frameshield)
    end
    if inst.valkyrie_turn and inst.valkyrie_armor_2 then
        inst:ListenForEvent("attacked", On_frameshield)
    end
    if inst.valkyrie_turn and inst.valkyrie_armor_3 then
        inst:ListenForEvent("attacked", On_frameshield)
    end
    if inst.valkyrie_turn and inst.valkyrie_armor_4 then
        inst:ListenForEvent("attacked", On_frameshield)
    end

end

---女武神闪电
local function on_Valkyrie_all(inst)
    --带电攻击
    if inst.active_valkyrie and inst.switch then
        if not inst.components.electricattacks then
            inst:AddComponent("electricattacks")
        end
        inst.components.electricattacks:AddSource("active_valkyrie_switch")
    elseif inst.components.electricattacks then
        inst.components.electricattacks:RemoveSource("active_valkyrie_switch")
    end

    if inst.active_valkyrie then
        local _, cfg = GetIdxConfig(inst.lv, CALL_LIGHTINING_DATA)
        if cfg then
            StartTimer(inst, "call_lightning_on", cfg.duration)
        end
    else
        inst.components.timer:StopTimer("call_lightning_on")
    end

    --开启女武神的远程闪电攻击
    if inst.active_valkyrie and not inst.components.timer:TimerExists("on_hitLightnings") and inst.components.stamina_sleep.current > 0 and not inst:HasTag("playerghost") then
        local _, cfg = GetIdxConfig(inst.lv, lightning_activate_cfg)
        if cfg then
            inst.components.timer:StartTimer("on_hitLightnings", cfg.duration)
        end
    end

    if inst.on_Valkyrie_1 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_2 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_3 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_1(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_4 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_1(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_5 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_2(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_6 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_2(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_7 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_3(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_8 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_3(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_9 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_4(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_10 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_4(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_11 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_4(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_12 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_4(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_13 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_4(inst)
        inst.valkyrie_turn = true
    elseif inst.on_Valkyrie_14 and inst.active_valkyrie and inst.components.stamina_sleep.current > 0 and not inst.components.health:IsDead() then
        frameshield_4(inst)
        inst.valkyrie_turn = true
    end

    --不是女武神状态重置相关标志
    if not inst.active_valkyrie then
        --这个标志是表示在女武神状态下主动开启了带电远程闪电攻击
        inst.switch = false
        --被动的远程闪电，但是不带电击伤害
        inst.on_hitLightnings = false
        inst.components.timer:StopTimer("on_hitLightnings")
    end

    --睡眠低于20自动解除女武神模式
    if inst.components.stamina_sleep.current < 20 then
        if inst.active_valkyrie then
            inst.active_valkyrie = false
            inst.components.combat:SetRange(2)
        end
        inst.valkyrie_turn = false
    end
end

local function Valkyrie_level_1(inst)
    inst.on_Valkyrie_1 = true
    inst.valkyrie_level = 1
end
local function Valkyrie_level_2(inst)
    inst.on_Valkyrie_2 = true
    inst.on_Valkyrie_1 = false
    inst.valkyrie_level = 2
end
local function Valkyrie_level_3(inst)
    inst.on_Valkyrie_3 = true
    inst.on_Valkyrie_2 = false
    inst.valkyrie_level = 3
end
local function Valkyrie_level_4(inst)
    inst.on_Valkyrie_4 = true
    inst.on_Valkyrie_3 = false
    inst.valkyrie_level = 4
end
local function Valkyrie_level_5(inst)
    inst.on_Valkyrie_5 = true
    inst.on_Valkyrie_4 = false
    inst.valkyrie_level = 5
end
local function Valkyrie_level_6(inst)
    inst.on_Valkyrie_6 = true
    inst.on_Valkyrie_5 = false
    inst.valkyrie_level = 6
end
local function Valkyrie_level_7(inst)
    inst.on_Valkyrie_7 = true
    inst.on_Valkyrie_6 = false
    inst.valkyrie_level = 7
end
local function Valkyrie_level_8(inst)
    inst.on_Valkyrie_8 = true
    inst.on_Valkyrie_7 = false
    inst.valkyrie_level = 8
end
local function Valkyrie_level_9(inst)
    inst.on_Valkyrie_9 = true
    inst.on_Valkyrie_8 = false
    inst.valkyrie_level = 9
end
local function Valkyrie_level_10(inst)
    inst.on_Valkyrie_10 = true
    inst.on_Valkyrie_9 = false
    inst.valkyrie_level = 10
end
local function Valkyrie_level_11(inst)
    inst.on_Valkyrie_11 = true
    inst.on_Valkyrie_10 = false
    inst.valkyrie_level = 11
end
local function Valkyrie_level_12(inst)
    inst.on_Valkyrie_12 = true
    inst.on_Valkyrie_11 = false
    inst.valkyrie_level = 12
end
local function Valkyrie_level_13(inst)
    inst.on_Valkyrie_13 = true
    inst.on_Valkyrie_12 = false
    inst.valkyrie_level = 13
end
local function Valkyrie_level_14(inst)
    inst.on_Valkyrie_14 = true
    inst.on_Valkyrie_13 = false
    inst.valkyrie_level = 14
end


--berserk
local function OnHitfreeze(inst, data)
    local hitfreeze = .1
    local other = data.target
    if other and not other:HasTag("stalkerminion") and not other:HasTag("smashable") and not other:HasTag("alignwall") and not other:HasTag("shadowminion") and other.components.health then
        if inst.components.hunger.current < 30 then
            if other and math.random() < hitfreeze and other.components.freezable then
                other.components.freezable:AddColdness(0.1)
                -- other.components.freezable:SpawnShatterFX()
            end
            if other.components.burnable and other.components.burnable:IsBurning() and not other:HasTag("buzzard") then
                other.components.burnable:Extinguish()
            end
        end
    end
end

local function berserk_hit(inst, data)
    if not inst.berserk then
        inst.components.combat:SetRange(2)
    end
    inst.f_attack = false
    if inst.berserk then
        local other = data.target
        if not other:HasTag("smashable") and not other:HasTag("structure") and not other:HasTag("alignwall") and not other:HasTag("shadowminion") then
            local fx = SpawnPrefab("groundpoundring_fx")
            local fx2 = SpawnPrefab("small_puff")

            if other then
                --fx.entity:SetParent(other.entity)
                fx.Transform:SetScale(0.45, 0.45, 0.45)
                fx2.Transform:SetScale(0.6, 0.6, 0.6)
                --fx.Transform:SetPosition(0, 0, 0)
                fx.Transform:SetPosition(other:GetPosition():Get())
                fx2.Transform:SetPosition(other:GetPosition():Get())
                --SpawnPrefab("groundpoundring_fx").Transform:SetPosition(other:GetPosition():Get())

                ----inst:RemoveEventCallback("onhitother", berserk_hit)
            end
        end
    end
end
--月圆狂暴以及离开月圆解除狂暴
local function moon_berserk(inst)
    if not TheWorld.state.isfullmoon and not inst:HasTag("playerghost") then
        if inst.fberserk or inst.berserk then
            inst.berserk = false
            inst.fberserk = false
            SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
        end
        if inst.changed_moon then
            inst.changed_moon = false
            inst.components.locomotor:Stop()
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_4)
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
            inst:DoTaskInTime(0.5, function()
                if not (inst.tiny_sleep or inst.sleep_on) then
                    inst.sg:GoToState("knockout")
                end
                inst.tiny_sleep = true
            end)
        end
    elseif TheWorld.state.isfullmoon and not inst.valkyrie and not inst.sleep_on and not inst.tiny_sleep then
        if not inst.berserk then
            inst.berserk = true
            SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
        end
        --判断是自然满月（排除天体祭坛）
        if not inst.changed_moon and IsNaturalFullMoon() then
            inst.changed_moon = true
        end
    end
end

local function berserk_countdown(inst)

end
---DoPeriodicTask(1)
local function berserk_changer(inst)
    if TheWorld.state.isnight and TheWorld.state.isfullmoon and not inst.tiny_sleep and not inst.sleep_on then
        if not inst.berserk then
            if IsNaturalFullMoon() then
                inst.changed_moon = true
            end
            inst.fullmoon = true
            inst.berserks = true
            if not inst:HasTag("playerghost") then
            end
        end
    elseif not TheWorld.state.isnight or not TheWorld.state.isfullmoon then
        if inst.berserk then
            inst:DoTaskInTime(2, function()
                inst.fullmoon = false
                inst.berserks = false
                if not inst:HasTag("playerghost") and not inst.fberserk then
                    if inst.components.hunger.current >= 160 then
                    elseif inst.components.hunger.current < 160 then
                    end
                end
            end)
        end
    end
end

---force berserk强制狂暴
local function force_berserk(inst)
    if inst.berserk_on then
        if not inst.fberserk and not inst.berserk then
            SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
            inst.components.talker:Say("..feel my power..")
            inst.fberserk = true
            StartTimer(inst, "fberserk_duration", 300)
        end
    end
end

-- ====================== 【全局配置区 统一修改所有数值】 ======================
-- musha血量倍率配置
local DIFF_MULTIPLY = {
    easy = { base = 94, multi = 6 },
    normal = { base = 75, multi = 5 },
    hard = { base = 68, multi = 2 },
    hardcore = { base = 49, multi = 1 },
}
--- 伤害倍率分段
---@field lv number 等级
---@field val number 伤害倍率
local DMG_MULTI_CFG = {
    { lv = 1880, val = 1.5 },
    { lv = 7000, val = 2 }
}

--- 等级配置表
---@field exp_threshold number 当前等级所需经验
---@field tip string 升级弹窗文本
---@field setters function 赋值/执行函数列表，统一处理技能解锁
local LEVEL_UNLOCK_CFG = {
    {
        lv = 1,
        exp_threshold = 0,
        death_exp = 1,
        base = {
            easy = 100,
            normal = 80,
            hard = 70,
            hardcore = 50,
        },
    },
    {
        lv = 2,
        exp_threshold = 10,
        death_exp = 3,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "2\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_E_SHIELD .. "\nLV 1/5",
    },
    {
        lv = 3,
        exp_threshold = 20,
        death_exp = 6,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "3\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_POWER .. ": 1/4 \n" .. STRINGS.MUSHA_T_SKILL_VALKYRIE .. ": 1/2",
        setters = function(inst)
            Valkyrie_level_1(inst)
        end
    },
    {
        lv = 4,
        exp_threshold = 30,
        death_exp = 9,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "4\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. ": 1/7\n" .. STRINGS.MUSHA_T_SKILL_V_POWER .. ": 1/4 \n" .. STRINGS.MUSHA_T_SKILL_VALKYRIE .. ": 1/2",
        setters = function(inst)
            Valkyrie_level_1(inst)
        end
    },
    {
        lv = 5,
        exp_threshold = 50,
        death_exp = 12,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "5\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 1/8",
        setters = function(inst)
            Valkyrie_level_2(inst)
        end
    },
    {
        lv = 6,
        exp_threshold = 80,
        death_exp = 16,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "6\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_E_SHIELD .. "\nLV 2/5",
        setters = function(inst)
            Valkyrie_level_2(inst)
        end
    },
    {
        lv = 7,
        exp_threshold = 130,
        death_exp = 20,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "7\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_B_ARMOR .. "\nLV 1/2",
        setters = function(inst)
            Valkyrie_level_2(inst)
            --狂暴护甲
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 8,
        exp_threshold = 200,
        death_exp = 24,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "8\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_ARMOR .. "\nLV 1/4",
        setters = function(inst)
            Valkyrie_level_3(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 9,
        exp_threshold = 340,
        death_exp = 28,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "9\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 2/8",
        setters = function(inst)
            Valkyrie_level_4(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 10,
        exp_threshold = 430,
        death_exp = 32,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "10\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_E_SHIELD .. "\nLV 3/5 \n" .. STRINGS.MUSHA_T_SKILL_UP_ACTIVE,
        setters = function(inst)
            Valkyrie_level_4(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 11,
        exp_threshold = 530,
        death_exp = 37,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "11\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. "\nLV 2/7",
        setters = function(inst)
            Valkyrie_level_4(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 12,
        exp_threshold = 640,
        death_exp = 42,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "12\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. "\nLV 3/7",
        setters = function(inst)
            Valkyrie_level_4(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 13,
        exp_threshold = 760,
        death_exp = 47,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "13\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_ARMOR .. "\nLV 2/4",
        setters = function(inst)
            Valkyrie_level_5(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 14,
        exp_threshold = 890,
        death_exp = 52,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "14\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 3/8",
        setters = function(inst)
            Valkyrie_level_6(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 15,
        exp_threshold = 1030,
        death_exp = 57,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "15\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_E_SHIELD .. "\nLV 4/5",
        setters = function(inst)
            Valkyrie_level_6(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 16,
        exp_threshold = 1180,
        death_exp = 63,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "16\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. "\nLV 4/7",
        setters = function(inst)
            Valkyrie_level_6(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 17,
        exp_threshold = 1340,
        death_exp = 69,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "17\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_ARMOR .. "\nLV 3/4",
        setters = function(inst)
            Valkyrie_level_7(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 18,
        exp_threshold = 1600,
        death_exp = 75,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "18\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 4/8",
        setters = function(inst)
            Valkyrie_level_8(inst)
            inst.berserk_a_1 = true
        end
    },
    {
        lv = 19,
        exp_threshold = 1700,
        death_exp = 81,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "19\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_B_ARMOR .. "\nLV 2/2",
        setters = function(inst)
            Valkyrie_level_8(inst)
            inst.berserk_a_2 = true
        end
    },
    {
        lv = 20,
        exp_threshold = 1900,
        death_exp = 87,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "20\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. "\nLV 5/7\n" .. STRINGS.MUSHA_T_SKILL_UP_ACTIVE,
        setters = function(inst)
            Valkyrie_level_8(inst)
            inst.berserk_a_2 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 21,
        exp_threshold = 2100,
        death_exp = 94,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "21\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_E_SHIELD .. "\nLV 5/5",
        setters = function(inst)
            Valkyrie_level_8(inst)
            inst.berserk_a_2 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 22,
        exp_threshold = 2300,
        death_exp = 111,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "22\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_ARMOR .. "\nLV 4/4",
        setters = function(inst)
            Valkyrie_level_9(inst)
            inst.berserk_a_2 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 23,
        exp_threshold = 2500,
        death_exp = 118,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "23\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 5/8",
        setters = function(inst)
            Valkyrie_level_10(inst)
            inst.berserk_a_2 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 24,
        exp_threshold = 3000,
        death_exp = 125,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "24\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_BERSERK .. "\nLV 2/2",
        setters = function(inst)
            Valkyrie_level_10(inst)
            inst.berserk_a_3 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 25,
        exp_threshold = 3500,
        death_exp = 132,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "25\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. "\nLV 6/7",
        setters = function(inst)
            Valkyrie_level_10(inst)
            inst.berserk_a_3 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 26,
        exp_threshold = 4000,
        death_exp = 140,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "26\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 6/8",
        setters = function(inst)
            Valkyrie_level_11(inst)
            inst.berserk_a_3 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 27,
        exp_threshold = 4500,
        death_exp = 150,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "27\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_CRITICAL .. "\nLV 7/7",
        setters = function(inst)
            Valkyrie_level_11(inst)
            inst.berserk_a_3 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 28,
        exp_threshold = 5000,
        death_exp = 160,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "28\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 7/8",
        setters = function(inst)
            Valkyrie_level_12(inst)
            inst.berserk_a_3 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 29,
        exp_threshold = 6000,
        death_exp = 170,
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "29\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_V_LIGHTNING .. "\nLV 4/4",
        setters = function(inst)
            Valkyrie_level_13(inst)
            inst.berserk_a_3 = true
            --1.5倍伤害
            inst._damageMultiplier2 = 1.5
        end
    },
    {
        lv = 30,
        exp_threshold = 8000,
        death_exp = 200,
        base = {
            easy = 300,
            normal = 250,
            hard = 150,
            hardcore = 80,
        },
        tip = STRINGS.MUSHA_LEVEL_LEVEL .. "30\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_DOUBLE .. "\n" .. STRINGS.MUSHA_T_SKILL_UNLOCK .. STRINGS.MUSHA_T_SKILL_VALKYRIE .. " \nLV 2/2\n" .. STRINGS.MUSHA_T_SKILL_UP_ACTIVE,
        setters = function(inst)
            Valkyrie_level_14(inst)
            inst.berserk_a_3 = true
            --双倍伤害
            inst._damageMultiplier2 = 2
        end
    },
}

-- ====================== 【工具函数 抽离重复计算逻辑】 ======================
-- 根据等级匹配解锁配置
local function GetLevelConfig(lvl)
    local idx = 1
    local crt_cfg = LEVEL_UNLOCK_CFG[idx]

    for i, cfg in ipairs(LEVEL_UNLOCK_CFG) do
        if lvl < cfg.exp_threshold then
            break
        end
        idx = i
        crt_cfg = cfg
    end

    return idx, crt_cfg
end

-- 计算难度倍率
local function GetDiffMultiply(inst)
    if inst.musha_difficult_status then
        return DIFF_MULTIPLY[inst.musha_difficult_status]
    end
    return DIFF_MULTIPLY.normal
end

--- 更新血量、理智上限
local function UpdateMaxStats(inst, lv)
    local config = GetDiffMultiply(inst)
    local level_conf = LEVEL_UNLOCK_CFG[lv]
    --对应等级的血量和脑残，基础值是一样的
    local conf_base = level_conf and level_conf.base
    local max_health = inst.components.health.maxhealth
    local sanity_max = inst.components.sanity.max
    local a = max_health - inst.musha_health_bonus
    local b = sanity_max - inst.musha_sanity_bonus
    --如果对应的等级有指定三围值，就直接使用，没有则按照算法进行计算
    if conf_base and inst.musha_difficult_status then
        local base = conf_base[inst.musha_difficult_status]
        inst.musha_health_bonus = base - a
        inst.musha_sanity_bonus = base - b
    else
        inst.musha_health_bonus = lv * config.multi
        inst.musha_sanity_bonus = lv * config.multi
    end
    inst.components.health.maxhealth = math.ceil(a + inst.musha_health_bonus)
    inst.musha_sanity_bonus = inst.musha_sanity_bonus + math.max(0, (inst.level - 8000) * 0.01)
    inst.components.sanity.max = math.ceil(b + inst.musha_sanity_bonus)
end

--- 播放升级音效统一封装
local function PlayLevelUpSfx(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/cookingpot_finish", "snd")
    inst.SoundEmitter:PlaySound("dontstarve/wilson/equip_item_gold")
end

-- ====================== 等级相关，包含计算经验，升级 ======================
--升级，只有当等级变化才会调用
function fns:LevelUp(inst)
    local cfg = LEVEL_UNLOCK_CFG[inst.lv]
    --升级语音
    inst.components.talker:Say(cfg.tip)
    --升级音效
    PlayLevelUpSfx(inst)
    -- 更新血量、理智上限
    UpdateMaxStats(inst, inst.lv)
    --==================刷新技能===============
    --刷新带电护盾等级
    fns:ShieldLevel(inst)
    --刷新致命一击等级
    fns:CriticalLevel(inst)
    --发送升级事件
    inst:PushEvent("levelup")
end
--计算经验
local function LevelExp(inst)
    local current_large_lvl = inst.level

    -- 经验提示台词（等级≤8000显示）
    if inst.level <= 8000 then
        inst.components.talker:Say(STRINGS.MUSHA_LEVEL_EXP .. "\n" .. current_large_lvl)
    end

    -- 获取当前等级对应的解锁配置
    local lv, unlock_cfg = GetLevelConfig(current_large_lvl)


    -- 执行本等级段固定技能逻辑
    if type(unlock_cfg.setters) == "function" then
        unlock_cfg.setters(inst)
    end

    -- 仅首次到达该等级弹窗提示+音效
    if inst.lv ~= lv then
        inst.lv = lv
        fns:LevelUp(inst)
    end

    -- 当等级大30时，剩余经验可以按比例转换成精神值，需要每次获取到经验都更新理智上限
    if inst.lv >= 30 then
        UpdateMaxStats(inst, lv)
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

local tynychance = 0.1
local largechance = 0.75
local foodnormalchance = 0.45
local foodgoodchance = 0.65
local foodlargechance = 0.85

---在指定世界坐标生成瓦丝格丽尔灵魂特效（Wathgrithr Spirit）
---@param inst table 触发该函数的实体实例（通常为 Musha 角色自身，可用于后续扩展）
---@param x number 生成位置的 X 轴世界坐标
---@param y number 生成位置的 Y 轴世界坐标（高度层）
---@param z number 生成位置的 Z 轴世界坐标
---@param scale number 特效模型的缩放比例（1.0 为原始尺寸，<1 缩小，>1 放大）
---@usage
local function spawnspirit(inst, x, y, z, scale)
    local fx = SpawnPrefab("wathgrithr_spirit")
    fx.Transform:SetPosition(x, y, z)
    fx.Transform:SetScale(scale, scale, scale)
end

local smallScale = 0.5
local medScale = 0.7
local largeScale = 1.1
local function onkilll(inst, data)
    local victim = data.victim
    if IsValidVictim(victim) then
        local level = 0
        local delta = victim.components.combat.defaultdamage * 0.5
        if math.random() < largechance then
            level = level + 1
            inst.components.sanity:DoDelta(delta)
            local time = victim.components.health.destroytime or 2
            local x, y, z = victim.Transform:GetWorldPosition()
            local scale = (victim:HasTag("smallcreature") and smallScale)
                    or (victim:HasTag("largecreature") and largeScale)
                    or medScale
            inst:DoTaskInTime(time, spawnspirit, x, y, z, scale)
            if math.random() < 0.15 and (victim:HasTag("hound") or victim:HasTag("prey") or victim:HasTag("spider")) and victim.components.combat then
                inst:DoTaskInTime(1, function()
                    SpawnPrefab("musha_spore").Transform:SetPosition(victim:GetPosition():Get())
                end)
            end
        end

        if (victim:HasTag("epic") or victim:HasTag("deerclops") or victim:HasTag("bearger")
                or victim:HasTag("moose") or victim:HasTag("dragonfly")) and victim.components.combat then
            local delta = victim.components.combat.defaultdamage * 0.1
            inst.components.sanity:DoDelta(delta)
            local time = victim.components.health.destroytime or 2
            local x, y, z = victim.Transform:GetWorldPosition()
            local scale = (victim:HasTag("smallcreature") and smallScale)
                    or (victim:HasTag("largecreature") and largeScale)
                    or medScale
            inst:DoTaskInTime(time, spawnspirit, x, y, z, scale)
        end

        if level ~= 0 then
            inst.level = inst.level + level
            LevelExp(inst)
        end
    end
end

--- 统一延迟说话（替代所有重复的DoTaskInTime+Say）
---@param lines
---@param delay number 延迟时间
local function DelayTalk(inst, lines, delay)
    inst:DoTaskInTime(delay or DELAY_TALK, function()
        SayRandomLine(inst, lines)
    end)
end
---判断是否跳过疲劳回复（对接之前的disable_sleep_mechanics开关）
local function ShouldSkipFatigueRecover(inst)
    return inst.disable_sleep_mechanics  -- 原No_Sleep_Princess，建议改名更清晰
end
--- 计算食物经验（对接之前的等级/难度系统，不硬编码）
local function CalcFoodExp(inst, base_exp, prob)
    -- 没roll中概率直接返回0
    if math.random() > prob then
        return 0
    end
    -- 对接难度系统：easy加20%，hardcore减20%（和之前等级配置的规则统一）
    local diff_mod = 1
    if inst.difficulty_mode == "easy" then
        diff_mod = 1.2
    elseif inst.difficulty_mode == "hardcore" then
        diff_mod = 0.8
    end
    -- 对接等级系统：经验不超过当前等级剩余需求（避免溢出）
    local cur_stage = GetCurrentStage(inst)
    local exp_needed = cur_stage.exp_threshold - inst.level
    local final_exp = math.floor(base_exp * diff_mod)
    return math.min(final_exp, exp_needed)
end
--- 通用进食惩罚逻辑（替代厌口味/公主口味的重复扣血扣San逻辑）
local function ApplyFoodPenalty(inst, cfg)
    inst.sg:GoToState("refuseeat")
    inst.components.sanity:DoDelta(cfg.sanity or 0)
    if cfg.health and inst.components.health.currenthealth > cfg.min_health then
        inst.components.health:DoDelta(cfg.health)
    end
end

-- 特殊食物识别（替代原字符串匹配）
local function GetSpecialFoodCfg(food)
    if food:HasTag("coffee_food") then
        return SPECIAL_FOOD.COFFEE
    elseif food:HasTag("mandrakesoup_food") then
        return SPECIAL_FOOD.MANDRAKE_SOUP
    elseif food:HasTag("wormlight_food") then
        return SPECIAL_FOOD.WORMLIGHT
    end
end

--- 设置的讨厌食物,不受狂暴，咖啡因苹果，蝴蝶影响
local function GetTastePenaltyCfg(inst, food)
    if inst.berserk or food:HasTag("green_fruit") or food.prefab == "butterflywings" or food.prefab == "glowdust" then
        return
    end
    local edible = food.components.edible
    if inst.dis_taste and edible.foodtype == inst.dis_taste then
        return TASTE_PENALTY[inst.dis_taste]
    end
end

---吃食物回调函数
local function OnEat(inst, food)
    if inst == nil or food == nil then
        return
    end

    if inst.components.health and inst.components.health:IsDead() then
        return
    end

    --得到的经验值
    local level = 0
    --咖啡
    if string.find(tostring(food), "coffe") then
        SayRandomLine(inst, STRINGS.MUSHA_TALK_COFFEE_RANDOM)
        inst.components.stamina_sleep:DoDelta(8)
        level = level + 1
    else
        --曼德拉汤
        if food.prefab == "mandrakesoup" or food.nameoverride == "mandrakesoup" then
            inst.components.fatigue_sleep:DoDelta(-50)
            inst.components.stamina_sleep:DoDelta(50)
            inst.components.spellpower:DoDelta(50)
            level = level + 25
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FOOD_EXP)
        elseif food.prefab == "wormlight" then
            inst.components.spellpower:DoDelta(15)
        elseif food.components.edible.hungervalue > 140 or food.components.edible.healthvalue > 35 then
            if not inst.No_Sleep_Princess and inst.components.fatigue_sleep.current >= 0 then
                inst.components.fatigue_sleep:DoDelta(-30)
            end
            if food.components.edible and math.random() < foodlargechance then
                level = level + 1
            end
        elseif food.components.edible.hungervalue > 55 or food.components.edible.healthvalue > 29 or food.components.edible.sanityvalue > 19 then
            if not inst.No_Sleep_Princess and inst.components.fatigue_sleep.current >= 0 then
                inst.components.fatigue_sleep:DoDelta(-2)
            end
            if food.components.edible and math.random() < foodgoodchance then
                level = level + 1
            end
        elseif food.components.edible.hungervalue > 24 or food.components.edible.healthvalue > 19 or food.components.edible.sanityvalue > 14 then
            if not inst.No_Sleep_Princess and inst.components.fatigue_sleep.current >= 0 then
                inst.components.fatigue_sleep:DoDelta(-1)
            end
            if food.components.edible and math.random() < foodnormalchance then
                level = level + 1
            end
        else
            if food.components.edible and math.random() < tynychance then
                level = level + 1
            end
        end
    end

    --讨厌的食物,排除狂暴状态，咖啡因苹果
    local taste_cfg = GetTastePenaltyCfg(inst, food)
    if taste_cfg then
        DelayTalk(inst, taste_cfg.talks)
        ApplyFoodPenalty(inst, taste_cfg)
    end
    if inst.dis_taste and not inst.berserk then
        if food.components.edible and (inst.dis_taste == "MEAT" and food.components.edible.foodtype == "VEGGIE") or (inst.dis_taste == "VEGGIE" and food.components.edible.foodtype == "MEAT") then
            local a = food.components.edible.foodtype == "VEGGIE" and 5 or 2
            if food.components.edible.hungervalue >= 25 then
                inst.components.hunger:DoDelta(a)
            else
                inst.components.hunger:DoDelta(1)
            end
        end
    end
    MushDebugInfo("OnEat", "berserk: ", inst.berserk, "fberserk: ", inst.fberserk)
    --讨厌的食物，排除狂暴状态，怪物肉等
    if food.components.edible and not inst.berserk and not inst.fberserk then
        local taste_cfg1
        if string.find(tostring(food), "monster") then
            taste_cfg1 = TASTE_PENALTY.MONSTER
            MushDebugInfo("OnEat", "MONSTER", "taste_cfg1: ", taste_cfg1, "talks", taste_cfg1.talks)
        elseif food.prefab == "butterflywings" then
            taste_cfg1 = TASTE_PENALTY.PRINCESS_BUG
            MushDebugInfo("OnEat", "PRINCESS_BUG", "taste_cfg1: ", taste_cfg1, "talks", taste_cfg1.talks)
        elseif food:HasTag("stale") or food:HasTag("spoiled") then
            taste_cfg1 = TASTE_PENALTY.PRINCESS_STALE
            MushDebugInfo("OnEat", "PRINCESS_STALE", "taste_cfg1: ", taste_cfg1, "talks", taste_cfg1.talks)
        end
        if taste_cfg1 then
            inst:DoTaskInTime(taste_cfg1.delay or DELAY_TALK, function()
                MushDebugInfo("OnEat", "taste_cfg1: ", taste_cfg1.talks)
                SayRandomLine(inst, taste_cfg1.talks)
                inst.sg:GoToState("refuseeat")
                if taste_cfg1.sanity then
                    inst.components.sanity:DoDelta(taste_cfg1.sanity)
                end
            end)

            if taste_cfg1.berserk_chance and math.random() < taste_cfg1.berserk_chance then
                force_berserk(inst)
            end
        end
    end
    inst.level = inst.level + level
    LevelExp(inst)
end

--- 统一更新战斗属性：把原phasechange里散在4个状态分支里的移速/攻速/伤害/抗性等逻辑全部收拢到这里
--- 后续调战斗数值只需要改STRENGTH_STATS_CFG配置表，不用碰逻辑代码
local function UpdateCombatStats(inst, strength_state)
    -- 取当前状态的战斗基础配置，对应之前定义的STRENGTH_STATS_CFG
    local cfg = STRENGTH_STATS_CFG[strength_state]
    -- 设置移速
    inst.components.locomotor.walkspeed = TUNING.WILSON_WALK_SPEED * cfg.walkspeed_mult
    inst.components.locomotor.runspeed = TUNING.WILSON_RUN_SPEED * cfg.runspeed_mult
    -- 设置攻速
    inst.components.combat:SetAttackPeriod(cfg.attack_period_base)
    -- 设置攻击距离：狂暴状态攻击距离2
    if cfg.attack_range then
        inst.components.combat:SetRange(cfg.attack_range)
    end
    -- 设置区域伤害：装备冰霜锤时，其它状态都是2，狂暴状态有4码的范围伤害，不装备冰霜锤狂暴是2，其他状态是0
    local weapon = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    if weapon and weapon:HasTag("frost_hammer") and not weapon.boost then
        inst.components.combat:SetAreaDamage(cfg.area_damage_range_frost_hammer, cfg.area_damage_mult, AreaHitCheck)
    else
        inst.components.combat:SetAreaDamage(cfg.area_damage_range, cfg.area_damage_mult, AreaHitCheck)
    end

    -- 设置火焰抗性：满状态/普通状态0.75火焰伤害，女武神/狂暴状态免疫火焰伤害
    inst.components.health.fire_damage_scale = cfg.fire_resist
    -- 设置伤害倍率：区分远程/近战，同时叠加等级倍率（满级双倍伤害的_damageMultiplier2逻辑保留）
    local weapon = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
    if weapon and (weapon:HasTag("range_weapon") or weapon:HasTag("bowm") or weapon:HasTag("blowdart") or weapon:HasTag("ranged") or weapon:HasTag("projectile") or weapon:HasTag("thrown")) then
        -- 远程武器用远程伤害倍率
        inst.components.combat.damagemultiplier = inst._damagemultiplier_range or 1
    elseif weapon and not (weapon:HasTag("range_weapon") or weapon:HasTag("bowm") or weapon:HasTag("blowdart") or weapon:HasTag("ranged") or weapon:HasTag("projectile") or weapon:HasTag("thrown")) then
        inst.components.combat.damagemultiplier = (inst._damagemultiplier and inst._damagemultiplier or 1) * (inst._damageMultiplier2 and inst._damageMultiplier2 or 1)
        -- 近战武器叠加基础倍率和等级倍率（满级双倍）
        local level_dmg_mult = inst._damageMultiplier2 or 1
        inst.components.combat.damagemultiplier = (inst._damagemultiplier or 1) * level_dmg_mult
    else
        inst.components.combat.damagemultiplier = 0.5
    end
end

---饥饿监听回调函数
local function hungrycheck(inst, data)
    if inst.strength == "full" then
        inst.components.hunger:SetRate(TUNING.WILSON_HUNGER_RATE * 1.1)
    elseif inst.strength == "normal" then
        inst.components.hunger:SetRate(TUNING.WILSON_HUNGER_RATE * 1.0)
    elseif inst.strength == "valkyrie" then
        inst.components.hunger:SetRate(TUNING.WILSON_HUNGER_RATE * 1.4)
    elseif inst.strength == "hunger" then
        inst.components.hunger:SetRate(TUNING.WILSON_HUNGER_RATE * 1.4)

    end
end
---更新状态
local function UpdateStrength(inst, new_strength)
    UpdateAnimState(inst, new_strength)
    -- 状态没变就直接返回，避免重复更新
    if inst.strength == new_strength then
        return
    end
    inst.strength = new_strength
    UpdateMushaAppearance(inst, new_strength)
    UpdateCombatStats(inst, new_strength)
    -- 清理旧状态的残留效果，比如女武神带电、狂暴护甲监听
    if inst.components.electricattacks then
        inst.components.electricattacks:RemoveSource(inst)
    end
    inst:RemoveEventCallback("attacked", On_frameshield)
    -- 激活新状态的专属效果
    if new_strength == MUSHA_STRENGTH.VALKYRIE then
        if not inst.components.electricattacks then
            inst:AddComponent("electricattacks")
        end
        inst.components.electricattacks:AddSource(inst)
        flameshield_active(inst)
    elseif new_strength == MUSHA_STRENGTH.BERSERK then
        if inst.berserk_a_1 then
            frameshield_1(inst)
        elseif inst.berserk_a_2 then
            frameshield_2(inst)
        elseif inst.berserk_a_3 then
            frameshield_3(inst)
        end
    end

    if inst.strength == "full" then
        inst.berserk = false
        inst.valkyrie = false
        inst.normal = true
        inst.valkyrie_turn = false
        inst.switch = false
        inst.berserk_armor_1 = false
        inst.berserk_armor_2 = false
        inst.berserk_armor_3 = false
    end
    if inst.strength == "normal" then
        inst.berserk = false
        inst.valkyrie = false
        inst.normal = true
        inst.valkyrie_turn = false
        inst.switch = false
        inst.berserk_armor_1 = false
        inst.berserk_armor_2 = false
        inst.berserk_armor_3 = false
    end
    if inst.strength == "valkyrie" then
        inst.berserk = false
        inst.valkyrie = true
        inst.normal = false
        inst.berserk_armor_1 = false
        inst.berserk_armor_2 = false
        inst.berserk_armor_3 = false
    end
    if inst.strength == "berserk" then
        inst.berserk = true
        inst.valkyrie = false
        inst.normal = false
        inst.active_valkyrie = false
        inst.switch = false
        inst.valkyrie_turn = false
        if inst.berserk_a_1 then
            inst.berserk_armor_1 = true
        elseif inst.berserk_a_2 then
            inst.berserk_a_1 = false
            inst.berserk_armor_2 = true
        elseif inst.berserk_a_3 then
            inst.berserk_a_2 = false
            inst.berserk_armor_3 = true
        end
    end
end

--- 核心状态切换函数：只做状态判定和分发，不做具体逻辑
--- 状态无变化时直接返回，减少不必要的性能开销
---inst:DoPeriodicTask(0, phasechange)
local function phasechange(inst)

    --3级
    if inst.lv >= 3 then
        --是否已女武神技能掌握
        inst.valkyrie_on = true
    else
        inst.valkyrie_on = false
    end
    --7级
    if inst.lv >= 7 then
        --是否已学习狂暴技能
        inst.berserk_on = true
    else
        inst.berserk_on = false
    end

    -- 先判定当前应该进入的状态
    -- 狂暴的优先级高于女武神
    local new_strength = MUSHA_STRENGTH.NORMAL
    local hunger = inst.components.hunger.current
    local stamina = inst.components.stamina_sleep.current
    if inst.berserk or inst.fberserk then
        new_strength = MUSHA_STRENGTH.BERSERK
        inst.active_valkyrie = false
        inst.switch = false
    elseif inst.active_valkyrie and stamina >= 20 then
        new_strength = MUSHA_STRENGTH.VALKYRIE
    elseif hunger >= 160 then
        new_strength = MUSHA_STRENGTH.FULL
    end

    UpdateStrength(inst, new_strength)
    --根据状态和时段更新san的速率
    if not inst.lightaura then
        inst.components.sanity.dapperness = CalcSanityDapperness(inst, new_strength)
    end

    if inst.tiny_sleep or inst.sleep_on then
        inst.music_armor = true
        inst.sleepbuff = true
        inst:ShowHUD(true)
    elseif not (inst.tiny_sleep or inst.sleep_on) then
        inst.sleepbuff = false
    elseif not (inst.tiny_sleep or inst.sleep_on) and not inst.nsleep then
        inst.music_armor = false
    end

    if inst.music_armor then
        if inst.components.hunger ~= nil and inst.components.hunger.current > 0 then
            inst.components.health.externalabsorbmodifiers:SetModifier(inst, 1, "music_armor")
            inst.remove_shield = false
        end
    else
        inst.remove_shield = true
    end

    if inst.remove_shield then
        inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, "music_armor")
    end
end

local function music_start(inst)
    if not inst.SoundEmitter:PlayingSound("mushamusic") then
        local epicfight1 = "dontstarve/music/music_epicfight"
        local epicfight2 = "dontstarve/music/music_epicfight_winter"
        local epicfight3 = "dontstarve_DLC001/music/music_epicfight_spring"
        local epicfight4 = "dontstarve_DLC001/music/music_epicfight_summer"
        local danger1 = "dontstarve/music/music_danger"
        local danger2 = "dontstarve/music/music_danger_winter"
        local danger3 = "dontstarve_DLC001/music/music_danger_spring"
        local danger4 = "dontstarve_DLC001/music/music_danger_summer"
        local moonbase1 = "dontstarve/music/music_epicfight_moonbase"
        local moonbase2 = "dontstarve/music/music_epicfight_moonbase_b"
        local toadstool = "dontstarve/music/music_epicfight_toadboss"
        local beequeen = "dontstarve/music/music_epicfight_4"
        local dragonfly = "dontstarve/music/music_epicfight_3"
        local shadowchess = "dontstarve/music/music_epicfight_ruins"
        local klaus = "dontstarve/music/music_epicfight_5a"
        local klaus2 = "dontstarve/music/music_epicfight_5b"
        local antlion = "dontstarve/music/music_epicfight_antlion"
        local stalker = "dontstarve/music/music_epicfight_stalker"
        local stalker2 = "dontstarve/music/music_epicfight_stalker_b"
        local default = "dontstarve/music/music_epicfight_ruins"

        if math.random() < 0.15 then
            inst.SoundEmitter:PlaySound("dontstarve/music/music_hoedown", "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 1")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(stalker, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 2")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(stalker2, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 3")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(antlion, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 4")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(epicfight1, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 5")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(epicfight2, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 6")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(epicfight3, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 7")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(epicfight4, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 8")
        elseif math.random() < 0.1 then
            inst.SoundEmitter:PlaySound(danger1, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 9")
        elseif math.random() < 0.1 then
            inst.SoundEmitter:PlaySound(danger2, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 10")
        elseif math.random() < 0.1 then
            inst.SoundEmitter:PlaySound(danger3, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 11")
        elseif math.random() < 0.1 then
            inst.SoundEmitter:PlaySound(danger4, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 12")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(moonbase1, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 13")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(moonbase2, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 14")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(toadstool, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 15")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(beequeen, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 16")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(dragonfly, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 17")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(shadowchess, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 18")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(klaus, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 19")
        elseif math.random() < 0.2 then
            inst.SoundEmitter:PlaySound(klaus2, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 20")
        else
            inst.SoundEmitter:PlaySound(default, "mushamusic")
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC .. " 24")
        end

    end
end

local function TimerDone(inst, data)
    --免疫伤害冷却
    if data.name == "forcefield" then
        local field_check = SpawnPrefab("field_check")
        field_check.entity:SetParent(inst.entity)
        field_check.Follower:FollowSymbol(inst.GUID, "headbase", -5, -300, -0.5)
    elseif data.name == "fberserk_duration" then
        if inst.fberserk then
            inst.fberserk = false
            inst.berserk = false
            inst.components.locomotor:Stop()
            inst.components.talker:Say(STRINGS.MUSHA_TALK_SLEEP_DIZZY_4)
            SpawnPrefab("statue_transition").Transform:SetPosition(inst:GetPosition():Get())
            SpawnPrefab("statue_transition_2").Transform:SetPosition(inst:GetPosition():Get())
            inst:DoTaskInTime(0.5, function()
                if not (inst.tiny_sleep or inst.sleep_on) then
                    inst.sg:GoToState("knockout")
                end
                inst.tiny_sleep = true
            end)
        end
    elseif data.name == "call_lightning_on" then
        CallLightningOn(inst)
    elseif data.name == "on_hitLightnings" then
        Lightnings_level(inst)
    end
end

local function DoEffects(pet)
    local x, y, z = pet.Transform:GetWorldPosition()
    SpawnPrefab("shadow_despawn").Transform:SetPosition(x, y, z)
    SpawnPrefab("statue_transition_2").Transform:SetPosition(x, y, z)
end

local function KillPet(pet)
    if pet.components.health then
        pet.components.health:Kill()

    end
end

local function OnSpawnPet(inst, pet)
    if pet:HasTag("shadowminion") then
        --Delayed in case we need to relocate for migration spawning
        pet:DoTaskInTime(0, DoEffects)

        if not (inst.components.health:IsDead() or inst:HasTag("playerghost")) then
            inst.components.sanity:AddSanityPenalty(pet, TUNING.SHADOWWAXWELL_SANITY_PENALTY[string.upper(pet.prefab)])
            inst:ListenForEvent("onremove", inst._onpetlost, pet)
            if not pet:HasTag("shadowmusha") and pet.components.skinner then
                pet.components.skinner:CopySkinsFromPlayer(inst)
            end
        elseif pet._killtask == nil then
            pet._killtask = pet:DoTaskInTime(math.random(), KillPet)
        end
    elseif inst._OnSpawnPet ~= nil then
        inst:_OnSpawnPet(pet)
    end
end

local function OnDespawnPet(inst, pet)
    if pet:HasTag("shadowminion") then
        DoEffects(pet)
        pet:Remove()
    elseif inst._OnDespawnPet ~= nil then
        inst:_OnDespawnPet(pet)
    end
end

local function ondeath(inst)
    for k, v in pairs(inst.components.petleash:GetPets()) do
        if v:HasTag("shadowminion") and v._killtask == nil then
            v._killtask = v:DoTaskInTime(math.random(), KillPet)
        end
    end
    if not inst.no_panalty then
        local level = 0
        local level_unlock_cfg = LEVEL_UNLOCK_CFG[inst.lv]
        if level_unlock_cfg and level_unlock_cfg.death_exp then
            level = level - level_unlock_cfg.death_exp
            inst:DoTaskInTime(4.5, function()
                inst.components.talker:Say(STRINGS.MUSHA_DEATH_PENALTY .. level)
            end)
            inst.level = math.max(0, inst.level + level)
            LevelExp(inst)
        end
    end
    inst.active_valkyrie = false
    inst.components.combat:SetRange(2)
end

local function onnewstate(inst)
    if inst._wasnomorph ~= inst.sg:HasStateTag("nomorph") then
        inst._wasnomorph = not inst._wasnomorph
        if not inst._wasnomorph then
            phasechange(inst)
        end
    end
end

local function onbecamehuman(inst)
    if inst._wasnomorph == nil then
        inst._wasnomorph = inst.sg:HasStateTag("nomorph")
        inst.talksoundoverride = nil
        inst.hurtsoundoverride = nil
        inst:ListenForEvent("newstate", onnewstate)
        phasechange(inst)
    end
end

local function onbecameghost(inst)
    if inst._wasnomorph ~= nil then
        inst._wasnomorph = nil
        inst.talksoundoverride = nil
        inst.hurtsoundoverride = nil
        inst:RemoveEventCallback("newstate", onnewstate)
    end
end

local function OnLoad(inst)
    inst:ListenForEvent("ms_respawnedfromghost", onbecamehuman)
    inst:ListenForEvent("ms_becameghost", onbecameghost)
    if inst:HasTag("playerghost") then
        onbecameghost(inst)
    else
        onbecamehuman(inst)
    end
end

local function OnPreLoad(inst, data)
    inst.lv = data.lv or 1
    inst.musha_cos_name = data.musha_cos_name
    inst.yamche_egg_hunted = data.yamche_egg_hunted
    inst.arong_egg_hunted = data.arong_egg_hunted
    inst.treasure = data.treasure or 0
    inst.count_w = data.count_w or 0
    inst.music = data.music or 0
    inst.level = data.level or 0
    LevelExp(inst)
    fns:LevelUp(inst)
end

local function OnSave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
    data.music = inst.music
    data.count_w = inst.count_w
    data.treasure = inst.treasure
    data.yamche_egg_hunted = inst.yamche_egg_hunted
    data.arong_egg_hunted = inst.arong_egg_hunted
    data.musha_cos_name = inst.musha_cos_name
end

--------------------------------------------------------------
local function musha_taste(inst)
    --公主设定吃饱了不吃东西，只吃设定的食物
    if inst.hungry_state ~= "full" and inst.components.hunger:GetPercent() > 0.9 then
        inst.hungry_state = "full"
        inst.components.eater:SetDiet({ FOODGROUP.OMNI }, { FOODGROUP.BERRIES_AND_SEEDS })
        inst.zero_hungry = false
    elseif inst.hungry_state ~= "normal" and inst.components.hunger:GetPercent() <= 0.9 and inst.components.hunger:GetPercent() > 0 then
        inst.hungry_state = "normal"
        if inst.normal_taste then
            inst.components.eater:SetDiet({ FOODGROUP.OMNI }, { FOODGROUP.OMNI })
        elseif inst.meat_taste then
            inst.components.eater:SetDiet({ FOODGROUP.OMNI }, { FOODTYPE.MEAT, FOODTYPE.GOODIES })
        elseif inst.veggie_taste then
            inst.components.eater:SetDiet({ FOODGROUP.OMNI }, { FOODTYPE.VEGGIE, FOODTYPE.GOODIES })
        end
    elseif inst.hungry_state ~= "hungry" and inst.components.hunger:GetPercent() <= 0 then
        inst.hungry_state = "hungry"
        if not inst.zero_hungry then
            if inst.meat_taste then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_FOOD_VEGE)
            end
            if inst.veggie_taste then
                inst.components.talker:Say(STRINGS.MUSHA_TALK_FOOD_MEAT)
            end
            inst.zero_hungry = true
        end
        -- OMNI：全类型通用食物组（不含元素类/特殊类食物）
        inst.components.eater:SetDiet({ FOODGROUP.OMNI }, { FOODGROUP.OMNI })
    end
end

--------------------------------------------------------------------------
local function ClientFatigue_sleepPercentChange(inst)
    if not TheWorld.ismastersim and inst.fatigue_sleepbadge ~= nil then
        if inst._clientcurrentfatigue_sleepperc ~= inst._currentfatigue_sleepperc:value() then
            local oldperc = inst._clientcurrentfatigue_sleepperc
            if oldperc == nil then
                oldperc = 0
            end
            inst._clientcurrentfatigue_sleepperc = inst._currentfatigue_sleepperc:value()
            inst.fatigue_sleepbadge:SetPercent(inst._clientcurrentfatigue_sleepperc, inst._clientfatigue_sleepmax)

            local down = (inst:HasTag("sleeping") or inst.sleep_on or inst.tiny_sleep or inst.lightaura)
            local anim = down and "arrow_loop_decrease" or "neutral"
            if inst.arrowdir ~= anim then
                inst.arrowdir = anim
                inst.fatigue_sleeparrow:GetAnimState():PlayAnimation(anim, true)
            end
        end
    end
end

local function ClientSetFatigue_sleepMax(inst)
    if not TheWorld.ismastersim and inst.fatigue_sleepbadge ~= nil then
        if inst._clientfatigue_sleepmax ~= inst._fatigue_sleepmax:value() then
            inst._clientfatigue_sleepmax = inst._fatigue_sleepmax:value()
        end
    end
end
--------------------------------------------------------------------------
local function ClientStamina_sleepPercentChange(inst)
    if not TheWorld.ismastersim and inst.stamina_sleepbadge ~= nil then
        if inst._clientcurrentstamina_sleepperc ~= inst._currentstamina_sleepperc:value() then
            local oldperc = inst._clientcurrentstamina_sleepperc
            if oldperc == nil then
                oldperc = 0
            end
            inst._clientcurrentstamina_sleepperc = inst._currentstamina_sleepperc:value()
            inst.stamina_sleepbadge:SetPercent(inst._clientcurrentstamina_sleepperc, inst._clientstamina_sleepmax)

            local up = (inst:HasTag("sleeping") or inst.sleep_on or inst.tiny_sleep or inst.lightaura)
            local anim = up and "arrow_loop_increase" or "neutral"
            if inst.arrowdir ~= anim then
                inst.arrowdir = anim
                inst.stamina_sleeparrow:GetAnimState():PlayAnimation(anim, true)
            end
        end
    end
end

local function ClientSetStamina_sleepMax(inst)
    if not TheWorld.ismastersim and inst.stamina_sleepbadge ~= nil then
        if inst._clientstamina_sleepmax ~= inst._stamina_sleepmax:value() then
            inst._clientstamina_sleepmax = inst._stamina_sleepmax:value()
        end
    end
end

local function ClientSetSpellpowerMax(inst)
    if not TheWorld.ismastersim and inst.spellpowerbadge ~= nil then
        if inst._clientspellpowermax ~= inst._spellpowermax:value() then
            inst._clientspellpowermax = inst._spellpowermax:value()
        end
    end
end

local function ShouldRecoilFn(inst, attacker, weapon, damage)
    if not inst.components.timer:TimerExists("forcefield") and inst.components.spellpower.current >= 5 and damage and damage > 0 then
        inst.SoundEmitter:PlaySound("dontstarve/characters/wendy/abigail/shield/on")
        inst:AddDebuff("forcefield", "forcefield2")
        inst.components.spellpower:DoDelta(-5)
        --免疫护盾进入cd
        StartTimer(inst, "forcefield", 20)
        return true
    end
end

function fns.StaminaSleepDelta(inst)
    if not inst.valkyrie and not inst.berserk and inst.strength then
        local cfg = STRENGTH_STATS_CFG[inst.strength]
        -- 计算攻速：基础攻速 + 清醒值损耗带来的攻速惩罚,目前满状态最慢攻速0.2，普通状态0.3,女武神和狂暴不受影响
        local fatigue_multi = math.floor((inst.components.stamina_sleep.max - inst.components.stamina_sleep.current) / 5)
        inst.components.combat:SetAttackPeriod(cfg.attack_period_base + 0.005 * fatigue_multi)

        -- 计算移速：基础移速 + 清醒值损耗带来的移速惩罚，目前满状态基础移速是1.2，普通状态是1.1
        local walk_speed = cfg.walkspeed_mult - 0.04 * fatigue_multi
        local run_speed = cfg.walkspeed_mult - 0.01 * fatigue_multi
        inst.components.locomotor.walkspeed = TUNING.WILSON_WALK_SPEED * walk_speed
        inst.components.locomotor.runspeed = TUNING.WILSON_RUN_SPEED * run_speed
        if inst.components.stamina_sleep.current < 30 and not inst.components.rider:IsRiding() then
            if not inst:HasTag("groggy") then
                inst:AddTag("groggy")
            end
        elseif inst.components.stamina_sleep.current >= 30 and inst:HasTag("groggy") and not inst.groggy_task then
            inst.groggy_task = inst:DoTaskInTime(8, function()
                inst:RemoveTag("groggy")
                inst.groggy_task = nil
            end)
        end
    end

    if not inst.active_valkyrie and inst.components.stamina_sleep.current >= 20 then
        inst.switch = false
    end

    --开启女武神，但是疲劳值值不足，则无法进入女武神状态，但是增加范围攻击
    if inst.active_valkyrie and inst.components.stamina_sleep.current < 20 then
        inst.components.combat:SetRange(2)
    end
end

function fns.Equip(inst, data)
    UpdateCombatStats(inst, inst.strength)
end
function fns.UnEquip(inst, data)
    UpdateCombatStats(inst, inst.strength)
end

local function SetDifficultyStatus(inst, difficult_status)
    inst.musha_difficult_status = difficult_status
    local level_conf = LEVEL_UNLOCK_CFG[1]
    --对应等级的血量和脑残，基础值是一样的
    local conf_base = level_conf and level_conf.base
    local base = 80
    --如果对应的等级有指定三围值，就直接使用，没有则按照算法进行计算
    if conf_base then
        base = conf_base[inst.musha_difficult_status] or 80
    end
    inst.components.health:SetMaxHealth(base)
    inst.components.sanity:SetMax(base)
end

local function on_yamcheinfo(inst)
    local followers = inst.components.leader:GetFollowersByTag("yamche")
    if followers and #followers > 0 then
        followers[1].yamcheinfo = true
    end
end

local function on_critterinfo(inst)
    local followers = inst.components.leader:GetFollowersByTag("critter")
    if followers and #followers > 0 then
        followers[1].yamcheinfo = true
    end
end

local function ShowInfo(inst)
    -- 辅助函数：计算百分比
    local function GetPercent(current, max)
        return string.format("%d%%", (current / max) * 100)
    end

    -- 获取数值
    local stamina_cur = inst.components.stamina_sleep.current
    local fatigue_cur = inst.components.fatigue_sleep.current
    local music_cur = inst.music
    local treasure_cur = inst.treasure
    local exp_cur = inst.level
    local level = inst.lv

    -- 计算百分比
    local stamina_pct = GetPercent(stamina_cur, 100)
    local fatigue_pct = GetPercent(fatigue_cur, 100)
    local music_pct = GetPercent(music_cur, 100)
    local treasure_pct = GetPercent(treasure_cur, 100)

    -- 显示宠物信息
    on_yamcheinfo(inst)
    on_critterinfo(inst)

    -- 构建输出
    local lines = {}

    if level < 30 then
        local next_lv = math.min(level + 1, 30)
        local next_exp = LEVEL_UNLOCK_CFG[next_lv].exp_threshold
        local level_exp = string.format("%d/%d", exp_cur, next_exp)
        lines = {
            string.format("[%s]: %-7d %s: %-9s",
                    STRINGS.MUSHA_LEVEL_LEVEL, level,
                    STRINGS.MUSHA_LEVEL_EXP, level_exp),
            string.format("[%s]: %-7s [%s]: %-9s",
                    STRINGS.MUSHA_LEVEL_SLEEP, stamina_pct,
                    STRINGS.MUSHA_LEVEL_TIRED, fatigue_pct),
            string.format("[%s]: %-7s [%s]: %-9s",
                    STRINGS.MUSHA_LEVEL_MUSIC, music_pct,
                    STRINGS.MUSHA_LEVEL_SNIFF, treasure_pct)
        }
    else
        local extra_exp = exp_cur - 8000
        lines = {
            string.format("%s: 30 [MAX]", STRINGS.MUSHA_LEVEL_LEVEL),
            string.format("Extra EXP %d", extra_exp),
            string.format("[%s]: %-7s [%s]: %-7s",
                    STRINGS.MUSHA_LEVEL_SLEEP, stamina_pct,
                    STRINGS.MUSHA_LEVEL_TIRED, fatigue_pct),
            string.format("[%s]: %-7s [%s]: %-7s",
                    STRINGS.MUSHA_LEVEL_MUSIC, music_pct,
                    STRINGS.MUSHA_LEVEL_SNIFF, treasure_pct)
        }
    end
    inst.components.talker:Say(table.concat(lines, "\n"))
end


-- 技能配置表
local SKILL_CONFIG = {
    -- 主动技能
    ACTIVE_SKILLS = {
        { key = "sleep", name = STRINGS.MUSHA_SKILL_SLEEP, max = 1, shortcut = "T" },
        { key = "power", name = STRINGS.MUSHA_SKILL_POWER, max = 4, shortcut = "R" },
        { key = "shield", name = STRINGS.MUSHA_SKILL_SHIELD, max = 4, shortcut = "C" },
        { key = "music", name = STRINGS.MUSHA_SKILL_MUSIC, max = 1, shortcut = "X" },
        { key = "shadow", name = STRINGS.MUSHA_SKILL_SHADOW, max = 6, shortcut = "G" },
    },
    -- 被动技能
    PASSIVE_SKILLS = {
        { key = "valkyrie_level", name = STRINGS.MUSHA_SKILL_VALKYR, max = 14 },
        { key = "berserk", name = STRINGS.MUSHA_SKILL_BERSERK, max = 3 },
        { key = "electra_shield_level", name = STRINGS.MUSHA_SKILL_ELECTRA, max = 5 },
        { key = "critical_level", name = STRINGS.MUSHA_SKILL_CRITIC, max = 7 },
        { key = "double", name = STRINGS.MUSHA_SKILL_DOUBLE, max = 1 },
    }
}

-- 等级配置表（等级区间 -> 技能当前值）
local LEVEL_SKILL_DATA = {
    [0] = { sleep = 1, power = 0, shield = 1, music = 1, shadow = 0, valkyrie_level = 0, berserk = 0, double = 0 },
    [5] = { sleep = 1, power = 0, shield = 1, music = 1, shadow = 0, valkyrie_level = 0, berserk = 0, double = 0 },
    [10] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 0, valkyrie_level = 1, berserk = 0, double = 0 },
    [30] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 0, valkyrie_level = 1, berserk = 0, double = 0 },
    [50] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 1, valkyrie_level = 2, berserk = 0, double = 0 },
    [80] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 1, valkyrie_level = 2, berserk = 0, double = 0 },
    [125] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 1, valkyrie_level = 2, berserk = 1, double = 0 },
    [200] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 1, valkyrie_level = 3, berserk = 1, double = 0 },
    [340] = { sleep = 1, power = 1, shield = 1, music = 1, shadow = 1, valkyrie_level = 4, berserk = 1, double = 0 },
    [430] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 2, valkyrie_level = 4, berserk = 1, double = 0 },
    [530] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 2, valkyrie_level = 4, berserk = 1, double = 0 },
    [640] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 2, valkyrie_level = 4, berserk = 1, double = 0 },
    [760] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 2, valkyrie_level = 5, berserk = 1, double = 0 },
    [890] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 2, valkyrie_level = 6, berserk = 1, double = 0 },
    [1030] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 3, valkyrie_level = 6, berserk = 1, double = 0 },
    [1180] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 3, valkyrie_level = 6, berserk = 1, double = 0 },
    [1340] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 3, valkyrie_level = 7, berserk = 1, double = 0 },
    [1510] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 3, valkyrie_level = 8, berserk = 1, double = 0 },
    [1690] = { sleep = 1, power = 2, shield = 2, music = 1, shadow = 3, valkyrie_level = 8, berserk = 2, double = 0 },
    [1880] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 4, valkyrie_level = 8, berserk = 2, double = 0 },
    [2080] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 4, valkyrie_level = 8, berserk = 2, double = 0 },
    [2290] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 4, valkyrie_level = 9, berserk = 2, double = 0 },
    [2500] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 4, valkyrie_level = 10, berserk = 2, double = 0 },
    [2850] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 4, valkyrie_level = 10, berserk = 3, double = 0 },
    [3200] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 5, valkyrie_level = 10, berserk = 3, double = 0 },
    [3700] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 5, valkyrie_level = 11, berserk = 3, double = 0 },
    [4200] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 5, valkyrie_level = 11, berserk = 3, double = 0 },
    [4700] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 5, valkyrie_level = 12, berserk = 3, double = 0 },
    [5500] = { sleep = 1, power = 3, shield = 3, music = 1, shadow = 5, valkyrie_level = 13, berserk = 3, double = 0 },
    [7000] = { sleep = 1, power = 4, shield = 4, music = 1, shadow = 6, valkyrie_level = 14, berserk = 3, double = 1 },
}

-- 格式化技能行
local function FormatSkillLine(prefix, name, current, max, shortcut)
    local count_text = string.format("[%-2d/%-2d]", current, max)
    if shortcut then
        return string.format("%s %-20s %s-(%s)", prefix, name, count_text, shortcut)
    else
        return string.format("%s %-25s %s", prefix, name, count_text)
    end
end

-- 获取当前等级对应的技能数据
local function GetSkillDataForLevel(level)
    local skill_data = nil
    local max_level = 0

    -- 找到小于等于当前等级的最高等级配置
    for lvl, data in pairs(LEVEL_SKILL_DATA) do
        if level >= lvl and lvl > max_level then
            max_level = lvl
            skill_data = data
        end
    end

    return skill_data or LEVEL_SKILL_DATA[0]
end

local function MushaSKILLINFO(inst)
    local level = inst.level or 0
    local skill_data = GetSkillDataForLevel(level)

    if not skill_data then
        return
    end

    local lines = { STRINGS.MUSHA_SKILL_ACTIVE }

    -- 主动技能
    for _, skill in ipairs(SKILL_CONFIG.ACTIVE_SKILLS) do
        local current = skill_data[skill.key] or 0
        table.insert(lines, FormatSkillLine("[*]", skill.name, current, skill.max, skill.shortcut))
    end

    -- 被动技能标题
    table.insert(lines, STRINGS.MUSHA_SKILL_PASSIVE)

    -- 被动技能
    for _, skill in ipairs(SKILL_CONFIG.PASSIVE_SKILLS) do
        local current = inst[skill.key] or inst.skill_t[skill.key] or skill_data[skill.key] or 0
        table.insert(lines, FormatSkillLine("[*]", skill.name, current, skill.max, nil))
    end

    -- 输出
    inst.components.talker:Say(table.concat(lines, "\n"))
end

local function GetRegenConfig(inst)
    if inst.components.health:IsDead() then
        return REGEN_CFG.NONE
    end

    -- 火花护盾
    if inst.on_sparkshield and not inst.sleepbuff then
        return REGEN_CFG.SPARK
    end

    -- 睡眠回血
    if not inst.on_sparkshield and inst.sleepbuff then
        if inst.sleep_on then
            return REGEN_CFG.SLEEP
        elseif inst.tiny_sleep then
            return REGEN_CFG.TINY
        end
        return REGEN_CFG.NONE
    end

    -- 普通状态
    if inst.normal and not inst.valkyrie and not inst.berserk then
        return REGEN_CFG.NONE
    end

    -- 女武神状态
    if inst.valkyrie and not inst.berserk then
        local lvl = math.clamp(inst.valkyrie_level or 1, 1, 14)
        return REGEN_CFG.VALKYRIE[lvl]
    end

    -- 狂暴状态
    if inst.berserk and not inst.valkyrie then
        local lvl = math.clamp(inst.berserk_level or 1, 1, 3)
        return REGEN_CFG.BERSERK[lvl]
    end

    return REGEN_CFG.NONE
end

---更新生命值再生
local function UpdateHealthRegen(inst)
    if inst.components.health:IsDead() then
        if inst.current_regen_cfg[1] ~= 0 then
            inst.components.health:StartRegen(0, 0)
            inst.current_regen_cfg = { 0, 0 }
        end
        return
    end

    local new_cfg = GetRegenConfig(inst)

    -- 只有配置变化时才重新设置
    if new_cfg[1] ~= inst.current_regen_cfg[1] or new_cfg[2] ~= inst.current_regen_cfg[2] then
        inst.components.health:StartRegen(new_cfg[1], new_cfg[2])
        inst.current_regen_cfg = new_cfg
    end
end
---生命值再生
local function HealthRegen(inst)
    if not inst.normal_health_regen then
        inst.normal_health_regen = inst:DoPeriodicTask(0.5, function()
            UpdateHealthRegen(inst)
        end)
    end
end

-- 获取当前法力恢复量
local function GetManaRegenAmount(inst)
    if inst.dmana_veasy then
        return MANA_REGEN_CFG.very_easy
    elseif inst.dmana_easy then
        return MANA_REGEN_CFG.easy
    elseif inst.dmana_normal then
        return MANA_REGEN_CFG.normal
    elseif inst.dmana_hard then
        return MANA_REGEN_CFG.hard
    elseif inst.dmana_hardcore then
        return MANA_REGEN_CFG.hardcore
    else
        return MANA_REGEN_CFG.default
    end
end

-- 温度调节函数
local function AdjustTemperature(inst)
    if inst.components.temperature == nil then
        return
    end

    local current_temp = inst.components.temperature:GetCurrent()

    if current_temp <= 0 then
        inst.components.temperature:SetTemperature(current_temp + 1)
    elseif current_temp > 45 then
        inst.components.temperature:SetTemperature(current_temp - 1)
    end
end

-- 音乐控制函数
local function ControlMusic(inst, should_play)
    if should_play then
        -- 开始播放音乐
        if not inst.music_q then
            inst.music_q = true
            inst.SoundEmitter:KillSound("mushamusic")
            music_start(inst)
        end
    else
        -- 停止播放音乐
        if inst.music_q then
            inst.music_q = false
            inst.components.talker:Say(STRINGS.MUSHA_MUSIC_DYNAMIC_OFF)
            inst.SoundEmitter:KillSound("mushamusic")
            inst.keep_check = true
            -- 延迟重置 keep_check（如果需要的话）
            if inst.keep_check then
                inst:DoTaskInTime(0.5, function()
                    inst.keep_check = false
                end)
            end
        end
    end
end

local function Sp(inst)
    -- 主周期任务
    if not inst.check_aura then
        inst.check_aura = inst:DoPeriodicTask(2, function()
            -- 光环激活时的处理
            if inst.lightaura then
                -- 法力恢复
                if inst.components.spellpower ~= nil and inst.components.spellpower.current < 100 then
                    local mana_amount = GetManaRegenAmount(inst)
                    inst.components.spellpower:DoDelta(mana_amount)
                end

                -- 温度调节
                AdjustTemperature(inst)

                -- 开花效果
                StartBlooming(inst)

                -- 音乐控制
                ControlMusic(inst, true)
            else
                -- 光环关闭时的处理
                StopBlooming(inst)
                ControlMusic(inst, false)
            end
        end)
    end
end

--------------------------------------------------------------------------
-- 工具函数：获取当前应该使用的 debuff
--------------------------------------------------------------------------
local function GetCurrentTiredDebuff(inst)
    local fatigue = inst.components.fatigue_sleep.current or 0

    for i = #TIRED_DEBUFFS, 1, -1 do
        local cfg = TIRED_DEBUFFS[i]
        if fatigue > cfg.threshold then
            return cfg.prefab
        end
    end
    return nil
end

--------------------------------------------------------------------------
-- 应用 debuff（只创建 / 移除，不重复）
--------------------------------------------------------------------------
local function ApplyTiredDebuff(inst, prefab_name)
    -- 已经存在同样的 debuff
    if inst._tired_debuff_prefab == prefab_name then
        return
    end

    -- 移除旧的
    if inst._tired_debuff_ent ~= nil then
        inst._tired_debuff_ent:Remove()
        inst._tired_debuff_ent = nil
        inst._tired_debuff_prefab = nil
    end

    -- 创建新的
    if prefab_name then
        local fx = SpawnPrefab(prefab_name)
        if fx then
            fx.entity:SetParent(inst.entity)
            fx.Follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, -10, 40, -0.5)
            inst._tired_debuff_ent = fx
            inst._tired_debuff_prefab = prefab_name
        end
    end
end

---生成女武神脚下的猫爪特效
local function CheckStatusSleep(inst)
    --------------------------------------------------------------------------
    -- 主周期任务（干净版）
    --------------------------------------------------------------------------
    if not inst.check_status_sleep then
        inst.check_status_sleep = inst:DoPeriodicTask(2, function()

            -- 睡眠 / 幽灵 / 非女武神 → 清除 debuff
            if not inst.active_valkyrie then
                ApplyTiredDebuff(inst, nil)
                return
            end

            -- 女武神 + 疲劳
            local prefab = GetCurrentTiredDebuff(inst)
            ApplyTiredDebuff(inst, prefab)
        end)
    end
end

------------------------------------------------------------
-- 等级配置表（原四个分支合并）
------------------------------------------------------------
local LEVEL_CONFIGS = {
    { lv = 1, min_level = 0, max_level = 430, base_damage = 40, frost_damage = 5, fire_damage = 15, freeze = 1.5 },
    { lv = 11, min_level = 431, max_level = 1880, base_damage = 60, frost_damage = 10, fire_damage = 30, freeze = 2 },
    { lv = 21, min_level = 1881, max_level = 6999, base_damage = 80, frost_damage = 15, fire_damage = 45, freeze = 2.5 },
    { lv = 30, min_level = 7000, max_level = math.huge, base_damage = 100, frost_damage = 20, fire_damage = 60, freeze = 3 },
}

local function on_hitLightnings_9(inst, data)
    local other = data.target
    if other:HasTag("smashable") or other:HasTag("shadowminion") or other:HasTag("alignwall") then
        return
    end

    local _, cfg = GetIdxConfig(inst.lv, LEVEL_CONFIGS)
    if not cfg then
        return
    end

    inst.SoundEmitter:PlaySound("dontstarve/rain/thunder_close")
    inst.lightning_spell_cost = false

    ------------------------------------------------------------
    -- 公共特效（原四个分支完全相同）
    ------------------------------------------------------------
    if inst.loud_1 or inst.loud_2 or inst.loud_3 then
        SpawnPrefab("lightning").Transform:SetPosition(other:GetPosition():Get())
    end

    SpawnPrefab("lightning2").Transform:SetPosition(other:GetPosition():Get())
    SpawnPrefab("shock_fx").Transform:SetPosition(other:GetPosition():Get())

    local fx = SpawnPrefab("firering_fx")
    fx.Transform:SetScale(0.6, 0.6, 0.6)
    fx.Transform:SetPosition(other:GetPosition():Get())

    ------------------------------------------------------------
    -- 应用伤害（使用配置表数值）
    ------------------------------------------------------------
    other.components.health:DoDelta(-cfg.base_damage)

    -- 元素效果
    if inst.frost and other.components.freezable then
        other.components.freezable:AddColdness(cfg.freeze)
        other.components.health:DoDelta(-cfg.frost_damage)
    elseif inst.fire and other.components.burnable then
        other.components.burnable:Ignite()
        other.components.health:DoDelta(-cfg.fire_damage)
    end

    ------------------------------------------------------------
    -- 公共状态重置（原四个分支完全相同）
    ------------------------------------------------------------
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

    ------------------------------------------------------------
    -- Burn 标签的额外处理（保持不变）
    ------------------------------------------------------------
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

    if other.components.burnable and other.components.burnable:IsBurning() then
        other.components.burnable:Extinguish()
    end
end

local function FailStatu(inst, is_state)
    if is_state then
        if inst.components.rider:IsRiding() then
            inst.sg:GoToState("repelled")
        else
            inst.sg:GoToState("mindcontrolled_pst")
        end
    end
    inst.components.combat:SetRange(2)
    --移除光照
    if inst.wormlight == nil then
        inst.AnimState:SetBloomEffectHandle("")
    end
    --退出暗影潜行状态
    if inst.in_shadow then
        inst.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 0)
        inst.in_shadow = false
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    --恢复状态
    inst.active_valkyrie = false
    inst.switch = false
    inst.on_hitLightnings = false
end

--按R激活女武神
local function Lightning_a(inst)

    if not inst.valkyrie_on then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_EXP .. "\n[REQUIRE]: level 3")
        return
    end

    if inst.sneaka then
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
        return
    end

    if inst.berserk then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_GRRR)
        --织影者可以弹开人的护盾特效
        local fx = SpawnPrefab("stalker_shield_musha")
        fx.Transform:SetScale(0.5, 0.5, 0.5)
        fx.Transform:SetPosition(inst:GetPosition():Get())
        --身上环绕的闪电特效
        local shocking = SpawnPrefab("musha_spin_fx")
        shocking.Transform:SetPosition(inst:GetPosition():Get())
        if shocking then
            shocking.entity:AddFollower()
            shocking.Follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)
        end
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 10, nil, { "INLIMBO", "player", "companion", "structure", })
        for _, v in pairs(ents) do
            if inst.components.spellpower.current >= 1 and v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not v.components.health:IsDead() and not (v:HasTag("berrythief") or v:HasTag("bird") or v:HasTag("butterfly")) and not v:HasTag("groundspike") and not v:HasTag("stalkerminion") and not v:HasTag("structure") and not v:HasTag("groundspike") and not v:HasTag("stalkerminion") and v.components.locomotor and not v.ghost_spark and v.components.combat and (v.components.combat.target == inst or v:HasTag("monster") or v:HasTag("burn") or v:HasTag("werepig") or v:HasTag("frog")) then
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

                if v:HasTag("burn") and v.components.combat ~= nil then
                    --爆炸特效
                    SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                    if not v:HasTag("slow") then
                        v:AddTag("slow")
                    end
                    if v:HasTag("slow") then
                        if not v.shocked then
                            v.components.health:DoDelta(-30)
                        elseif v.shocked then
                            --爆炸特效
                            SpawnPrefab("explode_small").Transform:SetPosition(v:GetPosition():Get())
                            v.components.health:DoDelta(-45)
                            local shocking = SpawnPrefab("musha_spin_fx")
                            shocking.Transform:SetPosition(v:GetPosition():Get())
                            shocking.entity:AddFollower()
                            shocking.Follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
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
                end
                if not v.components.health.invincible then
                    if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                        v.sg:GoToState("hit_stunlock")
                    else
                        v.sg:GoToState("hit")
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
        return
    end

    if inst.components.stamina_sleep.current >= 20 and inst.components.sanity.current >= 0 and not inst.components.health:IsDead() and not inst.active_valkyrie then
        inst.active_valkyrie = true
    elseif (inst.components.stamina_sleep.current < 20 or inst.components.sanity.current <= 0) and not inst.active_valkyrie then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_GRRR)
        FailStatu(inst)
    elseif inst.components.sanity.current <= 0 and inst.active_valkyrie then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SANITY)
        FailStatu(inst)
        inst:RemoveEventCallback("onhitother", on_hitLightnings_9)
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
    end

    if inst.active_valkyrie and inst.components.stamina_sleep.current >= 20 and not inst.switch and inst.components.sanity.current > 0 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") and not inst.on_hitLightnings then
        if not inst.fail_switch or inst.components.spellpower.current >= 9 then
            inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
            local shocking = SpawnPrefab("musha_spin_fx")
            shocking.Transform:SetPosition(inst:GetPosition():Get())
            if shocking then
                shocking.entity:AddFollower()
                shocking.Follower:FollowSymbol(inst.GUID, inst.components.combat.hiteffectsymbol, 0, 0, 0.5)
            end
        end
        if inst.components.spellpower.current >= 9 then
            inst.components.spellpower:DoDelta(-9)
            inst.lightning_spell_cost = true
            inst.components.combat:SetRange(10, 12)
            inst:ListenForEvent("onhitother", on_hitLightnings_9)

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
            --这个标志是表示在女武神状态下主动开启了带电远程闪电攻击
            inst.switch = true
            inst.fail_switch = false
        else
            if inst.fail_switch then
                FailStatu(inst)
                inst.fail_switch = false
            else
                inst.fail_switch = true
            end
        end
    elseif inst.active_valkyrie and not inst.components.health:IsDead() and (inst.on_hitLightnings or inst.switch) then
        FailStatu(inst)
        inst:RemoveEventCallback("onhitother", on_hitLightnings_9)
        --点火花的特效
        SpawnPrefab("sparks").Transform:SetPosition(inst:GetPosition():Get())
        if inst.lightning_spell_cost then
            inst.components.spellpower:DoDelta(6)
        end
    elseif not inst.switch and inst.components.sanity.current <= 0 and not inst.components.health:IsDead() and not inst:HasTag("playerghost") then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_NEED_SANITY)
    end

    if inst:HasTag("playerghost") then
        inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_REVENGE)

        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 10)
        for k, v in pairs(ents) do
            if v:IsValid() and v.entity:IsVisible() and v.components.health and not v.components.health:IsDead() and not v.ghost_spark and not (v:HasTag("berrythief") or v:HasTag("bird") or v:HasTag("butterfly")) and not v:HasTag("groundspike") and not v:HasTag("player") and not v:HasTag("stalkerminion") and not inst.components.rider ~= nil and not inst.components.rider:IsRiding() and not inst.sg:HasStateTag("moving") and not inst.sg:HasStateTag("attack") and not v:HasTag("structure") and v.components.combat and (v.components.combat.target == inst or v:HasTag("monster") or v:HasTag("burn") or v:HasTag("werepig") or v:HasTag("frog")) then
                v.ghost_spark = true
                SpawnPrefab("lightning2").Transform:SetPosition(v:GetPosition():Get())
                local shocking = SpawnPrefab("musha_spin_fx")
                shocking.Transform:SetPosition(v:GetPosition():Get())
                if shocking then
                    local follower = shocking.entity:AddFollower()
                    inst.SoundEmitter:PlaySound("dontstarve/maxwell/shadowmax_appear")
                    follower:FollowSymbol(v.GUID, v.components.combat.hiteffectsymbol, 0, 0, 0.5)
                end
                v.components.health:DoDelta(-10)
                if v:HasTag("spider") and not v:HasTag("spiderqueen") then
                    v.sg:GoToState("hit_stunlock")
                elseif v:HasTag("hound") then
                    v.sg:GoToState("hit")
                end
                v:DoTaskInTime(3, function()
                    v.ghost_spark = false
                end)

            end
        end
    end

    local yamche = inst.components.leader:GetFollowersByTag("yamcheb")
    for _, v in pairs(yamche) do
        if inst.components.leader:IsFollower(v) and inst.switch then
            v.yamche_lightning = true
        end
    end
end

local function common_postinit(inst)
    inst.customidleanim = "idle_warly"
    inst.soundsname = "willow"
    inst.MiniMapEntity:SetIcon("musha_mapicon.tex")
    --解锁老奶奶书籍的标签
    inst:AddTag("bookbuilder") -- book maker
    inst:AddTag("reader")
    inst:AddTag("musha")
    --解锁沃利专属配方的标签
    inst:AddTag("masterchef")
    inst:AddTag("professionalchef")
    inst:AddTag("expertchef")

    --可控燃烧，防止点燃之后蔓延
    inst:AddTag("controlled_burner")

    inst.AnimState:AddOverrideBuild("player_idles_warly")
    inst.AnimState:AddOverrideBuild("player_idles_wes")

    inst.entity:AddLight()
    inst.Light:SetRadius(2.5)
    inst.Light:SetFalloff(.8)
    inst.Light:SetIntensity(.8)
    inst.Light:SetColour(150 / 255, 150 / 255, 150 / 255)
    inst.entity:AddLightWatcher()
    inst:AddComponent("musha_keyhandler")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY", "INFO")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY5", "INFO2")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY2", "Lightning_a")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY3", "on_shield_act")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY4", "buff")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY6", "yamche")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY7", "visual_hold")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY15", "visual_cos")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY8", "yamche2")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY9", "yamche3")
    inst.components.musha_keyhandler:AddActionListener("musha", "YAMCHE_WORKER", "yamche_worker")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY11", "shadows")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY12", "sleeping")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY13", "arong")
    inst.components.musha_keyhandler:AddActionListener("musha", "KEY14", "dall")

    inst._fatigue_sleepmax = net_float(inst.GUID, "_fatigue_sleepmax", "clientsetfatigue_sleepmax")
    inst._currentfatigue_sleepperc = net_float(inst.GUID, "_currentfatigue_sleepperc", "clientfatigue_sleeppercentchange")
    inst._stamina_sleepmax = net_float(inst.GUID, "_stamina_sleepmax", "clientsetstamina_sleepmax")
    inst._currentstamina_sleepperc = net_float(inst.GUID, "_currentstamina_sleepperc", "clientstamina_sleeppercentchange")
    inst._spellpowermax = net_float(inst.GUID, "_spellpowermax", "clientsetspellpowermax")
    inst._currentspellpowerperc = net_float(inst.GUID, "_currentspellpowerperc", "clientspellpowerpercentchange")
    if not TheWorld.ismastersim then
        inst:ListenForEvent("clientsetspellpowermax", ClientSetSpellpowerMax)
        inst:ListenForEvent("clientfatigue_sleeppercentchange", ClientFatigue_sleepPercentChange)
        inst:ListenForEvent("clientsetfatigue_sleepmax", ClientSetFatigue_sleepMax)
        inst:ListenForEvent("clientstamina_sleeppercentchange", ClientStamina_sleepPercentChange)
        inst:ListenForEvent("clientsetstamina_sleepmax", ClientSetStamina_sleepMax)
    end
end

local function master_postinit(inst)

    inst.lv = 1
    inst.level = 0
    inst.music = 0
    inst.count_w = 50
    inst.treasure = 95
    -- 记录 Musha血量的加成
    inst.musha_health_bonus = 0
    -- 记录 Musha精神值的加成
    inst.musha_sanity_bonus = 0
    -- 记录当前回血配置
    inst.current_regen_cfg = { 0, 0 }
    --技能等级表
    inst.skill_t = {

    }
    -----------

    if inst.components.petleash ~= nil then
        inst._OnSpawnPet = inst.components.petleash.onspawnfn
        inst._OnDespawnPet = inst.components.petleash.ondespawnfn
        inst.components.petleash:SetMaxPets(inst.components.petleash:GetMaxPets() + 6)
    else
        inst:AddComponent("petleash")
        inst.components.petleash:SetMaxPets(6)
    end
    inst.components.petleash:SetOnSpawnFn(OnSpawnPet)
    inst.components.petleash:SetOnDespawnFn(OnDespawnPet)

    inst._onpetlost = function(pet)
        inst.components.sanity:RemoveSanityPenalty(pet)
    end

    --wormwood
    inst:AddComponent("bloomness")
    inst.components.bloomness:SetDurations(TUNING.WORMWOOD_BLOOM_STAGE_DURATION, TUNING.WORMWOOD_BLOOM_FULL_DURATION)
    inst.components.bloomness.onlevelchangedfn = UpdateBloomStage
    inst.components.bloomness.calcratefn = CalcBloomRateFn
    inst.components.bloomness.calcfullbloomdurationfn = CalcFullBloomDurationFn
    -----------
    inst:AddComponent("sanityaura")

    inst:AddComponent("stamina_sleep")
    inst:AddComponent("fatigue_sleep")

    inst:AddComponent("mypower_musha")

    inst:AddComponent("timer")

    inst:AddComponent("spellpower")
    inst.components.spellpower:SetPercent(0.5)

    --------------------------
    inst.components.health:SetMaxHealth(80)

    inst.components.combat:SetShouldRecoilFn(ShouldRecoilFn)

    inst.components.sanity:SetMax(80)
    inst.components.hunger:SetMax(200)

    inst.components.temperature.hurtrate = 0.5

    inst.components.eater:SetOnEatFn(OnEat)
    inst.components.eater.stale_hunger = TUNING.WICKERBOTTOM_STALE_FOOD_HUNGER
    inst.components.eater.stale_health = TUNING.WICKERBOTTOM_STALE_FOOD_HEALTH
    inst.components.eater.spoiled_hunger = TUNING.WICKERBOTTOM_SPOILED_FOOD_HUNGER
    inst.components.eater.spoiled_health = TUNING.WICKERBOTTOM_SPOILED_FOOD_HEALTH

    inst:ListenForEvent("hungerdelta", musha_taste)
    inst:ListenForEvent("killed", onkilll)
    inst:ListenForEvent("death", ondeath)

    inst._wasnomorph = nil
    inst.talksoundoverride = nil
    inst.hurtsoundoverride = nil

    inst.components.talker.fontsize = 28

    inst:AddComponent("reader")

    inst.components.foodaffinity:AddPrefabAffinity("taffy", TUNING.AFFINITY_15_CALORIES_LARGE)

    inst.sleep_on = false
    inst.tiny_sleep = false
    phasechange(inst)

    inst.sleep_test = inst:DoPeriodicTask(0, sleep_test)
    inst.consume_sleep1 = inst:DoPeriodicTask(1, consume_stamina)
    inst.on_fatigue = inst:DoPeriodicTask(1, on_fatigue)
    inst.sleep_temp_min = TUNING.SLEEP_TARGET_TEMP_BEDROLL_FURRY
    inst.sleep_temp_max = TUNING.SLEEP_TARGET_TEMP_BEDROLL_FURRY * 1.5
    inst.sleepheal = inst:DoPeriodicTask(5, onsleepheal)
    inst.summon_drake = inst:DoPeriodicTask(6, summon_drake)
    inst.light_call = inst:DoPeriodicTask(0, light_call)
    inst.summon_lighting = inst:DoPeriodicTask(15, summon_lighting)

    inst.manashield = inst:DoPeriodicTask(20, function(inst)

    end)

    --监听attacked，被攻击后生成护盾
    inst.Call_lightining_defense = function(attacked, data)

        inst.music_armor = false

        if inst.LightWatcher:IsInLight() and data and data.attacker --[[and data.attacker.components.burnable]] and not inst.fberserk and not inst.berserks and data.attacker.components.health ~= nil and not data.attacker.components.health:IsDead() and not data.attacker:HasTag("thorny") and not data.attacker:HasTag("shadowcreature") and not data.attacker:HasTag("burn") and not data.attacker:HasTag("groundspike") and data.attacker.components.locomotor and inst.components.sanity.current >= 10 then
            data.attacker:AddTag("burn")
            SpawnPrefab("sparks").Transform:SetPosition(data.attacker:GetPosition():Get())
        end
    end
    inst:ListenForEvent("attacked", inst.Call_lightining_defense, inst)
    inst:ListenForEvent("onhitother", Call_lightining_attack)
    inst.Call_lightining_check = inst:DoPeriodicTask(0.5, Call_lightining_check)
    inst.Call_lightining_debuff = inst:DoPeriodicTask(0, Call_lightining_debuff)
    inst.berserk_changer = inst:DoPeriodicTask(1, berserk_changer)

    inst:DoPeriodicTask(2, function()
        local x, y, z = inst.Transform:GetWorldPosition()
        local yamche = TheSim:FindEntities(x, y, z, 20, { "yamche" })
        for k, v in pairs(yamche) do
            if v.components.follower and v.components.follower.leader and inst.components.leader:IsFollower(v) then
                if inst.berserks or inst.fberserk then
                    if not v.crazyness then
                        v.crazyness = true
                    end
                elseif not inst.berserks and not inst.fberserk and not v.peace then
                    if v.crazyness then
                        v.crazyness = false
                    end
                end
            end
        end
    end)

    --sleep hit
    inst.wakefn = function(attacked, data)
        if data and data.attacker and (inst.sleep_on or inst.tiny_sleep) and data.attacker.components.combat then
            inst.sleep_on = false
            inst.tiny_sleep = false
            inst.sg:GoToState("wakeup")
            inst.musha_press = false
            inst:DoTaskInTime(1, function()
                inst.music_armor = false
            end)
        end
    end
    inst:ListenForEvent("attacked", inst.wakefn, inst)

    if not inst.no_bodyguard then
        inst.guardianfn = function()
            guard(inst)
        end
        inst:ListenForEvent("attacked", inst.guardianfn)
    end

    inst:DoPeriodicTask(3, function()
        if TheWorld.state.isfullmoon and TheWorld.state.isnight then
            inst.components.sanity:DoDelta(1)
        end
    end)

    inst.time_perfomance = inst:DoPeriodicTask(1, function()
        if inst.sleep_on and inst.music < 100 then
            inst.music = inst.music + inst.music_diff
        end
    end)

    inst.check_sleeping = inst:DoPeriodicTask(2, function()

        --musha处于寒冷或炎热状态并有免疫伤害时，会持续掉蓝
        if inst.components.temperature ~= nil then
            if inst:IsFreezing() and inst.components.temperature:GetCurrent() < 0 then
                inst.unstable_mana = true
            elseif inst:IsOverheating() and inst.components.temperature:GetCurrent() > TUNING.OVERHEAT_TEMP then
                inst.unstable_mana = true
            elseif inst.components.temperature:GetCurrent() >= 0 or inst.components.temperature:GetCurrent() <= TUNING.OVERHEAT_TEMP then
                inst.unstable_mana = false
            end
        end

        if (inst.sleep_on or inst.tiny_sleep) and not inst.sg:HasStateTag("tent") then
            local max_music = 100
            local min_music = 0
            local mxx = math.floor(max_music - min_music)
            local curr = math.floor(inst.music - min_music)
            local musics = "" .. math.floor(curr * 100 / mxx) .. "%"
            inst.components.talker:StopIgnoringAll("sleeping")
            inst.components.talker.fontsize = 22
            inst.components.talker:Say("[" .. STRINGS.MUSHA_LEVEL_MUSIC .. "]: " .. (musics))
        end
    end)

    --icon badge
    CheckStatusSleep(inst)

    inst.Valkyrie_all = inst:DoPeriodicTask(0, on_Valkyrie_all)
    inst.phasechange = inst:DoPeriodicTask(0, phasechange)

    inst:ListenForEvent("hungerdelta", hungrycheck)
    --inst:ListenForEvent("hungerdelta", active_sparkshield)
    inst:ListenForEvent("hungerdelta", flameshield_active)

    ---berserk passive skill
    inst:ListenForEvent("onhitother", berserk_hit)

    inst.On_freeze = function(_, data)
        if inst.berserk and data.attacker and data.attacker.components.freezable and not data.attacker:HasTag("thorny") and not data.attacker:HasTag("shadowcreature") and not data.attacker.freezy then
            data.attacker.components.freezable:AddColdness(0.5)
            data.attacker.components.freezable:SpawnShatterFX()
            data.attacker.freezy = true
        end
    end
    inst:ListenForEvent("attacked", inst.On_freeze)

    inst.on_shard_freeze = function(_, data)
        local weapon = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if data.attacker and not data.attacker:HasTag("thorny") and not data.attacker:HasTag("shadowcreature") and data.attacker.components.health and data.attacker.components.combat then
            if weapon and weapon:HasTag("frost_hammer") then
                if inst.f_attack and data.attacker and data.attacker.components.freezable then
                    local prefab = "icespike_fx_" .. math.random(1, 4)
                    local fx = SpawnPrefab(prefab)
                    local shards = math.random(0.75, 1.25)
                    fx.Transform:SetScale(shards, shards, shards)
                    fx.Transform:SetPosition(data.attacker:GetPosition():Get())

                    data.attacker.components.freezable:AddColdness(0.4)
                    data.attacker.components.freezable:SpawnShatterFX()
                end
            end
            if data.attacker.components.burnable and data.attacker.components.burnable:IsBurning() and not data.attacker:HasTag("buzzard") then
                data.attacker.components.burnable:Extinguish()
            end
        end
    end
    inst:ListenForEvent("attacked", inst.on_shard_freeze)

    moon_berserk(inst)
    --isfullmoon是个 boolean 变量，只有当它的值发生 false→true或 true→false变化时，回调才会被调用, 也就是进入满月和离开满月会回调一次
    inst:WatchWorldState("isfullmoon", moon_berserk)

    -------------
    inst._blooming = false
    inst.DoTrail = DoTrail
    inst.StartBlooming = StartBlooming
    inst.StopBlooming = StopBlooming
    inst.OnEntityWake = ForestOnEntityWake
    inst.OnEntitySleep = ForestOnEntitySleep

    Sp(inst)
    -------------
    HealthRegen(inst)

    ShieldOn(inst)
    Critical(inst)

    inst:ListenForEvent("stamina_sleepdelta", fns.StaminaSleepDelta)
    inst:ListenForEvent("equip", fns.Equip)
    inst:ListenForEvent("unequip", fns.UnEquip)
    inst:ListenForEvent("timerdone", TimerDone)

    inst.SetDifficultyStatus = SetDifficultyStatus
    inst.ShowInfo = ShowInfo
    inst.MushaSKILLINFO = MushaSKILLINFO
    inst.Lightning_a = Lightning_a

    inst.OnLoad = OnLoad
    inst.OnNewSpawn = OnLoad

    inst.OnSave = OnSave
    inst.OnPreLoad = OnPreLoad

    return inst
end

return MakePlayerCharacter("musha", prefabs, assets, common_postinit, master_postinit, start_inv)
