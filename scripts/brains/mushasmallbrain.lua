require "behaviours/chaseandattack"
require "behaviours/wander"
require "behaviours/faceentity"
require "behaviours/follow"
require "behaviours/standstill"
require "behaviours/leash"
require "behaviours/panic"
require "behaviours/runaway"
require "behaviours/doaction"
require "behaviours/musha_dodge"
require "musha_contact"

local MIN_FOLLOW_DIST = 0
local MAX_FOLLOW_DIST = 6
--local TARGET_FOLLOW_DIST = (MAX_FOLLOW_DIST+MIN_FOLLOW_DIST)/2
local TARGET_FOLLOW_DIST = 3
--local GO_HOME_DIST = 1
local GO_HOME_DIST = 0

----
local MIN_FOLLOW_LEADER = 1
local MAX_FOLLOW_LEADER = 4
--local TARGET_FOLLOW_LEADER = (MAX_FOLLOW_LEADER+MIN_FOLLOW_LEADER)/2
local TARGET_FOLLOW_LEADER = 2
local LEASH_RETURN_DIST = 3.5
local LEASH_MAX_DIST = 5
----
local SEE_ENEMY_DIST = 4
----

local MAX_CHASE_TIME = 30

local TRADE_DIST = 20

local MAX_WANDER_DIST = 6

local SEE_ITEM_DIST = 10
local SEE_FOOD_DIST = 10
local TIME_BETWEEN_EATING = 10
local FIND_FOOD_HUNGER_PERCENT = 0.2
local FIND_FOOD_HUNGER_PERCENT2 = 0.2
--local MAX_WANDER_DIST = 20
--local MAX_CHASE_DIST = 30

local START_RUN_DIST = 4
local STOP_RUN_DIST = 6

local KEEP_WORKING_DIST = 15
local SEE_WORK_DIST = 20

local DIG_TAGS = { "stump", "grave", "farm_debris" }

local mushasmallbrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)

local function HasStateTags(inst, tags)
    for k, v in pairs(tags) do
        if inst.sg:HasStateTag(v) then
            return true
        end
    end
end

local function KeepWorkingAction(inst, actiontags)
    return inst.components.follower.leader and inst.components.follower.leader:GetDistanceSqToInst(inst) <= KEEP_WORKING_DIST * KEEP_WORKING_DIST and
            HasStateTags(inst.components.follower.leader, actiontags)
end

local function StartWorkingCondition(inst, actiontags)
    return inst.components.follower.leader and not inst.pick1 and not inst.working_food and HasStateTags(inst.components.follower.leader, actiontags) and not HasStateTags(inst, actiontags)
end

local function FindObjectToWorkAction(inst, action)
    if inst.sg:HasStateTag("working") then
        return
    end
    local target = FindEntity(inst.components.follower.leader, SEE_WORK_DIST, function(item)
        return item.components.workable and item.components.workable.action == action
    end)
    if target then
        --print(GetTime(), target)
        return BufferedAction(inst, target, action)
    end
end

local function IsHungry(inst)
    return inst.components.hunger and inst.components.hunger:GetPercent() < FIND_FOOD_HUNGER_PERCENT
end
local function IsHungry2(inst)
    return inst.components.hunger and inst.components.hunger:GetPercent() < FIND_FOOD_HUNGER_PERCENT2
end
local function Working_yamche(inst)
    return inst.working_food and not inst.item_max_full
end
local function Pick1(inst)
    return inst.pick1
end
local function IsStarving(inst)
    return inst.components.hunger and inst.components.hunger:IsStarving()

end
local function ShouldStandStill(inst)
    return inst.components.hunger and inst.components.hunger:IsStarving() and inst:HasTag("never")
end
local function CanStandStill(inst)
    return inst.components.hunger and inst.components.hunger:IsStarving() and inst.fightn2 and inst:HasTag("never")
end

local function CanStandStill(inst)
    return inst.components.hunger and inst.components.hunger:IsStarving() and inst:HasTag("animals") and inst:HasTag("never")
end

local ValidFoodsToPick_f = { "green_fruit", "berries", "cave_banana", "carrot", "red_cap", "blue_cap", "green_cap",
                             -------
                             "corn", "pumpkin", "eggplant", "durian", "pomegranate", "dragonfruit", "cactus_meat", "watermelon", "smallmeat", "smallmeat_dried", "monstermeat", "monstermeat_dried", "humanmeat_dried", "meat", "meat_dried",
                             ---cook
                             "dragonpie", "waffles", "ratatouille", "fruitmedley", "monsterlasagna", "frogglebunwich", "pumpkincookie", "pumpkincookie", "honeyham", "meatballs", "wetgoop", "stuffedeggplant", "taffy", "honeynuggets", "turkeydinner", "fishsticks", "jammypreserves", "fishtacos", "butterflymuffin", "perogies", "kabobs", "bonestew", "baconeggs", "mandrakesoup",
    --"powcake",
                             ---------sw
                             "sweet_potato", "seaweed",
}

