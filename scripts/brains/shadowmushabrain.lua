require "behaviours/wander"
require "behaviours/faceentity"
require "behaviours/chaseandattack"
require "behaviours/panic"
require "behaviours/follow"
require "behaviours/attackwall"
require "behaviours/standstill"
require "behaviours/leash"
require "behaviours/runaway"

local BrainCommon = require("brains/braincommon")
---官方瓦器人
local StorageRobotCommon = require "prefabs/storage_robot_common"
--忽略列表
local ignorethese = { --[[ [item] = worker ]] }

local ShadowMushaBrain = Class(Brain, function(self, inst)
    Brain._ctor(self, inst)
end)
---忽略物品
function ShadowMushaBrain:IgnoreItem(item)
    self:UnignoreItem()

    self._targetitem = item
    self._targetitem_event_onputininventory = function()
        self:UnignoreItem()
    end

    ignorethese[item] = self.inst
    item:ListenForEvent("onputininventory", self._targetitem_event_onputininventory)
end
---取消忽略
function ShadowMushaBrain:UnignoreItem()
    if self._targetitem then
        ignorethese[self._targetitem] = nil
        if self._targetitem_event_onputininventory ~= nil then
            if self._targetitem:IsValid() then
                self._targetitem:RemoveEventCallback("onputininventory", self._targetitem_event_onputininventory)
            end
            self._targetitem_event_onputininventory = nil
        end
        self._targetitem = nil
    end
end

function ShadowMushaBrain:ShouldIgnoreItem(item)
    return ignorethese[item] ~= nil and ignorethese[item] ~= self.inst
end

--Images will help chop, mine and fight.

local MIN_FOLLOW_DIST = 0
local TARGET_FOLLOW_DIST = 6
local MAX_FOLLOW_DIST = 8

local START_FACE_DIST = 4
local KEEP_FACE_DIST = 8

local KEEP_WORKING_DIST = 14
local SEE_WORK_DIST = 10

local KEEP_DANCING_DIST = 4

local KITING_DIST = 3
local STOP_KITING_DIST = 5

local RUN_AWAY_DIST = 5
local STOP_RUN_AWAY_DIST = 8

local AVOID_EXPLOSIVE_DIST = 5

local DIG_TAGS = { "stump", "grave", "farm_debris" }

local WANDER_TIMING = { minwaittime = 6, randwaittime = 6 }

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
    return inst.components.follower.leader and HasStateTags(inst.components.follower.leader, actiontags) and not HasStateTags(inst, actiontags)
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

local function GetLeader(inst)
    return inst.components.follower.leader
end

local function GetLeaderPos(inst)
    return inst.components.follower.leader:GetPosition()
end

local function GetFaceTargetFn(inst)
    local target = FindClosestPlayerToInst(inst, START_FACE_DIST, true)
    return target ~= nil and not target:HasTag("notarget") and target or nil
end

local function KeepFaceTargetFn(inst, target)
    return not target:HasTag("notarget") and inst:IsNear(target, KEEP_FACE_DIST)
end

local function GetFaceLeaderFn(inst)
    local target = GetLeader(inst)
    return target ~= nil and target.entity:IsVisible() and inst:IsNear(target, START_FACE_DIST) and target or nil
end

local function KeepFaceLeaderFn(inst, target)
    return target.entity:IsVisible() and inst:IsNear(target, KEEP_FACE_DIST)
end

local function IsNearLeader(inst, dist)
    local leader = GetLeader(inst)
    return leader ~= nil and inst:IsNear(leader, dist)
end

