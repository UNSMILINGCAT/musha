local fns = {}
local assets = {
    Asset("ANIM", "anim/phoenixspear.zip"),
    Asset("ANIM", "anim/swap_phoenixspear.zip"),
    Asset("ANIM", "anim/swap_phoenixspear2.zip"),
    Asset("ANIM", "anim/swap_phoenixspear_2r.zip"),
    Asset("ANIM", "anim/swap_phoenixspear_broken.zip"),
    Asset("ATLAS", "images/inventoryimages/phoenixspear.xml"),
    Asset("IMAGE", "images/inventoryimages/phoenixspear.tex"),

}
---------------------------

---工作效率
local function work(inst)
    if inst.boost then
        inst.components.tool:OnRemoveFromEntity()
        inst.components.tool:SetAction(ACTIONS.DIG, 1 + inst.lv * .3)
    end
end

local function levelexp(inst, data)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
        inst.components.fueled.rate = -inst.lv * .1
        work(inst)
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_SPEAR .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_SPEAR .. "] \n[MAX]")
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
        if data.boost then
            inst.boost = data.boost
        end
        if data.broken then
            inst.broken = data.broken
        end
    end
end

local function OnLoad(inst, data)
    fns.Upgradedamage(inst)
    if inst.boost then
        fns.on_boost(inst)
    end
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
    data.charge_time = inst.charge_time
    data.boost = inst.boost
    data.broken = inst.broken
    --保存位面伤害
    data.basedamage = inst.components.planardamage and inst.components.planardamage:GetBaseDamage()
end

local function OnDurability(inst, data)
    inst.broken = true
    inst.components.weapon:SetDamage(1)
    inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    fns.off_boost(inst)
    fns.changeAnim(inst)
end

local function onblink(staff, pos, caster)

    if caster.components.sanity ~= nil then
        caster.components.sanity:DoDelta(-6)
    end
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
        if inst.components.blinkstaff ~= nil then
            inst:RemoveComponent("blinkstaff")
        end
    elseif not inst.broken then
        if inst.boost then
            local str = inst.lv <= 10 and "(2D/30C)" or (inst.lv > 10 and inst.lv <= 20 and "(4D/40C)") or "(8D/50C)"
            local strLv = inst.lv < 30 and inst.lv or "Max30"
            inst.components.weapon:SetDamage(50 + 5 * inst.lv)
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SPEAR_FROST .. "]\n (" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_ITEM_FREEZE .. " " .. str)
        elseif not inst.boost then
            local str = inst.lv <= 10 and "(10D/12C)" or (inst.lv > 10 and inst.lv <= 20 and "(15D/20C)") or "(20D/28C)"
            local strLv = inst.lv < 30 and inst.lv or "Max30"
            inst.components.weapon:SetDamage(34 + inst.lv)
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SPEAR_FIRE .. "]\n (" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_FIRE .. " " .. str)
        end
    end
end
-------- --------
-------- --------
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
    fns.changeAnim(inst)
    if not inst.forgelab_on then
        if math.random() < expchance1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_SPEAR .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_SPEAR .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4500 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_SPEAR .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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
-------- --------