local ValidFoodsToPick = { "green_fruit", "berries", "cave_banana", "carrot", "red_cap", "blue_cap", "green_cap",
                           -------
                           "corn", "pumpkin", "eggplant", "durian", "pomegranate", "dragonfruit", "cactus_meat", "watermelon", "smallmeat", "smallmeat_dried", "monstermeat", "monstermeat_dried", "humanmeat", "humanmeat_dried", "meat", "meat_dried", "cutgrass", "twigs", "cutreeds",

                           "coffe_beans_raw", "coffe_beans", "cutwheat", "tee", "tee_g", "tee_m", "tee_s", "tee_r", "tee_r2",
                           ---cook
                           "dragonpie", "waffles", "ratatouille", "fruitmedley", "monsterlasagna", "frogglebunwich", "pumpkincookie", "pumpkincookie", "honeyham", "meatballs", "wetgoop", "stuffedeggplant", "taffy", "honeynuggets", "turkeydinner", "fishsticks", "jammypreserves", "fishtacos", "butterflymuffin", "perogies", "kabobs", "bonestew", "baconeggs", "mandrakesoup",
    --"powcake",
                           ---------sw
                           "sweet_potato", "seaweed",
}

local ValidItems = {
    "arrowm", "arrowm_broken", "moonglass", "goldnugget", "rocks", "cutstone", "nitre", "flint",
    "thulecite", "thulecite_pieces", "marble", "redgem", "purplegem", "bluegem", "yellowgem", "greengem",
    "orangegem", "log", "boards", "cutgrass", "dug_berrybush", "dug_berrybush2", "dug_grass", "rope", "twigs", "dug_sapling", "gears", "spidergland", "healingsalve", "mosquitosack", "silk", "spidereggsack", "ash", "poop", "charcoal", "beefalowool", "cutreeds", "houndstooth", "ice", "stinger", "livinglog", "lightbulb", "honeycomb", "berry_bush",
    "turf_road", "turf_rocky", "turf_forest", "turf_marsh", "turf_grass", "saltrock", "turf_savanna", "turf_dirt", "turf_woodfloor", "turf_carpetfloor", "turf_checkerfloor", "turf_cave", "turf_fungus", "turf_fungus_red", "turf_fungus_green", "turf_sinkhole", "turf_underrock", "turf_mud",
    "walrus_tusk", "houndstooth", "wormlight_lesser", "wormlight", "nightmarefuel", "manrabbit_tail",
    "trinket_1", "trinket_2", "trinket_3", "trinket_4", "trinket_5", "trinket_6", "trinket_7", "trinket_8", "trinket_9", "trinket_10", "trinket_11", "trinket_12",
    "tentaclespots", "beefalowool", "boneshard", "transistor", "goose_feather", "drumstick",
    "bearger_fur", "dragon_scales", "furtuft",
    "acorn", "pinecone", "pigskin", "marblebean", "mandrake",

    ---------sw
    "coral", "bamboo", "dug_bambootree", "vine", "dug_bush_vine", "limestone", "obsidian", "palmleaf", "snakeoil", "snakeskin", "messagebottle", "messagebottleempty", "fabric",
    "turf_jungle", "turf_swamp", "turf_volcano", "turf_tidalmarsh", "turf_meadow",
    "hail_ice", "sand",
    --"coconut",
    "coffe_beans_raw", "coffe_beans", "cutwheat", "tee", "tee_g", "tee_m", "tee_s", "tee_r", "tee_r2",
    --[["dug_coffebush",]] "dug_tee_tree", "dug_wheat",
}

local productIgnoreItems = {
    --花         恶魔花            植物勋章            风铃花
    "petals", "petals_evil", "plant_certificate", "sora_flh_helper"
}

local itemIgnoreItems = {
    --红鞭炮           沐浴球     肥料包         强心针         火药
    "firecrackers", "bathbomb", "compostwrap", "lifeinjector", "gunpowder",
}

local eatIgnore = {
    "ice"
}

local function itemIgnoreList(item, list)
    if item == nil then
        return false
    end
    for k, v in pairs(list) do
        if v == item then
            return false
        end
    end
    return true
end

local function ItemIsInList(item, list)
    for k, v in pairs(list) do
        if v == item or k == item then
            return true
        end
    end
end

local function Item_1(inst)
    local target = FindEntity(inst, SEE_ITEM_DIST, function(item)
        local invItem = item.components.inventoryitem
        return (ItemIsInList(item.prefab, ValidItems) or invItem and invItem.canbepickedup and not invItem.canonlygoinpocket and item.components.stackable and itemIgnoreList(item.prefab, itemIgnoreItems)) and not item:HasTag("irreplaceable") and not item:HasTag("_equippable") and not item:HasTag("_container") and not item:HasTag("bundle") and not item:HasTag("nobundling") and (not item:HasTag("no_edible")) and (not inst:HasTag("fire"))
    end)
    if target and not inst.item_max_full then
    end
    return target
end
local function Item_2(inst)
    local target = FindEntity(inst, SEE_ITEM_DIST, function(item)
        return inst.components.eater:CanEat(item) and item.components.inventoryitem and item.components.inventoryitem.canbepickedup and (not item:HasTag("no_edible")) and (not inst:HasTag("fire"))
    end)
    if target and not inst.item_max_full then
    end
    return target
end

local function Find_Item_1(inst)
    local target = Item_1(inst)
    if target and not inst.item_max_full then
        mushaprint("-----item =" .. tostring(target))
        return BufferedAction(inst, target, ACTIONS.PICKUP)
    end
