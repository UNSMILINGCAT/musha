local function OnRegen(inst)
    inst.components.pickable:Regen()
end

local function MushaPick(self, picker)
    if self.canbepicked and self.caninteractwith then
        if self.transplanted and self.cycles_left ~= nil then
            self.cycles_left = math.max(0, self.cycles_left - 1)
        end

        if self.protected_cycles ~= nil then
            self.protected_cycles = self.protected_cycles - 1
            if self.protected_cycles <= 0 then
                self.protected_cycles = nil
                if self.inst.components.witherable ~= nil then
                    self.inst.components.witherable:Enable(true)
                end
            end
        end

        local loot = nil
        if picker ~= nil and (picker.components.inventory ~= nil or picker.components.container ~= nil) and (self.product ~= nil or self.use_lootdropper_for_product ~= nil) then
            if self.droppicked and self.inst.components.lootdropper ~= nil then
                local pt = self.inst:GetPosition()
                pt.y = pt.y + (self.dropheight or 0)
                if self.use_lootdropper_for_product then
                    self.inst.components.lootdropper:DropLoot(pt)
                else
                    local num = self.numtoharvest or 1
                    for i = 1, num do
                        self.inst.components.lootdropper:SpawnLootPrefab(self.product, pt)
                    end
                end
            else
                if self.use_lootdropper_for_product then
                    loot = {}
                    for _, prefab in ipairs(self.inst.components.lootdropper:GenerateLoot()) do
                        table.insert(loot, self.inst.components.lootdropper:SpawnLootPrefab(prefab))
                    end
                    if not IsTableEmpty(loot) then
                        picker:PushEvent("picksomething", { object = self.inst, loot = loot })
                    end
                    for i, item in ipairs(loot) do
                        if item.components.inventoryitem ~= nil and item:IsValid() then
                            local inv = picker.components.inventory or picker.components.container
                            if inv then
                                inv:GiveItem(item, nil, self.inst:GetPosition())
                            end
                        end
                    end
                else
                    loot = SpawnPrefab(self.product)
                    if loot ~= nil then
                        if loot.components.inventoryitem ~= nil then
                            loot.components.inventoryitem:InheritMoisture(TheWorld.state.wetness, TheWorld.state.iswet)
                        end
                        if self.numtoharvest > 1 and loot.components.stackable ~= nil then
                            loot.components.stackable:SetStackSize(self.numtoharvest)
                        end
                        picker:PushEvent("picksomething", { object = self.inst, loot = loot })
                        local inv = picker.components.inventory or picker.components.container
                        if inv then
                            inv:GiveItem(loot, nil, self.inst:GetPosition())
                        end
                    end
                end
            end
        end

        if self.onpickedfn ~= nil then
            self.onpickedfn(self.inst, picker, loot)
        end

        self.canbepicked = false

        if self.baseregentime ~= nil and not (self.paused or self:IsBarren() or self.inst:HasTag("withered")) then
            if TheWorld.state.isspring then
                self.regentime = self.baseregentime * TUNING.SPRING_GROWTH_MODIFIER
            end

            if not self.useexternaltimer then
                if self.task ~= nil then
                    self.task:Cancel()
                end
                self.task = self.inst:DoTaskInTime(self.regentime, OnRegen)
                self.targettime = GetTime() + self.regentime
            else
                self.stopregentimer(self.inst)
                self.startregentimer(self.inst, self.regentime)
            end
        end

        self.inst:PushEvent("picked", { picker = picker, loot = loot, plant = self.inst })

        if self.remove_when_picked then
            self.inst:Remove()
        end

        return true
    end
end
return MushaPick