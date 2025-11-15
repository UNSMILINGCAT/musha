local assets = {
    Asset("ANIM", "anim/bowm.zip"),
    Asset("ANIM", "anim/swap_bowm.zip"),
    Asset("ANIM", "anim/swap_bowm2.zip"),
    --Asset("ANIM", "anim/swap_bowm3.zip"),
    Asset("ANIM", "anim/swap_bowm_boost.zip"),
    Asset("ANIM", "anim/swap_bowm_broken.zip"),

    Asset("ATLAS", "images/inventoryimages/bowm.xml"),
    Asset("IMAGE", "images/inventoryimages/bowm.tex"),

}

local prefabs = {
}

local function boostFX(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        if inst.boost then
            local change_fx = SpawnPrefab("firesplash_fx")
            change_fx.Transform:SetScale(0.2, 0.2, 0.2)
            local follower = change_fx.entity:AddFollower()
            follower:FollowSymbol(owner.GUID, "swap_object", 1, -100, 1)
        else
            local fx = SpawnPrefab("lantern_winter_fx_held2")
            local followerx = fx.entity:AddFollower()
            followerx:FollowSymbol(owner.GUID, "swap_object", 1, -150, 1)
        end
    end
end

local function changeAnim(inst, owner)
    if not owner then
        return
    end
    if inst.broken then
        owner.AnimState:OverrideSymbol("swap_object", "swap_bowm_broken", "bowm")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    elseif not inst.boost then
        owner.AnimState:OverrideSymbol("swap_object", "swap_bowm", "bowm")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    elseif inst.boost then
        owner.AnimState:OverrideSymbol("swap_object", "swap_bowm_boost", "swap_bowm_boost")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
end

local function say(inst)
    if inst.broken then
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    elseif inst.boost then
        local fire = inst.level < 250 and "(20D/20C)" or inst.level >= 250 and inst.level < 1400 and "(30D/30C)" or "(40D/40C)" or ""
        local musha_weapon_sanity = inst.level >= 1400 and STRINGS.MUSHA_WEAPON_SANITY or ""
        --san吸收
        local sanity = inst.level >= 1400 and inst.level < 4000 and "(1/15C)" or inst.level >= 4000 and "(2/20C)" or ""
        inst.components.talker:Say(string.format("%s\n%s(%d)\n%s %s\n%s %s", STRINGS.MUSHA_WEAPON_BB_BOW, STRINGS.MUSHA_WEAPON_DAMAGE, inst.components.weapon:GetDamage(), STRINGS.MUSHA_WEAPON_FIRE, fire, musha_weapon_sanity, sanity))
    else
        local musha_weapon_poison = inst.lv <= 10 and "(4D/30C)" or (inst.lv > 10 and inst.lv <= 20 and "(8D/35C)") or "(120D/40C)"
        local musha_weapon_sanity = inst.lv >= 30 and STRINGS.MUSHA_WEAPON_SANITY .. "\n(1/25C)" or inst.lv >= 21 and STRINGS.MUSHA_WEAPON_SANITY .. "\n(2/30C)" or ""
        inst.components.talker:Say(string.format("[%s(%d)]\n%s(%d)\n%s %s\n%s", STRINGS.MUSHA_WEAPON_BB_VIPER, inst.lv, STRINGS.MUSHA_WEAPON_DAMAGE, inst.components.weapon:GetDamage(), STRINGS.MUSHA_WEAPON_POISON, musha_weapon_poison, musha_weapon_sanity))
    end
end

local function TakeItem_effect(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.2, 0.2, 0.2)
        fx.Transform:SetPosition(owner:GetPosition():Get())
    end
end

---更新伤害
local function Upgradedamage(inst)
    if inst.broken then
        inst.boost = false
        inst.components.weapon:SetDamage(1)
    else
        inst.components.weapon:SetDamage(20 + inst.lv)
    end
    say(inst)
end

local function levelexp(inst, data)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
        Upgradedamage(inst)
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_BOW .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_BOW .. "] \n[MAX]")
    end