end
local function Find_Item_2(inst)
    local target = Item_2(inst)
    if target and not inst.item_max_full then
        return BufferedAction(inst, target, ACTIONS.PICKUP)
    end
end

local function CanSeeFood(inst)
    local target = FindEntity(inst, SEE_FOOD_DIST, function(item)
        return itemIgnoreList(item.prefab, eatIgnore) and inst.components.eater:CanEat(item) and item.components.perishable and (not item:HasTag("no_edible")) and (not inst:HasTag("fire"))
    end)

    if target then
        --print("CanSeeFood", inst.name, target.name)
    end
    return target
end

local function FindFoodAction(inst)
    local target = CanSeeFood(inst)
    if target then
        return BufferedAction(inst, target, ACTIONS.EAT)
    end
end

local function EatFoodAction(inst)

    local target = nil

    --[[if inst.sg:HasStateTag("busy") or
    (inst.components.inventory and inst.components.inventory:IsFull()) or
    math.random() < 0.75 then
        return
    end]]

    if inst.components.inventory and inst.components.eater then

        target = inst.components.inventory:FindItem(function(item)
            return inst.components.eater:CanEat(item) and item.components.perishable
        end)

        if target then
            return BufferedAction(inst, target, ACTIONS.EAT)
        end
    end

    local pt = inst:GetPosition()
    local ents = TheSim:FindEntities(pt.x, pt.y, pt.z, SEE_FOOD_DIST)

    if not target then
        for k, item in pairs(ents) do
            if item.components.pickable and item.components.pickable.caninteractwith and item.components.pickable:CanBePicked()
                    and (ItemIsInList(item.components.pickable.product, ValidFoodsToPick_f) or item.prefab == "worm") and (not item:HasTag("no_edible")) and (not inst:HasTag("fire")) then
                target = item
                break
            end
        end
    end

    if target then
        return BufferedAction(inst, target, ACTIONS.PICK)
    end

    if not target then
        for k, item in pairs(ents) do
            if item.components.crop and item.components.crop:IsReadyForHarvest() then
                target = item
                break
            end
        end
    end

    if target then
        return BufferedAction(inst, target, ACTIONS.HARVEST)
    end

    if inst.components.combat.target then
        return
    end
end

local function Working_food(inst)

    local target = nil
    if target and inst.working_food then
        return BufferedAction(inst, target, ACTIONS.PICKUP)
    end

    local pt = inst:GetPosition()
    local ents = TheSim:FindEntities(pt.x, pt.y, pt.z, SEE_FOOD_DIST)

    if not target then
        for k, item in pairs(ents) do
            if item.components.pickable and item.components.pickable.caninteractwith and item.components.pickable:CanBePicked() and (not item:HasTag("no_edible")) and (not inst:HasTag("fire")) then
                local product = item.components.pickable.product or item.components.pickable.use_lootdropper_for_product
                mushaprint("=====product =" .. tostring(product))
                if itemIgnoreList(product, productIgnoreItems) then
                    target = item
                    break
                end
            end
        end
    end

    if target then
        return BufferedAction(inst, target, ACTIONS.PICK)
    end

    if not target then
        for k, item in pairs(ents) do
            if item.components.crop and item.components.crop:IsReadyForHarvest() and (not item:HasTag("no_edible")) and (not inst:HasTag("fire")) then
                target = item
                break
            elseif item.components.dryer and item.components.dryer:IsDone() and (not inst:HasTag("fire")) then
                target = item
                break
            elseif item.components.stewer and item.components.stewer:IsDone() and (not item:HasTag("no_edible")) and (not inst:HasTag("fire")) then
                target = item
                break

            end
        end
    end

    if target then
        return BufferedAction(inst, target, ACTIONS.HARVEST)
    end

    if inst.components.combat.target then
        return
    end
end

local function GetTraderFn(inst)
    return (inst.components.follower.leader and inst.components.trader:IsTryingToTradeWithMe(inst.components.follower.leader)) and inst.components.follower.leader or nil
end

local function KeepTraderFn(inst, target)
    return inst.components.trader:IsTryingToTradeWithMe(target)
end

local function BabyRunAway(inst, target)
    return inst.level1 and not inst.fightn and not inst.components.trader:IsTryingToTradeWithMe(target)
end

local function BattleCommand(inst, target)
    return inst.fightn and not inst.components.trader:IsTryingToTradeWithMe(target)
end
local function Peace(inst, target)
    return inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace and not inst.components.trader:IsTryingToTradeWithMe(target)
end
local function Peace_check(inst)
    if inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace and not inst.crazyness then
        return false
    else
        return true
    end
end
local function CrazyMusha(inst, target)
    if inst.components.follower and inst.components.follower.leader then
        return inst.components.follower.leader.crazy and not inst.components.trader:IsTryingToTradeWithMe(target)
    end
end
local function GetOwner(inst)
    return inst.components.follower.leader
end

local function KeepFaceTargetFn(inst, target)
    return inst.components.follower.leader == target
end

--------------

local function focus_leader(inst)
    return inst.components.follower ~= nil and inst.focus_leader and inst.components.follower.leader or nil
end

local function GetLeader(inst)
    local target = inst.components.combat.target
    return inst.components.follower ~= nil and inst.attack_mode ~= MUSHA_YAMCHE_ATTACKMODE.peace and not target and inst.components.follower.leader or nil
