local Musha_Armor_SetCondition = require "musha_armor"
require "musha_get_precise_decimal"
local assets = {
    Asset("ANIM", "anim/swap_frostpocket.zip"),
    Asset("ANIM", "anim/swap_frostback.zip"),
    Asset("ATLAS", "images/inventoryimages/broken_frosthammer.xml"),
    Asset("IMAGE", "images/inventoryimages/broken_frosthammer.tex"),
    Asset("ANIM", "anim/armor_butterfly_green_s.zip"),
    Asset("ANIM", "anim/armor_butterfly_blue_s.zip"),
    Asset("ANIM", "anim/armor_butterfly_blue.zip"),
    Asset("ANIM", "anim/armor_butterfly_s.zip"),
    Asset("ANIM", "anim/armor_butterfly.zip"),
    Asset("ANIM", "anim/armor_frostar.zip"),
}

local function levelexp(inst, data)

    local cur = math.pow(inst.lv + 1, 2) * 5
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_FROST .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_FROST .. " \n[MAX]")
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

    elseif not inst.broken and not inst.shield then
        inst.components.armor:SetAbsorption(0.03 + getPreciseDecimal(0.82 * (inst.lv - 1) / 29, 2))
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_FROST .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_FREEZE .. "(" .. math.ceil(inst.lv * 0.7) + 19. .. ")")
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
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_FROST .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4600 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_FROST .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4600 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_FROST .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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

local function sanity_cost(inst, owner)

    if not inst.components.heater and inst.shield then
        inst:AddComponent("heater")
    end
    if owner.components.sanity and inst.shield then

        owner.components.sanity:DoDelta(-1, false)
        inst.components.heater:SetThermics(false, true)
        inst.components.heater.equippedheat = -2
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    end

end

local function Release_Frost(inst, owner)

    local danger = FindEntity(owner, 7, function(target)
        return (target:HasTag("monster") and not target:HasTag("player") and not owner:HasTag("spiderwhisperer"))
                or (target:HasTag("monster") and not target:HasTag("player") and owner:HasTag("spiderwhisperer") and not target:HasTag("spider"))
                or (target:HasTag("pig") and not target:HasTag("player") and owner:HasTag("spiderwhisperer"))
                or (target.components.combat and target.components.combat.target == owner)
    end)

    local hounded = TheWorld.components.hounded
    if hounded ~= nil and (hounded:GetWarning() or hounded:GetAttacking()) then

        danger = true
    end

    if owner and owner.sg then
        if danger and not owner.on_sparkshield and not owner.sg:HasStateTag("musha_book") and not inst.shield and not owner.valkyrie and not owner.berserk and not inst.danger_wing_s then
            inst.danger_wing_s = true
            inst.danger_wing = false
            inst.peace_wing = false
            inst.blue_wing_s = false
            inst.blue_wing = false
            if inst.level >= 0 and inst.level < 250 then
                inst.components.equippable.walkspeedmult = 1.15
            elseif inst.level >= 250 and inst.level < 250 then
                inst.components.equippable.walkspeedmult = 1.2
            elseif inst.level >= 250 and inst.level < 1400 then
                inst.components.equippable.walkspeedmult = 1.25
            elseif inst.level >= 1400 and inst.level < 4000 then
                inst.components.equippable.walkspeedmult = 1.3
            elseif inst.level >= 4000 then
                inst.components.equippable.walkspeedmult = 1.35
            end
            owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_s", "swap_body_tall")
        elseif danger and not owner.on_sparkshield and not owner.sg:HasStateTag("musha_book") and not inst.shield and (owner.valkyrie or owner.berserk) and not inst.danger_wing then
            inst.danger_wing_s = false
            inst.danger_wing = true
            inst.peace_wing = false
            inst.blue_wing_s = false
            inst.blue_wing = false
            if inst.level >= 0 and inst.level < 250 then
                inst.components.equippable.walkspeedmult = 1.2
            elseif inst.level >= 250 and inst.level < 250 then
                inst.components.equippable.walkspeedmult = 1.25
            elseif inst.level >= 250 and inst.level < 1400 then
                inst.components.equippable.walkspeedmult = 1.3
            elseif inst.level >= 1400 and inst.level < 4000 then
                inst.components.equippable.walkspeedmult = 1.35
            elseif inst.level >= 4000 then
                inst.components.equippable.walkspeedmult = 1.4
            end
            owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly", "swap_body_tall")
        elseif not owner.on_sparkshield and not owner.sg:HasStateTag("musha_book") and not danger and not inst.shield and not inst.peace_wing then
            inst.danger_wing_s = false
            inst.danger_wing = false
            inst.peace_wing = true
            inst.blue_wing_s = false
            inst.blue_wing = false
            inst.components.equippable.walkspeedmult = 1.0
            owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_green_s", "swap_body_tall")
        elseif owner.sg:HasStateTag("musha_book") and not inst.blue_wing_s and not inst.shield then
            inst.danger_wing_s = false
            inst.danger_wing = false
            inst.peace_wing = false
            inst.blue_wing_s = true
            inst.blue_wing = false
            inst.components.equippable.walkspeedmult = 1.0
            owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_blue", "swap_body_tall")
        elseif not owner.sg:HasStateTag("musha_book") and (owner.on_sparkshield or inst.shield) and not inst.blue_wing then
            inst.danger_wing_s = false
            inst.danger_wing = false
            inst.peace_wing = false
            inst.blue_wing_s = false
            inst.blue_wing = true
            inst.components.equippable.walkspeedmult = 1.0
            owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_blue", "swap_body_tall")
        end
    end
