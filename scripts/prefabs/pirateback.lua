local assets = {
    --Asset("ANIM", "anim/swap_pirate_booty_bag.zip"),
    Asset("ANIM", "anim/swap_pirate_musha_bag.zip"),
    Asset("ANIM", "anim/armor_pirate.zip"),
}

local assets_item = {
    Asset("ANIM", "anim/musha_chest.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_chest.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_chest.tex"),
}
--------
local function SpawnGold(inst, owner)

    inst.SoundEmitter:PlaySound("dontstarve/wilson/equip_item_gold")

    local goldnugget = SpawnPrefab("goldnugget")
    local pt = Vector3(inst.Transform:GetWorldPosition()) + Vector3(0, 2, 0)

    goldnugget.Transform:SetPosition(pt:Get())
    local angle = owner.Transform:GetRotation() * (PI / 180)
    local sp = (math.random() + 1) * -1
    goldnugget.Physics:SetVel(sp * math.cos(angle), math.random() * 2 + 2, -sp * math.sin(angle))
    goldnugget.components.inventoryitem:OnDropped()

end

local function OnBlocked(owner)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_armour")
end

local function onopen(inst)
    --  inst.SoundEmitter:PlaySound("dontstarve/wilson/backpack_open", "open")
    if inst.is_chest then
        inst.AnimState:PlayAnimation("open")
        inst.SoundEmitter:PlaySound("dontstarve/wilson/chest_open")
    else
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    end
end

local function onclose(inst)
    --   inst.SoundEmitter:PlaySound("dontstarve/wilson/backpack_close", "open")
    if inst.is_chest then
        inst.AnimState:PlayAnimation("close")
        inst.SoundEmitter:PlaySound("dontstarve/wilson/chest_close")
    else
        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    end
end

local function chest_open(inst)
    inst.AnimState:PlayAnimation("open")
    inst.SoundEmitter:PlaySound("dontstarve/wilson/chest_open")
end

local function chest_close(inst)
    inst.AnimState:PlayAnimation("close")
    inst.SoundEmitter:PlaySound("dontstarve/wilson/chest_close")
end