local function onattack_FRAME(inst, attacker, target)

    local owner = inst.components.inventoryitem.owner
    local framechance1 = 0.12
    local framechance2 = 0.20
    local framechance3 = 0.28
    local framechance4 = 0.36
    local freezechance1 = 0.3
    local freezechance2 = 0.4
    local freezechance3 = 0.5
    local freezechance4 = 0.6

    local expchance = 0.05
    local damagedur1 = 0.2
    local damagedur2 = 0.5
    local damagedur3 = 0.7
    local damagedur4 = 1

    if math.random() < expchance and not inst.broken and inst.level < 4000 then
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
        local splash = SpawnPrefab("splash")
        local pos = Vector3(target.Transform:GetWorldPosition())
        splash.Transform:SetPosition(pos:Get())
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    end

    if not inst.boost and not inst.broken then

        if target and inst.level < 250 and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and math.random() < framechance1 then
            local fx = SpawnPrefab("firesplash_fx")
            fx.Transform:SetScale(0.4, 0.4, 0.4)
            fx.Transform:SetPosition(target:GetPosition():Get())
            if target.components.burnable then
                target.components.burnable:Ignite()
            end
            target.components.health:DoDelta(-10)
        elseif target and inst.level >= 250 and inst.level < 1400 and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and math.random() < framechance2 then
            local fx = SpawnPrefab("firesplash_fx")
            fx.Transform:SetScale(0.4, 0.4, 0.4)
            fx.Transform:SetPosition(target:GetPosition():Get())
            if target.components.burnable then
                target.components.burnable:Ignite()
            end
            target.components.health:DoDelta(-15)
        elseif target and inst.level >= 1400 and inst.level < 2200 and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and math.random() < framechance3 then
            local fx = SpawnPrefab("firesplash_fx")
            fx.Transform:SetScale(0.4, 0.4, 0.4)
            fx.Transform:SetPosition(target:GetPosition():Get())
            if target.components.burnable then
                target.components.burnable:Ignite()
            end
            target.components.health:DoDelta(-20)
        elseif target and inst.level >= 2200 and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and math.random() < framechance4 then
            local fx = SpawnPrefab("firesplash_fx")
            fx.Transform:SetScale(0.4, 0.4, 0.4)
            fx.Transform:SetPosition(target:GetPosition():Get())
            if target.components.burnable then
                target.components.burnable:Ignite()
            end
            target.components.health:DoDelta(-25)
            if inst.level >= 4000 and math.random() < 0.4 then
                local fx2 = SpawnPrefab("statue_transition")
                local pos = Vector3(target.Transform:GetWorldPosition())
                fx2.Transform:SetPosition(pos:Get())
                attacker.components.sanity:DoDelta(2)

            end
        end

    elseif inst.boost and target.components.locomotor and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() then

        local fx = SpawnPrefab("groundpoundring_fx")
        local pos = Vector3(target.Transform:GetWorldPosition())
        fx.Transform:SetScale(0.3, 0.3, 0.3)
        fx.Transform:SetPosition(pos:Get())

        if math.random() < freezechance1 and target.components.freezable and inst.level < 250 then
            target.components.freezable:AddColdness(0.12)
            target.components.freezable:SpawnShatterFX()
            target.components.health:DoDelta(-2)
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1, 0.6, 1)
            fx.Transform:SetPosition(target:GetPosition():Get())
        elseif math.random() < freezechance2 and target.components.freezable and inst.level >= 250 and inst.level < 1400 then
            target.components.freezable:AddColdness(0.24)
            target.components.freezable:SpawnShatterFX()
            target.components.health:DoDelta(-4)
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1, 0.8, 1)
            fx.Transform:SetPosition(target:GetPosition():Get())
        elseif math.random() < freezechance3 and target.components.freezable and inst.level >= 1400 and inst.level < 2200 then
            target.components.freezable:AddColdness(0.36)
            target.components.freezable:SpawnShatterFX()
            target.components.health:DoDelta(-8)
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1, 0.9, 1)
            fx.Transform:SetPosition(target:GetPosition():Get())
        elseif math.random() < freezechance4 and target.components.freezable and inst.level >= 2200 then
            target.components.freezable:AddColdness(0.40)
            target.components.freezable:SpawnShatterFX()
            target.components.health:DoDelta(-10)
            local prefab = "icespike_fx_" .. math.random(1, 4)
            local fx = SpawnPrefab(prefab)
            fx.Transform:SetScale(1, 1.1, 1)
            fx.Transform:SetPosition(target:GetPosition():Get())
        end
    end

    if target.components.burnable and target.components.burnable:IsBurning() and not target:HasTag("buzzard") then
        target.components.burnable:Extinguish()
    end
end

function fns.changeAnim(inst, owner)
    owner = owner or inst.components.inventoryitem and inst.components.inventoryitem.owner
    if inst == nil or owner == nil then
        return
    end
    if inst.components.equippable and inst.components.equippable:IsEquipped() then
        if inst.broken then
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixspear_broken", "phoenixspear")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        elseif inst.boost then
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixspear2", "phoenixspear")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixspear", "phoenixspear")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        end
    end
end

function fns.blinkstaff(inst, owner)
    if owner == nil or inst == nil then
        return
    end
    if inst.level >= 4000 then
        if not inst.boost and not inst.broken and not inst.components.blinkstaff and owner.components.sanity.current >= 10 then
            inst:AddComponent("blinkstaff")
            inst.components.blinkstaff:SetFX("sand_puff_large_front", "sand_puff_large_back")
            inst.components.blinkstaff.onblinkfn = onblink
        elseif inst.components.blinkstaff and (inst.boost or inst.broken or owner.components.sanity.current < 10) then
            inst:RemoveComponent("blinkstaff")
        end
    end
