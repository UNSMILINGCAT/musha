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
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
end

local function onclose(inst)
    --   inst.SoundEmitter:PlaySound("dontstarve/wilson/backpack_close", "open")
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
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

    inst.defense = function(attacked, data)
        if math.random() < 0.76 then
            local shadowangle = math.random(1, 360)
            local offset = FindWalkableOffset(inst:GetPosition(), shadowangle * DEGREES, math.random(2, 2), 5, false, false)
            local tentacle = SpawnPrefab("tentacle_shadow")
            local x, y, z = inst.Transform:GetWorldPosition()
            if not offset == nil then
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

    --同步不朽之力
    if inst:HasTag("keepfresh") then
        if chest.setImmortal then
            chest.setImmortal(chest)
        end
    end
end

local function ondeploy(inst, pt, deployer)
    local chest = SpawnPrefab("musha_chest")
    if chest then
        chest.Transform:SetPosition(pt.x, pt.y, pt.z)
        chest.AnimState:PlayAnimation("place")
        chest.AnimState:PushAnimation("closed", true)
        chest.SoundEmitter:PlaySound("dontstarve/common/chest_craft")
        transformItem(inst, chest)
        inst:Remove()
    end
end

local function OnDismantle(inst)
    local item = SpawnPrefab("pirateback")
    item.Transform:SetPosition(inst.Transform:GetWorldPosition())
    transformItem(inst, item)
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
    inst:AddTag("portableitem")
    inst:AddTag("musha_backpack")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("pirateback.tex")

    inst:AddTag("marble")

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
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("insulator")
    inst.components.insulator.insulation = TUNING.INSULATION_MED

    MakeHauntableLaunchAndDropFirstItem(inst)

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
MakePlacer("common/pirateback_placer", "chest", "musha_chest", "closed"),
Prefab("common/musha_chest", chestfn, assets_item)
