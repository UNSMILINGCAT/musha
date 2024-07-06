local assets = {
    Asset("ANIM", "anim/arrowm.zip"),
    Asset("ATLAS", "images/inventoryimages/bowm.xml"),
    Asset("IMAGE", "images/inventoryimages/bowm.tex"),
    Asset("ATLAS", "images/inventoryimages/arrowm.xml"),
    Asset("IMAGE", "images/inventoryimages/arrowm.tex"),
    Asset("ATLAS", "images/inventoryimages/dummy_arrow0.xml"),
    Asset("IMAGE", "images/inventoryimages/dummy_arrow0.tex"),
    Asset("ATLAS", "images/inventoryimages/dummy_arrow1.xml"),
    Asset("IMAGE", "images/inventoryimages/dummy_arrow1.tex"),
    Asset("ATLAS", "images/inventoryimages/dummy_arrow2.xml"),
    Asset("IMAGE", "images/inventoryimages/dummy_arrow2.tex"),
    Asset("ATLAS", "images/inventoryimages/arrowm_broken.xml"),
    Asset("IMAGE", "images/inventoryimages/arrowm_broken.tex"),

}

local function no_aggro(attacker, target)
    local targets_target = target.components.combat ~= nil and target.components.combat.target or nil
    return targets_target ~= nil and targets_target:IsValid() and targets_target ~= attacker and attacker ~= nil and attacker:IsValid()
            and (GetTime() - target.components.combat.lastwasattackedbytargettime) < 4
            and (targets_target.components.health ~= nil and not targets_target.components.health:IsDead())
end

local function arrow_hit(inst, attacker, target)
    local inventory = attacker and attacker.components.inventory
    if target:HasTag("bird") or target:HasTag("rabbit") or target:HasTag("butterfly") then
        local prefab = math.random() < 0.4 and "arrowm" or "arrowm_broken"
        local arrow = SpawnPrefab(prefab)
        if arrow then
            if inventory then
                inventory:GiveItem(arrow)
            else
                arrow.Transform:SetPosition(target:GetPosition():Get())
            end
        end
    else
        local prefab = math.random() < 0.7 and "arrowm" or "arrowm_broken"
        local arrow = SpawnPrefab(prefab)
        if arrow then
            if inventory then
                inventory:GiveItem(arrow)
            else
                arrow.Transform:SetPosition(target:GetPosition():Get())
            end
        end
    end
end

local function arrowm_broken()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("blow_dart")
    inst.AnimState:SetBuild("arrowm")
    inst.AnimState:PlayAnimation("idle_red")
    inst.Transform:SetScale(1, 1.45, 1)

    inst:AddTag("arrowm_broken")
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inspectable")
    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_TINYITEM
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/arrowm_broken.xml"
    inst:AddComponent("tradable")
    inst:AddComponent("fuel")
    inst.components.fuel.fuelvalue = TUNING.SMALL_FUEL
    MakeSmallBurnable(inst, TUNING.SMALL_BURNTIME)
    MakeSmallPropagator(inst)
    MakeHauntableLaunchAndIgnite(inst)

    return inst
end

local function OnAttack(inst, attacker, target)
    local impactfx = SpawnPrefab("impact")
    if impactfx and attacker then
        local follower = impactfx.entity:AddFollower()
        follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
        impactfx:FacePoint(attacker.Transform:GetWorldPosition())
    end
end

local function OnPreHit(inst, attacker, target)
    if target ~= nil and target:IsValid() and target.components.combat ~= nil then
        target.components.combat.temp_disable_aggro = no_aggro(attacker, target)
    end
end

