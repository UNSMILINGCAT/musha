local function on_player_despawned(inst)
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

local function onDeath(inst)
    if not GetGhostEnabled() then
        for k, v in pairs(inst.musha_pet) do
            if v then
                v.persists = true
                inst.musha_pet[k] = nil
            end
        end
    end
end

local TourGuide = Class(function(self, inst)
    self.inst = inst
    self.pets = {}
    inst.musha_pet = {}
    self._onpetremove = function(pet)
        local index = pet:HasTag("yamcheb") and "yamche" or pet:HasTag("Arongb") and "arong" or pet.GUID
        self:RemovePet(index)
    end
    self:Setup()
end)

function TourGuide:Setup()
    local inst = self.inst
    inst:ListenForEvent("player_despawn", on_player_despawned)
    inst:ListenForEvent("death", onDeath)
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
        data.musha_spellpower_max = inst.musha_spellpower_max
        if inst:HasTag("musha") then
            data.musha_tag = true;
        end
    end

    local oldOnPreLoad = inst.OnPreLoad
    inst.OnPreLoad = function(inst, data)
        if oldOnPreLoad then
            oldOnPreLoad(inst, data)
        end
        inst.musha_spellpower_max = data.musha_spellpower_max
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
    end
    local OldSaveForReroll = inst.SaveForReroll
    inst.SaveForReroll = function(inst)
        --mushaprint("-----SaveForReroll = inst = " .. tostring(inst))
        local data = OldSaveForReroll ~= nil and OldSaveForReroll(inst) or nil
        inst.components.tourguide:OnSave(data)
        if inst.prefab == "musha" then
            data.musha_level = inst.level
        else
            data.musha_level = inst.musha_level
        end
        if inst.prefab == "musha" or inst:HasTag("musha") then
            data.musha_tag = true;
        end
        data.musha_spellpower_max = inst.musha_spellpower_max or inst.components.spellpower and inst.components.spellpower.max
        return next(data) ~= nil and data or nil
    end
    local OldLoadForReroll = inst.LoadForReroll
    inst.LoadForReroll = function(inst, data)
        --mushaprint("-----LoadForReroll inst = " .. tostring(inst) .. " data.musha_pet = " .. tostring(data.musha_pet))
        inst.components.tourguide:OnLoad(data)
        if inst.prefab == "musha" then
            inst.level = type(data.musha_level) == "number" and data.musha_level or 0
            if inst.components.spellpower and data.musha_spellpower_max then
                inst.components.spellpower:SetMax(data.musha_spellpower_max)
            end
        else
            inst.musha_level = type(data.musha_level) == "number" and data.musha_level or 0
            inst.musha_spellpower_max = data.musha_spellpower_max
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

function TourGuide:AddPet(index, pet)
    if pet and self.inst.musha_pet[index] == nil then
        self.inst.musha_pet[index] = pet
        self.pets[index] = pet
        pet.persists = false
        self.inst:ListenForEvent("onremove", self._onpetremove, pet)
        if self.inst.components.leader then
            self.inst.components.leader:AddFollower(pet)
            if not pet:IsNearPlayer(40) then
                pet.Transform:SetPosition(self.inst:GetPosition():Get())
            end
        end
    end
end

function TourGuide:RemovePet(index)
    if self.inst.musha_pet[index] then
        local pet = self.inst.musha_pet[index]
        self.inst.musha_pet[index] = nil
        self.pets[index] = nil
        self.inst:RemoveEventCallback("onremove", self._onpetremove, pet)
        pet.persists = true
        if self.inst.components.leader ~= nil then
            self.inst.components.leader:RemoveFollower(pet)
        end
    end
end

function TourGuide:GetPet(index)
    return self.pets[index] or self.inst.musha_pet[index]
end

function TourGuide:IsPet(pet)
    for _, v in pairs(self.pets) do
        if v == pet then
            return true
        end
    end
    return false
end

function TourGuide:OnSave(data)
    local musha_pet = {}
    for k, v in pairs(self.inst.musha_pet) do
        if v then
            musha_pet[k] = v:GetSaveRecord() or nil
            if data then
                v:Remove(true)
            end
        end
    end
    if data then
        data.musha_pet = musha_pet
    end
    return { musha_pet = musha_pet }
end

function TourGuide:OnLoad(data)
    if data and data.musha_pet then
        for k, v in pairs(data.musha_pet) do
            if not self.inst.musha_pet[k] and data.musha_pet[k] then
                self:AddPet(k, SpawnSaveRecord(v) or nil)
                self.inst.musha_pet[k].components.colourtweener:StartTween({ 1, 1, 1, 1 }, 19 * FRAMES)
            end
        end
    end
end

return TourGuide