local function onequip(inst, owner)
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(EQUIPSLOTS.BACK or EQUIPSLOTS.PACK or EQUIPSLOTS.BODY, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end
    inst:ListenForEvent("blocked", OnBlocked, owner)
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end

    if inst.Pirate then
        owner.AnimState:OverrideSymbol("swap_body", "armor_pirate", "swap_body")
    elseif inst.Green then
        owner.AnimState:OverrideSymbol("swap_body", "armor_mushaa", "swap_body")
    elseif inst.Pink then
        owner.AnimState:OverrideSymbol("swap_body", "armor_mushab", "swap_body")
    elseif inst.Blue then
        owner.AnimState:OverrideSymbol("swap_body", "armor_frostar", "swap_body")
    elseif inst.Chest then
        owner.AnimState:OverrideSymbol("swap_body", "swap_pirate_musha_bag", "backpack")
        owner.AnimState:OverrideSymbol("swap_body", "swap_pirate_musha_bag", "swap_body")
    end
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

    inst.goldnugget_task = inst:DoPeriodicTask(TUNING.TOTAL_DAY_TIME, function()
        SpawnGold(inst, owner)
    end)

    inst.defense = function(_, _)
        if math.random() < 0.76 then
            local shadowangle = math.random(1, 360)
            local offset = FindWalkableOffset(inst:GetPosition(), shadowangle * DEGREES, math.random(2, 2), 5, false, false)
            local tentacle = SpawnPrefab("tentacle_shadow")
            local x, y, z = inst.Transform:GetWorldPosition()
            if offset then
                tentacle.Transform:SetPosition(x + offset.x, y + offset.y, z + offset.z)
            end
        end
    end

    inst:ListenForEvent("attacked", inst.defense, owner)
end

local function onunequip(inst, owner)
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("backpack")
    owner.AnimState:ClearOverrideSymbol("swap_body_tall")
    -- owner.components.inventory:SetOverflow(nil)
    -- inst.components.container:Close(owner)
    inst:RemoveEventCallback("attacked", inst.defense, owner)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
    inst.goldnugget_task:Cancel()
    inst.goldnugget_task = nil

end

local function onbuilt(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle_empty")
end

local function transformItem(inst, chest)
    if inst.components.container ~= nil then
        local inv = inst.components.container
        for i = 1, inv:GetNumSlots() do
            local item = inv:GetItemInSlot(i)
            if chest.components.container then
                chest.components.container:GiveItem(item)
            else
                inst.components.container:DropEverything()
            end
        end
    end
end

local function OnDismantle(inst)
    local item = SpawnPrefab("pirateback")
    item.Transform:SetPosition(inst.Transform:GetWorldPosition())
    transformItem(inst, item)
    inst:Remove()
end

local function changeToPirateBack(inst)
    inst.is_chest = false

    inst:SetPrefabName("pirateback")

    if inst:HasTag("structure") then
        inst:RemoveTag("structure")
    end
    if inst:HasTag("musha_dismantle") then
        inst:RemoveTag("musha_dismantle")
    end

    if inst:HasTag("chest") then
        inst:RemoveTag("chest")
    end

    if not inst:HasTag("musha_backpack") then
        inst:AddTag("musha_backpack")
    end

    inst.MiniMapEntity:SetIcon("pirateback.tex")
    inst.AnimState:SetBank("pirate_booty_bag")
    inst.AnimState:SetBuild("swap_pirate_musha_bag")
    inst.AnimState:PlayAnimation("anim")

    if inst.components.container then
        if inst.components.container:IsOpen() then
            inst.components.container:Close()
        end
        inst.components.container:WidgetSetup("pirateback")
    end
    if inst.change_container then
        inst.change_container:set(false)
    end
    if not inst.components.inventoryitem then
        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.atlasname = "images/inventoryimages/pirateback.xml"
    end
    if not inst.components.insulator then
        inst:AddComponent("insulator")
        inst.components.insulator.insulation = TUNING.INSULATION_MED
    end
    if inst.components.portablestructure then
        inst:RemoveComponent("portablestructure")
    end
    if inst.components.smart_minisign then
        if inst.components.smart_minisign.sign ~= nil then
            inst.components.smart_minisign.sign:Remove()
        end
        inst:RemoveComponent("smart_minisign")
    end

    MakeHauntableLaunchAndDropFirstItem(inst)--作祟

end

local function changeToChest(inst, pt)

    if inst.components.container then
        inst.components.container:Close()
        inst.components.container:WidgetSetup("musha_chest")
    end

    if inst.change_container then
        inst.change_container:set(true)
    end

    if inst.components.inventoryitem then
        inst.components.inventoryitem:OnDropped()
        inst:RemoveComponent("inventoryitem")
    end
    if pt then
        inst.Transform:SetPosition(pt.x, pt.y, pt.z)
    end

    if not inst:HasTag("structure") then
        inst:AddTag("structure")
    end
    if not inst:HasTag("musha_dismantle") then
        inst:AddTag("musha_dismantle")
    end

    if not inst:HasTag("chest") then
        inst:AddTag("chest")
    end

    if inst:HasTag("musha_backpack") then
        inst:RemoveTag("musha_backpack")
    end

    inst.MiniMapEntity:SetIcon("musha_chest.tex")
    inst.AnimState:SetBank("chest")
    inst.AnimState:SetBuild("musha_chest")
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("closed", true)
    inst.SoundEmitter:PlaySound("dontstarve/common/chest_craft")

    if inst.components.insulator then
        inst:RemoveComponent("insulator")
    end

    if not inst.components.portablestructure then
        inst:AddComponent("portablestructure")
        inst.components.portablestructure:SetOnDismantleFn(changeToPirateBack)
    end
    if inst.components.hauntable then
        inst.components.hauntable:SetOnHauntFn(function()
            return true
        end)
    end

    inst:SetPrefabName("pirateback_chest")

    --兼容智能木牌
    if TUNING.SMART_SIGN_DRAW_ENABLE then
        SMART_SIGN_DRAW(inst)
    end
end

local function ondeploy(inst, pt)
    inst.is_chest = true
    changeToChest(inst, pt)
end

local function onhammered(inst)
    OnDismantle(inst)
end

local function changecontainer(inst)
    if inst.change_container then
        local chest = inst.change_container:value()
        if chest then
            inst.replica.container.issidewidget = false
            inst.replica.container:WidgetSetup("musha_chest")
            inst:SetPrefabName("pirateback_chest")
        else
            inst.replica.container:WidgetSetup("pirateback")
            inst:SetPrefabName("pirateback")
        end
    end
end

local function OnSave(inst, data)
    if inst.is_chest then
        data.is_chest = inst.is_chest
    end
end

local function OnPreLoad(inst, data)
    if data.is_chest then
        inst.is_chest = data.is_chest
        changeToChest(inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("pirate_booty_bag")
    inst.AnimState:SetBuild("swap_pirate_musha_bag")
    inst.AnimState:PlayAnimation("anim")

    inst:AddTag("backpack")
    inst:AddTag("fridge")
    inst:AddTag("lowcool")
    inst:AddTag("musha_items")
    inst:AddTag("aquatic")
    inst:AddTag("portableitem")
    inst:AddTag("musha_backpack")
    inst:AddTag("NPC_workable")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("pirateback.tex")

    inst:AddTag("marble")

    inst.foleysound = "dontstarve/movement/foley/marblearmour"

    MakeInventoryFloatable(inst, nil, nil)

    inst.change_container = net_bool(inst.GUID, "container", "changecontainer")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst:ListenForEvent("changecontainer", changecontainer)
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/pirateback.xml"

    inst:AddComponent("deployable")
    inst.components.deployable.ondeploy = ondeploy
    inst.components.deployable:SetDeploySpacing(DEPLOYSPACING.MEDIUM)

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("pirateback")  --主机设置容日
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BACK or EQUIPSLOTS.PACK or EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(nil)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(function()
    end)

    inst:AddComponent("insulator")
    inst.components.insulator.insulation = TUNING.INSULATION_MED

    MakeHauntableLaunchAndDropFirstItem(inst)

    MakeSnowCovered(inst, .01)

    inst.OnSave = OnSave
    inst.OnPreLoad = OnPreLoad

    local old_remove = inst.Remove
    function inst:Remove()
        if self.components.inventoryitem then
            old_remove(self)
        end
    end

    return inst
end

local function chestfn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("musha_chest.tex")

    inst.AnimState:SetBank("chest")
    inst.AnimState:SetBuild("musha_chest")
    inst.AnimState:PlayAnimation("closed", true)

    inst:AddTag("structure")
    inst:AddTag("chest")
    inst:AddTag("musha_chest")
    inst:AddTag("pogproof")
    inst:AddTag("fridge")
    inst:AddTag("NPC_workable")

    MakeSnowCoveredPristine(inst)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("musha_chest")  --主机设置容日
    inst.components.container.onopenfn = chest_open
    inst.components.container.onclosefn = chest_close

    inst:AddComponent("inspectable")

    inst:AddComponent("portablestructure")
    inst.components.portablestructure:SetOnDismantleFn(OnDismantle)

    inst:AddComponent("lootdropper")
    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(nil)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(onhammered)

    inst:ListenForEvent("onbuilt", onbuilt)

    inst:AddComponent("hauntable")
    inst.components.hauntable:SetHauntValue(TUNING.HAUNT_TINY)
    --兼容智能木牌
    if TUNING.SMART_SIGN_DRAW_ENABLE then
        SMART_SIGN_DRAW(inst)
    end
    MakeSnowCovered(inst, .01)
    return inst
end

return Prefab("common/inventory/pirateback", fn, assets),
Prefab("pirateback_chest", fn, assets),
MakePlacer("common/pirateback_placer", "chest", "musha_chest", "closed"),
Prefab("common/musha_chest", chestfn, assets_item)