end

local function OnBlocked(owner)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_armour")
end

local function onopen(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    -- if inst.components.container ~= nil then
    -- inst.components.container:open
    -- end
    return false -- already fiished to use, you can use it again.
end

local function onclose(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    -- if inst.components.container ~= nil then
    -- inst.components.container:close
    -- end
end

local function OnLoad(inst, data)
    UpgradeArmor(inst)
end

local function OnPutInInventory(inst)
    UpgradeArmor(inst)
end

local function OnTakeDamage(inst, damage_amount)
    if inst.components.fueled then
        inst.components.fueled:DoDelta(-damage_amount)
    end
end

---------------------------------------shield on
local function consume(inst, owner)
    if not inst.broken and inst.shield then
        OnTakeDamage(inst, 1)
    end
    if inst.broken and inst.shield then
        inst.components.fueled:DoDelta(0)
    end
end

local function on_shield(inst, owner)
    if inst.shield and not inst.broken then
        inst.components.talker:Say(STRINGS.MUSHA_ITEM_SHIELD .. "\n" .. STRINGS.MUSHA_ARMOR .. "(100)\n" .. STRINGS.MUSHA_ITEM_COOL)
        inst.components.armor:SetAbsorption(1)
        inst.consume = inst:DoPeriodicTask(1, function()
            consume(inst, owner)
        end)

    elseif inst.shield and inst.broken then
        inst.components.talker:Say(STRINGS.MUSHA_ITEM_SHIELD_BROKEN .. "\n" .. STRINGS.MUSHA_ARMOR .. "(0)")
        inst.components.armor:SetAbsorption(0)
        if inst.consume then
            inst.consume:Cancel()
            inst.consume = nil
        end
    end
end

local function off_shield(inst)
    if inst.shield then
        inst.shield = false
        UpgradeArmor(inst)
        if inst.consume then
            inst.consume:Cancel()
            inst.consume = nil
        end
    end
    if inst.components.heater then
        inst:RemoveComponent("heater")
    end
end
--------------Shield hat
local function stopusingshield(inst, data)
    local hat = inst._musha_butterfly_armor
    if hat and hat.components.useableitem and not (data.statename == "shell_idle" or data.statename == "shell_hit" or data.statename == "shell_enter") then
        inst.shield = false
        hat.components.useableitem:StopUsingItem()
    end
    --[[if inst.components.container ~= nil then
    inst.components.container:Open(owner)
    end]]
end

---燃料持续消耗更新函数
local function UpDateFn(inst)
    --print("-----fueled更新")
    local armor = inst.components.armor
    armor:SetCondition(inst.components.fueled.currentfuel)
end

local function onequip(inst, owner)
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(inst.components.equippable.equipslot, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end

    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")

    UpgradeArmor(inst)
    inst.components.fueled:StartConsuming()

    inst:ListenForEvent("blocked", OnBlocked, owner)
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end

    owner.AnimState:OverrideSymbol("swap_body_tall", "armor_butterfly_green_s", "swap_body_tall")
    owner.AnimState:OverrideSymbol("swap_body", "armor_frostar", "backpack")
    owner.AnimState:OverrideSymbol("swap_body", "armor_frostar", "swap_body")
    if inst.level < 750 then
        inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    elseif inst.level >= 750 then
        inst.components.equippable.dapperness = TUNING.DAPPERNESS_SMALL
    end

    inst.task1 = inst:DoPeriodicTask(0.2, function()
        Release_Frost(inst, owner)
    end)
    if not inst.no_butterfly_shield then
        inst.task2 = inst:DoPeriodicTask(3, function()
            sanity_cost(inst, owner)
        end)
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

    inst.freezefn = function(attacked, data)
        local attacker = data.attacker
        local freezechance1 = 0.2
        local freezechance2 = 0.3
        local freezechance3 = 0.4
        local freezechance4 = 0.5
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
        elseif data and math.random() < freezechance3 and attacker and attacker.components.freezable and inst.level >= 1400 and inst.level < 2200 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.4)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 1, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        elseif data and math.random() < freezechance3 and attacker and attacker.components.freezable and inst.level >= 2200 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.5)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 1.1, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        end
    end
    inst:ListenForEvent("attacked", inst.freezefn, owner)

    inst:ListenForEvent("attacked", inst.expfn, owner)
    if not inst.no_butterfly_shield then
        inst:ListenForEvent("newstate", stopusingshield, owner)
    end

    owner._musha_butterfly_armor = inst
end
local function onuseshield(inst, owner)
    if inst.components.container ~= nil and inst.no_butterfly_shield then
        inst.components.container:Open(owner)
    end
    if not inst.broken and not inst.no_butterfly_shield then
        inst.shield = true
        on_shield(inst)
        local owner = inst.components.inventoryitem.owner
        if owner then
            owner.sg:GoToState("shell_enter")
            owner.SoundEmitter:PlaySound("dontstarve/wilson/pickup_reeds")
        end

    elseif inst.broken then

    end
end

local function offuseshield(inst, owner)
    --[[if inst.components.container ~= nil then
        inst.components.container:Open(owner)
        end]]
    if inst.consume then
        inst.consume:Cancel()
        inst.consume = nil
    end
    off_shield(inst)

end

local function onunequip(inst, owner)
    if inst.task1 then
        inst.task1:Cancel()
        inst.task1 = nil
    end
    if inst.task2 then
        inst.task2:Cancel()
        inst.task2 = nil
    end
    if inst.components.heater then
        inst:RemoveComponent("heater")
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    if inst.components.container ~= nil then

    end
    inst.components.fueled:StopConsuming()

    inst:RemoveEventCallback("blocked", OnBlocked, owner)

    owner.AnimState:ClearOverrideSymbol("swap_body_tall")
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("backpack")
    inst:RemoveEventCallback("attacked", inst.freezefn, owner)
    inst:RemoveEventCallback("attacked", inst.expfn, owner)
    if not inst.no_butterfly_shield then
        inst:RemoveEventCallback("newstate", stopusingshield, owner)
    end
    UpgradeArmor(inst)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end

    owner._musha_butterfly_armor = nil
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
    inst.AnimState:SetBuild("armor_frostar")
    inst.AnimState:PlayAnimation("anim")
    inst:AddTag("waterproofer")
    inst:AddTag("musha_items")
    inst:AddTag("butterfly")
    inst:AddTag("fridge")
    inst:AddTag("backpack")
    inst:AddTag("musha_backpack")
    inst:AddTag("lowcool")
    inst:AddTag("aquatic")
    inst:AddTag("armor")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("broken_frosthammer.tex")
    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
    inst.components.talker.offset = Vector3(0, 100, 0)
    inst.components.talker.symbol = "swap_object"

    inst:AddTag("shell")

    inst.foleysound = "dontstarve/movement/foley/shellarmour"

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem.atlasname = "images/inventoryimages/broken_frosthammer.xml"
    --  inst.components.inventoryitem.cangoincontainer = false

    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.03)
    inst.components.armor.ontakedamage = OnTakeDamage
    inst.components.armor.SetCondition = Musha_Armor_SetCondition

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    if not inst.no_butterfly_shield then
        inst:AddComponent("useableitem")
        inst.components.useableitem:SetOnUseFn(onuseshield)
        inst.components.useableitem:SetOnStopUseFn(offuseshield)
    end

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(TUNING.INSULATION_LARGE)
    inst.components.insulator:SetSummer()

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("broken_frosthammer")  --主机设置容日
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose

    inst.OnLoad = OnLoad
    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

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

    MakeHauntableLaunchAndDropFirstItem(inst)

    return inst
end

return Prefab("common/inventory/broken_frosthammer", fn, assets)

