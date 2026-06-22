local function OnTimerDone(inst, data)
    if data.name == "buffover" then
        inst.components.debuff:Stop()
    end
end
--免疫攻击伤害
local function ShouldRecoilFn(inst, attacker, weapon, damage)
    if damage and damage > 0 then
        inst:AddDebuff("musha_forcefield", "musha_forcefield")
        inst.SoundEmitter:PlaySound("dontstarve/characters/wendy/abigail/shield/on")
        local buff = inst:GetDebuff("buff_musha_forceshield")
        if buff then
            buff.components.debuff:Stop()
        end
        return true
    end
end
---重置buff持续时间
local function SetBuffDuration(inst, duration)
    inst.components.timer:StopTimer("buffover")
    if duration then
        inst.components.timer:StartTimer("buffover", duration)
    end
end

local function MakeBuff(name, onattachedfn, onextendedfn, ondetachedfn, duration, priority, prefabs)
    local function OnAttached(inst, target)
        inst.entity:SetParent(target.entity)
        inst.Transform:SetPosition(0, 0, 0) --in case of loading
        inst:ListenForEvent("death", function()
            inst.components.debuff:Stop()
        end, target)

        if onattachedfn ~= nil then
            onattachedfn(inst, target)
        end
    end

    local function OnExtended(inst, target)
        --重置buff时间
        SetBuffDuration(inst, duration)

        if onextendedfn ~= nil then
            onextendedfn(inst, target)
        end
    end

    local function OnDetached(inst, target)
        if ondetachedfn ~= nil then
            ondetachedfn(inst, target)
        end
        inst:Remove()
    end

    local function fn()
        local inst = CreateEntity()

        if not TheWorld.ismastersim then
            inst:DoTaskInTime(0, inst.Remove)
            return inst
        end

        inst.entity:AddTransform()

        inst.entity:Hide()
        inst.persists = false

        inst:AddTag("CLASSIFIED")

        inst:AddComponent("debuff")
        inst.components.debuff:SetAttachedFn(OnAttached)
        inst.components.debuff:SetDetachedFn(OnDetached)
        inst.components.debuff:SetExtendedFn(OnExtended)
        inst.components.debuff.keepondespawn = true

        inst:AddComponent("timer")
        if duration then
            inst.components.timer:StartTimer("buffover", duration)
        end

        inst:ListenForEvent("timerdone", OnTimerDone)

        inst.SetBuffDuration = SetBuffDuration

        return inst
    end

    return Prefab("buff_" .. name, fn, nil, prefabs)
end
--buff列表
local buffs = {
    {
        name = "mushabuilder",
        onattachedfn = function(inst, target)
            if target.components.builder then
                target.components.builder.musha_tagbuildmode = true
            end
        end,
        ondetachedfn = function(inst, target)
            if target.components.builder then
                target.components.builder.musha_tagbuildmode = false
            end
        end,
        duration = TUNING.BUFF_MUSHABUILDER or 180
    },
    {
        name = "musha_forceshield",
        onattachedfn = function(inst, target)
            if target.components.combat then
                target.components.combat:SetShouldRecoilFn(ShouldRecoilFn)
            end
        end,
        ondetachedfn = function(inst, target)
            if target.components.combat then
                target.components.combat:SetShouldRecoilFn(nil)
            end
        end,
    },
}
local ret = {}
for k, v in pairs(buffs) do
    table.insert(ret, MakeBuff(v.name, v.onattachedfn, v.onextendedfn, v.ondetachedfn, v.duration))
end

return unpack(ret)