local TOWORK_CANT_TAGS = { "fire", "smolder", "event_trigger", "INLIMBO", "NOCLICK", "carnivalgame_part", "statueglommer", "grave", "musha_not_work" }
local function FindEntityToWorkAction(inst, action, addtltags)
    -- DEPRECATED, use FindAnyEntityToWorkActionsOn.
    local leader = GetLeader(inst)
    if leader ~= nil then
        --Keep existing target?
        local target = inst.sg.statemem.target
        if target ~= nil and
                target:IsValid() and
                not (target:IsInLimbo() or
                        target:HasTag("NOCLICK") or
                        target:HasTag("event_trigger")) and
                target:IsOnValidGround() and
                target.components.workable ~= nil and
                target.components.workable:CanBeWorked() and
                target.components.workable:GetWorkAction() == action and
                not (target.components.burnable ~= nil
                        and (target.components.burnable:IsBurning() or
                        target.components.burnable:IsSmoldering())) and
                target.entity:IsVisible() and
                target:IsNear(leader, KEEP_WORKING_DIST) then

            if addtltags ~= nil then
                for i, v in ipairs(addtltags) do
                    if target:HasTag(v) then
                        return BufferedAction(inst, target, action)
                    end
                end
            else
                return BufferedAction(inst, target, action)
            end
        end

        --Find new target
        target = FindEntity(leader, SEE_WORK_DIST, nil, { action.id .. "_workable" }, TOWORK_CANT_TAGS, addtltags)
        return target ~= nil and BufferedAction(inst, target, action) or nil
    end
end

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

--重新生成工作点
local function SpawnWorkerLocation(inst)
    local leader = inst.components.follower.leader
    if not leader then
        return nil
    end
    if inst.SaveSpawnPoint and (inst.work_not_target or not GetSpawn(inst)) then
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
    if spawn == nil and not leader.musha_worker then
        return nil
    end

    if inst.SaveSpawnPoint and spawn then
        local px, _, pz = leader.Transform:GetWorldPosition()
        local dx, dz = px - spawn.x, pz - spawn.z
        if dx * dx + dz * dz > 50 * 50 then
            inst:SaveSpawnPoint(nil, nil, true)
        end
    end

    local px, py, pz = inst.Transform:GetWorldPosition()
    local target = FilterAnyWorkableTargets(TheSim:FindEntities(px, py, pz, TUNING.MUSHA_WORKER_WORK_RADIUS_LOCAL, nil, TOWORK_CANT_TAGS, ANY_TOWORK_MUSTONE_TAGS), ignorethese, leader, inst)
    if target ~= nil and spawn and not leader.musha_worker then
        local maxdist = TUNING.MUSHA_WORKER_WORK_RADIUS + TUNING.MUSHA_WORKER_WORK_RADIUS_LOCAL
        local dx, dz = px - spawn.x, pz - spawn.z
        if dx * dx + dz * dz > maxdist * maxdist then
            target = nil
        end
    end
    if target == nil and spawn then
        target = FilterAnyWorkableTargets(TheSim:FindEntities(spawn.x, spawn.y, spawn.z, TUNING.MUSHA_WORKER_WORK_RADIUS, nil, TOWORK_CANT_TAGS, ANY_TOWORK_MUSTONE_TAGS), ignorethese, leader, inst)
    end

    inst.work_not_target = not target and true or false

    action = target ~= nil and PickValidActionFrom(target) or nil

    return action ~= nil and BufferedAction(leader or inst, target, action, inst) or nil
end

local function DanceParty(inst)
    inst:PushEvent("dance")
end

local function ShouldDanceParty(inst)
    local leader = GetLeader(inst)
    return leader ~= nil and leader.sg:HasStateTag("dancing")
end

local function ShouldAvoidExplosive(target)
    return target.components.explosive == nil
            or target.components.burnable == nil
            or target.components.burnable:IsBurning()
end

local function ShouldRunAway(target, inst)
    if target.components.health ~= nil and target.components.health:IsDead() then
        return false
    elseif target:HasTag("shadowcreature") then
        if target.HostileToPlayerTest ~= nil then
            local leader = GetLeader(inst)
            return leader ~= nil and target:HostileToPlayerTest(leader)
        end
        return false
    elseif target:HasTag("stalker") then
        return target.atriumstalker
                or (target.canfight and target.components.combat ~= nil and target.components.combat:HasTarget())
    end
    return true
end

local function ShouldKite(target, inst)
    return inst.components.combat:TargetIs(target)
            and target.components.health ~= nil
            and not target.components.health:IsDead()
end

