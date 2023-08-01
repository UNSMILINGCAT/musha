local fns = {}
---------------------------
local assets = {
    Asset("ANIM", "anim/mushasword.zip"),
    Asset("ATLAS", "images/inventoryimages/mushasword.xml"),
    Asset("IMAGE", "images/inventoryimages/mushasword.tex"),
    Asset("ANIM", "anim/swap_mushasword_base.zip"),
    Asset("ANIM", "anim/swap_mushasword.zip"),
    Asset("ANIM", "anim/swap_mushasword2.zip"),
    Asset("ANIM", "anim/swap_mushasword3.zip"),

    Asset("ANIM", "anim/swap_mushasword_boost.zip"),
    Asset("ANIM", "anim/swap_mushasword2_boost.zip"),
    Asset("ANIM", "anim/swap_mushasword3_boost.zip"),
}
local function boostFX(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil and inst.boost then
        local change_fx = SpawnPrefab("firesplash_fx")
        change_fx.Transform:SetScale(0.2, 0.2, 0.2)
        local follower = change_fx.entity:AddFollower()
        follower:FollowSymbol(owner.GUID, "swap_object", 1, -100, 1)
    end
end
local function levelexp(inst)
    local cur = math.pow(inst.lv + 1, 2) * 5
    while inst.level >= cur and inst.lv < 30 do
        inst.lv = inst.lv + 1
        cur = math.pow(inst.lv + 1, 2) * 5
    end
    if inst.lv < 30 then
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. "] \n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]\n" .. (inst.level) .. "/" .. tostring(cur))
    else
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. "] \n[MAX]")
    end
end

local function onpreload(inst, data)
    if data then
        if data.lv then
            inst.lv = data.lv
        end
        if data.level then
            inst.level = data.level
        end
    end
end
local function onsave(inst, data)
    data.lv = inst.lv
    data.level = inst.level
end

local function onblink(staff, pos, caster)

    if caster.components.sanity ~= nil then
        caster.components.sanity:DoDelta(-6)
    end
end

local function blinkstaff_reticuletargetfn()
    local player = ThePlayer
    local rotation = player.Transform:GetRotation() * DEGREES
    local pos = player:GetPosition()
    for r = 13, 1, -1 do
        local numtries = 2 * PI * r
        local pt = FindWalkableOffset(pos, rotation, r, numtries)
        if pt ~= nil then
            return pt + pos
        end
    end
end

local function Upgradedamage(inst, data)
    if inst.components.fueled:IsEmpty() then
        inst.broken = true
    elseif not inst.components.fueled:IsEmpty() then
        inst.broken = false
    end
    if inst.broken then
        inst.boost = false
        if inst.components.blinkstaff ~= nil then
            inst:RemoveComponent("blinkstaff")
        end
        inst.components.weapon:SetDamage(1)
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")

    elseif not inst.broken then
        local str = inst.lv <= 10 and "(5D/12C)" or (inst.lv > 10 and inst.lv <= 20 and "(10D/20C)") or "(15D/20C)"
        local strLv = inst.lv < 30 and inst.lv or "Max30"
        inst.components.weapon:SetDamage(34 + inst.lv)
        inst.components.talker:Say("[" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. "] (" .. strLv .. ")\n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (" .. inst.components.weapon:GetDamage() .. ")\n" .. STRINGS.MUSHA_WEAPON_FIRE .. " " .. str)
    end
end

local function OnDurability(inst, data)
    inst.broken = true
    Upgradedamage(inst)
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end
end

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

local function TakeItem(inst, item, data)
    local expchance0 = 1
    local expchance1 = 0.3
    local expchance2 = 0.2
    local expchance3 = 0.12
    inst.components.fueled:DoDelta(500)
    TakeItem_effect(inst)
    inst.broken = false
    Upgradedamage(inst)
    if not inst.forgelab_on then
        if math.random() < expchance1 and inst.level <= 4500 then
            inst.level = inst.level + 2
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(2)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance2 and inst.level <= 4500 then
            inst.level = inst.level + 5
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(5)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
        elseif math.random() < expchance3 and inst.level <= 4500 then
            inst.level = inst.level + 8
            levelexp(inst)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. " \n" .. STRINGS.MUSHA_ITEM_LUCKY .. " +(8)\n[" .. STRINGS.MUSHA_ITEM_GROWPOINTS .. "]" .. (inst.level))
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
    if inst.broken then
        inst.broken = false
    end

end
-------- --------
local function OnLoad(inst, data)
    Upgradedamage(inst)
end

