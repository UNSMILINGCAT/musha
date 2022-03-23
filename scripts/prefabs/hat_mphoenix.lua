local Musha_Armor_SetCondition = require "musha_armor"
local assets = {
    Asset("ANIM", "anim/hat_mphoenix.zip"),
    Asset("ATLAS", "images/inventoryimages/hat_mphoenix.xml"),
    Asset("IMAGE", "images/inventoryimages/hat_mphoenix.tex")
}


---------------------------
--------------growable

local function levelexp(inst, data)

    local cur = math.pow(inst.lv + 1, 2) * 5
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_HAT_PHOENIX .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_HAT_PHOENIX .. " \n[MAX]")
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
    end
end

local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
end

local function health(inst, owner)
    if (owner.components.health and owner.components.health:IsHurt()) then
        owner.components.health:DoDelta(1, false)
    end
end

local function OnTakeDamage(inst, damage_amount)
    if inst.components.fueled then
        inst.components.fueled:DoDelta(-damage_amount)
    end
end

local function consume(inst, owner)
    if not inst.broken and inst.boost then
        OnTakeDamage(inst, 1)
    end
    if inst.broken and inst.boost then
        inst.components.fueled:DoDelta(0)
    end
end

local function UpgradeArmor(inst, data, owner)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end
    if inst.broken then
        inst.components.fueled:StopConsuming()
        inst.components.armor:SetAbsorption(0)
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BROKEN .. "\n" .. STRINGS.MUSHA_ARMOR .. " (0)\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
    elseif not inst.broken and not inst.boost then
        inst.components.armor:SetAbsorption(0.64 + 0.01 * inst.lv)
        if inst.lv < 10 then
            inst.components.equippable.walkspeedmult = 1.02
            inst.components.equippable.dapperness = 0
            inst.components.insulator.insulation = TUNING.INSULATION_MED
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(MED)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(2)")
        elseif inst.lv >= 10 and inst.lv < 20 then
            inst.components.equippable.walkspeedmult = 1.05
            inst.components.equippable.dapperness = 0
            inst.components.insulator.insulation = TUNING.INSULATION_MED
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(MED)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(5)")
        elseif inst.lv >= 20 and inst.lv < 30 then
            inst.components.equippable.walkspeedmult = 1.08
            inst.components.equippable.dapperness = 0
            inst.components.insulator.insulation = TUNING.INSULATION_MED
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(MED)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(8)")
        else
            inst.components.equippable.walkspeedmult = 1.1
            inst.components.equippable.dapperness = 0
            inst.components.insulator.insulation = TUNING.INSULATION_MED
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(MED)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(10)")
        end
    elseif not inst.broken and inst.boost then
        inst.components.armor:SetAbsorption(0.64 + 0.01 * inst.lv)
        if inst.lv < 10 then
            inst.components.equippable.walkspeedmult = 0.8
            inst.components.equippable.dapperness = TUNING.DAPPERNESS_MED
            inst.components.insulator.insulation = TUNING.INSULATION_LARGE
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(Large)\n" .. STRINGS.MUSHA_ITEM_REGEN .. "(2)\n" .. STRINGS.MUSHA_ITEM_SANITY_REGEN .. "(MED)\n" .. STRINGS.MUSHA_ITEM_SPEED_DOWN .. "(20)")
        elseif inst.lv >= 10 and inst.lv < 20 then
            inst.components.equippable.walkspeedmult = 0.85
            inst.components.equippable.dapperness = TUNING.DAPPERNESS_LARGE
            inst.components.insulator.insulation = TUNING.INSULATION_LARGE
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(Large)\n" .. STRINGS.MUSHA_ITEM_REGEN .. "(2)\n" .. STRINGS.MUSHA_ITEM_SANITY_REGEN .. "(Large)\n" .. STRINGS.MUSHA_ITEM_SPEED_DOWN .. "(15)")
        elseif inst.lv >= 20 and inst.lv < 30 then
            inst.components.equippable.walkspeedmult = 0.9
            inst.components.equippable.dapperness = TUNING.DAPPERNESS_LARGE
            inst.components.insulator.insulation = TUNING.INSULATION_LARGE
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(Large)\n" .. STRINGS.MUSHA_ITEM_REGEN .. "(2)\n" .. STRINGS.MUSHA_ITEM_SANITY_REGEN .. "(Large)\n" .. STRINGS.MUSHA_ITEM_SPEED_DOWN .. "(10)")
        else
            inst.components.equippable.walkspeedmult = 0.95
            inst.components.equippable.dapperness = TUNING.DAPPERNESS_LARGE
            inst.components.insulator.insulation = TUNING.INSULATION_LARGE
            inst.components.talker:Say("[" .. STRINGS.MUSHA_HAT_PHOENIX .. " (" .. inst.lv .. ")]\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(Large)\n" .. STRINGS.MUSHA_ITEM_REGEN .. "(2)\n" .. STRINGS.MUSHA_ITEM_SANITY_REGEN .. "(Large)\n" .. STRINGS.MUSHA_ITEM_SPEED_DOWN .. "(5)")
        end
    end
