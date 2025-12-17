local fns = {}
local assets = {
    Asset("ANIM", "anim/mushasword_frost.zip"),
    Asset("ATLAS", "images/inventoryimages/mushasword_frost.xml"),
    Asset("IMAGE", "images/inventoryimages/mushasword_frost.tex"),
    Asset("IMAGE", "images/inventoryimages/musha_sickle.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_sickle.xml"),
    Asset("IMAGE", "images/inventoryimages/musha_sickle_boost.tex"),
    Asset("ATLAS", "images/inventoryimages/musha_sickle_boost.xml"),
    Asset("ANIM", "anim/swap_mushasword_base.zip"),
    Asset("ANIM", "anim/swap_mushasword_frost1.zip"),
    Asset("ANIM", "anim/swap_mushasword_frost2.zip"),
    Asset("ANIM", "anim/swap_mushasword_frost3.zip"),
    Asset("ANIM", "anim/swap_mushasword_frost1_boost.zip"),
    Asset("ANIM", "anim/swap_mushasword_frost2_boost.zip"),
    Asset("ANIM", "anim/swap_mushasword_frost3_boost.zip"),
    Asset("ANIM", "anim/swap_phoenixspear3rd.zip"),
    Asset("ANIM", "anim/musha_sickle.zip"),
    Asset("ANIM", "anim/musha_sickle_boost.zip"),
    Asset("ANIM", "anim/swap_musha_sickle.zip"),
    Asset("ANIM", "anim/swap_musha_sickle_boost.zip"),
}
local function boostFX(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil and inst.boost then
        local fx = SpawnPrefab("lantern_winter_fx_held2")
        local follower = fx.entity:AddFollower()
        follower:FollowSymbol(owner.GUID, "swap_object", 1, -150, 1)
    end
end
---设置光照
local function setLight(inst)
    if inst.Light == nil then
        return
    end
    if inst.level < 250 then
        inst.Light:SetRadius(.3)
        inst.Light:SetFalloff(.5)
        inst.Light:SetIntensity(.5)
        inst.Light:SetColour(80 / 255, 120 / 255, 250 / 255)
    elseif inst.level >= 250 and inst.level < 1400 then
        inst.Light:SetRadius(.5)
        inst.Light:SetFalloff(.5)
        inst.Light:SetIntensity(.5)
        inst.Light:SetColour(80 / 255, 120 / 255, 250 / 255)
    elseif inst.level >= 1400 then
        inst.Light:SetRadius(.8)
        inst.Light:SetFalloff(.5)
        inst.Light:SetIntensity(.5)
        inst.Light:SetColour(80 / 255, 120 / 255, 250 / 255)
    end
end
local function levelexp(inst)

    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
        fns.Upgradedamage(inst)
        setLight(inst)
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. "] \n[MAX]")
    end
end

local function OnPreLoad(inst, data)
    if data then
        if data.lv and data.lv > 1 then
            inst.lv = data.lv
        end
        if data.level then
            inst.level = data.level
        end
        if data.boost then
            inst.boost = data.boost
        end
        if data.broken then
            inst.broken = data.broken
        end
    end
end

local function OnLoad(inst, data)
    fns.Upgradedamage(inst)
    setLight(inst)
    if inst.boost then
        fns.on_boost(inst)
    end
    --设置位面伤害
    if data and data.basedamage then
        if not inst.components.planardamage then
            inst:AddComponent("planardamage")
        end
        inst.components.planardamage:SetBaseDamage(data.basedamage)
    end
end

local function OnSave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
    data.boost = inst.boost
    data.broken = inst.broken
    --保存位面伤害
    data.basedamage = inst.components.planardamage and inst.components.planardamage:GetBaseDamage()
end

local function onblink(_, _, caster)
    if caster.components.sanity ~= nil then
        caster.components.sanity:DoDelta(-6)
    end
end

