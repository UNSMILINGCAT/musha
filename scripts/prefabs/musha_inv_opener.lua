local function OnRemoveEntity(inst)
    if inst._parent ~= nil then
        inst._parent.musha_inv_opener = nil
    end
end

local function OnEntityReplicated(inst)
    inst._parent = inst.entity:GetParent()
    --mushaprint("=====musha_inv_opener OnEntityReplicated", inst, inst._parent, inst._parent and inst._parent.replica.inventory)
    if inst._parent == nil then
    elseif inst._parent.replica.inventory ~= nil then
        inst._parent.replica.inventory:Musha_AttachOpener(inst)
    else
        inst._parent.musha_inv_opener = inst
        inst.OnRemoveEntity = OnRemoveEntity
    end
end

local function fn()
    local inst = CreateEntity()

    if TheWorld.ismastersim then
        inst.entity:AddTransform() --So we can follow parent's sleep state
    end
    inst.entity:AddNetwork()
    inst.entity:Hide()
    inst:AddTag("CLASSIFIED")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        --Client interface
        inst.OnEntityReplicated = OnEntityReplicated
        return inst
    end

    inst.persists = false

    return inst
end

return Prefab("musha_inv_opener", fn)