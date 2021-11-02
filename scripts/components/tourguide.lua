local TourGuide = Class(function(self, inst)
    self.inst = inst
    self:Setup()
end)

local function getFloorSpawnPoint(inst)
    local pt = Vector3(inst.Transform:GetWorldPosition())
    local theta = math.random() * 2 * PI
    --    local radius = 13
    local radius = 8
    local offset = FindWalkableOffset(pt, theta, radius, 12, true)
    if offset then
        --        local pos = pt + offset
        local pos = pt + offset
        if TheWorld.Map:IsPassableAtPoint(pos.x, pos.y, pos.z) then
            return pos
        end
    end
    return nil
end

local function on_player_despawned(inst)
    --print("-----玩家消失回调函数 inst = " .. tostring(inst))
    for k, v in pairs(inst.musha_pet) do
        if v then
            v:PushEvent("despawn")
        end
    end
end

function TourGuide:Setup()
    local inst = self.inst
    inst.musha_pet = {}
    inst:ListenForEvent("player_despawn", on_player_despawned)
    -- override inst.OnSave
    local old_OnSave = inst.OnSave
    inst.OnSave = function(inst, data)
        if old_OnSave then
            --print("-----old_OnSave")
            old_OnSave(inst, data)
        end
        --print("-----tourguide_OnSave")
        inst.components.tourguide:OnSave(inst, data)
    end

    -- oberride inst.inst.OnLoad
    local old_OnLoad = inst.OnLoad
    inst.OnLoad = function(inst, data)
        if old_OnLoad then
            --print("-----old_OnLoad")
            old_OnLoad(inst, data)
        end
        --print("-----tourguide_OnLoad")
        inst.components.tourguide:OnLoad(inst, data)
    end
end

function TourGuide:OnSave(inst, data)
    if data then
        data.musha_pet = {}
        for k, v in pairs(inst.musha_pet) do
            if v then
                --print("-----如果玩家离开游戏，保存记录，并移除实体")
                v.isremove = false
                data.musha_pet[k] = v:GetSaveRecord() or nil
                v.isremove = true
                --print("-----TourGuide:inst_OnSave inst = " .. tostring(v) .. "   " .. tostring(data.musha_pet))
            end
        end
    end
end

function TourGuide:LoadTourist(record)
    local inst = self.inst
    local tourist = SpawnSaveRecord(record) or nil
    if tourist then
        local pos = getFloorSpawnPoint(inst) or Point(inst.Transform:GetWorldPosition())
        tourist.Physics:Teleport(pos.x, pos.y, pos.z) --x,y,z
        inst.components.leader:AddFollower(tourist)
        if tourist.prefab == "arong" then
            inst.musha_pet.arong = tourist
        else
            inst.musha_pet.yamche = tourist
        end
    end
end

function TourGuide:OnLoad(inst, data)
    if data and data.tourists then
        for k, record in pairs(data.tourists) do
            inst:DoTaskInTime(0.5, function()
                self:LoadTourist(record)
            end)
        end
    end
    if data and data.musha_pet then
        for k, v in pairs(data.musha_pet) do
            --print("-----TourGuide:inst_OnLoad inst = " .. tostring(data.musha_pet[k]))
            if not inst.musha_pet[k] and data.musha_pet[k] then
                inst.musha_pet[k] = SpawnSaveRecord(v) or nil
                inst.components.leader:AddFollower(inst.musha_pet[k])
                inst.musha_pet[k].isremove = true
                inst.musha_pet[k].components.colourtweener:StartTween({ 1, 1, 1, 1 }, 19 * FRAMES)
                --print("-----TourGuide:SpawnSaveRecord inst = " .. tostring(inst.musha_pet[k]))
            end
        end
    end
end

return TourGuide