function fns.Upgradedamage(inst)
    if inst.broken then
        inst.components.weapon:SetDamage(1)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    elseif not inst.broken then
        local str = inst.lv <= 10 and "(2D/20C)" or (inst.lv > 10 and inst.lv <= 20 and "(4D/30C)") or "(8D/40C)"
        local strLv = inst.lv < 30 and inst.lv or "Max30"
        inst.components.weapon:SetDamage(34 + inst.lv)
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. "] (" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_ITEM_FREEZE .. " " .. str)
    end
end

local function OnDurability(inst)
    inst.broken = true
    fns.Upgradedamage(inst)
    if inst.boost then
        fns.off_boost(inst)
    else
        fns.changeAnim(inst)
    end
end
local function forgelab(inst)
    inst._5 = false
    inst._4 = false
    inst._3 = false
    inst._2 = false
    inst._1 = false
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 5, { "forge_musha" })
        for _, v in pairs(ents) do
            if v ~= nil then
                v.active_forge = true
                if v._5 then
                    inst._5 = true
                elseif v._4 then
                    inst._4 = true
                elseif v._3 then
                    inst._3 = true
                elseif v._2 then
                    inst._2 = true
                elseif v._1 then
                    inst._1 = true
                end
                inst.active_forge = false
            end
        end
    end
end
-------- --------
local function TakeItem_effect(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.2, 0.2, 0.2)
        fx.Transform:SetPosition(owner:GetPosition():Get())
    end
end
local function OnRepaired(inst)
    local expchance0 = 1
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    TakeItem_effect(inst)
    inst.broken = false
    fns.Upgradedamage(inst)
    fns.changeAnim(inst)
    if not inst.forgelab_on then
        if math.random() < expchance1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4500 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif math.random() < expchance0 and inst.level <= 4500 then
            inst.level = inst.level + 1
            levelexp(inst)
        end
    elseif inst.forgelab_on then
        inst.active_forge = true
        forgelab(inst)
        if inst._5 and inst.level <= 4500 then
            inst.level = inst.level + 30
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(30)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif inst._4 and inst.level <= 4500 then
            inst.level = inst.level + 20
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(20)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif inst._3 and inst.level <= 4500 then
            inst.level = inst.level + 10
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(10)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif inst._2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif inst._1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))
        elseif not inst._5 and not inst._4 and not inst._3 and not inst._2 and not inst._1 and inst.level <= 4500 then
            inst.level = inst.level + 1
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(1)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level))

        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
end
-------- --------

local function onattack_Frost(inst, attacker, target)
    local freezechance1 = 0.2
    local freezechance2 = 0.3
    local freezechance3 = 0.4
    local freezechance1b = 0.4
    local freezechance2b = 0.6
    local freezechance3b = 0.8
    local expchance = 0.1

    if math.random() < expchance and not inst.broken and inst.level <= 4500 then
        inst.level = inst.level + 1
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON .. ":GP+1")
    end
    if target and inst.broken then
        TakeItem_effect(inst)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    end

    if math.random() < freezechance1 and target.components.freezable and not inst.boost and inst.level < 250 then
        target.components.freezable:AddColdness(0.12)
        target.components.freezable:SpawnShatterFX()
        target.components.health:DoDelta(-2)
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        fx.Transform:SetScale(1, 0.6, 1)
        fx.Transform:SetPosition(target:GetPosition():Get())
    elseif math.random() < freezechance2 and target.components.freezable and not inst.boost and inst.level >= 250 and inst.level < 1400 then
        target.components.freezable:AddColdness(0.24)
        target.components.freezable:SpawnShatterFX()
        target.components.health:DoDelta(-4)
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        fx.Transform:SetScale(1, 0.8, 1)
        fx.Transform:SetPosition(target:GetPosition():Get())
    elseif math.random() < freezechance3 and target.components.freezable and not inst.boost and inst.level >= 1400 then
        target.components.freezable:AddColdness(0.36)
        target.components.freezable:SpawnShatterFX()
        target.components.health:DoDelta(-8)
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        fx.Transform:SetScale(1, 0.9, 1)
        fx.Transform:SetPosition(target:GetPosition():Get())
    elseif math.random() < freezechance1b and target.components.freezable and inst.boost and inst.level < 250 then
        target.components.freezable:AddColdness(0.24)
        target.components.freezable:SpawnShatterFX()
        target.components.health:DoDelta(-4)
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        fx.Transform:SetScale(1, 0.8, 1)
        fx.Transform:SetPosition(target:GetPosition():Get())
    elseif math.random() < freezechance2b and target.components.freezable and inst.boost and inst.level >= 250 and inst.level < 1400 then
        target.components.freezable:AddColdness(0.48)
        target.components.freezable:SpawnShatterFX()
        target.components.health:DoDelta(-8)
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        fx.Transform:SetScale(1, 1, 1)
        fx.Transform:SetPosition(target:GetPosition():Get())
    elseif math.random() < freezechance3b and target.components.freezable and inst.boost and inst.level >= 1400 then
        target.components.freezable:AddColdness(0.72)
        target.components.freezable:SpawnShatterFX()
        target.components.health:DoDelta(-16)
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        fx.Transform:SetScale(1, 1.2, 1)
        fx.Transform:SetPosition(target:GetPosition():Get())
    end
    if target.components.sleeper and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end
    if target.components.burnable and target.components.burnable:IsBurning() then
        target.components.burnable:Extinguish()
    end
