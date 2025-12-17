local assets = {
    Asset("ANIM", "anim/armor_mushab.zip"),
    Asset("ATLAS", "images/inventoryimages/armor_mushab.xml"),
    Asset("IMAGE", "images/inventoryimages/armor_mushab.tex"),
    Asset("ANIM", "anim/musha_backpack.zip"),
}

local function healowner(inst, owner)
    if (owner.components.health and owner.components.health:IsHurt())
            and (owner.components.hunger and owner.components.hunger.current > 160) then
        owner.components.health:DoDelta(2, false)
    elseif (owner.components.health and owner.components.health:IsHurt())
            and (owner.components.hunger and owner.components.hunger.current < 160 and owner.components.hunger and owner.components.hunger.current > 30) then
        owner.components.health:DoDelta(1, false)
        owner.components.sanity:DoDelta(1, false)
    elseif (owner.components.health and owner.components.health:IsHurt())
            and (owner.components.hunger and owner.components.hunger.current < 30) then
        owner.components.sanity:DoDelta(2, false)
    end
    if owner and owner.components.spellpower then
        owner.components.spellpower:DoDelta(inst.lv * .1)
    end
end
--------------growable

local function levelexp(inst)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
    end
    if inst.lv < 30 then
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAA .. " \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. cur)
    else
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " \n[MAX]")
    end
end

local function OnPreLoad(inst, data)
    if data then
        inst.lv = data.lv or 1
        inst.level = data.level or 0
        levelexp(inst)
    end
end
local function OnSave(inst, data)
    data.lv = inst.lv
    data.level = inst.level <= 4600 and inst.level or 4600
end
---------------------------------------

local function UpgradeArmor(inst)
    if inst.broken then
        inst.components.armor:SetAbsorption(0)
        --设置位面防御
        inst.components.planardefense:SetBaseDefense(0)
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_BROKEN .. "\n" .. STRINGS.MUSHA_ARMOR .. " (0)\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
    else
        inst.components.armor:SetAbsorption(0.32 + 0.02 * inst.lv)
        inst.components.planardefense:SetBaseDefense(1 + 0.3 * inst.lv)
        inst.components.talker:Say(STRINGS.MUSHA_ARMOR_MUSHAB .. " (" .. inst.lv .. ")]" .. "\n" .. STRINGS.MUSHA_ARMOR .. " (" .. inst.components.armor.absorb_percent * 100 .. ")\n" .. STRINGS.MUSHA_ITEM_FREEZE .. "(" .. math.ceil(inst.lv * 0.7) + 19. .. ")\n" .. STRINGS.MUSHA_ITEM_REGEN .. "\n[" .. STRINGS.MUSHA_ITEM_WARMNCOOL .. "]")
    end
end

local function ChangeInsulation(inst)
    if TheWorld.state.issummer then
        inst.components.insulator:SetSummer()
    elseif not TheWorld.state.issummer then
        inst.components.insulator:SetWinter()
    end
end

local function PercentChanged(inst, data)
    if data.percent > 0 and inst.broken then
        inst.broken = false
        UpgradeArmor(inst)
    end
end

local function OnFinished(inst)
    inst.broken = true
    UpgradeArmor(inst)
end
local function forgelab(inst, data)
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 6, { "forge_musha" })
        for k, v in pairs(ents) do
            if inst.active_forge then
                v.active_forge = true
                inst.active_forge = false
            end
        end
    end
end
-------- --------
local function OnRepaired(inst)
    ---0.3
    local expchance1 = 0.3
    ---0.2
    local expchance2 = 0.2
    ---0.12
    local expchance3 = 0.12
    SpawnPrefab("splash").Transform:SetPosition(inst:GetPosition():Get())
    --更新一下护甲
    UpgradeArmor(inst)
    if not inst.forgelab_on then
        if inst.level <= 4600 then
            local exp = math.random() < expchance1 and 2 or math.random() < expchance2 and 5 or math.random() < expchance3 and 8 or 1
            inst.level = inst.level + exp
            if exp > 1 then
                inst.components.talker:Say(string.format("[%s]\n%s +(%d)\n[%s]%d", STRINGS.MUSHA_ARMOR_MUSHAB, STRINGS.MUSHA_ITEM_LUCKY, exp, STRINGS.MUSHA_ITEM_GROWPOINTS, inst.level), 0)
            end
        end
    elseif inst.forgelab_on then
        inst.active_forge = true
        forgelab(inst)
        local exp = math.random() < expchance3 and 40 or math.random() < expchance2 and 25 or math.random() < expchance1 and 10 or 5
        if inst.level <= 4600 then
            inst.level = inst.level + exp
            inst.components.talker:Say(string.format("[%s x5]\n+(%d)\n[%s]%d", STRINGS.MUSHA_TALK_FORGE_LUCKY, exp, STRINGS.MUSHA_ITEM_GROWPOINTS, inst.level))
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
    levelexp(inst)
end
-------- --------

local function OnLoad(inst, data)
    UpgradeArmor(inst)
end

------
local function OnBlocked(owner)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_scalemail")
end

local function onopen(inst)
    inst.SoundEmitter:PlaySound("dontstarve/wilson/lighter_on")
