require "prefabutil"
local assets = {
    Asset("ANIM", "anim/musha_egg.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cooked.xml"),

    Asset("ANIM", "anim/musha_eggs1.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg1.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg1.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked1.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked1.xml"),

    Asset("ANIM", "anim/musha_eggs2.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg2.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg2.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked2.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked2.xml"),

    Asset("ANIM", "anim/musha_eggs3.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg3.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg3.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked3.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked3.xml"),

    Asset("ANIM", "anim/musha_egg1.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg4.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg4.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked4.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked4.xml"),

    Asset("ANIM", "anim/musha_egg2.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg5.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg5.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked5.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked5.xml"),

    Asset("ANIM", "anim/musha_egg3.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg6.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg6.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked6.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked6.xml"),

    Asset("ANIM", "anim/musha_egg8.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg7.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg7.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_cracked7.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cracked7.xml"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_cooked.xml"),

    Asset("ANIM", "anim/musha_egg_random.zip"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_random.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_random.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_egg_random_cracked.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_egg_random_cracked.xml"),
}

----------------
local function Activateicon(inst)
    local minimap = TheWorld.minimap.MiniMap

    minimap:DrawForgottenFogOfWar(true)
    if not inst.components.maprevealer then
        inst:AddComponent("maprevealer")
    end
    inst.components.maprevealer.revealperiod = 1
    inst.components.maprevealer:Start()

end
local function green_apple(inst)
    inst:DoTaskInTime(1, function()
        local apple = SpawnPrefab("green_apple_plant")
        apple.Transform:SetPosition(inst:GetPosition():Get())
        SpawnPrefab("pine_needles").Transform:SetPosition(apple:GetPosition():Get())
        apple.AnimState:PlayAnimation("grow")
    end)
end

local function Hatch(inst, cooker, chef)
    local yamchebird = SpawnPrefab(inst.super_baby and "musha_yamche_super" or "musha_yamche")
    yamchebird.musha_chef = chef
    yamchebird.super_baby = inst.super_baby
    yamchebird.lv = inst.lv or 1
    yamchebird.level = inst.level or 0
    yamchebird.Transform:SetPosition(inst.Transform:GetWorldPosition())
    if inst.lv then
        yamchebird.userfunctions.GrowupYamche(yamchebird)
    end
    yamchebird.sg:GoToState("hatch")
    if not inst.cooking_born then
        green_apple(inst)
    end
    inst:Remove()
    return "carnival_sparkle_fx"
end

local function CheckHatch(inst)
    if inst.components.hatchable.state == "hatch" then
        Hatch(inst)
    end
end

local function PlayUncomfySound(inst)
    inst.SoundEmitter:KillSound("uncomfy")
    if inst.components.hatchable.toohot then
        inst.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_hot_steam_LP", "uncomfy")
    elseif inst.components.hatchable.toocold then
        inst.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_cold_shiver_LP", "uncomfy")
    end
end

local function OnNear(inst)
    if inst.components.playerprox ~= nil and
            inst.components.playerprox:IsPlayerClose() and
            inst.components.hatchable.state == "hatch" and
            not inst.components.inventoryitem:IsHeld() then
        Hatch(inst)
    end
end

local function OnDropped(inst)
    inst.components.hatchable:StartUpdating()
    CheckHatch(inst)
    inst.holding = false
    PlayUncomfySound(inst)
    inst.Light:Enable(true)
end

local function OnPutInInventory(inst)
    inst.components.hatchable:StopUpdating()
    inst.SoundEmitter:KillSound("uncomfy")
    inst.holding = true
    inst.Light:Enable(false)
end

local function OnLoadPostPass(inst)
    --V2C: in case of load order of hatchable and inventoryitem components
    if inst.components.inventoryitem:IsHeld() then
        OnPutInInventory(inst)
    end
end

local function GetStatus(inst)
    if inst.components.hatchable ~= nil and inst.components.hatchable.state == "uncomfy" then
        return (inst.components.hatchable.toohot and "HOT")
                or (inst.components.hatchable.toocold and "COLD")
                or nil
    end
end

local function OnHatchState(inst, state)
    inst.SoundEmitter:KillSound("uncomfy")
    if state == "crack" then
        local prefab = inst.super_baby and "musha_egg_random_cracked" or inst.lv and "musha_egg_cracked" .. inst.lv or "musha_egg_cracked"
        local cracked = SpawnPrefab(prefab)
        if cracked then
            cracked.Transform:SetPosition(inst.Transform:GetWorldPosition())
            cracked.AnimState:PlayAnimation("crack")
            cracked.AnimState:PushAnimation("idle_happy", true)
            cracked.SoundEmitter:PlaySound("dontstarve/creatures/egg/egg_hatch_crack")
            inst:Remove()
        end
    elseif state == "uncomfy" then
        if inst.components.hatchable.toohot then
            inst.AnimState:PlayAnimation("idle_hot", true)
        elseif inst.components.hatchable.toocold then
            inst.AnimState:PlayAnimation("idle_cold", true)
        end
        PlayUncomfySound(inst)
    elseif state == "comfy" then
        inst.AnimState:PlayAnimation("idle_happy", true)
    elseif state == "hatch" then
        CheckHatch(inst)
    end
end
-----

local function OnSave(inst, data)
    data.level = inst.level
end

local function OnPreLoad(inst, data)
    inst.level = data.level or 0
end

local function commonfn(def, withsound, cookable)
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    if withsound then
        inst.entity:AddSoundEmitter()
    end
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBuild(def.build or def.name)
    inst.AnimState:SetBank("egg")
    inst.AnimState:PlayAnimation("egg")

    inst.entity:AddLight()
    inst.Light:SetRadius(1)
    inst.Light:SetFalloff(.7)
    inst.Light:SetIntensity(.5)
    inst.Light:SetColour(150 / 255, 150 / 255, 150 / 255)
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    inst.Light:Enable(true)

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon(def.name .. ".tex")
    inst.MiniMapEntity:SetDrawOverFogOfWar(true)

    if cookable then
        inst:AddTag("cookable")
    end

    --添加水面漂浮动画
    MakeInventoryFloatable(inst)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. def.name .. ".xml"

    if cookable then
        inst:AddComponent("cookable")
        inst.components.cookable.product = Hatch
    end

    inst:AddComponent("characterspecific_musha")
    inst.components.characterspecific_musha:SetOwner("musha")
    inst.components.characterspecific_musha:SetStorable(false)

    inst.level = 0

    inst.OnSave = OnSave
    inst.OnPreLoad = OnPreLoad

    return inst
end

local function defaultfn(def)
    local inst = commonfn(def, true, true)

    if not TheWorld.ismastersim then
        return inst
    end

    inst.super_baby = def.super_baby
    inst.lv = def.lv

    inst:AddComponent("hatchable")
    inst.components.hatchable:SetOnState(OnHatchState)
    inst.components.hatchable:SetCrackTime(1)
    inst.components.hatchable:SetHatchTime(TUNING.SMALLBIRD_HATCH_TIME)
    inst.components.hatchable:SetHatchFailTime(TUNING.SMALLBIRD_HATCH_TIME * 900000000000)
    inst.components.hatchable:SetHeaterPrefs(false, nil, true)
    inst.components.hatchable:StartUpdating()

    inst.components.inspectable.getstatus = GetStatus

    inst.OnLoadPostPass = OnLoadPostPass

    inst.activatetask = inst:DoTaskInTime(0.1, Activateicon)

    return inst
end

local function MakeEgg(def)
    local function fn()
        return defaultfn(def)
    end
    return Prefab(def.name, fn, assets)
end

local function MakeCracked(def)
    local function fn()
        local inst = defaultfn(def)

        if not TheWorld.ismastersim then
            return inst
        end

        inst.components.hatchable.state = "comfy"

        inst.components.hatchable:StartUpdating()

        inst:AddComponent("playerprox")
        inst.components.playerprox:SetDist(6, 6)
        inst.components.playerprox:SetOnPlayerNear(OnNear)

        return inst
    end

    return Prefab(def.name, fn, assets)
end

local ret = {}

local egg_defs = {
    { name = "musha_egg" },
    { name = "musha_egg1", build = "musha_eggs1", lv = 1 },
    { name = "musha_egg2", build = "musha_eggs2", lv = 2 },
    { name = "musha_egg3", build = "musha_eggs3", lv = 3 },
    { name = "musha_egg4", build = "musha_egg1", lv = 4 },
    { name = "musha_egg5", build = "musha_egg2", lv = 5 },
    { name = "musha_egg6", build = "musha_egg3", lv = 6 },
    { name = "musha_egg7", build = "musha_egg8", lv = 7 },
    { name = "musha_egg_random", lv = 5, super_baby = true }
}

local cracked_defs = {
    { name = "musha_egg_cracked", build = "musha_egg" },
    { name = "musha_egg_cracked1", build = "musha_eggs1", lv = 1 },
    { name = "musha_egg_cracked2", build = "musha_eggs2", lv = 2 },
    { name = "musha_egg_cracked3", build = "musha_eggs3", lv = 3 },
    { name = "musha_egg_cracked4", build = "musha_egg1", lv = 4 },
    { name = "musha_egg_cracked5", build = "musha_egg2", lv = 5 },
    { name = "musha_egg_cracked6", build = "musha_egg3", lv = 6 },
    { name = "musha_egg_cracked7", build = "musha_egg8", lv = 7 },
    { name = "musha_egg_random_cracked", build = "musha_egg_random", lv = 5, super_baby = true },
}

for k, v in pairs(egg_defs) do
    table.insert(ret, MakeEgg(v))
end

for k, v in pairs(cracked_defs) do
    table.insert(ret, MakeCracked(v))
end

return unpack(ret)