local function ShouldWatchMinigame(inst)
    if inst.components.follower.leader ~= nil and inst.components.follower.leader.components.minigame_participator ~= nil then
        if inst.components.combat.target == nil or inst.components.combat.target.components.minigame_participator ~= nil then
            return true
        end
    end
    return false
end

local function WatchingMinigame(inst)
    return (inst.components.follower.leader ~= nil and inst.components.follower.leader.components.minigame_participator ~= nil) and inst.components.follower.leader.components.minigame_participator:GetMinigame() or nil
end

local function WatchingMinigame_MinDist(inst)
    local minigame = WatchingMinigame(inst)
    return minigame ~= nil and minigame.components.minigame.watchdist_min or 0
end
local function WatchingMinigame_TargetDist(inst)
    local minigame = WatchingMinigame(inst)
    return minigame ~= nil and minigame.components.minigame.watchdist_target or 0
end
local function WatchingMinigame_MaxDist(inst)
    local minigame = WatchingMinigame(inst)
    return minigame ~= nil and minigame.components.minigame.watchdist_max or 0
end

local function CreateWanderer(self, maxdist)
    return Wander(self.inst,
            function()
                return GetSpawn(self.inst)
            end,
            maxdist,
            nil, nil, nil, nil,
            { -- Small wander radius with a dapper stroll.
                should_run = false,
                wander_dist = 4,
            }
    )
end

local function CreateIdleOblivion(self, delay, range)
    range = range * range
    return LoopNode {
        WaitNode(delay),
        ActionNode(function()
            local leader = GetLeader(self.inst)
            local spawnpt = GetSpawn(self.inst)
            --NOTE: range is squared already
            if leader ~= nil and spawnpt ~= nil and leader:GetDistanceSqToPoint(spawnpt) >= range then
                self.inst:PushEvent("seekoblivion")
            end
        end),
    }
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
---瓦器人拾取代码
local function PickUpAction(inst)

    --if inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT and StorageRobotCommon.GetSpawnPoint(inst) then
    --    return
    --end

    local activeitem = inst.components.inventory:GetActiveItem()

    if activeitem ~= nil then
        inst.components.inventory:DropItem(activeitem, true, true)
    end

    ----------------

    local item = inst.components.inventory:GetFirstItemInAnySlot()

    if item and (item.components.stackable == nil or item.components.stackable:IsFull()) then
        return
    end

    ----------------

    item = StorageRobotCommon.FindItemToPickupAndStore(inst, item)

    if item == nil then
        return
    end

    inst.brain:IgnoreItem(item)

    return BufferedAction(inst, item, ACTIONS.PICKUP, nil, nil, nil, nil, nil, nil, inst.PICKUP_ARRIVE_DIST)
end
---瓦器人存取代码
local function StoreItemAction(inst)
    --if inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT
    --        and StorageRobotCommon.GetSpawnPoint(inst) then
    --    return
    --end

    local item = inst.components.inventory:GetFirstItemInAnySlot() or inst.components.inventory:GetActiveItem() -- This is intentionally backwards to give the bigger stacks first.

    if item == nil then
        return nil
    end

    inst.brain:UnignoreItem()

    local container = StorageRobotCommon.FindContainerWithItem(inst, item)

    return container ~= nil and BufferedAction(inst, container, ACTIONS.STORE, item) or nil
end

local function GoHomeAction(inst)
    local pos = StorageRobotCommon.GetSpawnPoint(inst)

    if pos == nil then
        return
    end

    inst.brain:UnignoreItem()

    local item = inst.components.inventory:GetFirstItemInAnySlot() or inst.components.inventory:GetActiveItem() -- This is intentionally backwards to give the bigger stacks first.

    --V2C: Why are we doing work in a GET action function?
    if item ~= nil then
        inst.components.inventory:DropItem(item, true, true)
    end

    --V2C: Why are we not using Leash?
    --     For now, just adding this min-dist check so we don't get locked in this node forever.
    --快到home附近时，关闭所有打开的容器，防止站在箱子附近时会造成箱子一直是打开的状态
    if inst:GetDistanceSqToPoint(pos) < 0.25 then
        if inst.components.inventory then
            local containers = inst.components.inventory.opencontainers
            for container_inst in pairs(containers) do
                local container = container_inst.components.container
                if container then
                    container:Close(inst)
                end
            end
        end
        return
    end
    return BufferedAction(inst, nil, ACTIONS.WALKTO, nil, pos, nil, 0.2)
