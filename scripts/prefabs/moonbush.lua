local assets = {
}

local prefabs = {
    "berries",
}

local function setberries(inst, pct)
    if inst._setberriesonanimover then
        inst._setberriesonanimover = nil
        inst:RemoveEventCallback("animover", setberries)
    end

    local berries = (pct == nil and "") or
            (pct >= .9 and "berriesmost") or
            (pct >= .33 and "berriesmore") or
            "berries"

    for _, v in ipairs({ "berries", "berriesmore", "berriesmost" }) do
        if v == berries then
            inst.AnimState:Show(v)
        else
            inst.AnimState:Hide(v)
        end
    end
end

local function setberriesonanimover(inst)
    if inst._setberriesonanimover then
        setberries(inst, nil)
    else
        inst._setberriesonanimover = true
        inst:ListenForEvent("animover", setberries)
    end
end

local function cancelsetberriesonanimover(inst)
    if inst._setberriesonanimover then
        setberries(inst, nil)
    end
end

local function ontransplantfn(inst)
    inst.AnimState:PlayAnimation("dead")
    setberries(inst, nil)
    inst.components.pickable:MakeBarren()
end

local function makeemptyfn(inst)
    if POPULATING then
        inst.AnimState:PlayAnimation("idle", true)
        inst.AnimState:SetTime(math.random() * inst.AnimState:GetCurrentAnimationLength())
    elseif inst:HasTag("withered") or inst.AnimState:IsCurrentAnimation("dead") then
        --inst.SoundEmitter:PlaySound("dontstarve/common/bush_fertilize")
        inst.AnimState:PlayAnimation("dead_to_idle")
        inst.AnimState:PushAnimation("idle", true)
    else
        inst.AnimState:PlayAnimation("idle", true)
    end
    setberries(inst, nil)
end

local function makebarrenfn(inst)
    if not POPULATING and (inst:HasTag("withered") or inst.AnimState:IsCurrentAnimation("idle")) then
        inst.AnimState:PlayAnimation("idle_to_dead")
        inst.AnimState:PushAnimation("idle", true)
    else
        inst.AnimState:PlayAnimation("idle", true)
    end
    cancelsetberriesonanimover(inst)
end

local function shake(inst)
    inst.AnimState:PlayAnimation("shake")
    inst.AnimState:PushAnimation("idle", true)
    cancelsetberriesonanimover(inst)
end

local function OnHaunt(inst)
    if math.random() <= TUNING.HAUNT_CHANCE_ALWAYS then
        shake(inst)
        inst.components.hauntable.hauntvalue = TUNING.HAUNT_COOLDOWN_TINY
        return true
    end
    return false
end

local function onpickedfn(inst)
    inst.AnimState:PlayAnimation("picked")
    inst.AnimState:PushAnimation("idle", true)
    setberriesonanimover(inst)
end

local function getregentimefn(inst)
    if inst.components.pickable == nil then
        return TUNING.BERRY_REGROW_TIME
    end
    --V2C: nil cycles_left means unlimited picks, so use max value for math
    local max_cycles = inst.components.pickable.max_cycles
    local cycles_left = inst.components.pickable.cycles_left or max_cycles
    local num_cycles_passed = math.max(0, max_cycles - cycles_left)
    return TUNING.BERRY_REGROW_TIME
            + TUNING.BERRY_REGROW_INCREASE * num_cycles_passed
            + TUNING.BERRY_REGROW_VARIANCE * math.random()
end

local function makefullfn(inst)
    local anim = "idle"
    local berries
    if inst.components.pickable ~= nil then
        if inst.components.pickable:CanBePicked() then
            berries = inst.components.pickable.cycles_left ~= nil and inst.components.pickable.cycles_left / inst.components.pickable.max_cycles or 1
        elseif inst.components.pickable:IsBarren() then
            anim = "dead"
        end
    end
    if anim ~= "idle" then
        inst.AnimState:PlayAnimation(anim)
    elseif POPULATING then
        inst.AnimState:PlayAnimation("idle", true)
        inst.AnimState:SetTime(math.random() * inst.AnimState:GetCurrentAnimationLength())
    else
        inst.AnimState:PlayAnimation("grow")
        inst.AnimState:PushAnimation("idle", true)
    end
    setberries(inst, berries)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    --  MakeSmallObstaclePhysics(inst, .1)

    inst:AddTag("bush")
    inst:AddTag("moonbush")
    inst:AddTag("renewable")

    --witherable (from witherable component) added to pristine state for optimization
    inst:AddTag("witherable")

    --   inst.MiniMapEntity:SetIcon(bushname..".png")

    inst.AnimState:SetBank("musha_moonbush")
    inst.AnimState:SetBuild("musha_moonbush")
    inst.AnimState:PlayAnimation("idle", true)
    setberries(inst, 1)
    inst.Transform:SetScale(0.85, 0.85, 0.85)

    --MakeDragonflyBait(inst, 1)
    MakeSnowCoveredPristine(inst)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("pickable")
    inst.components.pickable.picksound = "dontstarve/wilson/harvest_berries"
    inst.components.pickable:SetUp("berries", TUNING.BERRY_REGROW_TIME)

    inst.components.pickable.getregentimefn = getregentimefn
    inst.components.pickable.onpickedfn = onpickedfn
    inst.components.pickable.makeemptyfn = makeemptyfn
    inst.components.pickable.makebarrenfn = makebarrenfn
    inst.components.pickable.makefullfn = makefullfn
    inst.components.pickable.ontransplantfn = ontransplantfn
    inst.components.pickable.max_cycles = TUNING.BERRYBUSH_CYCLES + math.random(2)
    inst.components.pickable.cycles_left = inst.components.pickable.max_cycles

    inst:AddComponent("witherable")
    inst:AddComponent("follower")
    MakeLargeBurnable(inst)
    MakeMediumPropagator(inst)
    if not inst.components.follower.leader then
        inst:DoTaskInTime(2, function()
            if not inst.components.follower.leader then
                inst.AnimState:PlayAnimation("shake")
                inst:DoTaskInTime(1.25, function()
                    SpawnPrefab("small_puff").Transform:SetPosition(inst:GetPosition():Get())
                    inst:Remove()
                end)
            end
        end)
    end
    MakeHauntableIgnite(inst)
    AddHauntableCustomReaction(inst, OnHaunt, false, false, true)


    --   inst:AddComponent("lootdropper")
    --   inst:AddComponent("workable")
    --   inst.components.workable:SetWorkAction(ACTIONS.DIG)
    --   inst.components.workable:SetOnFinishCallback(dig_up)
    --   inst.components.workable:SetWorkLeft(1)

    inst:AddComponent("inspectable")
    inst.components.inspectable.nameoverride = "berrybush"

    --   inst:ListenForEvent("onwenthome", shake)
    MakeSnowCovered(inst)
    --   MakeNoGrowInWinter(inst)
    return inst
end

return Prefab("moonbush", fn, assets, prefabs)