end

local function SkinInitFn(inst, skin_name)
    if inst.boost then
        local build = skin_name .. "_boost"
        inst.AnimState:SetBuild(build)
        inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. build .. ".xml"
        inst.components.inventoryitem:ChangeImageName(build)
    end
end

function fns.changeAnim(inst, owner)
    owner = owner or inst.components.inventoryitem and inst.components.inventoryitem.owner

    local skin_build = inst:GetSkinBuild()
    if skin_build then
        local build = inst.boost and skin_build .. "_boost" or skin_build
        inst.AnimState:SetBuild(build)
        inst.components.inventoryitem.atlasname = "images/inventoryimages/" .. build .. ".xml"
        inst.components.inventoryitem:ChangeImageName(build)
    end

    if inst.components.equippable and inst.components.equippable:IsEquipped() and owner then
        if skin_build then
            local swap_build = "swap_" .. skin_build
            swap_build = inst.boost and swap_build .. "_boost" or swap_build
            owner.AnimState:OverrideSymbol("swap_object", swap_build, "swap_" .. skin_build)
        else
            local swap_build = inst.boost and (inst.level < 250 and "swap_mushasword_frost1_boost" or inst.level < 1400 and "swap_mushasword_frost2_boost" or
                    (inst.frostblade3rd_spear and "swap_phoenixspear3rd" or "swap_mushasword_frost3_boost"))
            swap_build = not inst.boost and (inst.level < 250 and "swap_mushasword_base" or inst.level < 1400 and "swap_mushasword_frost1" or "swap_mushasword_frost2") or swap_build
            swap_build = inst.broken and "swap_mushasword_base" or swap_build
            if swap_build then
                local swap_bank = swap_build == "swap_phoenixspear3rd" and "phoenixspear" or "swap_nightmaresword"
                owner.AnimState:OverrideSymbol("swap_object", swap_build, swap_bank)
            end
        end
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    end
end

function fns.blinkstaff(inst, owner)
    if owner == nil or inst == nil then
        return
    end
    if inst.level >= 250 then
        if inst.boost and not inst.components.blinkstaff and owner.components.sanity.current >= 10 then
            inst:AddComponent("blinkstaff")
            inst.components.blinkstaff:SetFX("sand_puff_large_front", "sand_puff_large_back")
            inst.components.blinkstaff.onblinkfn = onblink
        elseif inst.components.blinkstaff and (not inst.boost or owner.components.sanity.current < 10) then
            inst:RemoveComponent("blinkstaff")
        end
    end
end