local function OnHit(inst, attacker, target)
    --[[local impactfx = SpawnPrefab("impact")
    if impactfx and attacker then
        local follower = impactfx.entity:AddFollower()
        follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0 )
        impactfx:FacePoint(attacker.Transform:GetWorldPosition())
    end]]

    if target:HasTag("bird") or target:HasTag("rabbit") or target:HasTag("butterfly") then
        if math.random() < 0.4 then
            SpawnPrefab("arrowm").Transform:SetPosition(target:GetPosition():Get())
        else
            SpawnPrefab("arrowm_broken").Transform:SetPosition(target:GetPosition():Get())
        end

    else

        if math.random() < 0.7 then
            if target.components.inventory ~= nil then
                target.components.inventory:GiveItem(SpawnPrefab("arrowm"))
            elseif target.components.inventory == nil and target.components.container ~= nil then
                target.components.container:GiveItem(SpawnPrefab("arrowm"))
            elseif target.components.inventory == nil and target.components.container == nil then
                SpawnPrefab("arrowm").Transform:SetPosition(target:GetPosition():Get())
            end
        else
            SpawnPrefab("arrowm_broken").Transform:SetPosition(target:GetPosition():Get())
        end

    end

    inst:Remove()
end

local function OnMiss(inst, owner, target)
    inst:Remove()
end

local function onthrown(inst)
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
end

local function projectile_fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    --inst.Transform:SetFourFaced()

    --MakeProjectilePhysics(inst)
    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("blow_dart")
    inst.AnimState:SetBuild("arrowm")
    inst.AnimState:PlayAnimation("dart_pipe")
    inst.Transform:SetScale(1, 1.45, 1)
    inst:AddTag("projectile")
    inst:AddTag("NOCLICK")
    inst:AddTag("sharp")
    inst:AddTag("weapon")

    MakeInventoryFloatable(inst, "small", 0.05, { 0.75, 0.5, 0.75 })

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(10)
    inst.components.weapon:SetOnAttack(OnAttack)

    inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(45)
    inst.components.projectile:SetHoming(false)
    inst.components.projectile:SetOnPreHitFn(OnPreHit)
    inst.components.projectile:SetOnHitFn(OnHit)
    inst.components.projectile:SetOnMissFn(OnMiss)
    inst.components.projectile.range = 30
    inst.components.projectile:SetLaunchOffset(Vector3(0, 1.1, 0))

    inst:ListenForEvent("onthrown", onthrown)

    --[[inst:AddComponent("projectile")
    inst.components.projectile:SetSpeed(35)
    inst.components.projectile:SetHoming(false)
    inst.components.projectile:SetHitDist(1.5)
    inst.components.projectile:SetOnPreHitFn(OnPreHit)
    inst.components.projectile:SetOnHitFn(OnHit)
    inst.components.projectile:SetOnMissFn(OnMiss)
    inst.components.projectile.range = 30
    inst.components.projectile.has_damage_set = true

    inst.components.projectile:SetLaunchOffset(Vector3(0,1.1,0))]]

    return inst
end

local function arrow_normal(removephysicscolliders)
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("blow_dart")
    inst.AnimState:SetBuild("arrowm")
    inst.AnimState:PlayAnimation("idle_pipe")
    inst.Transform:SetScale(1, 1.45, 1)

    inst:AddTag("musha_arrow")
    inst:AddTag("slingshotammo")
    inst:AddTag("reloaditem_ammo")

    if removephysicscolliders then
        RemovePhysicsColliders(inst)
    end

    --MakeInventoryFloatable(inst, "small", 0.05, {0.75, 0.5, 0.75})
    local swap_data = { bank = "blow_dart", anim = "idle_pipe" }
    MakeInventoryFloatable(inst, "small", 0.2, 0.65, nil, nil, swap_data)

    inst:SetPrefabName("musha_arrow")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("reloaditem")

    inst:AddComponent("inspectable")
    inst:AddComponent("stackable")
    --inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_TINYITEM
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/arrowm.xml"
    inst:AddComponent("tradable")

    return inst
end

local function ImpactFx(inst, attacker, target)
    if target ~= nil and target:IsValid() then
        local impactfx = SpawnPrefab(inst.arrow_def.impactfx)
        if impactfx and attacker then
            local follower = impactfx.entity:AddFollower()
            follower:FollowSymbol(target.GUID, target.components.combat.hiteffectsymbol, 0, 0, 0)
            impactfx:FacePoint(attacker.Transform:GetWorldPosition())
        end
    end
end

local function OnPreHit(inst, attacker, target)
    if target ~= nil and target:IsValid() and target.components.combat ~= nil and no_aggro(attacker, target) then
        target.components.combat:SetShouldAvoidAggro(attacker)
    end
end

