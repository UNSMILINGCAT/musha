local fns = {}
local assets = {
    Asset("ANIM", "anim/mushasword4.zip"),
    Asset("ANIM", "anim/swap_phoenixaxe.zip"),
    Asset("ANIM", "anim/swap_phoenixaxe2.zip"),
    Asset("ANIM", "anim/swap_phoenixaxe_broken.zip"),
    Asset("ATLAS", "images/inventoryimages/mushasword4.xml"),
    Asset("IMAGE", "images/inventoryimages/mushasword4.tex"),

}
---------------------------
local function boostFX(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        local change_fx = SpawnPrefab("firesplash_fx")
        change_fx.Transform:SetScale(0.2, 0.2, 0.2)
        local follower = change_fx.entity:AddFollower()
        follower:FollowSymbol(owner.GUID, "swap_object", 1, -100, 1)
    end
end

---工作效率
local function work(inst)
    if inst.boost then
        inst.components.tool:OnRemoveFromEntity()
        inst.components.tool:SetAction(ACTIONS.MINE, 1 + inst.lv * .3)
    else
        inst.components.tool:OnRemoveFromEntity()
        inst.components.tool:SetAction(ACTIONS.CHOP, 1 + inst.lv * .3)
    end

end

local function levelexp(inst)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
        inst.components.fueled.rate = -inst.lv * .1
        work(inst)
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_AXE .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_AXE .. "] \n[MAX]")
    end
end

local function onpreload(inst, data)
    if data then
        inst.lv = data.lv or 1
        inst.level = data.level or 0
        inst.broken = data.broken
    end
end

local function OnLoad(inst, data)
    if data and data.boost then
        inst.components.useableitem:StartUsingItem()
    end
    work(inst)
    inst.components.fueled.rate = -inst.lv * .1
    --设置位面伤害
    if data and data.basedamage then
        if not inst.components.planardamage then
            inst:AddComponent("planardamage")
        end
        inst.components.planardamage:SetBaseDamage(data.basedamage)
    end
end

local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
    data.boost = inst.boost
    data.broken = inst.broken
    data.charge_time = inst.charge_time
    --保存位面伤害
    data.basedamage = inst.components.planardamage and inst.components.planardamage:GetBaseDamage()
end

local function OnDurability(inst)
    inst.broken = true
    inst.components.weapon:SetDamage(1)
    inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    if inst.boost then
        fns.off_boost(inst)
    else
        fns.changeAnim(inst)
    end
end

local function onblink(_, _, caster)

    if caster.components.sanity ~= nil then
        caster.components.sanity:DoDelta(-6)
    end
end

function fns.Upgradedamage(inst, data)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end

    if inst.broken then
        inst.components.weapon:SetDamage(1)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")

    elseif not inst.broken then
        if inst.boost then
            local musha_weapon_blood = inst.lv <= 10 and "(4D/50C)" or (inst.lv > 10 and inst.lv <= 20 and "(7D/55C)") or "(9D/60C)"
            local musha_weapon_dark = inst.lv <= 10 and "(10D/12C)" or (inst.lv > 10 and inst.lv <= 20 and "(15D/20C)") or "(25D/36C)"
            local strLv = inst.lv < 30 and inst.lv or "Max30"
            inst.components.weapon:SetDamage(50 + 5 * inst.lv)
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_PAXE .. "]\n (" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_BLOOD .. musha_weapon_blood .. "\n" .. STRINGS.MUSHA_WEAPON_DARK .. musha_weapon_dark)
        elseif not inst.boost then
            local musha_weapon_dark = inst.lv <= 10 and "(10D/12C)" or (inst.lv > 10 and inst.lv <= 20 and "(15D/20C)") or "(25D/36C)"
            local strLv = inst.lv < 30 and inst.lv or "Max30"
            inst.components.weapon:SetDamage(34 + inst.lv)
            inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_AXE .. "]\n (" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_DARK .. musha_weapon_dark)
        end
    end
end

