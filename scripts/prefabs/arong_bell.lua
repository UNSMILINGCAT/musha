local assets = {
    Asset("ANIM", "anim/cowbell.zip"),

    Asset("INV_IMAGE", "beef_bell"),
    Asset("INV_IMAGE", "beef_bell_linked"),
}

local prefabs = {
    "spawn_fx_medium",
}

local TWEEN_TARGET = { 0, 0, 0, 1 }
local TWEEN_TIME = 13 * FRAMES
local function on_player_despawned(inst)
    --print("-----arong_bell_on_player_despawned")
    for beef, _ in pairs(inst.components.leader.followers) do
        local fx = SpawnPrefab("spawn_fx_medium")
        fx.Transform:SetPosition(beef.Transform:GetWorldPosition())
        beef:PushEvent("despawn")
    end
end

local function get_other_player_linked_bell(inst, other)
    if other.components.inventory ~= nil then
        return other.components.inventory:FindItem(function(item)
            return (item ~= inst) and (item.prefab == "arong_bell") and item:_HasBeefalo()
        end)
    elseif other.components.container ~= nil then
        return other.components.container:FindItem(function(item)
            return (item ~= inst) and (item.prefab == "arong_bell") and item:_HasBeefalo()
        end)
    else
        return nil
    end
end

local function on_put_in_inventory(inst, owner)
    local grand_owner = inst.components.inventoryitem:GetGrandOwner()
    if grand_owner ~= nil then
        -- If the bell being picked up has a beefalo...
        if inst:_HasBeefalo() then
            -- ...look for another bell in the picking up player's inventory and drop it.
            local other_bell = get_other_player_linked_bell(inst, grand_owner)
            if other_bell ~= nil then
                if grand_owner.components.inventory ~= nil then
                    grand_owner.components.inventory:DropItem(other_bell, true, true)
                elseif grand_owner.components.container ~= nil then
                    grand_owner.components.container:DropItem(other_bell)
                end
            end
        end
    end
end

local function cleanup_bell(inst)
    inst:RemoveTag("nobundling")
    inst.components.inventoryitem:ChangeImageName("beef_bell")
    inst.AnimState:PlayAnimation("idle1", true)
end

local function on_beef_disappeared(inst, beef)
    --print("-----musha_on_beef_disappeared")
    cleanup_bell(inst)

    inst.components.useabletargeteditem:StopUsingItem()
end

local function has_beefalo(inst)
    return inst.components.leader:CountFollowers() > 0
end

local function get_beefalo(inst)
    for beef, v in pairs(inst.components.leader.followers) do
        if v then
            return beef
        end
    end

    return nil
end

local function on_used_on_beefalo(inst, target, user)
    if target.SetBeefBellOwner ~= nil then

        -- This may run with a nil user on load.
        if user ~= nil and get_other_player_linked_bell(inst, user) ~= nil then
            return false, "BEEF_BELL_HAS_BEEF_ALREADY"
        end

        local beef_set_successful, failreason = target:SetBeefBellOwner(inst, user)

        if beef_set_successful then
            inst.components.inventoryitem:ChangeImageName("beef_bell_linked")
            inst.AnimState:PlayAnimation("idle2", true)
            inst:AddTag("nobundling")
            local grantowner = inst.components.inventoryitem:GetGrandOwner()
            if grantowner and grantowner:HasTag("arongb") and grantowner.components.container then
                grantowner:DoTaskInTime(
                        0.5,
                        function()
                            grantowner.components.container:DropItem(inst)
                        end
                )
            end
        end

        if failreason == nil then
            return beef_set_successful
        else
            local full_failreason = string.upper(inst.prefab) .. "_" .. failreason
            return beef_set_successful, full_failreason
        end
    else
        return false, "BEEF_BELL_INVALID_TARGET"
    end
end

local function on_stop_use(inst)
    -- drop skins.
    inst.components.leader:RemoveAllFollowers()

    cleanup_bell(inst)
end

local function on_bell_save(inst, data)
    --print("-----arong_bell_on_bell_save owner = " .. tostring(inst))
    for beef, _ in pairs(inst.components.leader.followers) do
        data.beef_record = beef:GetSaveRecord()
        break
    end
end

local function on_bell_load(inst, data)
    --print("-----arong_bell_on_bell_load inst = " .. tostring(inst))
    if data and data.beef_record then
        local beef = SpawnSaveRecord(data.beef_record)
        if beef ~= nil then
            inst.components.useabletargeteditem:StartUsingItem(beef)
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("cowbell")
    inst.AnimState:SetBuild("cowbell")
    inst.AnimState:PlayAnimation("idle1", true)

    MakeInventoryFloatable(inst)

    inst:AddTag("bell")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnPutInInventoryFn(on_put_in_inventory)
    inst.components.inventoryitem:ChangeImageName("beef_bell")

    inst:AddComponent("useabletargeteditem")
    inst.components.useabletargeteditem:SetTargetPrefab("arong")
    inst.components.useabletargeteditem:SetOnUseFn(on_used_on_beefalo)
    inst.components.useabletargeteditem:SetOnStopUseFn(on_stop_use)
    inst.components.useabletargeteditem:SetInventoryDisable(true)

    inst:AddComponent("leader")
    inst.components.leader.onremovefollower = on_beef_disappeared

    inst:AddComponent("migrationpetowner")
    inst.components.migrationpetowner:SetPetFn(get_beefalo)

    inst._HasBeefalo = has_beefalo
    inst.GetBeefalo = get_beefalo
    inst.OnSave = on_bell_save
    inst.OnLoad = on_bell_load

    inst:ListenForEvent("player_despawn", on_player_despawned)
    --print("-----创建arong_bell实例 inst = " .. tostring(inst))
    return inst
end

return Prefab("arong_bell", fn, assets)