end

local function crazyness(inst)
    return inst.components.follower ~= nil and inst.attack_mode == MUSHA_YAMCHE_ATTACKMODE.peace and inst.components.follower.leader or nil
end

--[[
local function GetStayPos(inst)
	return inst.components.staycommand.locations["stayspot"]
end

local function GetWanderPoint(inst)
	if inst.components.staycommand and inst.components.staycommand:IsCurrentlyStaying() then
		return GetStayPos(inst)
	else
		local target = GetLeader(inst) or GetPlayer()
   		if target then
        		return target:GetPosition()
    		end
	end
end
local function ShouldGoHome(inst)
    local homePos = inst.components.staycommand.locations["stayspot"]
    local myPos = Vector3(inst.Transform:GetWorldPosition() )

    return (homePos and distsq(homePos, myPos) > GO_HOME_DIST)
end

local function GoHomeAction(inst)
    local homePos = inst.components.staycommand.locations["stayspot"]
    if homePos then
        return BufferedAction(inst, nil, ACTIONS.GOHOME, nil, homePos, nil, 2.2)
    end
end
]]
local function GetHome(inst)
    return inst.components.homeseeker ~= nil and inst.components.homeseeker.home or nil
end

local function GetHomePos(inst)
    local home = GetHome(inst)
    return home and home:GetPosition(GetReturnPos)
end
-------------------------------------------------------------------------------
--  Combat Avoidance
local COMBAT_TOO_CLOSE_DIST = 5                 -- distance for find enitities check
local COMBAT_TOO_CLOSE_DIST_SQ = COMBAT_TOO_CLOSE_DIST * COMBAT_TOO_CLOSE_DIST
local COMBAT_SAFE_TO_WATCH_FROM_DIST = 8        -- will run to this distance and watch if was too close
local COMBAT_SAFE_TO_WATCH_FROM_MAX_DIST = 12   -- combat is quite far away now, better catch up
local COMBAT_SAFE_TO_WATCH_FROM_MAX_DIST_SQ = COMBAT_SAFE_TO_WATCH_FROM_MAX_DIST * COMBAT_SAFE_TO_WATCH_FROM_MAX_DIST
local COMBAT_TIMEOUT = 6
-------------------------------------------------------------------------------
--  Combat Avoidance

local function _avoidtargetfn(self, target)
    if target == nil or not target:IsValid() then
        return false
    end

    local owner = self.inst.components.follower.leader
    local owner_combat = owner ~= nil and owner.components.combat or nil
    local target_combat = target.components.combat
    if owner_combat == nil or target_combat == nil then
        return false
    elseif target_combat:TargetIs(owner)
            or (target.components.grouptargeter ~= nil and target.components.grouptargeter:IsTargeting(owner)) then
        return true
    end

    local distsq = owner:GetDistanceSqToInst(target)
    if distsq >= COMBAT_SAFE_TO_WATCH_FROM_MAX_DIST_SQ then
        -- Too far
        return false
    elseif distsq < COMBAT_TOO_CLOSE_DIST_SQ and target_combat:HasTarget() then
        -- Too close to any combat
        return true
    end

    -- Is owner in combat with target?
    -- Are owner and target both in any combat?
    local t = GetTime()
    return ((owner_combat:IsRecentTarget(target) or target_combat:HasTarget()) and
            math.max(owner_combat.laststartattacktime or 0, owner_combat.lastdoattacktime or 0) + COMBAT_TIMEOUT > t
    ) or
            (owner_combat.lastattacker == target and
                    owner_combat:GetLastAttackedTime() + COMBAT_TIMEOUT > t
            )
end

local function CombatAvoidanceFindEntityCheck(self)
    return function(ent)
        if _avoidtargetfn(self, ent) then
            self.inst:PushEvent("critter_avoidcombat", { avoid = true })
            self.runawayfrom = ent
            return true
        end
        return false
    end
end

local function ValidateCombatAvoidance(self)
    if self.runawayfrom == nil then
        return false
    end

    if not self.runawayfrom:IsValid() then
        self.inst:PushEvent("critter_avoidcombat", { avoid = false })
        self.runawayfrom = nil
        return false
    end

    if not self.inst:IsNear(self.runawayfrom, COMBAT_SAFE_TO_WATCH_FROM_MAX_DIST) then
        return false
    end

    if not _avoidtargetfn(self, self.runawayfrom) then
        self.inst:PushEvent("critter_avoidcombat", { avoid = false })
        self.runawayfrom = nil
        return false
    end

    return true
end

local function getAttackOrHitRange(inst, target, hitRange)
    if inst and inst.components.combat then
        target = target or inst.components.combat.target
        local physicsRadius = target and target:GetPhysicsRadius(0) or 0
        local range = hitRange and inst.components.combat:GetHitRange() or inst.components.combat:GetAttackRange()
        return physicsRadius + range
    end
    return 0
end