-------- --------
-------- --------
local function forgelab(inst, data)
    inst._5 = false
    inst._4 = false
    inst._3 = false
    inst._2 = false
    inst._1 = false
    if inst.active_forge then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 5, { "forge_musha" })
        for k, v in pairs(ents) do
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
local function TakeItem(inst)
    local expchance0 = 1
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    inst.components.fueled:DoDelta(500)
    TakeItem_effect(inst)
    if inst.broken then
        inst.broken = false
        fns.changeAnim(inst)
    end
    fns.Upgradedamage(inst)
    if not inst.forgelab_on then
        if math.random() < expchance1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_AXE .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_AXE .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4500 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_AXE .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(30)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._4 and inst.level <= 4500 then
            inst.level = inst.level + 20
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(20)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._3 and inst.level <= 4500 then
            inst.level = inst.level + 10
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(10)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif inst._1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif not inst._5 and not inst._4 and not inst._3 and not inst._2 and not inst._1 and inst.level <= 4500 then
            inst.level = inst.level + 1
            levelexp(inst)
            inst.components.talker:Say(STRINGS.MUSHA_TALK_FORGE_LUCKY .. "\n+(1)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        end
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
    end
end
-------- --------
-------- --------
local function onattack_FRAME(inst, attacker, target)
    local poisone_1 = 0.5
    local poisone_2 = 0.55
    local poisone_3 = 0.6

    local expchance = 0.05
    local damagedur1 = 0.2
    local damagedur2 = 0.5
    local damagedur3 = 0.7
    local damagedur4 = 1

    if math.random() < expchance and not inst.broken and inst.level < 4000 then
        inst.level = inst.level + 1
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON .. ":GP+1")
        --levelexp(inst)
    end
    if target and not inst.broken and math.random() < damagedur1 then
        inst.components.fueled:DoDelta(-15)
    elseif target and not inst.broken and math.random() < damagedur2 then
        inst.components.fueled:DoDelta(-7)
    elseif target and not inst.broken and math.random() < damagedur3 then
        inst.components.fueled:DoDelta(-3)
    elseif target and not inst.broken and math.random() < damagedur4 then
        inst.components.fueled:DoDelta(-2)
    elseif target and inst.broken then
        local splash = SpawnPrefab("splash")
        local pos = Vector3(target.Transform:GetWorldPosition())
        splash.Transform:SetPosition(pos:Get())
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    end

    if target ~= nil and target.components.health and not target.components.health:IsDead() and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") then

        --if not inst.boost then
        local random1 = inst.lv * .01 + 0.1
        if target and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and math.random() < random1 then
            local damage = 10 + math.floor(inst.lv / 10) * 5
            local fx = SpawnPrefab("firesplash_fx")
            fx.Transform:SetScale(0.4, 0.4, 0.4)
            fx.Transform:SetPosition(target:GetPosition():Get())
            if target.components.burnable then
                target.components.burnable:Ignite()
            end
            local fx2 = SpawnPrefab("statue_transition")
            local pos = Vector3(target.Transform:GetWorldPosition())
            fx2.Transform:SetPosition(pos:Get())
            target.components.health:DoDelta(-damage)
            attacker.components.sanity:DoDelta(1)
        end

        if inst.boost then

            local fx3 = SpawnPrefab("groundpoundring_fx")
            local pos = Vector3(target.Transform:GetWorldPosition())
            fx3.Transform:SetScale(0.3, 0.3, 0.3)
            fx3.Transform:SetPosition(pos:Get())

            if (target.components.burnable or target.components.freezable) and not target:HasTag("structure") and not target:HasTag("smashable") and not target:HasTag("companion") and not target:HasTag("yamcheb") and not target:HasTag("yamche") then

                local random = inst.lv <= 10 and poisone_1 or (inst.lv > 10 and inst.lv <= 20 and poisone_2) or poisone_3

                if math.random() < random and inst.boost then

                    local damage = inst.lv <= 10 and 4 or (inst.lv > 10 and inst.lv <= 20 and 7) or 9
                    if not target:HasTag("slow_poison") then
                        target:AddTag("slow_poison")
                    end
                    if target.slow_poison == nil then
                        local poison = SpawnPrefab("debuff_blood")
                        if poison and target:HasTag("slow_poison") then
                            poison.Transform:SetPosition(target:GetPosition():Get())
                            local follower = poison.entity:AddFollower()
                            if target:HasTag("cavedweller") then
                                follower:FollowSymbol(target.GUID, "body", 0, -10, 0.5)
                            else
                                follower:FollowSymbol(target.GUID, target.components.combat and target.components.combat.hiteffectsymbol, 0, -10, 0.5)
                            end
                            target.slow_poison = poison
                        end
                    end
                    if inst.blood == nil then
                        inst.blood = SpawnPrefab("debuff_blood")
                        local follower = inst.blood.entity:AddFollower()
                        follower:FollowSymbol(attacker.GUID, "swap_object", 1, -150, 0.5)
                    end
                    target:DoPeriodicTask(3, function()
                        --mushaprint("=====slow_poison = target = " .. tostring(target))
                        if target:HasTag("slow_poison") and target.components.health and not target.components.health:IsDead() then
                            if attacker and attacker:IsValid() then
                                attacker.components.health:DoDelta(damage)
                            end
                            if target:HasTag("slow_poison") and target.components.combat and not target.components.health:IsDead() and not target:HasTag("epic") then
                                target.components.combat:GetAttacked(inst, damage)
                            elseif target:HasTag("slow_poison") and target.components.combat and not target.components.health:IsDead() and target:HasTag("epic") then
                                target.components.health:DoDelta(-damage)
                            end
                            target.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
                        elseif not target.components.health or target.components.health and target.components.health:IsDead() then
                            if target.slow_poison then
                                target.slow_poison:Remove()
                                target.slow_poison = nil
                            end
                            if inst and inst.blood then
                                inst.blood:Remove()
                                inst.blood = nil
                            end
                        end
                    end)
                    --target:DoTaskInTime(15, function()
                    --if target ~= nil and target.components.locomotor and poison then
                    --    target.components.locomotor.groundspeedmultiplier = 1
                    --    target:RemoveTag("slow_poison")
                    --    poison:Remove()
                    --end
                    --if inst.blood then
                    --    inst.blood:Remove()
                    --    inst.blood = nil
                    --end
                    --end)
                end
            end
        end
    end

    if target.components.burnable and target.components.burnable:IsBurning() and not target:HasTag("buzzard") then
        target.components.burnable:Extinguish()
    end
