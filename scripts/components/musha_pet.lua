local function ms_playerreroll(inst)
    mushaprint("=====ms_playerreroll player = " .. tostring(inst))
    inst.musha_ms_playerreroll = true
    --player.components.musha_tourguide:RemovePet("yamche")
    --player.components.musha_tourguide:RemovePet("arong")
end

local function on_player_despawned(inst)
    mushaprint("=====player_despawn inst = ", inst)
    for _, v in pairs(inst.components.musha_pet.pets) do
        if inst.musha_ms_playerreroll then
            v.persists = true
        else
            v:PushEvent("player_despawn")
            v:DoTaskInTime(13 * FRAMES, function()
                v:Remove(true)
            end)
        end
    end
end

local Musha_Pet = Class(function(self, inst)
    self.inst = inst
    self.pets = {}
    self._onpetremove = function(follower)
        local index = follower:HasTag("yamcheb") and "yamche" or follower:HasTag("Arongb") and "arong" or follower.GUID
        self:RemovePet(index)
    end
    self:Setup()
end)

function Musha_Pet:OnRemoveFromEntity()
    self.inst:RemoveEventCallback("ms_playerreroll", ms_playerreroll)
end

function Musha_Pet:Setup()
    local inst = self.inst
    inst:ListenForEvent("ms_playerreroll", ms_playerreroll)
    inst:ListenForEvent("player_despawn", on_player_despawned)
end

function Musha_Pet:AddPet(index, pet)
    if type(pet) == "table" and index and self.pets[index] == nil then
        mushaprint("=====AddPet index = ", index, " pet = ", pet)
        self.pets[index] = pet
        pet.persists = false
        self.inst:ListenForEvent("onremove", self._onpetremove, pet)
    end
end

function Musha_Pet:RemovePet(index)
    if self.pets[index] then
        mushaprint("=====RemovePet index = ", index, " pet = ", self.pets[index])
        self.inst:RemoveEventCallback("onremove", self._onpetremove, self.pets[index])
        self.pets[index].persists = true
        self.pets[index] = nil
    end
end

function Musha_Pet:OnSave(data)
    local musha_pet = {}
    for k, v in pairs(self.pets) do
        if v then
            musha_pet[k] = v:GetSaveRecord() or nil
            if data then
                v:Remove(true)
            end
            mushaprint("=====Musha_TourGuide:OnSave k = ", k, " pet = ", v)
        end
    end
    if data then
        data.musha_pet = musha_pet
    end
    return { musha_pet = musha_pet }
end

function Musha_Pet:OnLoad(data)
    if data then
        for k, v in pairs(data.musha_pet) do
            if v then
                local pet = SpawnSaveRecord(v)
                mushaprint("=====Musha_TourGuide:OnLoad k = ", k, " pet = ", pet)
                if self.inst.components.leader then
                    self.inst.components.leader:AddFollower(pet)
                    if k == "yamche" or k == "arong" then
                        self:AddPet(k, pet)
                    end
                end
                if pet.components.colourtweener then
                    pet.components.colourtweener:StartTween({ 1, 1, 1, 1 }, 19 * FRAMES)
                end
            end
        end
    end
end

return Musha_Pet