local function targetIsAttack(inst)
    local target = inst.components.combat.target
    if not (target and target.components.combat) then
        return
    end
    local is_attack = target.sg and (target.sg:HasStateTag("attack") or target.sg:HasStateTag("attacking"))

    local rotation = target:GetRotation()
    local angle = target:GetAngleToPoint(inst:GetPosition())
    local rotation_angle = math.abs(rotation - angle)
    local is_attack_ro = rotation_angle <= 45

    if is_attack then
        return is_attack and is_attack_ro
    end
    local laststartattacktime = target.components.combat.laststartattacktime
    local curr_time = GetTime()
    local currentAnimationLength = target.AnimState:GetCurrentAnimationLength()
    local currentstate_name = target.sg and target.sg.currentstate.name
    if target.sg_currentstate_name ~= currentstate_name then
        target.sg_currentstate_name = currentstate_name
        if target.musha_laststartattacktime ~= laststartattacktime then
            target.musha_laststartattacktime = laststartattacktime
            if laststartattacktime then
                currentAnimationLength = currentAnimationLength or 1
                local attack_time = curr_time - laststartattacktime
                target.is_attack_time = attack_time <= currentAnimationLength
            end
        else
            target.is_attack_time = false
        end
    end

    local is_attack_state = inst.components.musha_record and inst.components.musha_record:IsAttackState(target)
    is_attack = is_attack or target.is_attack_time or is_attack_state
    return is_attack and is_attack_ro
end

local function dodge(inst, range_offset)
    range_offset = range_offset or 0
    local target = inst.components.combat.target
    if not (target and target.components.combat) then
        return
    end

    local target_isFrozen = target.components.freezable and target.components.freezable:IsFrozen()

    if target_isFrozen then
        return
    end

    local is_attack = target.sg and (target.sg:HasStateTag("attack") or target.sg:HasStateTag("attacking"))
    local rotation = target:GetRotation()
    local hit_range = getAttackOrHitRange(target, inst, true)

    local y_attack_range = getAttackOrHitRange(inst, target)

    local dodge_range = math.max(getAttackOrHitRange(target, inst), getAttackOrHitRange(target, inst, true))
    local max_range = math.max(dodge_range, y_attack_range)
    dodge_range = math.random(math.ceil(math.min(dodge_range, y_attack_range)), math.ceil(max_range))

    if not inst.waittime or GetTime() > inst.waittime or not inst.dodge_range then
        inst.dodge_range = dodge_range
    end

    local laststartattacktime = target.components.combat.laststartattacktime
    local curr_time = GetTime()
    local currentAnimationLength = target.AnimState:GetCurrentAnimationLength()
    local currentstate_name = target.sg and target.sg.currentstate.name

    if target.sg_currentstate_name ~= currentstate_name then
        target.sg_currentstate_name = currentstate_name
        if target.musha_laststartattacktime ~= laststartattacktime then
            target.musha_laststartattacktime = laststartattacktime
            if laststartattacktime then
                currentAnimationLength = currentAnimationLength or 1
                local attack_time = curr_time - laststartattacktime
                target.is_attack_time = attack_time <= currentAnimationLength
            end
        else
            target.is_attack_time = false
        end
    end

    local is_atk = target.AnimState:IsCurrentAnimation("atk")

    local is_attack_state = inst.components.musha_record and inst.components.musha_record:IsAttackState(target)

    local angle = target:GetAngleToPoint(inst:GetPosition())
    local rotation_angle = math.abs(rotation - angle)
    local is_attack_ro = rotation_angle <= 45

    is_attack = is_attack or target.is_attack_time and is_attack_ro or is_attack_state or is_atk

    local currentAnimationTime = target.AnimState:GetCurrentAnimationTime()

    local result = Peace_check(inst) and (is_attack and is_attack_ro and inst:IsNear(target, inst.dodge_range) or inst.components.health:GetPercent() <= 0.3 and inst:IsNear(target, max_range))
    mushaprint("=============================================================================================")
    mushaprint("=====result = ", result, " is_attack = ", is_attack, " target = ", target, " rotation = ", rotation, " angle =", angle, " range = ", inst.dodge_range, " hit_range = ", hit_range)
    mushaprint("=====laststartattacktime = ", laststartattacktime, " curr_time = ", curr_time, " currentstate_name = ", currentstate_name)
    mushaprint("=====is_attack_time =", target.is_attack_time, " is_attack_ro = ", is_attack_ro, " currentAnimationTime = ", currentAnimationTime, " currentAnimationLength = ", currentAnimationLength)
    if result then
        inst.waittime = GetTime() + .25
    end
    return result
end

local TOWORK_CANT_TAGS = { "fire", "smolder", "event_trigger", "INLIMBO", "NOCLICK", "carnivalgame_part", "statueglommer", "grave", "musha_not_work" }

local ANY_TOWORK_ACTIONS = { ACTIONS.CHOP, ACTIONS.MINE, ACTIONS.DIG }
local ANY_TOWORK_MUSTONE_TAGS = { "CHOP_workable", "MINE_workable", "DIG_workable" }
local function PickValidActionFrom(target)
    if target.components.workable == nil then
        return nil
    end

    local desiredact = target.components.workable:GetWorkAction()
    for _, act in ipairs(ANY_TOWORK_ACTIONS) do
        if desiredact == act then
            return act
        end
    end
    return nil
end

local function Unignore(inst, sometarget, ignorethese)
    ignorethese[sometarget] = nil
end