local function OnHit(inst, attacker, target)
    if target ~= nil and target:IsValid() then
        if attacker and attacker:IsValid() then
            if inst.arrow_def ~= nil and inst.arrow_def.onhit ~= nil then
                inst.arrow_def.onhit(inst, attacker, target)
            end
            ImpactFx(inst, attacker, target)
        end
        if target.components.combat then
            target.components.combat:RemoveShouldAvoidAggro(attacker)
        end
    end
    inst:Remove()
end

local function OnMiss(inst, owner, target)
    inst:Remove()
end

local function make_projectile(arrow_def)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        MakeProjectilePhysics(inst)

        inst.AnimState:SetBank("blow_dart")
        inst.AnimState:SetBuild("blow_dart")
        inst.AnimState:PlayAnimation("dart_pipe")

        inst:AddTag("projectile")

        if arrow_def.tags then
            for _, tag in pairs(arrow_def.tags) do
                inst:AddTag(tag)
            end
        end

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst.persists = false

        inst.arrow_def = arrow_def

        if arrow_def.damage then
            inst:AddComponent("weapon")
            inst.components.weapon:SetDamage(arrow_def.damage)
        end

        inst:AddComponent("projectile")
        inst.components.projectile:SetSpeed(45)
        inst.components.projectile:SetHoming(false)
        inst.components.projectile:SetHitDist(1.5)
        inst.components.projectile:SetOnPreHitFn(OnPreHit)
        inst.components.projectile:SetOnHitFn(OnHit)
        inst.components.projectile:SetOnMissFn(OnMiss)
        inst.components.projectile:SetLaunchOffset(Vector3(1, 1, 0))
        inst.components.projectile.range = 30
        inst.components.projectile.has_damage_set = true
        inst:ListenForEvent("onthrown", onthrown)

        return inst
    end
    return Prefab(arrow_def.name .. "_proj", fn, assets)
end

local function make_inv(arrow_def)
    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddSoundEmitter()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)
        MakeInventoryFloatable(inst, nil, nil)

        inst.AnimState:SetRayTestOnBB(true)
        inst.AnimState:SetBank("blow_dart")
        inst.AnimState:SetBuild("arrowm")
        inst.AnimState:PlayAnimation("idle_pipe")
        inst.Transform:SetScale(1, 1.45, 1)
        inst.Transform:SetFourFaced()

        inst:AddTag("musha_arrow")
        inst:AddTag("slingshotammo")
        inst:AddTag("reloaditem_ammo")

        inst.entity:SetPristine()

        if not TheWorld.ismastersim then
            return inst
        end

        inst:AddComponent("reloaditem")

        inst:AddComponent("tradable")

        inst:AddComponent("stackable")
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_TINYITEM

        inst:AddComponent("inspectable")

        inst:AddComponent("inventoryitem")
        inst.components.inventoryitem:ChangeImageName("arrowm")
        inst.components.inventoryitem.atlasname = "images/inventoryimages/arrowm.xml"

        MakeHauntableLaunch(inst)

        if arrow_def.fuelvalue ~= nil then
            inst:AddComponent("fuel")
            inst.components.fuel.fuelvalue = arrow_def.fuelvalue
        end

        if arrow_def.onloadammo ~= nil and arrow_def.onunloadammo ~= nil then
            inst:ListenForEvent("ammoloaded", arrow_def.onloadammo)
            inst:ListenForEvent("ammounloaded", arrow_def.onunloadammo)
            inst:ListenForEvent("onremove", arrow_def.onunloadammo)
        end

        return inst
    end
    return Prefab(arrow_def.name, fn, assets)
end

local arrow_prefabs = {}

local arrow = {
    {
        name = "musha_arrow",
        onhit = arrow_hit,
    },
}

for _, v in ipairs(arrow) do
    v.impactfx = v.symbol or "impact"
    table.insert(arrow_prefabs, make_inv(v))
    table.insert(arrow_prefabs, make_projectile(v))
end
table.insert(arrow_prefabs, Prefab("arrowm", arrow_normal, assets))
table.insert(arrow_prefabs, Prefab("bowm_projectile", projectile_fn, assets))
table.insert(arrow_prefabs, Prefab("arrowm_broken", arrowm_broken, assets))
return unpack(arrow_prefabs)

	