local function onattack_Flame(inst, attacker, target)

    local flamechance = 0.12
    local flamechance2 = 0.20
    local flamechance3 = 0.28
    local flamechanceb = 0.17
    local flamechance2b = 0.25
    local flamechance3b = 0.33
    local expchance = 0.1
    local damagedur1 = 0.2
    local damagedur2 = 0.5
    local damagedur3 = 0.7
    local damagedur4 = 1

    if math.random() < expchance and not inst.broken and inst.level <= 4000 then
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
        SpawnPrefab("splash").Transform:SetPosition(inst:GetPosition():Get())
        inst.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN .. " \n" .. STRINGS.MUSHA_WEAPON_DAMAGE .. " (1)")
    end

    -----
    if math.random() < flamechance and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and not inst.boost and inst.level < 250 then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.4, 0.4, 0.4)
        fx.Transform:SetPosition(target:GetPosition():Get())
        if target.components.burnable then
            target.components.burnable:Ignite()
        end
        target.components.health:DoDelta(-5)
    elseif math.random() < flamechance2 and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and not inst.boost and inst.level >= 250 and inst.level < 1400 then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.4, 0.4, 0.4)
        fx.Transform:SetPosition(target:GetPosition():Get())
        if target.components.burnable then
            target.components.burnable:Ignite()
        end
        target.components.health:DoDelta(-10)
    elseif math.random() < flamechance3 and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and not inst.boost and inst.level >= 1400 then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.4, 0.4, 0.4)
        fx.Transform:SetPosition(target:GetPosition():Get())
        if target.components.burnable then
            target.components.burnable:Ignite()
        end
        target.components.health:DoDelta(-15)

    elseif math.random() < flamechanceb and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.boost and inst.level < 250 then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.4, 0.4, 0.4)
        fx.Transform:SetPosition(target:GetPosition():Get())
        if target.components.burnable then
            target.components.burnable:Ignite()
        end
        target.components.health:DoDelta(-10)

    elseif math.random() < flamechance2b and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.boost and inst.level >= 250 and inst.level < 1400 then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.4, 0.4, 0.4)
        fx.Transform:SetPosition(target:GetPosition():Get())
        if target.components.burnable then
            target.components.burnable:Ignite()
        end
        target.components.health:DoDelta(-20)

        if math.random() < 0.3 then
            local fx2 = SpawnPrefab("statue_transition")
            local pos = Vector3(target.Transform:GetWorldPosition())
            fx2.Transform:SetPosition(pos:Get())
            attacker.components.sanity:DoDelta(2)

        end

    elseif math.random() < flamechance3b and not target:HasTag("structure") and not target:HasTag("stalkerminion") and not target:HasTag("smashable") and not target:HasTag("alignwall") and not target:HasTag("shadowminion") and target.components.health and not target.components.health:IsDead() and inst.boost and inst.level >= 1400 then
        local fx = SpawnPrefab("firesplash_fx")
        fx.Transform:SetScale(0.4, 0.4, 0.4)
        fx.Transform:SetPosition(target:GetPosition():Get())
        if target.components.burnable then
            target.components.burnable:Ignite()
        end
        target.components.health:DoDelta(-30)

        if math.random() < 0.4 then
            local fx2 = SpawnPrefab("statue_transition")
            local pos = Vector3(target.Transform:GetWorldPosition())
            fx2.Transform:SetPosition(pos:Get())
            attacker.components.sanity:DoDelta(2)

        end

    end
    if target.components.sleeper and target.components.sleeper:IsAsleep() then
        target.components.sleeper:WakeUp()
    end
    if target.components.burnable and target.components.burnable:IsBurning() and not target:HasTag("buzzard") then
        target.components.burnable:Extinguish()
    end
    if target.components.combat and not target:HasTag("companion") then
        target.components.combat:SuggestTarget(attacker)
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
        elseif inst.components.blinkstaff and (not inst.boost or inst.broken or owner.components.sanity.current < 10) then
            inst:RemoveComponent("blinkstaff")
        end
    end
end

local function onequip(inst, owner)
    owner.fire = true
    Upgradedamage(inst)

    if inst.level < 250 then
        -- 250
        owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword_base", "swap_nightmaresword")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    elseif inst.level >= 250 and inst.level < 1400 then
        --250 1400
        owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword", "swap_nightmaresword")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
    elseif inst.level >= 1400 then
        --1400
        owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword2", "swap_nightmaresword")
        owner.AnimState:Show("ARM_carry")
        owner.AnimState:Hide("ARM_normal")
        inst.entity:AddLight()
        inst.Light:SetRadius(.8)
        inst.Light:SetFalloff(.5)
        inst.Light:SetIntensity(.5)
        inst.Light:SetColour(225 / 255, 120 / 255, 80 / 255)
    end
    inst._onsanitydelta = function()
        fns.blinkstaff(inst, owner)
    end
    inst:ListenForEvent("sanitydelta", inst._onsanitydelta, owner)