local function IgnoreThis(sometarget, ignorethese, leader, worker)
    if type(ignorethese[sometarget]) == "table" and ignorethese[sometarget].task ~= nil then
        ignorethese[sometarget].task:Cancel()
        ignorethese[sometarget].task = nil
    else
        ignorethese[sometarget] = { worker = worker, }
    end
    ignorethese[sometarget].task = leader:DoTaskInTime(5, Unignore, sometarget, ignorethese)
end

local function FilterAnyWorkableTargets(targets, ignorethese, leader, worker)
    for _, sometarget in ipairs(targets) do
        if type(ignorethese[sometarget]) == "table" and ignorethese[sometarget].worker ~= worker then
            -- Ignore me!
        elseif sometarget.components.burnable == nil or (not sometarget.components.burnable:IsBurning() and not sometarget.components.burnable:IsSmoldering()) then
            if sometarget:HasTag("DIG_workable") then
                for _, tag in ipairs(DIG_TAGS) do
                    if sometarget:HasTag(tag) then
                        if sometarget.components.workable:GetWorkLeft() == 1 then
                            IgnoreThis(sometarget, ignorethese, leader, worker)
                        end
                        return sometarget
                    end
                end
            else
                -- CHOP_workable and MINE_workable has no special cases to handle.
                if AllBuilderTaggedRecipes[sometarget.prefab] then
                    break
                end
                if sometarget.components.pickable then
                    break
                end
                if sometarget.components.workable:GetWorkLeft() == 1 then
                    IgnoreThis(sometarget, ignorethese, leader, worker)
                end
                return sometarget
            end
        end
    end
    return nil
end

local function GetSpawn(inst)
    return inst.GetSpawnPoint ~= nil and inst:GetSpawnPoint() or nil
end

local function spawnWorkerLocation(inst)
    local leader = inst.components.follower.leader
    if not leader then
        return nil
    end
    if inst.SaveSpawnPoint and not GetSpawn(inst) then
        local pt = leader:GetPosition()
        inst:SaveSpawnPoint(false, pt)
    end
    return nil
end

local function FindAnyEntityToWorkActionsOn(inst, ignorethese)
    -- This is similar to FindEntityToWorkAction, but to be very mod safe FindEntityToWorkAction has been deprecated.
    if inst.sg:HasStateTag("busy") then
        return nil
    end
    local leader = GetLeader(inst)
    if leader == nil then
        -- There is no purpose for a puppet without strings attached.
        return nil
    end

    local target = inst.sg.statemem.target
    local action
    if target ~= nil and target:IsValid() and not (target:IsInLimbo() or target:HasTag("NOCLICK") or target:HasTag("event_trigger")) and
            target:IsOnValidGround() and target.components.workable ~= nil and target.components.workable:CanBeWorked() and
            not (target.components.burnable ~= nil and (target.components.burnable:IsBurning() or target.components.burnable:IsSmoldering())) and
            target.entity:IsVisible() then
        -- Check if action is the one desired still.
        action = PickValidActionFrom(target)

        if action ~= nil and ignorethese[target] == nil then
            if target.components.workable:GetWorkLeft() == 1 then
                IgnoreThis(target, ignorethese, leader, inst)
            end
            return BufferedAction(inst, target, action)
        end
    end
    -- 'target' is invalid at this point, find a new one.

    local spawn = GetSpawn(inst)
    if spawn == nil then
        return nil
    end

    if inst.SaveSpawnPoint then
        local px, _, pz = leader.Transform:GetWorldPosition()
        local dx, dz = px - spawn.x, pz - spawn.z
        if dx * dx + dz * dz > 50 * 50 then
            inst:SaveSpawnPoint(nil, nil, true)
        end
    end

    local px, py, pz = inst.Transform:GetWorldPosition()
    local target = FilterAnyWorkableTargets(TheSim:FindEntities(px, py, pz, TUNING.MUSHA_WORKER_WORK_RADIUS_LOCAL, nil, TOWORK_CANT_TAGS, ANY_TOWORK_MUSTONE_TAGS), ignorethese, leader, inst)
    if target ~= nil then
        local maxdist = TUNING.MUSHA_WORKER_WORK_RADIUS + TUNING.MUSHA_WORKER_WORK_RADIUS_LOCAL
        local dx, dz = px - spawn.x, pz - spawn.z
        if dx * dx + dz * dz > maxdist * maxdist then
            target = nil
        end
    end
    if target == nil then
        target = FilterAnyWorkableTargets(TheSim:FindEntities(spawn.x, spawn.y, spawn.z, TUNING.MUSHA_WORKER_WORK_RADIUS, nil, TOWORK_CANT_TAGS, ANY_TOWORK_MUSTONE_TAGS), ignorethese, leader, inst)
    end
    if not target and inst.SaveSpawnPoint then
        inst:SaveSpawnPoint(nil, nil, true)
    end
    action = target ~= nil and PickValidActionFrom(target) or nil
    return action ~= nil and BufferedAction(inst, target, action) or nil
end

local COMBAT_TIMEOUT = 6
local function IsLeaderInCombat(leader)
    local leader_combat = leader.components.combat
    if leader_combat == nil then
        -- Leader can not attack nor be attacked by standard means.
        return false
    end

    local timeout_time = GetTime() - COMBAT_TIMEOUT
    local attack_time = math.max(leader_combat.laststartattacktime or 0, leader_combat.lastdoattacktime or 0)
    if attack_time > timeout_time then
        -- Recently attacked something.
        return true
    end

    if leader_combat:GetLastAttackedTime() > timeout_time then
        -- Recent damage.
        if leader_combat.lastattacker ~= nil and leader_combat.lastattacker.components.combat == nil then
            -- Done by something that is unable to attack, presume environmental.
            return false
        end
        return true
    end

    -- No threats known at this time.
    return false