local function onequip(inst, owner)
    owner.frost = true
    fns.changeAnim(inst, owner)

    if not inst.broken and inst.boost then
        inst.Light:Enable(true)
    end

    inst._onsanitydelta = function()
        fns.blinkstaff(inst, owner)
    end

    inst:ListenForEvent("sanitydelta", inst._onsanitydelta, owner)
end

local function onunequip(inst, owner)
    inst.Light:Enable(false)

    owner.frost = false

    owner:RemoveEventCallback("sanitydelta", inst._onsanitydelta, owner)

    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
end

-- compatible with SW mods
local function OnDropped(inst)
    if inst.DLC2 then
        local map = TheWorld.Map
        local x, y, z = inst.Transform:GetWorldPosition()
        local ground = map:GetTile(map:GetTileCoordsAtPoint(x, y, z))

        if ground == GROUND.WATER_MANGROVE or ground == GROUND.WATER_CORAL or ground == GROUND.WATER_DEEP or ground == GROUND.WATER_MEDIUM or ground == GROUND.IMPASSABLE or ground == GROUND.WATER_SHALLOW or ground == GROUND.MANGROVE or
                ground == GROUND.RIVER or ground == GROUND.OCEAN_CORAL or ground == GROUND.OCEAN_DEEP or ground == GROUND.OCEAN_MEDIUM or
                ground == GROUND.OCEAN_SHIPGRAVEYARD or ground == GROUND.OCEAN_SHALLOW or ground == GROUND.IMPASSABLE
        then
            if inst.DLC2_fly and not inst.floating then
                inst.floating = true
                MakeInventoryFloatable(inst, "idle_water", "idle")
            end
            inst.AnimState:PlayAnimation("idle_water", true)
            inst.AnimState:OverrideSymbol("water_ripple", "ripple_build", "water_ripple")
            inst.AnimState:OverrideSymbol("water_shadow", "ripple_build", "water_shadow")
        else
            inst.AnimState:PlayAnimation("idle", true)
            inst.AnimState:ClearOverrideSymbol("water_ripple", "ripple_build", "water_ripple")
            inst.AnimState:ClearOverrideSymbol("water_shadow", "ripple_build", "water_shadow")
        end
    end
end

function fns.off_boost(inst)
    inst.boost = false
    local owner = inst.components.inventoryitem.owner
    inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FROST .. "\n" .. STRINGS.MUSHA_WEAPON_SWORD_POWER_OFF)

    if inst.components.machine then
        inst.components.machine.ison = false
    end

    fns.blinkstaff(inst, owner)

    if inst:HasTag("musha_portal") then
        inst:RemoveTag("musha_portal")
    end
    inst.components.equippable.walkspeedmult = 1
    inst.components.equippable.runspeedmult = 1
    inst.Light:Enable(false)
    inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")

    if owner then
        fns.changeAnim(inst, owner)
    end
    inst.components.weapon:SetRange(0)
end

