local TourGuide = Class(function(self, inst)
    self.inst = inst
    self:Setup()
end)

local function on_player_despawned(inst)
    --print("-----玩家消失回调函数 inst = " .. tostring(inst))
    for k, v in pairs(inst.musha_pet) do
        if v then
            if inst.pet_not_despawn then
                v.persists = true
            else
                v:PushEvent("despawn")
            end
        end
    end
end

function TourGuide:Setup()
    local inst = self.inst
    inst.musha_pet = {}
    inst:ListenForEvent("player_despawn", on_player_despawned)
    inst:AddComponent("sharekilled")
    -- override inst.OnSave
    local old_OnSave = inst.OnSave
    inst.OnSave = function(inst, data)
        if old_OnSave then
            old_OnSave(inst, data)
        end
        if inst.musha_level then
            data.musha_level = inst.musha_level
        end
        if inst:HasTag("musha") then
            data.musha_tag = true;
        end
        inst.components.tourguide:OnSave(inst, data)
    end

    local oldOnPreLoad = inst.OnPreLoad
    inst.OnPreLoad = function(inst, data)
        if oldOnPreLoad then
            oldOnPreLoad(inst, data)
        end
        if data.musha_tag then
            inst:AddTag("musha")
        end
    end
    -- oberride inst.inst.OnLoad
    local old_OnLoad = inst.OnLoad
    inst.OnLoad = function(inst, data)
        if old_OnLoad then
            old_OnLoad(inst, data)
        end
        if data.musha_level then
            inst.musha_level = data.musha_level
        end
        inst.components.tourguide:OnLoad(inst, data)
    end
    local OldSaveForReroll = inst.SaveForReroll
    inst.SaveForReroll = function(inst)
        mushaprint("-----SaveForReroll = inst = " .. tostring(inst))
        local data = OldSaveForReroll ~= nil and OldSaveForReroll(inst) or nil
        inst.components.tourguide:OnSave(inst, data)
        if inst.prefab == "musha" then
            data.musha_level = inst.level
        else
            data.musha_level = inst.musha_level
        end
        if inst.prefab == "musha" or inst:HasTag("musha") then
            data.musha_tag = true;
        end
        if next(data.musha_pet) ~= nil then
            inst.pet_not_despawn = false
        end
        return next(data) ~= nil and data or nil
    end
    local OldLoadForReroll = inst.LoadForReroll
    inst.LoadForReroll = function(inst, data)
        mushaprint("-----LoadForReroll inst = " .. tostring(inst) .. " data.musha_pet = " .. tostring(data.musha_pet))
        inst.components.tourguide:OnLoad(inst, data)
        if inst.prefab == "musha" then
            inst.level = type(data.musha_level) == "number" and data.musha_level or 0
        else
            inst.musha_level = type(data.musha_level) == "number" and data.musha_level or 0
        end
        if inst.level and inst.musha_levelexp and type(inst.musha_levelexp) == "function" then
            inst.musha_levelexp(inst)
        end
        if data.musha_tag then
            inst:AddTag("musha")
        end
        OldLoadForReroll(inst, data)
    end
end

function TourGuide:OnSave(inst, data)
    if data then
        data.musha_pet = {}
        for k, v in pairs(inst.musha_pet) do
            if v then
                data.musha_pet[k] = v:GetSaveRecord() or nil
            end
        end
    end
end

function TourGuide:OnLoad(inst, data)
    if data and data.musha_pet then
        for k, v in pairs(data.musha_pet) do
            if not inst.musha_pet[k] and data.musha_pet[k] then
                inst.musha_pet[k] = SpawnSaveRecord(v) or nil
                inst.components.leader:AddFollower(inst.musha_pet[k])
                inst.musha_pet[k].persists = false
                inst.musha_pet[k].components.colourtweener:StartTween({ 1, 1, 1, 1 }, 19 * FRAMES)
            end
        end
    end
end

return TourGuide