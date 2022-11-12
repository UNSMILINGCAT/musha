require "prefabutil"

local assets = {
    Asset("ANIM", "anim/musha_oven.zip"),
    Asset("ANIM", "anim/ui_chest_3x3.zip"),
}

local prefabs = {
    "musha_ovenfire",
    "musha_ovenfire_cold",
    "collapse_small",
}

local function cooked(inst)

    local container = inst.components.container

    if not inst.on_cold then
        for i = 1, container:GetNumSlots() do
            local item = container:GetItemInSlot(i)
            if item then
                local replacement
                if item.components.cookable or item.prefab == "log" then
                    inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
                    local fx = SpawnPrefab("collapse_small")
                    local pos = Vector3(inst.Transform:GetWorldPosition())
                    fx.Transform:SetScale(0.5, 0.5, 0.5)
                    fx.Transform:SetPosition(pos:Get())

                    local fx2 = SpawnPrefab("small_puff")
                    fx2.entity:SetParent(inst.entity)
                    fx2.Transform:SetPosition(0, 3, 0)

                end

                if item.components.cookable then
                    replacement = item.components.cookable:GetProduct()
                elseif item.prefab == "log" then
                    replacement = "charcoal"

                elseif item.components.burnable and not item.prefab == "log" then
                    replacement = "ash"
                end
                if replacement then
                    local stacksize = 1
                    if item.components.stackable then
                        stacksize = item.components.stackable:StackSize()
                    end
                    local newprefab = SpawnPrefab(replacement)
                    if newprefab.components.stackable then
                        newprefab.components.stackable:SetStackSize(stacksize)
                    end
                    container:RemoveItemBySlot(i)
                    item:Remove()
                    container:GiveItem(newprefab, i)
                end
            end
        end
        return false
    end
    if inst.on_cold then
        for i = 1, container:GetNumSlots() do
            local item = container:GetItemInSlot(i)
            if item then
                local replacement
                if item.prefab == "watermelon" or item.prefab == "butter" or item.prefab == "cave_banana" then
                    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
                    local fx = SpawnPrefab("collapse_small")
                    local pos = Vector3(inst.Transform:GetWorldPosition())
                    fx.Transform:SetScale(0.5, 0.5, 0.5)
                    fx.Transform:SetPosition(pos:Get())
                end

                if item.prefab == "watermelon" then
                    replacement = "watermelonicle"
                elseif item.prefab == "butter" then
                    replacement = "icecream"
                elseif item.prefab == "cave_banana" then
                    replacement = "bananapop"
                end
                if replacement then
                    local stacksize = 1
                    if item.components.stackable then
                        stacksize = item.components.stackable:StackSize()
                    end
                    local newprefab = SpawnPrefab(replacement)
                    if newprefab.components.stackable then
                        newprefab.components.stackable:SetStackSize(stacksize)
                    end
                    container:RemoveItemBySlot(i)
                    item:Remove()
                    container:GiveItem(newprefab, i)
                end
            end
        end
        return false
    end
end

local function changeFire(inst)
    local isCold = inst.on_cold:value()
    if inst.components.burnable and #inst.components.burnable.fxdata == 1 then
        if isCold then
            if not inst:HasTag("fridge") then
                inst:AddTag("fridge")
            end
            inst.components.burnable.fxdata[1].prefab = "musha_ovenfire_cold"
        else
            if inst:HasTag("fridge") then
                inst:RemoveTag("fridge")
            end
            inst.components.burnable.fxdata[1].prefab = "musha_ovenfire"
        end
        if inst.components.fueled and not inst.components.fueled:IsEmpty() and inst.components.machine:IsOn() then
            inst.components.burnable:SpawnFX()
        end
    end
end