function fns.on_boost(inst)
    local owner = inst.components.inventoryitem.owner

    if inst.broken then
        if owner then
            owner.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
        end
        inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
        return false
    end
    if not inst.broken then
        inst.boost = true

        if inst.components.machine then
            inst.components.machine.ison = true
        end

        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        if inst.level < 250 then
            inst.components.talker:Say(STRINGS.MUSHA_WEAPON_SWORD_POWER_1 .. "\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "(1-)\n" .. STRINGS.MUSHA_ITEM_FREEZE .. "(4D/40C)")
            inst.components.equippable.walkspeedmult = 1.05
            inst.Light:Enable(true)
        elseif inst.level >= 250 and inst.level < 1400 then
            inst.components.talker:Say(STRINGS.MUSHA_WEAPON_SWORD_POWER_2 .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(10)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "(2-)\n" .. STRINGS.MUSHA_ITEM_FREEZE .. "(8D/60C) \n" .. STRINGS.MUSHA_WEAPON_BLINK)
            if not inst:HasTag("musha_portal") then
                inst:AddTag("musha_portal")
            end
            inst.components.equippable.walkspeedmult = 1.1
            inst.Light:Enable(true)
        elseif inst.level >= 1400 then
            inst.components.talker:Say(STRINGS.MUSHA_WEAPON_SWORD_POWER_3 .. "\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(15)\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "(3-)\n" .. STRINGS.MUSHA_ITEM_FREEZE .. "(12D/80C) \n" .. STRINGS.MUSHA_WEAPON_BLINK)

            if not inst:HasTag("musha_portal") then
                inst:AddTag("musha_portal")
            end

            inst.components.equippable.walkspeedmult = 1.15
            inst.Light:Enable(true)
            if inst.frostblade3rd_spear_range then
                inst.components.weapon:SetRange(1.1)
            end
        end
        -----------
        fns.blinkstaff(inst, owner)

        fns.changeAnim(inst, owner)
        boostFX(inst)
    end
end

local function AcceptTest(inst, item)
    --判断给与的物品是否带有位面伤害
    if item and item.components.planardamage then
        local basedamage = inst.components.planardamage and inst.components.planardamage:GetBaseDamage() or 0
        return item.components.planardamage:GetBaseDamage() > basedamage
    end
end

local function OnAccept(inst, giver, item, count)
    if not inst.components.planardamage then
        inst:AddComponent("planardamage")
    end
    inst.components.planardamage:SetBaseDamage(item.components.planardamage:GetBaseDamage())
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.entity:AddLight()
    inst.Light:SetRadius(.4)
    inst.Light:SetFalloff(.5)
    inst.Light:SetIntensity(.5)
    inst.Light:SetColour(80 / 255, 120 / 255, 250 / 255)
    inst.Light:Enable(true)

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("nightmaresword")
    inst.AnimState:SetBuild("mushasword_frost")
    inst.AnimState:PlayAnimation("idle")
    --inst.AnimState:SetMultColour(1, 1, 1, 0.7)

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("blade_f.tex")
    inst:AddTag("sharp")
    inst:AddTag("musha_items")
    inst:AddTag("musha_planardamage")
    inst:AddTag("musha_useitem")
    inst:AddTag("waterproofer")
    --inst:AddTag("aquatic")
    inst:AddComponent("talker")

    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.7, 0.85, 1, 1)
    inst.components.talker.offset = Vector3(200, -250, 0)
    inst.components.talker.symbol = "swap_object"

    inst.entity:SetPristine()

    inst:AddTag("weapon")

    local swap_data = { bank = "nightmaresword", anim = "anim" }
    MakeInventoryFloatable(inst, "small", 0.2, 0.80, nil, nil, swap_data)

    if not TheWorld.ismastersim then
        return inst
    end

    inst.boost = false
    inst.SkinInitFn = SkinInitFn

    inst:AddComponent("weapon")
    inst.components.weapon:SetOnAttack(onattack_Frost)

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst:DoTaskInTime(0, OnDropped)
    inst.components.inventoryitem.atlasname = "images/inventoryimages/mushasword_frost.xml"

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(fns.on_boost)
    inst.components.useableitem.mushaOnStopUseFn = fns.off_boost
    inst.components.useableitem.inuse = true

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = not getmushashare() and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("finiteuses")
    inst.components.finiteuses:SetMaxUses(500)
    inst.components.finiteuses:SetUses(500)
    inst.components.finiteuses:SetOnFinished(OnDurability)

    inst:AddComponent("musha_repairable")
    inst.components.musha_repairable:SetOnRepairedFn(OnRepaired)
    inst.components.musha_repairable.repairmaterial = "musha_item"
    inst.components.musha_repairable.justrunonrepaired = true

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader:SetOnAccept(OnAccept)

    inst.lv = 1
    inst.level = 0
    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = OnSave
    inst.OnPreLoad = OnPreLoad
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)
    return inst
end

return Prefab("common/inventory/mushasword_frost", fn, assets)