end

local function onpreload(inst, data)
    if data then
        inst.lv = data.lv or 1
        inst.level = data.level
    end
end

local function OnLoad(inst)
    Upgradedamage(inst)
end

local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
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
                inst.forge_lv = v.forge_lv
                inst.active_forge = false
            end
        end
    end
end
-------- --------
local function OnRepaired(inst, item, data)
    inst.broken = false
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    TakeItem_effect(inst)
    Upgradedamage(inst)
    if not inst.forgelab_on then
        if inst.level <= 4600 then
            local exp = math.random() < expchance1 and 2 or math.random() < expchance2 and 5 or math.random() < expchance3 and 8 or 1
            inst.level = inst.level + exp
            if exp > 1 then
                inst.components.talker:Say(string.format("[%s]\n%s +(%d)\n[%s]%d", STRINGS.MUSHA_WEAPON_SWORD_BOW, STRINGS.MUSHA_ITEM_LUCKY, exp, STRINGS.MUSHA_ITEM_GROWPOINTS, inst.level), 0)
            end
        end
    elseif inst.forgelab_on then
        inst.active_forge = true
        forgelab(inst)
        local exp = inst.forge_lv and (inst.forge_lv >= 5 and 30 or inst.forge_lv >= 4 and 20 or inst.forge_lv >= 3 and 10 or inst.forge_lv >= 2 and 5 or inst.forge_lv >= 1 and 2) or 1
        if inst.level <= 4600 then
            inst.level = inst.level + exp
            inst.components.talker:Say(string.format("%s\n+(%d)\n[%s]%d", STRINGS.MUSHA_TALK_FORGE_LUCKY, exp, STRINGS.MUSHA_ITEM_GROWPOINTS, inst.level))
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
    levelexp(inst)
end

local function fire_arrow(inst, attacker, target)
    if not attacker:HasTag("framea") and not attacker:HasTag("lightningblue1") and not attacker:HasTag("lightningblue2") then
        if math.random() < 0.7 and target.components.health and not target.components.health:IsDead() and target:HasTag("bird") then
            target:DoTaskInTime(0.3, function()
                if not target.components.health:IsDead() then
                    target.sg:GoToState("flyaway")

                end
            end)
        end

        if math.random() < 0.5 and target.components.health and not target.components.health:IsDead() and (target:HasTag("rabbit") or target:HasTag("butterfly")) then
            if target:HasTag("rabbit") and not target.components.health:IsDead() then
                target:DoTaskInTime(0.3, function()
                    target:PushEvent("gohome")
                end)
            end

        end

        if target:HasTag("rabbit") and target.components.health and not target.components.health:IsDead() then
            target:DoTaskInTime(0.3, function()
                target:PushEvent("gohome")
            end)
        end

    end
end

local function off(inst)
    local owner = inst.components.inventoryitem.owner
    if owner then
        inst.boost = false
        owner.bowm = false
        inst:RemoveTag("bowm")
        inst:RemoveTag("blowdart")
        inst.components.weapon:SetProjectile(nil)
        inst.components.weapon:SetRange(0)
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        changeAnim(inst, owner)
        boostFX(inst)
    end
end

local function on(inst)
    local owner = inst.components.inventoryitem.owner
    if owner then
        if inst.broken then
            owner.bowm = false
            inst:RemoveTag("bowm")
            inst:RemoveTag("blowdart")
            owner.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
        elseif inst.proj then
            inst.boost = true
            owner.bowm = true
            inst:AddTag("bowm")
            inst:AddTag("blowdart")
            inst.components.weapon:SetRange(12, 15)
            inst.components.weapon:SetProjectile(inst.proj or "bowm_projectile")
            inst.components.weapon:SetOnProjectileLaunch(fire_arrow)
            inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
            changeAnim(inst, owner)
            boostFX(inst)
        end
    end
end

local function OnStopUse(inst)
    off(inst)
    say(inst)
end