end

local function onclose(inst)
    inst.SoundEmitter:PlaySound("dontstarve/wilson/lighter_on")
end

local function onequip(inst, owner)
    if not inst.share_item and owner and not owner:HasTag("musha") and owner.components.inventory then
        owner.components.inventory:Unequip(inst.components.equippable.equipslot, true)
        owner:DoTaskInTime(0.5, function()
            owner.components.inventory:DropItem(inst)
        end)
    end

    inst:ListenForEvent("blocked", OnBlocked, owner)

    if TheWorld.state.issummer then
        inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
    elseif not TheWorld.state.issummer then
        inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
    end
    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
    ChangeInsulation(inst)
    owner.AnimState:OverrideSymbol("swap_body", "armor_mushab", "swap_body")
    if MUSHA_AVISUAL[inst.musha_avisual] then
        owner.AnimState:OverrideSymbol("swap_body_tall", MUSHA_AVISUAL[inst.musha_avisual], "swap_body_tall")
    end

    inst.task = inst:DoPeriodicTask(10, function()
        healowner(inst, owner)
    end)

    inst.expfn = function(attacked, data)
        local expchance = 0.5

        if data and data.attacker and math.random() < expchance and inst.level < 4010 then
            inst.level = inst.level + 1
            levelexp(inst)

        end
    end

    inst.freezefn = function(attacked, data)
        local attacker = data.attacker
        local freezechance1 = 0.2
        local freezechance2 = 0.3
        local freezechance3 = 0.4
        local prefab = "icespike_fx_" .. math.random(1, 4)
        local fx = SpawnPrefab(prefab)
        if data and math.random() < freezechance1 and attacker and attacker.components.freezable and inst.level < 250 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.2)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 0.5, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        elseif data and math.random() < freezechance2 and attacker and attacker.components.freezable and inst.level >= 250 and inst.level < 1400 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.3)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 0.7, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        elseif data and math.random() < freezechance3 and attacker and attacker.components.freezable and inst.level >= 1400 and attacker.components.combat then
            attacker.components.freezable:AddColdness(0.4)
            attacker.components.freezable:SpawnShatterFX()
            fx.Transform:SetScale(1, 1, 1)
            fx.Transform:SetPosition(attacker:GetPosition():Get())
        end
    end
    inst:ListenForEvent("attacked", inst.freezefn, owner)

    inst:ListenForEvent("attacked", inst.expfn, owner)


end

local function onunequip(inst, owner)
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("backpack")
    owner.AnimState:ClearOverrideSymbol("swap_body_tall")
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end

    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
    inst:RemoveEventCallback("attacked", inst.freezefn, owner)
    inst:RemoveEventCallback("attacked", inst.expfn, owner)
end

local function AcceptTest(inst, item)

end

local function OnAccept(inst, giver, item, count)

end

---公主甲
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, nil, nil)

    inst.AnimState:SetBank("armor_wood")
    inst.AnimState:SetBuild("armor_mushab")
    inst.AnimState:PlayAnimation("anim")

    inst:AddTag("musha_items")
    inst:AddTag("backpack")
    inst:AddTag("waterproofer")
    inst:AddTag("aquatic")
    inst:AddTag("musha_backpack")
    inst:AddTag("armor")
    inst:AddTag("show_broken_ui")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("armor_mushab.tex")

    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.95, 1)
    inst.components.talker.offset = Vector3(0, 100, 0)
    inst.components.talker.symbol = "swap_object"

    inst:AddTag("ruins")
    inst:AddTag("metal")

    inst.foleysound = "dontstarve/movement/foley/metalarmour"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/armor_mushab.xml"

    inst:AddComponent("waterproofer")
    inst.components.waterproofer:SetEffectiveness(0)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("armor_mushab")  --主机设置容日
    inst.components.container.onopenfn = onopen
    inst.components.container.onclosefn = onclose

    inst:AddComponent("insulator")
    inst.components.insulator:SetInsulation(TUNING.INSULATION_LARGE)
    ChangeInsulation(inst)
    -------------------------
    inst:AddComponent("armor")
    inst.components.armor:InitCondition(2000, 0.34)
    inst.components.armor:SetOnFinished(OnFinished)
    inst.components.armor:SetKeepOnFinished()
    inst:ListenForEvent("percentusedchange", PercentChanged)

    --增加位面防御
    inst:AddComponent("planardefense")
    inst.components.planardefense:SetBaseDefense(1)

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("musha_repairable")
    inst.components.musha_repairable:SetOnRepairedFn(OnRepaired)
    inst.components.musha_repairable.repairmaterial = "musha_item"
    inst.components.musha_repairable.justrunonrepaired = true

    --inst:AddComponent("trader")
    --inst.components.trader:SetAcceptTest(AcceptTest)
    --inst.components.trader:SetOnAccept(OnAccept)

    inst.lv = 1
    inst.level = 0
    inst.check_level = levelexp
    inst.OnSave = OnSave
    inst.OnPreLoad = OnPreLoad
    inst.OnLoad = OnLoad

    return inst
end

return Prefab("common/inventory/armor_mushab", fn, assets)