end

function fns.changeAnim(inst, owner)
    owner = owner or inst.components.inventoryitem and inst.components.inventoryitem.owner
    if inst == nil or owner == nil then
        return
    end
    if inst.components.equippable and inst.components.equippable:IsEquipped() then
        if inst.broken then
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixaxe_broken", "phoenixaxe")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        elseif inst.boost then
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixaxe2", "phoenixaxe")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        else
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixaxe", "phoenixaxe")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
        end
    end
end

function fns.blinkstaff(inst, owner)
    if owner == nil or inst == nil then
        return
    end
    if inst.boost and not inst.components.blinkstaff and owner.components.sanity.current >= 10 then
        inst:AddComponent("blinkstaff")
        inst.components.blinkstaff:SetFX("sand_puff_large_front", "sand_puff_large_back")
        inst.components.blinkstaff.onblinkfn = onblink
    elseif inst.components.blinkstaff and (not inst.boost or inst.broken or owner.components.sanity.current < 10) then
        inst:RemoveComponent("blinkstaff")
    end
end

local function onequip(inst, owner)
    fns.Upgradedamage(inst)
    owner.fire = true
    if not inst.broken then
        if inst.pick then
            inst.components.weapon:SetRange(1)
            inst.axe = false
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixaxe2", "phoenixaxe")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
            inst:AddTag("phoenix_axe")
            inst.boost = true
        else
            inst.components.weapon:SetRange(0)
            inst.axe = true
            inst.pick = false
            owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixaxe", "phoenixaxe")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")
            inst:RemoveTag("phoenix_axe")
        end
    elseif inst.broken then
        inst.components.weapon:SetRange(0)
        inst.axe = true
        inst.pick = false
        owner.AnimState:OverrideSymbol("swap_object", "swap_phoenixaxe_broken", "phoenixaxe")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
        inst:RemoveTag("phoenix_axe")
    end
    inst._onsanitydelta = function()
        fns.blinkstaff(inst, owner)
    end
    inst:ListenForEvent("sanitydelta", inst._onsanitydelta, owner)
