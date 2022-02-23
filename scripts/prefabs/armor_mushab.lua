local Musha_Armor_SetCondition = require "musha_armor"
local assets = {
    Asset("ANIM", "anim/armor_mushab.zip"),
    Asset("ATLAS", "images/inventoryimages/armor_mushab.xml"),
    Asset("IMAGE", "images/inventoryimages/armor_mushab.tex"),
    Asset("ANIM", "anim/musha_backpack.zip"),
}

local function healowner(inst, owner)
    if (owner.components.health and owner.components.health:IsHurt())
            and (owner.components.hunger and owner.components.hunger.current > 160) then
        owner.components.health:DoDelta(2, false)
    elseif (owner.components.health and owner.components.health:IsHurt())
            and (owner.components.hunger and owner.components.hunger.current < 160 and owner.components.hunger and owner.components.hunger.current > 30) then
        owner.components.health:DoDelta(1, false)
        owner.components.sanity:DoDelta(1, false)
    elseif (owner.components.health and owner.components.health:IsHurt())
            and (owner.components.hunger and owner.components.hunger.current < 30) then
        owner.components.sanity:DoDelta(2, false)
    end
end
--------------growable

local function levelexp(inst, data)

    local cur = math.pow(inst.lv + 1, 2) * 5
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " \n[MAX]")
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
    data.level = inst.level <= 4600 and inst.level or 4600
end
---------------------------------------

local function UpgradeArmor(inst, data)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end
    if inst.broken then
        inst.components.fueled:StopConsuming()
        inst.components.armor:SetAbsorption(0)
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_BROKEN .. "\n" .. STRINGS.MUSHA_ARMOR .. " (0)\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")

    elseif not inst.broken then
        inst.components.armor:SetAbsorption(0.32 + 0.02 * inst.lv)
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_FREEZE .. "(" .. math.ceil(inst.lv * 0.7) + 19. .. ")\n" .. STRINGS.MUSHA_ITEM_REGEN .. "\n[" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "]")
    end
end

local function ChangeInsulation(inst)
    if TheWorld.state.issummer then
        inst.components.insulator:SetSummer()
    elseif not TheWorld.state.issummer then
        inst.components.insulator:SetWinter()
    end
end

local function OnDurability(inst, data)
    --print("--------燃料没了")
    inst.broken = true
    UpgradeArmor(inst)
    inst.components.fueled:StopConsuming()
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
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4600 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4600 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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

------
local function OnBlocked(owner)
    --owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_armour")
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_scalemail")
end

local function onopen(inst)
    inst.SoundEmitter:PlaySound("dontstarve/wilson/lighter_on")
    -- if inst.components.container ~= nil then
    -- inst.components.container:Open(owner)
    -- end
end

local function onclose(inst)
    inst.SoundEmitter:PlaySound("dontstarve/wilson/lighter_on")
    -- if inst.components.container ~= nil then
    -- inst.components.container:Close(owner)
    -- end
end

local function OnTakeDamage(inst, damage_amount)
    if inst.components.fueled then
        inst.components.fueled:DoDelta(-damage_amount)
    end
end

---燃料持续消耗更新函数
local function UpDateFn(inst)
    --print("-----fueled更新 " .. tostring(inst.components.fueled:IsEmpty()))
    local armor = inst.components.armor
    armor:SetCondition(inst.components.fueled.currentfuel)
end

local function onequip(inst, owner)
    --print("-----装备")
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(EQUIPSLOTS.BODY or EQUIPSLOTS.BACK or EQUIPSLOTS.PACK, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end

    inst:ListenForEvent("blocked", OnBlocked, owner)

    if TheWorld.state.issummer then
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    elseif not TheWorld.state.issummer then
        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    end
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
    UpgradeArmor(inst)
    ChangeInsulation(inst)
    inst.components.fueled:StartConsuming()
    owner.AnimState:OverrideSymbol("swap_body", "armor_mushab", "swap_body")
    if inst.Bmm then
        owner.AnimState:OverrideSymbol("swap_body_tall", "musha_backpack5_mini", "swap_body_tall")
    elseif inst.BT then
        owner.AnimState:OverrideSymbol("swap_body_tall", "musha_backpack4_mini", "swap_body_tall")
    elseif inst.BS then
        owner.AnimState:OverrideSymbol("swap_body_tall", "musha_backpack3", "swap_body_tall")
    elseif inst.BM then
        owner.AnimState:OverrideSymbol("swap_body_tall", "musha_backpack", "swap_body_tall")
    elseif inst.BL then
        owner.AnimState:OverrideSymbol("swap_body_tall", "musha_backpack2", "swap_body_tall")
    elseif inst.WSP then
        owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_pink_s", "swap_body_tall")
    elseif inst.WSR then
        owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_s", "swap_body_tall")
    elseif inst.WSB then
        owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_blue_s", "swap_body_tall")
    elseif inst.WSH then
        owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_green_s", "swap_body_tall")
    elseif inst.WLR then
        owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly", "swap_body_tall")
    elseif inst.WLB then
        owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_blue", "swap_body_tall")
    end

    inst.task = inst:DoPeriodicTask(12, function()
        healowner(inst, owner)
    end)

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

    inst.freezefn = function(attacked, data)
        local attacker = data.attacker
        local freezechance1 = 0.2
        local freezechance2 = 0.3
        local freezechance3 = 0.4
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        if data and math.random() < freezechance1 and attacker and attacker.components.freezable and inst.level < 250 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.2)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 0.5, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        elseif data and math.random() < freezechance2 and attacker and attacker.components.freezable and inst.level >= 250 and inst.level < 1400 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.3)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 0.7, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        elseif data and math.random() < freezechance3 and attacker and attacker.components.freezable and inst.level >= 1400 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.4)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 1, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        end
    end
    inst:ListenForEvent("attacked", inst.freezefn, owner)

    inst:ListenForEvent("attacked", inst.expfn, owner)


end

local function onunequip(inst, owner)
    --print("-----卸下装备")
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    inst.components.fueled:StopConsuming()
    UpgradeArmor(inst)
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("backpack")
    owner.AnimState:ClearOverrideSymbol("swap_body_tall")
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end

    --   inst.components.container:Close(owner)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
    inst:RemoveEventCallback("attacked", inst.freezefn, owner)
    inst:RemoveEventCallback("attacked", inst.expfn, owner)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, nil, nil)

    inst.AnimState:SetBank("armor_wood")
    inst.AnimState:SetBuild("armor_mushab")
    inst.AnimState:PlayAnimation("anim")

    inst:AddTag("musha_items")
    inst:AddTag("backpack")
    inst:AddTag("waterproofer")
    inst:AddTag("aquatic")
    inst:AddTag("musha_backpack")
    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("armor_mushab.tex")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.95, 1)
    inst.components.talker.offset = Vector3(0, 100, 0)
    inst.components.talker.symbol = "swap_object"

    inst:AddTag("ruins")
    inst:AddTag("metal")

    inst.foleysound = "dontstarve/movement/foley/metalarmour"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/armor_mushab.xml"
    --inst.components.inventoryitem.cangoincontainer = false
    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("armor_mushab")  --主机设置容日
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(TUNING.INSULATION_LARGE)
    ChangeInsulation(inst)
    -------------------------
    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.34)
    inst.components.armor.ontakedamage = OnTakeDamage
    inst.components.armor.SetCondition = Musha_Armor_SetCondition

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY or EQUIPSLOTS.BACK or EQUIPSLOTS.PACK
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst.OnLoad = OnLoad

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

    return inst
end

return Prefab("common/inventory/armor_mushab", fn, assets)
