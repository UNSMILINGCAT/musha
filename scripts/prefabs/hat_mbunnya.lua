local Musha_Armor_SetCondition = require "musha_armor"
local assets = { Asset("ANIM", "anim/hat_mbunnya.zip"),
                 Asset("ANIM", "anim/hat_mbunnya2.zip"),
                 Asset("ATLAS", "images/inventoryimages/hat_mbunnya.xml"),
                 Asset("IMAGE", "images/inventoryimages/hat_mbunnya.tex"),
}
---------------------------
--------------growable

local function levelexp(inst, data)

    local cur = math.pow(inst.lv + 1, 2) * 5
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n[MAX]")
    end
    if inst.level >= cur and inst.lv < 30 then
        inst.lv = inst.lv + 1
    end
end

local function onpreload(inst, data)
    if data then
        if data.lv and data.lv > 1 then
            inst.lv = data.lv
        end
        if data.level then
            inst.level = data.level
            levelexp(inst)
        end
        if data.goggles_on then
            inst.goggles_on = data.goggles_on
        end
    end
end

local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
    data.goggles_on = inst.goggles_on
end
---------------------------------------
local function UpgradeArmor(inst, data)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
        inst.boost = false
        inst.Light:Enable(false)
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end
    if not inst.boost then
        inst.components.equippable.walkspeedmult = 1
    end
    if inst.broken then
        inst.boost = false
        inst.Light:Enable(false)
        inst.components.armor:SetAbsorption(0)
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BROKEN .. "\n" .. STRINGS.MUSHA_ARMOR .. " (0)\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
        inst.components.fueled:StopConsuming()
        if inst.task then
            inst.task:Cancel()
            inst.task = nil
        end

    elseif not inst.broken then
        inst.components.armor:SetAbsorption(0.4 + getPreciseDecimal(0.4 * (inst.lv - 1) / 29, 2))
        if inst.lv < 10 then
            inst.components.insulator.insulation = TUNING.INSULATION_SMALL
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_BUNNY .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(Small)\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")")
        elseif inst.lv >= 10 and inst.lv < 20 then
            inst.components.insulator.insulation = TUNING.INSULATION_MED
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_BUNNY .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(MED)\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")")
        elseif inst.lv >= 20 and inst.lv < 30 then
            inst.components.insulator.insulation = TUNING.INSULATION_MED_LARGE
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_BUNNY .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(MED)\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")")
        else
            inst.components.insulator.insulation = TUNING.INSULATION_LARGE
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_BUNNY .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(Great)\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")")
        end
    end
end

local function OnDurability(inst, data)
    inst.broken = true
    UpgradeArmor(inst)
    inst.components.fueled:StopConsuming()
end

local function ChangeInsulation(inst)
    if TheWorld.state.issummer then
        inst.components.insulator:SetSummer()
    elseif not TheWorld.state.issummer then
        inst.components.insulator:SetWinter()
    end
end
-------- --------
-------- --------
local function forgelab(inst, data)
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 6, { "forge_musha" })
        for k, v in pairs(ents) do
            if inst.active_forge then
                v.active_forge = true
                inst.active_forge = false
            end
        end
    end