end

local function onunequip(inst, owner)
    owner.fire = false
    Upgradedamage(inst)
    inst.Light:Enable(false)
    inst.boost = false
    if inst.task then
        inst.task:Cancel()
        inst.task = nil
    end
    if inst.sanity then
        inst.sanity:Cancel()
        inst.sanity = nil
    end

    owner:RemoveEventCallback("sanitydelta", inst._onsanitydelta, owner)

    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")

end

local function sanity(inst, owner)
    if owner.components.health and owner.components.health:IsHurt() then
        owner.components.sanity:DoDelta(1, false)
    end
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

local function OnPutInInventory(inst)
end

local function consume(inst, owner)
    if not inst.broken and inst.boost then
        inst.components.fueled:DoDelta(-0.1)
    end
    if inst.broken and inst.boost then
        inst.components.fueled:DoDelta(0)
    end
end

local function off_boost(inst, data)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        inst.boost = false
        inst.Light:Enable(false)
        if inst.components.blinkstaff ~= nil then
            inst:RemoveComponent("blinkstaff")
        end

        if not inst.broken then

            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON_SWORD_FIRE .. "\n" .. STRINGS.MUSHA_WEAPON_SWORD_POWER_OFF)
            if inst.task then
                inst.task:Cancel()
                inst.task = nil
            end
            if inst.sanity then
                inst.sanity:Cancel()
                inst.sanity = nil
            end
            inst.SoundEmitter:PlaySound("dontstarve/common/fireOut")
            onequip(inst, owner)

        elseif inst.broken then

            owner.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
            owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword_base", "swap_nightmaresword")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")

        end
    end
end