local function onBuild(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", false)
    inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    inst:DoTaskInTime(.1, function()
        if inst.components.burnable ~= nil then
            changeFire(inst)
        end
    end)
end

local function onSave(inst, data)
    data.on_cold = inst.on_cold:value()
end

local function onPreload(inst, data)
    inst.on_cold:set(data.on_cold or false)
end

local function onLoad(inst, _)
    changeFire(inst)
end

local function onopen(inst)
    if inst.components.burnable and not inst.components.burnable:IsBurning() then
        if not inst.components.fueled:IsEmpty() and not inst.components.machine:IsOn() then
            inst.components.machine:TurnOn()
        else
            inst.AnimState:SetBuild("musha_oven_open")
        end
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/icebox_open")
end

local function onclose(inst)
    if inst.burning then
        cooked(inst)
    end
    if not inst.components.burnable:IsBurning() then
        inst.AnimState:SetBuild("musha_oven")
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/icebox_close")
end

local function onhammered(inst, _)
    inst.components.lootdropper:DropLoot()
    local ash = SpawnPrefab("ash")
    ash.Transform:SetPosition(inst.Transform:GetWorldPosition())
    SpawnPrefab("collapse_small").Transform:SetPosition(inst.Transform:GetWorldPosition())
    inst.SoundEmitter:PlaySound("dontstarve/common/destroy_stone")
    inst:Remove()
end

local function OnHaunt(inst, _)
    if math.random() <= TUNING.HAUNT_CHANCE_RARE and
            inst.components.fueled ~= nil and
            not inst.components.fueled:IsEmpty() then
        inst.components.fueled:DoDelta(TUNING.MED_FUEL)
        inst.components.hauntable.hauntvalue = TUNING.HAUNT_SMALL
        return true
    end
    return false
end

local function onhit(inst, _)
    inst.components.container:DropEverything()
    inst.AnimState:PlayAnimation("hit")
    inst.AnimState:PushAnimation("idle")
end

local function onignite(inst)
    inst.burning = true
    inst.AnimState:SetBuild("musha_oven_open")
    if not inst.components.cooker then
        inst:AddComponent("cooker")
    end
    if not inst.components.machine:IsOn() then
        inst.components.machine:TurnOn()
    end
end

local function turnofffn(inst, _)
    if inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end
    inst:RemoveTag("fridge")
end
local function turnonfn(inst, _)
    if not inst.components.burnable:IsBurning() then
        inst.components.burnable:Ignite()
    end
    if inst.on_cold:value() then
        inst:AddTag("fridge")
    end
end

local function onextinguish(inst)
    inst.burning = false
    inst.AnimState:SetBuild("musha_oven")
    if inst.components.cooker then
        inst:RemoveComponent("cooker")
    end
    if inst.components.machine:IsOn() then
        inst.components.machine:TurnOff()
    end
end

local function updatefn(inst)
    if inst.components.burnable and inst.components.fueled then
        inst.components.burnable:SetFXLevel(inst.components.fueled:GetCurrentSection(), inst.components.fueled:GetSectionPercent())
    end
end

local function sectionfn(section, _, inst)
    if section == 0 then
        inst.components.burnable:Extinguish()
    else
        if not inst.components.burnable:IsBurning() then
            inst.components.burnable:Ignite()
        end
        inst.components.burnable:SetFXLevel(section, inst.components.fueled:GetSectionPercent())

    end
end

local function fn(_)

    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddMiniMapEntity()
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, .3)

    inst:AddTag("campfire")
    inst:AddTag("structure")
    inst:AddTag("wildfireprotected")

    inst.AnimState:SetBank("chiminea")
    inst.AnimState:SetBuild("musha_oven")
    inst.AnimState:PlayAnimation("idle", false)
    inst.MiniMapEntity:SetIcon("musha_oven.tex")

    -----------------------
    inst:AddComponent("talker")
    inst.components.talker.fontsize = 30
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 1, 1, 1)
    inst.components.talker.offset = Vector3(0, -500, 0)
    inst.components.talker.symbol = "swap_object"

    inst.on_cold = net_bool(inst.GUID, "musha_oven.on_cold")
    inst.on_cold:set(false)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end
    -------------------------
    inst:AddComponent("container")
    inst.components.container:WidgetSetup("musha_oven")
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose

    inst:AddComponent("machine")
    inst.components.machine.turnonfn = turnonfn
    inst.components.machine.turnofffn = turnofffn
    inst.components.machine.cooldowntime = 0

    -------------------------
    inst:AddComponent("lootdropper")

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(onhammered)
    inst.components.workable:SetOnWorkCallback(onhit)

    -------------------------
    inst:AddComponent("burnable")
    inst.components.burnable:AddBurnFX("musha_ovenfire", Vector3(0, 0, 0))

    inst:ListenForEvent("onextinguish", onextinguish)
    inst:ListenForEvent("onignite", onignite)

    inst:AddComponent("fueled")
    inst.components.fueled.maxfuel = TUNING.FIREPIT_FUEL_MAX
    inst.components.fueled.accepting = true
    inst.components.fueled:SetSections(5)
    inst.components.fueled.bonusmult = 5
    inst.components.fueled.ontakefuelfn = function()
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
        local fx2 = SpawnPrefab("small_puff")
        fx2.entity:SetParent(inst.entity)
        fx2.Transform:SetPosition(0, 3, 0)
    end
    inst.components.fueled.rate = 0.1
    inst.components.fueled:SetUpdateFn(updatefn)
    inst.components.fueled:SetSectionCallback(sectionfn)
    inst.components.fueled:InitializeFuelLevel(TUNING.FIREPIT_FUEL_START)

    -----------------------------

    inst:AddComponent("hauntable")
    inst.components.hauntable.cooldown = TUNING.HAUNT_COOLDOWN_HUGE
    inst.components.hauntable:SetOnHauntFn(OnHaunt)

    -----------------------------
    -----------------------------

    inst:AddComponent("inspectable")
    inst.components.inspectable.getstatus = function()
        local sec = inst.components.fueled:GetCurrentSection()
        if sec == 0 then
            return "OUT"
        elseif sec <= 4 then
            local t = { "EMBERS", "LOW", "NORMAL", "HIGH" }
            return t[sec]
        end
    end

    inst:ListenForEvent("onbuilt", onBuild)

    inst.ChangeFire = changeFire
    inst.OnSave = onSave
    inst.OnPreLoad = onPreload
    inst.OnLoad = onLoad

    return inst
end

return Prefab("common/objects/musha_oven", fn, assets, prefabs),
MakePlacer("common/musha_oven_placer", "chiminea", "musha_oven", "preview")