local function onattack_Flame(inst, attacker, target)
    if not inst.proj and inst:HasTag("bowm") and inst.boost then
        OnStopUse(inst)
        attacker.components.talker:Say(STRINGS.MUSHA_WEAPON_BB_ARROWS)
    end

    local poisone_1 = 0.3
    local poisone_2 = 0.35
    local poisone_3 = 0.4

    local flamechanceb = 0.2
    local flamechance2b = 0.3
    local flamechance3b = 0.4
    local expchance = 0.1

    if math.random() < expchance and not inst.broken and inst.level <= 4000 then
        inst.level = inst.level + 1
        levelexp(inst)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON .. ":GP+1")
    end
    if target and not target:HasTag("smashable") and not target:HasTag("companion") and not target:HasTag("yamcheb") and not target:HasTag("yamche") and (target.components.burnable or target.components.freezable) then
        if target.components.locomotor and target.components.health and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and not inst.boost then
            local random = math.random() < poisone_1 and inst.level < 250 or math.random() < poisone_2 and inst.level >= 250 and inst.level < 1400 or math.random() < poisone_3 and inst.level >= 1400
            local damage = inst.level < 250 and 4 or inst.level >= 250 and inst.level < 1400 and 8 or 12
            local duration = inst.level < 250 and 9 or inst.level >= 250 and inst.level < 1400 and 12 or 15
            if random and not inst.boost and not target:HasTag("slow_poison") then
                local poison = SpawnPrefab("poisonbubble_short2")
                poison.Transform:SetPosition(target:GetPosition():Get())
                poison.Transform:SetScale(0.3, 0.3, 0.3)
                target:AddTag("slow_poison")
                if poison and target:HasTag("slow_poison") then
                    local follower = poison.entity:AddFollower()
                    if not target:HasTag("cavedweller") then
                        follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, -10, 0.5)
                    else
                        follower:FollowSymbol(target.GUID, "body", 0, -10, 0.5)
                    end
                end
                target:DoPeriodicTask(3, function()
                    if target:IsValid() and target:HasTag("slow_poison") and target.components.combat and not target.components.health:IsDead() then
                        if target:HasTag("epic") then
                            target.components.health:DoDelta(-damage)
                        else
                            target.components.combat:GetAttacked(inst, damage)
                        end
                    end
                end)
                target:DoTaskInTime(duration, function()
                    target:RemoveTag("slow_poison")
                    poison:Remove()
                end)
            end
        elseif target.components.health and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.boost then
            if not (target:HasTag("bird") or target:HasTag("rabbit") or target:HasTag("butterfly")) then
                local random = math.random() < flamechanceb and inst.level < 250 or math.random() < flamechance2b and inst.level >= 250 and inst.level < 1400 or math.random() < flamechance3b and inst.level >= 1400
                local damage = inst.level < 250 and 20 or inst.level >= 250 and inst.level < 1400 and 30 or 40
                if random and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.boost then
                    local fx = SpawnPrefab("firesplash_fx")
                    fx.Transform:SetScale(0.4, 0.4, 0.4)
                    fx.Transform:SetPosition(target:GetPosition():Get())
                    if target.components.burnable then
                        target.components.burnable:Ignite()
                    end
                    target.components.health:DoDelta(-damage)
                end
            end
        end

        if math.random() < 0.15 and target.components.health and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.level >= 1400 and inst.level < 4000 then
            local fx = SpawnPrefab("statue_transition")
            local pos = Vector3(target.Transform:GetWorldPosition())
            fx.Transform:SetPosition(pos:Get())
            attacker.components.sanity:DoDelta(1)
        elseif math.random() < 0.2 and target.components.health and not target:HasTag("shadowcreature") and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.level >= 4000 then
            local fx = SpawnPrefab("statue_transition")
            local pos = Vector3(target.Transform:GetWorldPosition())
            fx.Transform:SetPosition(pos:Get())
            attacker.components.sanity:DoDelta(2)
        end
    end

    if target.components.sleeper and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end
    if target.components.burnable and target.components.burnable:IsBurning() and not target:HasTag("buzzard") then
        target.components.burnable:Extinguish()
    end
