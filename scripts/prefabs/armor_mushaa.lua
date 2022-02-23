local Musha_Armor_SetCondition = require "musha_armor"
local assets = {
    Asset("ANIM", "anim/armor_mushaa.zip"),
    Asset("ATLAS", "images/inventoryimages/armor_mushaa.xml"),
    Asset("IMAGE", "images/inventoryimages/armor_mushaa.tex"),
    Asset("ANIM", "anim/musha_backpack3.zip"),
}

local function levelexp(inst, data)

    local cur = math.pow(inst.lv + 1, 2) * 5
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n[MAX]")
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

    elseif not inst.broken then
        inst.components.armor:SetAbsorption(0.5 + 0.01 * inst.lv)
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " (" .. inst.lv .. ")" .. "\n" .. STRINGS.MUSHA_ARMOR .. " " .. inst.components.armor.absorb_percent * 100)
    end
end

local function OnDurability(inst, data)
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
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4600 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4600 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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

--------
--------
local function OnBlocked(owner)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_armour")
end

--local function onopen(inst, owner) 
local function onopen(inst, data)
    local owner = data.doer
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
end

local function onclose(inst, owner)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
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

local function onequip(inst, owner)
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(EQUIPSLOTS.BODY or EQUIPSLOTS.BACK or EQUIPSLOTS.PACK, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end

    inst:ListenForEvent("blocked", OnBlocked, owner)

    SpawnPrefab("green_leaves").Transform:SetPosition(inst:GetPosition():Get())
    UpgradeArmor(inst)
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
    inst.components.fueled:StartConsuming()
    owner.AnimState:OverrideSymbol("swap_body", "armor_mushaa", "swap_body")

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
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    inst.components.fueled:StopConsuming()
    UpgradeArmor(inst)
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("backpack")
    owner.AnimState:ClearOverrideSymbol("swap_body_tall")
    inst:RemoveEventCallback("attacked", inst.expfn, owner)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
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
    inst.AnimState:SetBuild("armor_mushaa")
    inst.AnimState:PlayAnimation("anim")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("armor_mushaa.tex")
    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.9, 1, 0.75, 1)
    inst.components.talker.offset = Vector3(0, 100, 0)
    inst.components.talker.symbol = "swap_object"

    inst:AddTag("backpack")
    --inst:AddTag("fridge")  --冰箱的标签  有了就可以保鲜
    inst:AddTag("musha_items")
    inst:AddTag("waterproofer")
    inst:AddTag("aquatic")
    inst:AddTag("musha_backpack")
    inst:AddTag("ruins")
    inst:AddTag("metal")

    inst.foleysound = "dontstarve/movement/foley/metalarmour"

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst.boost = true
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/armor_mushaa.xml"
    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    --inst.components.inventoryitem.cangoincontainer = false
    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.5)
    inst.components.armor.ontakedamage = OnTakeDamage
    inst.components.armor.SetCondition = Musha_Armor_SetCondition

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY or EQUIPSLOTS.BACK or EQUIPSLOTS.PACK
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("backpack")  --主机设置容日
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose

    inst.OnLoad = OnLoad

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

return Prefab("armor_mushaa", fn, assets)