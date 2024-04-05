local assets = {
    Asset("ANIM", "anim/hat_mbunnya.zip"),
    Asset("ANIM", "anim/hat_mbunnya2.zip"),
    Asset("ATLAS", "images/inventoryimages/hat_mbunnya.xml"),
    Asset("IMAGE", "images/inventoryimages/hat_mbunnya.tex"),
}
---------------------------
--------------growable

local CUSTOM_COLOURCUBES = {
    day = "images/colour_cubes/spring_day_cc.tex",
    dusk = "images/colour_cubes/spring_day_cc.tex",
    night = "images/colour_cubes/spring_day_cc.tex",
    full_moon = "images/colour_cubes/purple_moon_cc.tex",
}

local function animChange(inst, owner)
    if not (inst and owner) then
        return
    end
    if inst.boost then
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya2", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        if owner.prefab ~= "sora" then
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Hide("HAIR")
        end
        if owner:HasTag("player") then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
        end
    else
        owner.AnimState:OverrideSymbol("swap_hat", "hat_mbunnya", "swap_hat")
        owner.AnimState:Show("HAT")
        owner.AnimState:Show("HAT_HAIR")
        if owner.prefab ~= "sora" then
            owner.AnimState:Hide("HAIR_NOHAT")
            owner.AnimState:Hide("HAIR")
        end
        if owner:HasTag("player") then
            owner.AnimState:Hide("HEAD")
            owner.AnimState:Show("HEAD_HAT")
        end

    end

end

local function goggles(inst, isOpen)
    local owner = inst.components.inventoryitem.owner
    local playervision = owner and owner.components.playervision

    if playervision then

        if playervision.nightvision == not owner.replica.inventory:EquipHasTag("nightvision") then
            playervision.nightvision = not playervision.nightvision
            if not playervision.forcenightvision then
                playervision:UpdateCCTable()
                owner:PushEvent("nightvision", playervision.nightvision)
            end
        end

        if playervision.gogglevision == not owner.replica.inventory:EquipHasTag("goggles") then
            playervision.gogglevision = not playervision.gogglevision
            if not playervision.forcegogglevision then
                owner:PushEvent("gogglevision", { enabled = playervision.gogglevision })
            end
        end
        playervision:ForceNightVision(isOpen)
        playervision:SetCustomCCTable(isOpen and CUSTOM_COLOURCUBES or nil)
        inst.musha_vision:set(isOpen)
    end
end

local function levelexp(inst)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
        inst.components.fueled.rate = -inst.lv * .1
    end
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n[MAX]")
    end
end

local function onpreload(inst, data)
    if data then
        if data.lv and data.lv > 1 then
            inst.lv = data.lv
        end
        if data.level then
            inst.level = data.level
            levelexp(inst)
        end

    end
end

local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
end

local function OnTakeDamage(inst)
    if inst.components.fueled then
        inst.components.fueled:SetPercent(inst.components.armor:GetPercent())
    end
end