end

local function onequip(inst, owner)
    fns.Upgradedamage(inst)

    if not inst.broken then
        if inst.blue then
            local change_fx = SpawnPrefab("lantern_winter_fx_held2")
            local follower = change_fx.entity:AddFollower()
            follower:FollowSymbol(owner.GUID, "swap_object", 1, -300, 1)
            owner.fire = false
            owner.frost = true
            inst.boost = true
            inst.red = false
            inst:AddTag("frost_spear")
        else
            local change_fx = SpawnPrefab("firesplash_fx")
            change_fx.Transform:SetScale(0.2, 0.2, 0.2)
            local follower = change_fx.entity:AddFollower()
            follower:FollowSymbol(owner.GUID, "swap_object", 1, -100, 1)
            owner.frost = false
            owner.fire = false
            inst.red = true
            inst.blue = false
            inst:RemoveTag("frost_spear")
        end

    elseif inst.broken then
        owner.frost = false
        owner.fire = true
        inst.boost = false
        inst.red = true
        inst.blue = false
        inst:RemoveTag("frost_spear")
    end

    fns.changeAnim(inst, owner)

    inst._onsanitydelta = function()
        fns.blinkstaff(inst, owner)
    end
    inst:ListenForEvent("sanitydelta", inst._onsanitydelta, owner)
end

local function onunequip(inst, owner)
    fns.Upgradedamage(inst)
    owner.frost = false
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    owner:RemoveEventCallback("sanitydelta", inst._onsanitydelta, owner)
end

function fns.off_boost(inst)
    local owner = inst.components.inventoryitem.owner
    inst.boost = false
    inst.red = true
    inst.blue = false
    if inst:HasTag("frost_spear") then
        inst:RemoveTag("frost_spear")
    end

    if inst.components.machine then
        inst.components.machine.ison = false
    end

    inst.components.tool:OnRemoveFromEntity()
    if not inst.broken then
        if owner then
            local change_fx = SpawnPrefab("firesplash_fx")
            change_fx.Transform:SetScale(0.2, 0.2, 0.2)
            local follower = change_fx.entity:AddFollower()
            follower:FollowSymbol(owner.GUID, "swap_object", 1, -150, 1)
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    elseif inst.broken then
        inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
    end
    fns.changeAnim(inst)
    fns.Upgradedamage(inst)
    if owner ~= nil then
        owner.fire = true
        owner.frost = false
    end
end

function fns.on_boost(inst)
    local owner = inst.components.inventoryitem.owner
    if inst.broken then
        fns.Upgradedamage(inst)
        inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
    end

    if not inst.broken then
        inst.boost = true

        if inst.components.machine then
            inst.components.machine.ison = true
        end

        if owner then
            local change_fx = SpawnPrefab("lantern_winter_fx_held2")
            local follower = change_fx.entity:AddFollower()
            follower:FollowSymbol(owner.GUID, "swap_object", 1, -300, 1)
            owner.frost = true
            owner.fire = false
        end

        work(inst)

        fns.Upgradedamage(inst)
        inst:AddTag("frost_spear")
        inst.blue = true
        inst.red = false

        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    end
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

    inst.AnimState:SetBank("phoenixspear")
    inst.AnimState:SetBuild("phoenixspear")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("sharp")
    inst:AddTag("metal")
    inst:AddTag("musha_items")
    inst:AddTag("musha_useitem")
    inst:AddTag("musha_planardamage")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("phoenixspear.tex")

    inst:AddTag("waterproofer")
    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.65, 1)
    inst.components.talker.offset = Vector3(200, -250, 0)
    inst.components.talker.symbol = "swap_object"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("tool")
    inst:AddComponent("weapon")
    inst.components.weapon:SetRange(1.1)
    --inst.components.weapon:SetDamage(45)
    inst.components.weapon:SetOnAttack(fns.Upgradedamage)

    inst.components.weapon:SetOnAttack(onattack_FRAME)
    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/phoenixspear.xml"

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(fns.on_boost)
    inst.components.useableitem.mushaOnStopUseFn = fns.off_boost
    inst.components.useableitem.inuse = true

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = not getmushashare() and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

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

    inst.boost = false
    inst.red = true

    inst.lv = 1
    inst.level = 0

    levelexp(inst)
    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = OnLoad

    return inst
end

return Prefab("common/inventory/phoenixspear", fn, assets)