end

function ShadowMushaBrain:OnStart()
    -- Common AI for most of the shadow minions.
    local watch_game = WhileNode(function()
        return ShouldWatchMinigame(self.inst)
    end, "Watching Game",
            PriorityNode({
                Follow(self.inst, WatchingMinigame, WatchingMinigame_MinDist, WatchingMinigame_TargetDist, WatchingMinigame_MaxDist),
                RunAway(self.inst, "minigame_participator", 5, 7),
                FaceEntity(self.inst, WatchingMinigame, WatchingMinigame),
            }, 0.25))

    local dance_party = WhileNode(function()
        return ShouldDanceParty(self.inst)
    end, "Dance Party",
            PriorityNode({
                Leash(self.inst, GetLeaderPos, KEEP_DANCING_DIST, KEEP_DANCING_DIST),
                ActionNode(function()
                    DanceParty(self.inst)
                end),
            }, 0.25))

    local avoid_explosions = RunAway(self.inst, { fn = ShouldAvoidExplosive, tags = { "explosive" }, notags = { "INLIMBO" } }, AVOID_EXPLOSIVE_DIST, AVOID_EXPLOSIVE_DIST)
    local avoid_danger = RunAway(self.inst, { fn = ShouldRunAway, oneoftags = { "monster", "hostile" }, notags = { "player", "INLIMBO", "companion" } }, RUN_AWAY_DIST, STOP_RUN_AWAY_DIST)

    local face_player = WhileNode(function()
        return GetLeader(self.inst) ~= nil
    end, "Face Player",
            FaceEntity(self.inst, GetFaceTargetFn, KeepFaceTargetFn))

    local face_leader = FaceEntity(self.inst, GetFaceLeaderFn, KeepFaceLeaderFn)

    -- Select which shadow Waxwell brain to focus on based off of prefab.
    local root
    if self.inst.job == "musha_worker" then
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
            return leader ~= nil and not IsLeaderInCombat(leader) and leader.musha_worker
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
        root = PriorityNode({ -- This worker is set to do work and then vanish.
            -- Fun stuff.
            dance_party,
            watch_game,
            -- Keep watch out for danger.
            avoid_explosions,
            avoid_danger,
            -- Do the work needed to be done.
            --判断主人有砍树等动作，重新生成工作点
            --WhileNode(function()
            --    return StartWorkingCondition(self.inst, { "chopping", "prechop", "mining", "premine" })
            --end, "worker location", DoAction(self.inst, function()
            --    SpawnWorkerLocation(self.inst)
            --end)),

            WhileNode(function()
                local leader = GetLeader(self.inst)
                return not self.inst.sg:HasStateTag("phasing") and leader and leader.musha_worker
            end, "Keep Working",
                    DoAction(self.inst, function()
                        return FindAnyEntityToWorkActionsOn(self.inst, pickupparams.ignorethese)
                    end)),
            -- This Leash is to stop chasing after leader with loot if they keep moving too far away.
            --Leash(self.inst, GetSpawn, pickupparams.range + 4, math.min(6, pickupparams.range)),
            WhileNode(function()
                local leader = GetLeader(self.inst)
                return leader and leader.musha_worker
            end, "Keep PickUp", BrainCommon.NodeAssistLeaderPickUps(self, pickupparams)),
            -- Leashing is low priority.
            --Leash(self.inst, GetSpawn, math.min(8, pickupparams.range), math.min(4, pickupparams.range)),
            -- Wander around and stare.
            Follow(self.inst, GetLeader, MIN_FOLLOW_DIST, TARGET_FOLLOW_DIST, MAX_FOLLOW_DIST),
            face_leader,
            --ParallelNode {
            --    CreateWanderer(self, math.min(6, pickupparams.range)),
            --    CreateIdleOblivion(self, TUNING.SHADOWWAXWELL_MINION_IDLE_DESPAWN_TIME, pickupparams.range),
            --},
        }, 0.25)
    elseif self.inst.job == "musha_protector" then
        root = PriorityNode({ -- This protector is set to defend an area and then vanish.
            -- Fun stuff.
            dance_party,
            watch_game,
            -- Keep watch out for immediate danger.
            avoid_explosions,
            -- Attack.
            ChaseAndAttack(self.inst),
            -- Leashing is low priority.
            --Leash(self.inst, GetSpawn, math.min(8, TUNING.SHADOWWAXWELL_PROTECTOR_DEFEND_RADIUS), math.min(4, TUNING.SHADOWWAXWELL_PROTECTOR_DEFEND_RADIUS)),
            Follow(self.inst, GetLeader, MIN_FOLLOW_DIST, TARGET_FOLLOW_DIST, MAX_FOLLOW_DIST),
            -- Wander around and stare.
            face_leader,
            --ParallelNode {
            --    CreateWanderer(self, math.min(6, TUNING.SHADOWWAXWELL_PROTECTOR_DEFEND_RADIUS)),
            --    CreateIdleOblivion(self, TUNING.SHADOWWAXWELL_MINION_IDLE_DESPAWN_TIME, TUNING.SHADOWWAXWELL_PROTECTOR_DEFEND_RADIUS),
            --},
        }, 0.25)
    elseif self.inst.job == "musha_storage" then
        root = PriorityNode({
            WhileNode(function()
                return not self.inst.sg:HasAnyStateTag("busy")
            end, "NO BRAIN WHEN BUSY OR BROKEN",
                    PriorityNode({
                        DoAction(self.inst, PickUpAction, "Pick Up Item", true),
                        DoAction(self.inst, StoreItemAction, "Store Item", true),
                        DoAction(self.inst, GoHomeAction, "Return to spawn", true),
                        ParallelNode {
                            StandStill(self.inst),
                            SequenceNode {
                                ParallelNodeAny {
                                    WaitNode(6),
                                    ConditionWaitNode(function()
                                        --return self.inst.LOW_BATTERY_GOHOME and self.inst.components.fueled:GetPercent() < TUNING.WINONA_STORAGE_ROBOT_LOW_FUEL_PCT
                                    end), },
                                ActionNode(function()
                                    self.inst:PushEvent("sleepmode")
                                end),
                            },
                        },
                    }, .25)
            ),
        }, .25)
    else
        root = PriorityNode({
            ChaseAndAttack(self.inst, 10),

            WhileNode(function()
                return StartWorkingCondition(self.inst, { "chopping", "prechop" }) and
                        KeepWorkingAction(self.inst, { "chopping", "prechop" })
            end, "keep chopping",
                    DoAction(self.inst, function()
                        return FindObjectToWorkAction(self.inst, ACTIONS.CHOP)
                    end)),

            WhileNode(function()
                return StartWorkingCondition(self.inst, { "mining", "premine" }) and
                        KeepWorkingAction(self.inst, { "mining", "premine" })
            end, "keep mining",
                    DoAction(self.inst, function()
                        return FindObjectToWorkAction(self.inst, ACTIONS.MINE)
                    end)),

            --RunAway(self.inst, "crazy", 3, 4),

            --
            Follow(self.inst, GetLeader, MIN_FOLLOW_DIST, TARGET_FOLLOW_DIST, MAX_FOLLOW_DIST),
            IfNode(function()
                return GetLeader(self.inst)
            end, "has leader",
                    FaceEntity(self.inst, GetFaceTargetFn, KeepFaceTargetFn)),
            --

        }, 1.5)
    end

    self.bt = BT(self.inst, root)
end

function ShadowMushaBrain:OnInitializationComplete()
    if self.inst.SaveSpawnPoint ~= nil then
        self.inst:SaveSpawnPoint(true) --true: dont_overwrite
    end
end

return ShadowMushaBrain