---------------------------------------
local function UpgradeArmor(inst)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
        inst.boost = false
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end
    if inst.broken then
        inst.components.armor:SetAbsorption(0)
        --设置位面防御
        inst.components.planardefense:SetBaseDefense(0)
        inst.components.talker:Say(STRINGS.MUSHA_HAT_BROKEN .. "\n" .. STRINGS.MUSHA_ARMOR .. " (0)\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
        inst.components.equippable.walkspeedmult = 1
    elseif not inst.broken then
        --设置位面防御
        inst.components.planardefense:SetBaseDefense(1 + 0.3 * inst.lv)
        inst.components.armor:SetAbsorption(0.4 + getPreciseDecimal(0.4 * (inst.lv - 1) / 29, 2))
        inst.components.equippable.walkspeedmult = 1.2 + inst.lv * .01
        local insulation = inst.lv < 10 and TUNING.INSULATION_SMALL or inst.lv < 20 and TUNING.INSULATION_MED or inst.lv < 30 and TUNING.INSULATION_MED_LARGE or TUNING.INSULATION_LARGE
        inst.components.insulator.insulation = insulation
        inst.components.talker:Say("【" .. STRINGS.MUSHA_HAT_BUNNY .. " (" .. inst.lv .. ")】" .. "\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(" .. inst.components.insulator.insulation .. ")\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(" .. inst.components.equippable:GetWalkSpeedMult() .. ")")
    end
end

local function ChangeInsulation(inst, season)
    if season == SEASONS.SUMMER or season == SEASONS.AUTUMN then
        inst.components.insulator:SetSummer()
    else
        inst.components.insulator:SetWinter()
    end
end

-------- --------
-------- --------
local function forgelab(inst)
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 5, { "forge_musha" })
        for _, v in pairs(ents) do
            if v ~= nil then
                v.active_forge = true
                if v._5 then
                    inst.forge_lv = 5
                elseif v._4 then
                    inst.forge_lv = 4
                elseif v._3 then
                    inst.forge_lv = 3
                elseif v._2 then
                    inst.forge_lv = 2
                elseif v._1 then
                    inst.forge_lv = 1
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
local function TakeItem(inst, fuelvalue)
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    inst.components.fueled:DoDelta(500)
    inst.components.armor:Repair(500 + fuelvalue)
    inst.components.fueled:StartConsuming()
    TakeItem_effect(inst)
    UpgradeArmor(inst)
    if not inst.forgelab_on then
        if inst.level <= 4600 then
            local random = math.random()
            local exp = random < expchance3 and 8 or random < expchance2 and 5 or random < expchance1 and 2 or 1
            inst.level = inst.level + exp
            levelexp(inst)
            if exp > 1 then
                inst.components.talker:Say(STRINGS.MUSHA_HAT_BUNNYA .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(" .. exp .. ")\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
            end
        end
    elseif inst.forgelab_on then
        inst.active_forge = true
        forgelab(inst)
        if inst.forge_lv and inst.level <= 4600 then
            local exp = inst.forge_lv and inst.forge_lv * inst.forge_lv + inst.forge_lv or 1
            inst.level = inst.level + exp
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(" .. exp .. ")\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
end
-------- --------
-------- --------

-------- --------

local function drop_Cat(inst)
    inst.SoundEmitter:PlaySound("dontstarve/common/minerhatOut")
end

local function Gogglesoff(inst)
    if inst.boost then
        inst.boost = false
        inst:RemoveTag("goggles")
        inst:RemoveTag("musha_goggles")
        inst:RemoveTag("nightvision")
        local owner = inst.components.inventoryitem.owner
        if owner and inst.components.equippable:IsEquipped() and owner.components.talker and owner.SoundEmitter then
            goggles(inst, false)
            if inst.broken then
                owner.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
                inst.components.talker:Say(STRINGS.MUSHA_HAT_BROKEN .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(0)")
            else

            end
            owner.SoundEmitter:PlaySound("dontstarve_DLC001/common/moggles_off")
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            animChange(inst, owner)
        end
    end
end

local function Goggleson(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        UpgradeArmor(inst)

        if inst.broken then
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            owner.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
            inst.components.talker:Say(STRINGS.MUSHA_HAT_BROKEN .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(0)")
        elseif not inst.broken then
            inst.boost = true
            inst:AddTag("goggles")
            inst:AddTag("nightvision")
            inst:AddTag("musha_goggles")

            goggles(inst, true)
            owner.SoundEmitter:PlaySound("dontstarve_DLC001/common/moggles_on")
            inst.components.talker:Say("【" .. STRINGS.MUSHA_HAT_BUNNYA .. "(" .. inst.lv .. ")】\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "\n" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "(" .. inst.components.insulator.insulation .. ")\n" .. STRINGS.MUSHA_ITEM_SPEED .. "(" .. inst.components.equippable:GetWalkSpeedMult() .. ")")
            animChange(inst, owner)
        end
    end
end

local function OnDurability(inst)
    inst.broken = true
    Gogglesoff(inst)
    UpgradeArmor(inst)
end

---燃料持续消耗更新函数
local function UpDateFn(inst)
    local armor = inst.components.armor
    armor:SetCondition(inst.components.fueled.currentfuel)
end

local function onunequip(inst, owner)
    --mushaprint("----卸下装备 owner" .. tostring(owner))
    inst:RemoveEventCallback("attacked", inst.expfn, owner)
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAT_HAIR")
    owner.AnimState:Show("HAIR_NOHAT")
    owner.AnimState:Show("HAIR")
    if owner:HasTag("player") then
        owner.AnimState:Show("HEAD")
        owner.AnimState:Hide("HEAD_HAT")
    end
end

local function onequip(inst, owner)
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(EQUIPSLOTS.HEAD, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end
    inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    inst.expfn = function(_, data)
        local expchance = 0.5
        if data and data.attacker and math.random() < expchance and inst.level < 4010 then
            inst.level = inst.level + 1
            levelexp(inst)
        end
    end
    inst:ListenForEvent("attacked", inst.expfn, owner)
    animChange(inst, owner)
end

local function mushaVisionChange(inst)
    local isOpen = inst.musha_vision:value()
    if ThePlayer and inst.replica.inventoryitem:IsGrandOwner(ThePlayer) then
        local playervision = ThePlayer.components.playervision
        if playervision then
            playervision:ForceNightVision(isOpen)
            playervision:SetCustomCCTable(isOpen and CUSTOM_COLOURCUBES or nil)
        end
        local eslot = inst.replica.equippable and inst.replica.equippable:EquipSlot()
        ThePlayer:PushEvent("equip", { item = inst, eslot = eslot })
    end
end

local function onLoad(inst)
    UpgradeArmor(inst)
end

---------------hat fn sim

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:AddLight()
    inst.Light:SetFalloff(0.4)
    inst.Light:SetIntensity(.7)
    inst.Light:SetRadius(1.8)
    inst.Light:SetColour(155 / 255, 175 / 255, 195 / 255)
    --inst.Light:Enable(false)

    inst.AnimState:SetBank("hat_mbunnya")
    inst.AnimState:SetBuild("hat_mbunnya")

    inst.AnimState:PlayAnimation("idle")

    MakeInventoryPhysics(inst)

    inst:AddTag("waterproofer")
    inst:AddTag("hat")
    inst:AddTag("musha_items")
    inst:AddTag("musha_useitem")
    --inst:AddTag("goggles")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(0.6, 0.8, 1, 1)
    inst.components.talker.offset = Vector3(0, -500, 0)
    inst.components.talker.symbol = "swap_object"

    inst:AddComponent("floater")
    inst.components.floater:SetSize("med")
    inst.components.floater:SetScale(0.68)
    inst.entity:SetPristine()
    inst.musha_vision = net_bool(inst.GUID, "musha_vision", "musha_vision_change")
    if not TheWorld.ismastersim then
        inst:ListenForEvent("musha_vision_change", mushaVisionChange)
        return inst
    end

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/hat_mbunnya.xml"

    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.15)
    inst.components.armor.ontakedamage = OnTakeDamage
    --inst.components.armor.onrepair = OnTakeDamage
    inst.components.armor:SetKeepOnFinished()

    --增加位面防御
    inst:AddComponent("planardefense")
    inst.components.planardefense:SetBaseDefense(1)

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(Goggleson)
    inst.components.useableitem.mushaOnStopUseFn = Gogglesoff
    inst.components.useableitem.inuse = true

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.inventoryitem:SetOnDroppedFn(drop_Cat)

    inst:AddComponent("insulator")
    ChangeInsulation(inst, TheWorld.state.season)

    inst.lv = 1
    inst.level = 0
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = onLoad

    inst:AddComponent("fueled")
    inst.components.fueled.rate = -.1
    inst.components.fueled.fueltype = "CHEMICAL"
    inst.components.fueled:InitializeFuelLevel(2000)
    inst.components.fueled:SetUpdateFn(UpDateFn)
    inst.components.fueled:SetDepletedFn(OnDurability)
    inst.components.fueled:SetTakeFuelFn(TakeItem)
    inst.components.fueled.accepting = true
    inst.components.fueled:StartConsuming()

    inst:WatchWorldState("season", ChangeInsulation)

    return inst
end
---------------------------------
return Prefab("common/inventory/hat_mbunnya", fn, assets)