local function on_boost(inst)
    local player = inst.components.inventoryitem.owner
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        if inst.broken then
            inst.boost = false
            if inst.components.blinkstaff ~= nil then
                inst:RemoveComponent("blinkstaff")
            end
            player.components.talker:Say(STRINGS.MUSHA_WEAPON_BROKEN_TALK)
            inst.components.talker:Say("-" .. STRINGS.MUSHA_WEAPON .. "\n" .. STRINGS.MUSHA_ITEM_DUR .. " (0)")
            --inst.components.equippable.walkspeedmult = 1
            inst.Light:Enable(false)
            owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword_base", "swap_nightmaresword")
            owner.AnimState:Show("ARM_carry")
            owner.AnimState:Hide("ARM_normal")

        end
        if not inst.boost and not inst.broken then
            inst.boost = true
            --player.components.talker:Say("Power Blade !")
            inst.task = inst:DoPeriodicTask(1, function()
                consume(inst, owner)
            end)
            inst.SoundEmitter:PlaySound("dontstarve/common/fireAddFuel")
            inst.entity:AddLight()

            if inst.level < 250 then
                --250
                inst.components.talker:Say(STRINGS.MUSHA_WEAPON_SWORD_POWER_1 .. "\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "(1+)\n" .. STRINGS.MUSHA_WEAPON_FIRE_D .. " X2(10D)")
                --inst.components.equippable.walkspeedmult = 1.1
                inst.Light:SetRadius(.4)
                inst.Light:SetFalloff(.5)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(225 / 255, 120 / 255, 80 / 255)
                inst.Light:Enable(true)
                owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword_boost", "swap_nightmaresword")
                owner.AnimState:Show("ARM_carry")
                owner.AnimState:Hide("ARM_normal")

            elseif inst.level >= 250 and inst.level < 1400 then
                --250  1400
                inst.components.talker:Say(STRINGS.MUSHA_WEAPON_SWORD_POWER_2 .. "\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "(2+)\n" .. STRINGS.MUSHA_WEAPON_FIRE_D .. " X2(20D)) \n" .. STRINGS.MUSHA_WEAPON_BLINK)
                --inst.components.equippable.walkspeedmult = 1.2
                inst.Light:SetRadius(.7)
                inst.Light:SetFalloff(.5)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(225 / 255, 120 / 255, 80 / 255)
                inst.Light:Enable(true)
                owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword2_boost", "swap_nightmaresword")
                owner.AnimState:Show("ARM_carry")
                owner.AnimState:Hide("ARM_normal")

                if not inst.components.blinkstaff and owner.components.sanity.current >= 10 and not inst.broken then
                    inst:AddComponent("blinkstaff")
                    inst.components.blinkstaff:SetFX("sand_puff_large_front", "sand_puff_large_back")
                    inst.components.blinkstaff.onblinkfn = onblink
                end


            elseif inst.level >= 1400 then
                --1400
                inst.components.talker:Say(STRINGS.MUSHA_WEAPON_SWORD_POWER_2 .. "\n" .. STRINGS.MUSHA_ITEM_LIGHT .. "(3+)\n" .. STRINGS.MUSHA_WEAPON_FIRE_D .. " X2(30D)) \n" .. STRINGS.MUSHA_WEAPON_BLINK)
                if not inst.components.blinkstaff and owner.components.sanity.current >= 10 and not inst.broken then
                    inst:AddComponent("blinkstaff")
                    inst.components.blinkstaff:SetFX("sand_puff_large_front", "sand_puff_large_back")
                    inst.components.blinkstaff.onblinkfn = onblink
                end
                inst.sanity = inst:DoPeriodicTask(10, function()
                    sanity(inst, owner)
                end)
                --inst.components.equippable.walkspeedmult = 1.3
                inst.Light:SetRadius(1)
                inst.Light:SetFalloff(.5)
                inst.Light:SetIntensity(.5)
                inst.Light:SetColour(225 / 255, 120 / 255, 80 / 255)
                inst.Light:Enable(true)
                inst.AnimState:SetBank("nightmaresword")
                inst.AnimState:SetBuild("mushasword")
                inst.AnimState:PlayAnimation("idle")
                owner.AnimState:OverrideSymbol("swap_object", "swap_mushasword3_boost", "swap_nightmaresword")
                owner.AnimState:Show("ARM_carry")
                owner.AnimState:Hide("ARM_normal")
            end
            -----------
            boostFX(inst)
        end
    end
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
    inst.AnimState:SetBuild("mushasword")
    inst.AnimState:PlayAnimation("idle")
    --inst.AnimState:SetMultColour(1, 1, 1, 0.7)

    inst.entity:AddMiniMapEntity()
    inst.MiniMapEntity:SetIcon("blade_1.tex")
    inst:AddTag("sharp")
    inst:AddTag("musha_items")
    inst:AddTag("musha_useitem")
    inst:AddTag("waterproofer")
    inst:AddTag("aquatic")
    inst:AddComponent("talker")

    inst.components.talker.fontsize = 20
    inst.components.talker.font = TALKINGFONT
    inst.components.talker.colour = Vector3(1, 0.8, 0.65, 1)
    inst.components.talker.offset = Vector3(200, -250, 0)
    inst.components.talker.symbol = "swap_object"

    local swap_data = { bank = "nightmaresword", anim = "anim" }
    MakeInventoryFloatable(inst, "small", 0.2, 0.80, nil, nil, swap_data)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("weapon")
    inst.components.weapon:SetOnAttack(Upgradedamage)
    inst.components.weapon:SetOnAttack(onattack_Flame)

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem:SetOnDroppedFn(OnDropped)
    inst:DoTaskInTime(0, OnDropped)
    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst.components.inventoryitem.atlasname = "images/inventoryimages/mushasword.xml"

    inst.OnLoad = OnLoad

    inst:AddComponent("waterproofer")
    inst.components.waterproofer.effectiveness = 0

    inst:AddComponent("machine")
    inst.components.machine.turnonfn = on_boost
    inst.components.machine.turnofffn = off_boost
    inst.components.machine.cooldowntime = 1

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(on_boost)
    inst.components.useableitem.mushaOnStopUseFn = off_boost
    inst.components.useableitem.inuse = true

    inst:AddComponent("equippable")
    inst.components.equippable.restrictedtag = not getmushashare() and "musha" or nil
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = ("CHEMICAL" or "exp")
    inst.components.fueled:InitializeFuelLevel(2000)

    inst.components.fueled:SetDepletedFn(OnDurability)
    inst.components.fueled.ontakefuelfn = TakeItem
    inst.components.fueled.accepting = true
    inst.components.fueled:StopConsuming()
    inst.boost = false

    inst.lv = 1
    inst.level = 0

    inst:ListenForEvent("levelup", levelexp)
    inst.check_level = levelexp
    inst.OnSave = onsave
    inst.OnPreLoad = onpreload

    MakeHauntableLaunch(inst)
    return inst
end

return Prefab("common/inventory/mushasword", fn, assets)


----------------------------

