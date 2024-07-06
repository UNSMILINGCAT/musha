local MushaPetLeash = Class(function(self, inst)
    self.inst = inst

    self.petprefab = nil
    self.pets = {}
    self.maxpets = 1
    self.numpets = 0
    self.maxpetsperprefab = nil
    self.numpetsperprefab = nil

    self.onspawnfn = nil
    self.ondespawnfn = nil
    self.onpetremoved = nil

    self._onremovepet = function(pet)
        if self.pets[pet] ~= nil then
            self.pets[pet] = nil

            if self:IsPetAPrefabLimitedOne(pet.prefab) then
                self.numpetsperprefab[pet.prefab] = self.numpetsperprefab[pet.prefab] - 1
            else
                self.numpets = self.numpets - 1
            end
            if self.onpetremoved ~= nil then
                self.onpetremoved(self.inst, pet)
            end
        end
    end
end)

function MushaPetLeash:SetPetPrefab(prefab)
    self.petprefab = prefab
end

function MushaPetLeash:SetOnSpawnFn(fn)
    self.onspawnfn = fn
end

function MushaPetLeash:SetOnDespawnFn(fn)
    self.ondespawnfn = fn
end

function MushaPetLeash:SetOnRemovedFn(fn)
    self.onpetremoved = fn
end

function MushaPetLeash:SetMaxPets(num)
    self.maxpets = num
end

function MushaPetLeash:GetMaxPets()
    return self.maxpets
end

function MushaPetLeash:GetNumPets()
    return self.numpets
end

function MushaPetLeash:IsFull()
    return self.numpets >= self.maxpets
end

function MushaPetLeash:IsPetAPrefabLimitedOne(prefab)
    if self.maxpetsperprefab == nil then
        return false
    end

    return self.maxpetsperprefab[prefab] ~= nil
end

function MushaPetLeash:SetMaxPetsForPrefab(prefab, maxpets)
    self.maxpetsperprefab = self.maxpetsperprefab or {}
    self.maxpetsperprefab[prefab] = maxpets

    self.numpetsperprefab = self.numpetsperprefab or {}
    self.numpetsperprefab[prefab] = self.numpetsperprefab[prefab] or 0
end

function MushaPetLeash:GetMaxPetsForPrefab(prefab)
    if self.maxpetsperprefab == nil then
        return 0
    end

    return self.maxpetsperprefab[prefab] or 0
end

function MushaPetLeash:GetNumPetsForPrefab(prefab)
    if self.numpetsperprefab == nil then
        return 0
    end

    return self.numpetsperprefab and self.numpetsperprefab[prefab] or 0
end

function MushaPetLeash:GetPetsWithPrefab(prefab)
    if self:GetNumPetsForPrefab(prefab) == 0 then
        return nil
    end

    local pets = {}
    for k, v in pairs(self.pets) do
        if v.prefab == prefab then
            table.insert(pets, v)
        end
    end

    return pets
end

function MushaPetLeash:IsFullForPrefab(prefab)
    return self:GetNumPetsForPrefab(prefab) >= self:GetMaxPetsForPrefab(prefab)
end

function MushaPetLeash:HasPetWithTag(tag)
    for k, v in pairs(self.pets) do
        if v:HasTag(tag) then
            return true
        end
    end
    return false
end

function MushaPetLeash:GetPets()
    return self.pets
end

function MushaPetLeash:IsPet(pet)
    return self.pets[pet] ~= nil
end

local function LinkPet(self, pet, inlimbo)
    if self:IsPetAPrefabLimitedOne(pet.prefab) then
        if self:IsFullForPrefab(pet.prefab) then
            return false
        end
    else
        if self:IsFull() then
            return false
        end
    end

    pet:AddTag("musha_link_pet")
    pet:AddTag("owner_" .. self.inst.userid)
    self.pets[pet] = pet
    if self:IsPetAPrefabLimitedOne(pet.prefab) then
        self.numpetsperprefab[pet.prefab] = self.numpetsperprefab[pet.prefab] + 1
    else
        self.numpets = self.numpets + 1
    end
    self.inst:ListenForEvent("onremove", self._onremovepet, pet)
    pet.persists = false
    if not inlimbo and self.inst.components.tourguide then
        self.inst.components.tourguide:AddPet("yamche", pet)
    end
    return true
end

function MushaPetLeash:LinkPet(pet)
    return LinkPet(self, pet)
end

function MushaPetLeash:UnLinkPet(pet)
    if self.pets[pet] then
        pet:RemoveTag("musha_link_pet")
        pet:RemoveTag("owner_" .. self.inst.userid)
        self.pets[pet] = nil
        if self:IsPetAPrefabLimitedOne(pet.prefab) then
            self.numpetsperprefab[pet.prefab] = self.numpetsperprefab[pet.prefab] - 1
        else
            self.numpets = self.numpets - 1
        end
        self.inst:RemoveEventCallback("onremove", self._onremovepet, pet)
        if not (self.inst.components.tourguide and self.inst.components.tourguide:IsPet(pet)) then
            pet.persists = true
        end
        return true
    end
    return false
end

function MushaPetLeash:DespawnPet(pet)
    if self.pets[pet] ~= nil then
        if self.ondespawnfn ~= nil then
            self.ondespawnfn(self.inst, pet)
        else
            pet:Remove()
        end
    end
end

function MushaPetLeash:DespawnAllPets()
    local toremove = {}
    for k, v in pairs(self.pets) do
        table.insert(toremove, v)
    end
    for i, v in ipairs(toremove) do
        self:DespawnPet(v)
    end
end

function MushaPetLeash:OnSave()
    if next(self.pets) ~= nil then
        local data = {}
        for k, v in pairs(self.pets) do
            v.temp_save_platform_pos = true
            local saved--[[, refs]] = v:GetSaveRecord()
            v.temp_save_platform_pos = nil
            saved.musha_inlimbo = v:IsInLimbo()
            saved.musha_slot = v.components.inventoryitem and v.components.inventoryitem:GetSlotNum()
            saved.musha_equiped = v.components.equippable:IsEquipped()
            table.insert(data, saved)
        end
        return { pets = data }
    end
end

function MushaPetLeash:OnLoad(data)
    if data ~= nil and data.pets ~= nil then
        for i, v in ipairs(data.pets) do
            v.is_snapshot_save_record = self.inst.is_snapshot_user_session
            local pet = SpawnSaveRecord(v)
            v.is_snapshot_save_record = nil
            if pet ~= nil then
                LinkPet(self, pet, v.musha_inlimbo)
                if v.musha_equiped then
                    self.inst.components.inventory:Equip(pet)
                elseif v.musha_inlimbo then
                    self.inst.components.inventory:GiveItem(pet, v.musha_slot)
                end
                if self.onspawnfn ~= nil then
                    self.onspawnfn(self.inst, pet)
                end
            end
        end
        if self.inst.migrationpets ~= nil then
            for k, v in pairs(self.pets) do
                table.insert(self.inst.migrationpets, v)
            end
        end
    end
end

function MushaPetLeash:OnRemoveFromEntity()
    for k, v in pairs(self.pets) do
        self.inst:RemoveEventCallback("onremove", self._onremovepet, v)
    end
end

MushaPetLeash.OnRemoveEntity = MushaPetLeash.DespawnAllPets

return MushaPetLeash