end

-------------------------------------------------------------------------------
--------------
function mushasmallbrain:OnStart()

    local leader = GetLeader(self.inst)
    local ignorethese = {}
    if leader ~= nil then
        ignorethese = leader._brain_pickup_ignorethese or {}
        leader._brain_pickup_ignorethese = ignorethese
    end
    local function ShouldPickup()
        return not self.inst.sg:HasStateTag("busy")
    end
    local function ShouldDeliver()
        if self.inst.sg:HasStateTag("busy") then
            return false
        end
        local leader = GetLeader(self.inst)
        return leader ~= nil and not IsLeaderInCombat(leader)
    end
    local pickupparams = {
        cond = ShouldPickup,
        range = TUNING.SHADOWWAXWELL_WORKER_WORK_RADIUS,
        range_local = TUNING.SHADOWWAXWELL_WORKER_WORK_RADIUS_LOCAL,
        give_cond = ShouldDeliver,
        give_range = TUNING.SHADOWWAXWELL_WORKER_WORK_RADIUS,
        furthestfirst = false,
        --positionoverride = GetSpawn, --pass as function
        ignorethese = ignorethese,
        wholestacks = true,
        allowpickables = true,
    }

    local root = -- Panic(self.inst)),
    --
    --ChaseAndAttack(self.inst, 10),
    --return self.inst.components.health:GetPercent() < 0.15 end,
    PriorityNode({

        --[[RunAway(self.inst,  {tags={"_combat", "_health"}, notags={"wall", "INLIMBO"},fn=CombatAvoidanceFindEntityCheck(self)}, 7, 10, function(target) return BattleCommand(self.inst, target) end ),
        RunAway(self.inst, {tags={"_combat", "_health"}, notags={"wall", "INLIMBO"}, fn=CombatAvoidanceFindEntityCheck(self)}, COMBAT_TOO_CLOSE_DIST, COMBAT_SAFE_TO_WATCH_FROM_DIST, function(target) return CrazyMusha(self.inst, target) end),]]

        --WhileNode(function() return self.inst.components.health:GetPercent() < 0.2 end, "LowHealth", StandStill(self.inst, CanStandStill, Follow(self.inst, function() return self.inst.components.follower.leader end, 1, 2, 3 ))),
        --WhileNode(function()
        --    return Peace_check(self.inst) and self.inst.components.health:GetPercent() > 1 and (self.inst.components.combat.target == nil or not self.inst.components.combat:InCooldown())
        --end, "AttackMomentarily", ChaseAndAttack(self.inst, 9, 14)),

        WhileNode(function()
            return dodge(self.inst)
        end, "Dodge", Musha_Dodge(self.inst)),

        RunAway(self.inst, function(ent)
            if not (ent.components.combat and ent.components.combat.target == self.inst) then
                return
            end
            local target_isFrozen = ent.components.freezable and ent.components.freezable:IsFrozen()
            if target_isFrozen then
                return
            end
            local dodge_range = math.max(getAttackOrHitRange(ent, self.inst), getAttackOrHitRange(ent, self.inst, true))
            return Peace_check(self.inst) and self.inst.components.health:GetPercent() <= 0.3 and self.inst:IsNear(ent, dodge_range)
        end, 10, 10),

        WhileNode(function()
            local target = self.inst.components.combat.target
            if target and target.components.combat then
                if getAttackOrHitRange(target, self.inst) > getAttackOrHitRange(self.inst, target) and targetIsAttack(self.inst) then
                    return false
                end
            end
            return Peace_check(self.inst) and self.inst.components.health:GetPercent() <= 1 and (self.inst.components.combat.target == nil or not self.inst.components.combat:InCooldown())
        end, "AttackMomentarily", ChaseAndAttack(self.inst, 10, 20)),

        --ChaseAndAttack(self.inst, 10,14),

        PriorityNode {
            RunAway(self.inst, { tags = { "_combat", "_health" }, notags = { "wall", "INLIMBO" }, fn = CombatAvoidanceFindEntityCheck(self) }, COMBAT_TOO_CLOSE_DIST, COMBAT_SAFE_TO_WATCH_FROM_DIST),
            WhileNode(function()
                return ValidateCombatAvoidance(self)
            end, "Is Near Combat",
                    FaceEntity(self.inst, GetOwner, KeepFaceTargetFn)),
        },

        --Follow( self.inst, GetLeader, MIN_FOLLOW_DIST, TARGET_FOLLOW_DIST, MAX_FOLLOW_DIST),
        --WhileNode( function() return self.inst.components.follower.leader and self.inst.follow end, self.inst.components.combat:GiveUp()),
        FaceEntity(self.inst, GetTraderFn, KeepTraderFn),

        -- when starving prefer finding food over fighting
        SequenceNode {
            ConditionNode(function()
                return IsStarving(self.inst) and CanSeeFood(self.inst)
            end, "SeesFoodToEat"),
            ParallelNodeAny {
                WaitNode(math.random() * .4),
                PriorityNode {
                    StandStill(self.inst, ShouldStandStill),
                    Follow(self.inst, GetLeader, MIN_FOLLOW_DIST, TARGET_FOLLOW_DIST, MAX_FOLLOW_DIST),
                },
            },
            DoAction(self.inst, function()
                return FindFoodAction(self.inst)
            end), },

        -- RunAway(self.inst,  {tags={"_combat", "_health"}, notags={"wall", "INLIMBO"},fn=CombatAvoidanceFindEntityCheck(self)}, 7, 10, function(target) return BattleCommand(self.inst, target) end ),

        RunAway(self.inst, "epic", 8, 12, function(target)
            return Peace(self.inst, target)
        end),
        RunAway(self.inst, "monster", 5, 7, function(target)
            return Peace(self.inst, target)
        end),
        RunAway(self.inst, "insect", 1, 1, function(target)
            return Peace(self.inst, target)
        end),
        RunAway(self.inst, "frog", 3, 4, function(target)
            return Peace(self.inst, target)
        end),
        RunAway(self.inst, "guard", 2, 4, function(target)
            return Peace(self.inst, target)
        end),
        RunAway(self.inst, "spider", 2, 4, function(target)
            return Peace(self.inst, target)
        end),
        RunAway(self.inst, "hostile", 3, 4, function(target)
            return Peace(self.inst, target)
        end),

        WhileNode(function()
            return self.inst.fightn and not self.inst.components.health.takingfiredamage
        end, Wander(self.inst, GetHomePos, 0)),

        --WhileNode(function()
        --    return StartWorkingCondition(self.inst, { "chopping", "prechop" }) and
        --            KeepWorkingAction(self.inst, { "chopping", "prechop" })
        --end, "keep chopping",
        --        DoAction(self.inst, function()
        --            return FindObjectToWorkAction(self.inst, ACTIONS.CHOP)
        --        end)),
        --
        --WhileNode(function()
        --    return StartWorkingCondition(self.inst, { "mining", "premine" }) and
        --            KeepWorkingAction(self.inst, { "mining", "premine" })
        --end, "keep mining",
        --        DoAction(self.inst, function()
        --            return FindObjectToWorkAction(self.inst, ACTIONS.MINE)
        --        end)),

        WhileNode(function()
            return self.inst.attack_mode ~= MUSHA_YAMCHE_ATTACKMODE.peace and StartWorkingCondition(self.inst, { "chopping", "prechop", "mining", "premine" })
        end, "worker location", DoAction(self.inst, function()
            spawnWorkerLocation(self.inst)
        end)),

        WhileNode(function()
            return not self.inst.sg:HasStateTag("phasing")
        end, "Keep Working",
                DoAction(self.inst, function()
                    return FindAnyEntityToWorkActionsOn(self.inst, pickupparams.ignorethese)
                end, nil, nil, 1)),

        SequenceNode {
            ConditionNode(function()
                return IsHungry(self.inst) and CanSeeFood(self.inst)
            end, "SeesFoodToEat"),
            ParallelNodeAny {
                WaitNode(1 + math.random() * 2),
                --[[  PriorityNode {
                      StandStill(self.inst, ShouldStandStill),
                      Follow(self.inst, function() return self.inst.components.follower.leader end, MIN_FOLLOW_DIST, TARGET_FOLLOW_DIST, MAX_FOLLOW_DIST),},]]
            },
            DoAction(self.inst, function()
                return FindFoodAction(self.inst)
            end), },

        WhileNode(function()
            return IsHungry2(self.inst)
        end, "Should Eat",
                DoAction(self.inst, EatFoodAction)),


        SequenceNode {
            ConditionNode(function()
                return Pick1(self.inst) and Item_2(self.inst)
            end, "collect item"),
            ParallelNodeAny { WaitNode(0.25), DoAction(self.inst, function(item)
                return Find_Item_2(self.inst)
            end), }, },
        SequenceNode {
            ConditionNode(function()
                return Pick1(self.inst) and Item_1(self.inst)
            end, "collect item"),
            ParallelNodeAny { WaitNode(0.25), DoAction(self.inst, function(item)
                return Find_Item_1(self.inst)
            end), }, },

        SequenceNode {
            ConditionNode(function()
                return Working_yamche(self.inst)
            end, "collect item"),
            ParallelNodeAny { WaitNode(1 + math.random() * 2), DoAction(self.inst, function()
                return Working_food(self.inst)
            end), }, },

        --MAX_FOLLOW_LEADER
        Follow(self.inst, GetLeader, 0, 3, 6),
        Follow(self.inst, crazyness, 2, 8, 15),
        --FaceEntity(self.inst, GetLeader, GetLeader),
        FaceEntity(self.inst, focus_leader, focus_leader),
        FaceEntity(self.inst, crazyness, crazyness),
        WhileNode(function()
            return not self.inst.components.combat.target
        end, "wander", Wander(self.inst, function()
            if self.inst.components.follower.leader then
                return Vector3(self.inst.components.follower.leader.Transform:GetWorldPosition())
            end
        end, MAX_FOLLOW_DIST - 1, { minwalktime = .5, randwalktime = .5, minwaittime = 6, randwaittime = 3 }))
    }, .25)
    self.bt = BT(self.inst, root)
end

return mushasmallbrain