end

local function OnDurability(inst, data)
    inst.broken = true
    UpgradeArmor(inst)
    inst.components.fueled:StopConsuming()
    if inst.consume then
        inst.consume:Cancel()
        inst.consume = nil
    end
end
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
            inst.components.talker:Say(STRINGS.MUSHA_HAT_PHOENIX .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4600 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_HAT_PHOENIX .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4600 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_HAT_PHOENIX .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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

local function OnLoad(inst, data)
    UpgradeArmor(inst)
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
    UpgradeArmor(inst)
    inst.components.fueled:StartConsuming()
    if inst.boost then
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mphoenix", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        if owner.prefab ~= "sora" then
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Hide("HAIR")
        end
        if owner:HasTag("player") then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
        end
    elseif not inst.boost then
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mphoenix2", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        if owner.prefab ~= "sora" then
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Hide("HAIR")
        end
        if owner:HasTag("player") then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
        end
    end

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

    inst.gasfn = function(attacked, data)
        local other = data.attacker
        if data and data.attacker and data.attacker.components.sleeper and inst.boost then
            data.attacker.components.sleeper:AddSleepiness(5, 24)
            SpawnPrefab("small_puff").Transform:SetPosition(other:GetPosition():Get())
        end
    end
    inst:ListenForEvent("attacked", inst.gasfn, owner)
    inst:ListenForEvent("attacked", inst.expfn, owner)
end

local function onunequip(inst, owner)
    UpgradeArmor(inst)
    inst.components.fueled:StopConsuming()
    inst.boost = false
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end
    if inst.health then
        inst.health:Cancel()
        inst.health = nil
    end
    inst:RemoveEventCallback("attacked", inst.gasfn, owner)
    inst:RemoveEventCallback("attacked", inst.expfn, owner)

    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAT_HAIR")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")
    if owner:HasTag("player") then
        owner.AnimState:Show("HEAD")
        owner.AnimState:Hide("HEAD_HAT")
    end
end

local function maskon(inst, data, owner, fname_override)
    local owner = inst.components.inventoryitem.owner
    if owner and inst.boost then
        inst.boost = false
        if inst.task then
            inst.task:Cancel()
            inst.task = nil
        end
        if inst.health then
            inst.health:Cancel()
            inst.health = nil
        end
        UpgradeArmor(inst)
        --owner.components.talker:Say("mask off !")
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mphoenix2", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        if owner.prefab ~= "sora" then
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Hide("HAIR")
        end
        if owner:HasTag("player") then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
        end

        inst.components.useableitem:StopUsingItem()

    elseif owner and not inst.boost then
        inst.task = inst:DoPeriodicTask(1, function()
            consume(inst, owner)
        end)
        inst.health = inst:DoPeriodicTask(6, function()
            health(inst, owner)
        end)
        inst.boost = true
        UpgradeArmor(inst)
        --owner.components.talker:Say("mask on !")
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mphoenix", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        if owner.prefab ~= "sora" then
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Hide("HAIR")
        end
        if owner:HasTag("player") then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
        end

        inst.components.useableitem:StopUsingItem()
    end
    return false -- already fiished to use, you can use it again.
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, nil, nil)

    inst:AddTag("waterproofer")
    inst:AddTag("hat")
    inst:AddTag("musha_items")
    inst:AddTag("metal")
    inst.AnimState:SetBank("beehat")
    inst.AnimState:SetBuild("hat_mphoenix")
    inst.AnimState:PlayAnimation("anim")
    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("hat_mphoenix.tex")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.65, 1)
    inst.components.talker.offset = Vector3(0, -500, 0)
    inst.components.talker.symbol = "swap_object"

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/hat_mphoenix.xml"

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(maskon)
    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.65)
    inst.components.armor.ontakedamage = OnTakeDamage
    inst.components.armor.SetCondition = Musha_Armor_SetCondition

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.boost = false

    inst.OnLoad = OnLoad

    inst:AddComponent("insulator")

    inst:AddComponent("fueled")
    inst.components.fueled.rate = 0.1
    inst.components.fueled.fueltype = "CHEMICAL"
    inst.components.fueled:InitializeFuelLevel(2000)
    inst.components.fueled:SetUpdateFn(UpDateFn)
    inst.components.fueled:SetDepletedFn(OnDurability)
    inst.components.fueled:SetTakeFuelFn(TakeItem)
    inst.components.fueled.accepting = true
    inst.components.fueled:StopConsuming()

    inst.lv = 1
    inst.level = 0
    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload

    return inst
end
---------------------------------
return Prefab("common/inventory/hat_mphoenix", fn, assets) 