end
-------- --------
local function TakeItem(inst, fuelvalue)
    local expchance0 = 1
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    inst.components.fueled:DoDelta(500)
    inst.components.armor:Repair(500 + fuelvalue)
    SpawnPrefab("splash").Transform:SetPosition(inst:GetPosition():Get())
    inst.broken = false
    if inst.components.equippable:IsEquipped() and not inst.components.fueled.consuming then
        inst.components.fueled:StartConsuming()
    end
    UpgradeArmor(inst)
    if not inst.forgelab_on then
        if math.random() < expchance1 and inst.level <= 4600 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4600 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4600 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance0 and inst.level <= 4600 then
            inst.level = inst.level + 1
            levelexp(inst)
        end
    elseif inst.forgelab_on then
        inst.active_forge = true
        forgelab(inst)
        if math.random() < expchance1 and inst.level <= 4600 then
            inst.level = inst.level + 10
            levelexp(inst)
            inst.components.talker:Say("[ " .. STRINGS.MUSHA_TALK_FORGE_LUCKY .. " x5]\n+(10)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4600 then
            inst.level = inst.level + 25
            levelexp(inst)
            inst.components.talker:Say("[ " .. STRINGS.MUSHA_TALK_FORGE_LUCKY .. " x5]\n+(25)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4600 then
            inst.level = inst.level + 40
            levelexp(inst)
            inst.components.talker:Say("[ " .. STRINGS.MUSHA_TALK_FORGE_LUCKY .. " x5]\n+(40)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance0 and inst.level <= 4600 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say("[ " .. STRINGS.MUSHA_TALK_FORGE_LUCKY .. " x5]\n+(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
    if inst.broken then
        inst.broken = false
    end
end
-------- --------
-------- --------

-------- --------

local function OnLoad(inst, data)
    UpgradeArmor(inst)
end

local function drop_Cat(inst, ranout)
    inst.components.fueled:StopConsuming()
    inst.SoundEmitter:PlaySound("dontstarve/common/minerhatOut")
    inst.Light:Enable(false)
end

local function Goggles_on(inst)
    local owner = inst.components.inventoryitem.owner
    if not inst.broken then
        if inst.boost then
            --			if owner:GetSandstormLevel() >= TUNING.SANDSTORM_FULL_LEVEL and not owner.components.playervision:HasGoggleVision() then
            if not owner.components.playervision:HasGoggleVision() then
                if not inst:HasTag("goggles") then
                    inst.goggles_on = true
                    owner.components.inventory:Unequip(EQUIPSLOTS.HEAD, true)
                    owner:DoTaskInTime(0.1, function()
                        owner.components.inventory:Equip(inst)
                    end)
                end
            end

        elseif not inst.boost then
            if inst:HasTag("goggles") then
                inst:RemoveTag("goggles")
                inst.goggles_on = false
                owner.components.inventory:Unequip(EQUIPSLOTS.HEAD, true)
                owner:DoTaskInTime(0.1, function()
                    owner.components.inventory:Equip(inst)
                end)
            end
        end

    elseif inst.broken then
        if inst:HasTag("goggles") then
            inst:RemoveTag("goggles")
            inst.goggles_on = false
            owner.components.inventory:Unequip(EQUIPSLOTS.HEAD, true)
            owner:DoTaskInTime(0.1, function()
                owner.components.inventory:Equip(inst)
            end)
        end
    end
end

local function OnTakeDamage(inst, damage_amount)
    if inst.components.fueled then
        inst.components.fueled:DoDelta(-damage_amount)
    end
end

---燃料持续消耗更新函数
local function UpDateFn(inst)
    --print("-----fueled更新")
    local armor = inst.components.armor
    armor:SetCondition(inst.components.fueled.currentfuel)
end

local function onequip(inst, owner, fname_override)
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(EQUIPSLOTS.HEAD, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end

    if not inst.broken and owner:HasTag("player") then
        --		if owner:GetSandstormLevel() >= TUNING.SANDSTORM_FULL_LEVEL and not owner.components.playervision:HasGoggleVision() then
        if not owner.components.playervision:HasGoggleVision() then
            if inst.goggles_on then
                inst.boost = true
                if not inst:HasTag("goggles") then
                    inst:AddTag("goggles")
                end
            end
        else
            if inst.goggles_on then
                inst.goggles_on = false
            end
        end
    end

    ChangeInsulation(inst)

    inst.components.fueled:StartConsuming()
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    if not inst.boost then
        inst.Light:Enable(false)
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Hide("HAIR")
    elseif inst.boost then
        inst.Light:Enable(true)
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya2", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Hide("HAIR")
    end

    UpgradeArmor(inst)

    inst.expfn = function(attacked, data)
        local expchance = 0.5
        local damagedur1 = 0.2
        local damagedur2 = 0.5
        local damagedur3 = 0.7
        local damagedur4 = 1

        if data and data.attacker and math.random() < expchance and inst.level < 4010 then
            inst.level = inst.level + 1
            levelexp(inst)

        end
    end

    inst:ListenForEvent("attacked", inst.expfn, owner)

end

local function onunequip(inst, owner)
    if inst:HasTag("goggles") then
        inst:RemoveTag("goggles")
    end

    UpgradeArmor(inst)
    inst.boost = false
    --owner.components.playervision:ForceGoggleVision(false)
    --owner.components.playervision:ForceNightVision(false)

    inst.Light:Enable(false)
    inst.components.fueled:StopConsuming()
    inst:RemoveEventCallback("attacked", inst.expfn, owner)
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end

    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAT_HAIR")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")

end

local function consume(inst, owner)
    if not inst.broken and inst.boost then
        OnTakeDamage(inst, 1)
    end
    if inst.broken and inst.boost then
        inst.components.fueled:DoDelta(0)
    end
end

local function Goggleson(inst, data, owner, fname_override)
    local owner = inst.components.inventoryitem.owner
    ChangeInsulation(inst)
    UpgradeArmor(inst)
    if owner and inst.broken then
        inst.boost = false
        Goggles_on(inst)

        --owner.components.playervision:ForceGoggleVision(false)
        --owner.components.playervision:ForceNightVision(false)
        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")

        inst.Light:Enable(false)
        owner.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BROKEN .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(0)")

        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Hide("HAIR")
        inst.components.useableitem:StopUsingItem()

    elseif owner and not inst.boost and not inst.broken then
        inst.boost = true
        Goggles_on(inst)
        owner.SoundEmitter:PlaySound("dontstarve_DLC001/common/moggles_on")
        inst.Light:Enable(true)
        --owner.components.playervision:ForceGoggleVision(true)
        --if TheWorld.state.isnight then
        --owner.components.playervision:ForceNightVision(true)
        --end
        if inst.level >= 0 and inst.level < 90 then
            inst.components.equippable.walkspeedmult = 1.25

            inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNY .. "(I)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(25)")
        elseif inst.level >= 90 and inst.level < 350 then
            inst.components.equippable.walkspeedmult = 1.3

            inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNY .. "(II)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(30)")
        elseif inst.level >= 350 and inst.level < 850 then
            inst.components.equippable.walkspeedmult = 1.35

            inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNY .. "(III)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(35)")
        elseif inst.level >= 850 and inst.level < 1600 then
            inst.components.equippable.walkspeedmult = 1.4

            inst.components.talker:Say(STRINGS.MUSHA_ITEM_SPEED .. "(IV)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(40)")
        elseif inst.level >= 1600 and inst.level < 4000 then
            inst.components.equippable.walkspeedmult = 1.45

            inst.components.talker:Say(STRINGS.MUSHA_ITEM_SPEED .. "(V)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(45)")
        elseif inst.level >= 4000 then
            inst.components.equippable.walkspeedmult = 1.5

            inst.components.talker:Say(STRINGS.MUSHA_ITEM_SPEED .. "(VI)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(50)")
        end

        --owner.components.talker:Say("Goggle on !")
        inst.task = inst:DoPeriodicTask(1, function()
            consume(inst, owner)
        end)
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya2", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Hide("HAIR")

        inst.components.useableitem:StopUsingItem()

        -----------
    elseif owner and inst.boost and not inst.broken then
        inst.boost = false
        --[[if inst:HasTag("goggles") then
        inst:RemoveTag("goggles")
        end]]
        Goggles_on(inst)
        --owner.components.playervision:ForceGoggleVision(false)
        --owner.components.playervision:ForceNightVision(false)
        owner.SoundEmitter:PlaySound("dontstarve_DLC001/common/moggles_off")
        inst.components.equippable.walkspeedmult = 1
        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
        inst.Light:Enable(false)
        if inst.task then
            inst.task:Cancel()
            inst.task = nil
        end
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        owner.AnimState:Hide("HAIR_NOHAT")
        owner.AnimState:Hide("HAIR")
        UpgradeArmor(inst)
        inst.components.useableitem:StopUsingItem()
    end
    return false -- already fiished to use, you can use it again.
end

---------------hat fn sim

local function fn(sim)
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:AddLight()
    inst.Light:SetFalloff(0.4)
    inst.Light:SetIntensity(.7)
    inst.Light:SetRadius(1.8)
    inst.Light:SetColour(155 / 255, 175 / 255, 195 / 255)
    inst.Light:Enable(false)

    inst.AnimState:SetBank("hat_mbunnya")
    inst.AnimState:SetBuild("hat_mbunnya")

    inst.AnimState:PlayAnimation("idle")

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, nil, nil)

    inst:AddTag("waterproofer")
    inst:AddTag("hat")
    inst:AddTag("musha_items")
    --inst:AddTag("nightvision")
    --inst:AddTag("goggles")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.6, 0.8, 1, 1)
    inst.components.talker.offset = Vector3(0, -500, 0)
    inst.components.talker.symbol = "swap_object"

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/hat_mbunnya.xml"

    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.15)
    inst.components.armor.ontakedamage = OnTakeDamage
    inst.components.armor.SetCondition = Musha_Armor_SetCondition

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(Goggleson)
    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.inventoryitem:SetOnDroppedFn(drop_Cat)

    inst:AddComponent("insulator")
    --inst.components.insulator:SetWinter()
    --inst.components.insulator:SetSummer()

    inst.lv = 1
    inst.level = 0
    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload

    inst:AddComponent("fueled")
    inst.components.fueled.rate = 0.1
    inst.components.fueled.fueltype = "CHEMICAL"
    inst.components.fueled:InitializeFuelLevel(2000)
    inst.components.fueled:SetUpdateFn(UpDateFn)
    inst.components.fueled:SetDepletedFn(OnDurability)
    inst.components.fueled:SetTakeFuelFn(TakeItem)
    inst.components.fueled.accepting = true
    inst.components.fueled:StopConsuming()

    --UpgradeArmor(inst)

    return inst
end
---------------------------------
return Prefab("common/inventory/hat_mbunnya", fn, assets)