end

local function onequip(inst, owner)
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
    owner.fire = true
    changeAnim(inst, owner)
    say(inst)
end

local function onunequip(inst, owner)
    owner.fire = false
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    if inst.components.container ~= nil then
        inst.components.container:Close()
    end
end

local function OnUse(inst)
    on(inst)
    say(inst)
end

local function OnAmmoLoaded(inst, data)
    if inst.components.weapon ~= nil then
        if data ~= nil and data.item ~= nil then
            local proj = data.item.prefab .. "_proj"
            inst.proj = PrefabExists(proj) and proj or "bowm_projectile"
            data.item:PushEvent("ammoloaded", { slingshot = inst })
            on(inst)
        end
    end
end

local function OnAmmoUnloaded(inst, data)
    if inst.components.weapon ~= nil then
        inst.proj = nil
        if data ~= nil and data.prev_item ~= nil then
            data.prev_item:PushEvent("ammounloaded", { slingshot = inst })
        end
    end
    off(inst)
end

local function OnProjectileLaunched(inst, attacker, target)
    if inst.components.container ~= nil then
        local ammo_stack = inst.components.container:GetItemInSlot(1)
        local item = inst.components.container:RemoveItem(ammo_stack, false)
        if item ~= nil then
            if item == ammo_stack then
                item:PushEvent("ammounloaded", { slingshot = inst })
            end
            item:Remove()
        end
    end
end

local function OnFinished(inst)
    inst.broken = true
    OnStopUse(inst)
    TakeItem_effect(inst)
    Upgradedamage(inst)
end

local function mushabow()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:AddLight()
    inst.Light:SetRadius(.4)
    inst.Light:SetFalloff(.5)
    inst.Light:SetIntensity(.5)
    inst.Light:SetColour(80 / 255, 120 / 255, 250 / 255)
    inst.Light:Enable(true)

    MakeInventoryPhysics(inst)

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("bowm.tex")

    inst.AnimState:SetBank("bowm")
    inst.AnimState:SetBuild("bowm")
    inst.AnimState:PlayAnimation("idle")

    --inst:AddTag("bowm") inst:AddTag("blowdart")
    --inst:AddTag("sharp")
    inst:AddTag("musha_items")
    inst:AddTag("musha_useitem")
    inst:AddTag("waterproofer")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.65, 1)
    inst.components.talker.offset = Vector3(200, -250, 0)
    inst.components.talker.symbol = "swap_object"

    local swap_data = { bank = "bowm", anim = "anim" }
    MakeInventoryFloatable(inst, "small", 0.2, 0.80, nil, nil, swap_data)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup("slingshot")
        end
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("weapon")
    inst.components.weapon:SetOnAttack(onattack_Flame)
    inst.components.weapon:SetOnProjectileLaunched(OnProjectileLaunched)
    inst.components.weapon:SetProjectile(nil)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("slingshot")
    inst.components.container.canbeopened = false
    inst:ListenForEvent("itemget", OnAmmoLoaded)
    inst:ListenForEvent("itemlose", OnAmmoUnloaded)

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "bowm"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/bowm.xml"

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(OnUse)
    inst.components.useableitem.mushaOnStopUseFn = OnStopUse
    inst.components.useableitem.inuse = true

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = not getmushashare() and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(500)
    inst.components.finiteuses:SetUses(500)
    inst.components.finiteuses:SetOnFinished(OnFinished)

    inst:AddComponent("musha_repairable")
    inst.components.musha_repairable:SetOnRepairedFn(OnRepaired)
    inst.components.musha_repairable.repairmaterial = "musha_item"
    inst.components.musha_repairable.justrunonrepaired = true

    inst.lv = 1
    inst.level = 0
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)
    return inst
end

return Prefab("common/inventory/bowm", mushabow, assets, prefabs)
