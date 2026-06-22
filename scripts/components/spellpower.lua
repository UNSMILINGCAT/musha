--------------------------------------------------------------------------
-- 状态判断（统一接口）
--------------------------------------------------------------------------
local STATES = {
    IS_SLEEPING = function(inst)
        return inst.sleep_on
    end,
    IS_TINY_SLEEP = function(inst)
        return inst.tiny_sleep
    end,
    IS_VALKYRIE = function(inst)
        return inst.active_valkyrie
    end,
    IS_BERSERK = function(inst)
        return inst.berserk or inst.fberserk
    end,
    IS_NORMAL = function(inst)
        return inst.strength == "full" or inst.strength == "normal"
    end,
    IS_UNSTABLE = function(inst)
        return inst.unstable_mana
    end,
    HAS_MANA_SHIELD = function(inst)
        return not inst.components.timer:TimerExists("forcefield")
    end,
}

--------------------------------------------------------------------------
-- 难度回蓝倍率表（核心优化点）
--------------------------------------------------------------------------
local REGEN_TABLE = {
    [STATES.IS_SLEEPING] = {
        veasy = 4,
        easy = 3,
        normal = 2,
        hard = 1,
        hardcore = 0.5,
    },
    [STATES.IS_TINY_SLEEP] = {
        veasy = 1,
        easy = 0.5,
        normal = 0.25,
        hard = 0.1,
        hardcore = 0.1,
    },
    [STATES.IS_VALKYRIE] = {
        veasy = 0.3,
        easy = 0.2,
        normal = 0.1,
        hard = 0.05,
        hardcore = 0.025,
    },
    [STATES.IS_BERSERK] = {
        veasy = 0.6,
        easy = 0.4,
        normal = 0.2,
        hard = 0.1,
        hardcore = 0.1,
    },
    [STATES.IS_NORMAL] = {
        veasy = 0.1,
        easy = 0.05,
        normal = 0.01,
        hard = 0,
        hardcore = 0,
    },
}

--------------------------------------------------------------------------
-- 获取难度 key
--------------------------------------------------------------------------
local function GetDifficultyKey(inst)
    if inst.dmana_veasy then
        return "veasy"
    end
    if inst.dmana_easy then
        return "easy"
    end
    if inst.dmana_normal then
        return "normal"
    end
    if inst.dmana_hard then
        return "hard"
    end
    return "hardcore"
end

local function OnMax(self, max)
    self.inst.replica.spellpower:SetMax(max)
end

local function OnCurrent(self, current)
    self.inst.replica.spellpower:SetCurrent(current)
end

local function OnTaskTick(inst, self, period)
    self:DoRegen(period)
end

local SpellPower = Class(function(self, inst)
    self.inst = inst
    self.max = 100
    self.current = 50

    local period = 1
    self.inst:DoPeriodicTask(period, OnTaskTick, nil, self, period)

end, nil, {
    max = OnMax,
    current = OnCurrent
})

function SpellPower:OnSave()
    return {

        max = self.max,
        current = self.current or 0
    }
end

function SpellPower:OnLoad(data)
    if data ~= nil then
        self.max = data.max
        self.current = data.current
        self:DoDelta(0)
    end
end

function SpellPower:LongUpdate(dt)
    self:DoRegen(dt)
end

function SpellPower:GetPercent()
    return self.current / self.max
end

function SpellPower:GetDebugString()
    return string.format("%2.2f / %2.2f", self.current, self.max)
end

function SpellPower:SetMax(amount)
    self.max = amount
    self.current = amount
end

function SpellPower:DoDelta(delta, overtime, ignore_invincible)
    if not ignore_invincible and (self.inst.components.health.invincible == true and not self.inst.sg:HasStateTag("tent")) or self.inst.is_teleporting == true then
        return
    end

    local old = self.current
    local new = math.clamp(self.current + delta, 0, self.max)

    self.current = new
    self.inst:PushEvent("spellpowerdelta", { oldpercent = old / self.max, newpercent = self.current / self.max, overtime = overtime })
end

function SpellPower:SetPercent(p, overtime)
    local old = self.current
    self.current = p * self.max
    self.inst:PushEvent("spellpowerdelta", { oldpercent = old / self.max, newpercent = p, overtime = overtime })
end

function SpellPower:DoRegen(dt)
    local inst = self.inst

    -- 不稳定法力
    if STATES.IS_UNSTABLE(inst) then
        if self.current > 0 then
            local regen = STATES.HAS_MANA_SHIELD(inst) and -1 or 0
            self:DoDelta(dt * regen, true)
        end
        return
    end

    if self.current >= self.max then
        return
    end

    local difficulty = GetDifficultyKey(inst)
    local regen = 0.01

    for state_fn, cfg in pairs(REGEN_TABLE) do
        if state_fn(inst) then
            regen = cfg[difficulty] or regen
            break
        end
    end
    self:DoDelta((dt * regen), true)
end
return SpellPower