end

local function onunequip(inst, owner)
    if inst.components.blinkstaff ~= nil then
        inst:RemoveComponent("blinkstaff")
    end
    fns.Upgradedamage(inst)
    owner.fire = false
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")

    inst:RemoveTag("phoenix_axe")

    if inst.blood then
        inst.blood:Remove()
        inst.blood = nil
    end

    owner:RemoveEventCallback("sanitydelta", inst._onsanitydelta, owner)
end

function fns.off_boost(inst, data)
    inst.boost = false
    inst.axe = true
    inst.pick = false
    if inst:HasTag("phoenix_axe") then
        inst:RemoveTag("phoenix_axe")
    end
    if inst.components.blinkstaff ~= nil then
        inst:RemoveComponent("blinkstaff")
    end

    work(inst)

    inst.components.weapon:SetRange(0)

    if not inst.broken then
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
        boostFX(inst)
    elseif inst.broken then
        inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
    end
    fns.changeAnim(inst)
    fns.Upgradedamage(inst)
end

local function on_boost(inst)
    if inst.broken then
        inst.boost = false
        inst:RemoveComponent("blinkstaff")
        fns.Upgradedamage(inst)
        inst.axe = true
        inst.pick = false
        inst:RemoveTag("phoenix_axe")
        inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
    end

    if not inst.boost and not inst.broken then
        inst.boost = true

        work(inst)

        fns.Upgradedamage(inst)
        inst.pick = true
        inst.axe = false
        inst:AddTag("phoenix_axe")
        inst.components.weapon:SetRange(.9)

        --inst.SoundEmitter:PlaySound("dontstarve/common/gem_shatter")
        inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")

        boostFX(inst)

        fns.changeAnim(inst)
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

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("mushasword4")
    inst.AnimState:SetBuild("mushasword4")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("sharp")
    inst:AddTag("metal")
    inst:AddTag("musha_useitem")
    inst:AddTag("musha_planardamage")

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("mushasword4.tex")

    inst:AddTag("waterproofer")
    inst:AddComponent("talker")
    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.65, 1)
    inst.components.talker.offset = Vector3(200, -250, 0)
    inst.components.talker.symbol = "swap_object"

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("tool")
    inst.components.tool:SetAction(ACTIONS.CHOP, 2)
    inst.components.tool:EnableToughWork(true)

    inst:AddComponent("weapon")
    inst.components.weapon:SetRange(0)
    inst.components.weapon:SetDamage(90)
    inst.components.weapon:SetOnAttack(onattack_FRAME)

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/inventoryimages/mushasword4.xml"

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(on_boost)
    inst.components.useableitem.mushaOnStopUseFn = fns.off_boost
    inst.components.useableitem.inuse = true

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = not getmushashare() and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("fueled")
    inst.components.fueled.rate = -.1
    inst.components.fueled.fueltype = "CHEMICAL"
    inst.components.fueled:InitializeFuelLevel(2000)
    inst.components.fueled:SetDepletedFn(OnDurability)
    inst.components.fueled.ontakefuelfn = TakeItem
    inst.components.fueled.accepting = true
    inst.components.fueled:StartConsuming()

    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader:SetOnAccept(OnAccept)

    --inst.boost = false
    inst.axe = true
    inst:AddTag("musha_items")

    inst.lv = 1
    inst.level = 0

    levelexp(inst)
    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload
    inst.OnLoad = OnLoad

    return inst
end

return Prefab("common/inventory/mushasword4", fn, assets)

