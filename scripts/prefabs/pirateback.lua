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

    if MUSHA_AVISUAL[inst.musha_avisual] then
        owner.AnimState:OverrideSymbol("swap_body_tall", MUSHA_AVISUAL[inst.musha_avisual], "swap_body_tall")
    end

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
    inst:RemoveEventCallback("attacked", inst.defense, owner)
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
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

    inst:SetPrefabName("pirateback")
    SpawnSaveRecord(inst:GetSaveRecord())
    inst:Remove()

    if inst then
        return
    end
end

local function changeToChest(inst, pt)

    if pt then
        inst.Transform:SetPosition(pt.x, pt.y, pt.z)
        return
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
end

local function ondeploy(inst, pt)
    inst:SetPrefabName("pirateback_chest")
    local chest = SpawnSaveRecord(inst:GetSaveRecord())
    if chest then
        chest.Transform:SetPosition(pt.x, pt.y, pt.z)
        chest.AnimState:PlayAnimation("place")
        chest.AnimState:PushAnimation("closed")
        chest.SoundEmitter:PlaySound("dontstarve/common/chest_craft")
    end
    inst:Remove()
end

local function onhammered(inst)
    OnDismantle(inst)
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
    --放置标签，不加会显示栽种,加了才显示放置
    inst:AddTag("portableitem")
    inst:AddTag("musha_backpack")
    inst:AddTag("NPC_workable")
    --被攻击的音效
    inst:AddTag("marble")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("pirateback.tex")

    inst.foleysound = "dontstarve/movement/foley/marblearmour"

    MakeInventoryFloatable(inst, nil, nil)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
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
    inst.components.equippable.restrictedtag = not TUNING.MUSHA_SHARE_ITEM and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("insulator")
    inst.components.insulator.insulation = TUNING.INSULATION_MED

    MakeHauntableLaunchAndDropFirstItem(inst)

    MakeSnowCovered(inst, .01)

    return inst
end

local function chest()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("chest")
    inst.AnimState:SetBuild("musha_chest")
    inst.AnimState:PlayAnimation("closed")

    --加上背包标签，可以被赋予不朽之力
    inst:AddTag("backpack")
    inst:AddTag("fridge")
    inst:AddTag("lowcool")
    inst:AddTag("aquatic")
    inst:AddTag("NPC_workable")
    inst:AddTag("structure")
    inst:AddTag("chest")
    --收回标签
    inst:AddTag("musha_dismantle")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("musha_chest.tex")

    inst.foleysound = "dontstarve/movement/foley/marblearmour"

    MakeInventoryFloatable(inst, nil, nil)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("musha_chest")
    inst.components.container.onopenfn = chest_open
    inst.components.container.onclosefn = chest_close

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(nil)
    inst.components.workable:SetWorkLeft(1)
    inst.components.workable:SetOnFinishCallback(changeToPirateBack)

    inst:AddComponent("portablestructure")
    inst.components.portablestructure:SetOnDismantleFn(changeToPirateBack)

    inst:AddComponent("hauntable")
    inst.components.hauntable:SetHauntValue(TUNING.HAUNT_TINY)

    MakeSnowCovered(inst, .01)

    --兼容智能木牌
    if TUNING.SMART_SIGN_DRAW_ENABLE then
        SMART_SIGN_DRAW(inst)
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
    inst.AnimState:PlayAnimation("closed")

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
Prefab("pirateback_chest", chest, assets),
MakePlacer("pirateback_placer", "chest", "musha_chest", "closed"),
Prefab("common/musha_chest", chestfn, assets_item)
