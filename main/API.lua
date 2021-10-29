--local SpawnPrefab = GLOBAL.SpawnPrefab
local GetTime = GLOBAL.GetTime

local require = GLOBAL.require
local Crop = require "components/crop"
local Harvestable = require "components/harvestable"
local pickable = require "components/musha_pickable"
local Stewer = require "components/stewer"
local inventory = require "components/inventory"
local cooking = require "cooking"
AddIngredientValues({ "voltgoathorn" }, { inedible = 1 }) -- applicated for new cooking.lua code
-- local function StopWatchingRain(self)
-- if self.watchingrain then
-- self.watchingrain = nil
-- self:StopWatchingWorldState("israining", OnIsRaining)
-- end
-- end

-- ACTIONS.PICKUP._fn=function(self,act)
-- if act.doer.components.inventory ~= nil and
-- act.target ~= nil and
-- act.target.components.inventoryitem ~= nil and
-- (act.target.components.inventoryitem.canbepickedup or
-- (act.target.components.inventoryitem.canbepickedupalive and not act.doer:HasTag("player"))) and
-- not (act.target:IsInLimbo() or
-- (act.target.components.burnable ~= nil and act.target.components.burnable:IsBurning()) or
-- (act.target.components.projectile ~= nil and act.target.components.projectile:IsThrown())) then

-- if act.doer.components.itemtyperestrictions ~= nil and not act.doer.components.itemtyperestrictions:IsAllowed(act.target) then
-- return false, "restriction"
-- elseif act.target.components.container ~= nil and act.target.components.container:IsOpen() and not act.target.components.container:IsOpenedBy(act.doer) then
-- return false, "inuse"
-- end

-- act.doer:PushEvent("onpickupitem", { item = act.target })

-- if act.target.components.equippable ~= nil and not act.target.components.equippable:IsRestricted(act.doer) then
-- local equip = act.doer.components.inventory:GetEquippedItem(act.target.components.equippable.equipslot)
-- if equip ~= nil and not act.target.components.inventoryitem.cangoincontainer then
-- --special case for trying to carry two backpacks
-- if equip.components.inventoryitem ~= nil and equip.components.inventoryitem.cangoincontainer then
-- --act.doer.components.inventory:SelectActiveItemFromEquipSlot(act.target.components.equippable.equipslot)
-- act.doer.components.inventory:GiveItem(act.doer.components.inventory:Unequip(act.target.components.equippable.equipslot))
-- else
-- act.doer.components.inventory:DropItem(equip)
-- end
-- act.doer.components.inventory:Equip(act.target)
-- return true
-- elseif act.doer:HasTag("player") then
-- if equip == nil or act.doer.components.inventory:GetNumSlots() <= 0 then
-- act.doer.components.inventory:Equip(act.target)
-- return true
-- elseif GetGameModeProperty("non_item_equips") then
-- act.doer.components.inventory:DropItem(equip)
-- act.doer.components.inventory:Equip(act.target)
-- return true
-- end
-- end
-- end

-- act.doer.components.inventory:GiveItem(act.target, nil, act.target:GetPosition())

-- if act.target.components.characterspecific_musha and not act.target.components.characterspecific_musha:CanPickUp(act.doer) then
-- return false, "CHARACTERSPECIFIC_MUSHA"
-- end
-- else
-- return true

-- end

-- return ACTIONS.PICKUP._fn(act)
-- end

-- AddComponentPostInit("Cookable", function(self)
-- local GetProduct = Cookable.GetProduct
-- Cookable.GetProduct = function(self, ...)
-- local prefab = nil
-- if self.product then
-- prefab = self.product
-- if type(self.product) == "function" then
-- prefab = self.product(self.inst)
-- end
-- end
-- return prefab
-- end
-- GetProduct(self)
-- end)

AddComponentPostInit("harvestable", function(self)
    local oldHarvest = self.Harvest --获取原来的

    self.Harvest = function(self, picker, ...)
        --重新定义
        if picker and picker:HasTag("yamcheb") then
            --如果是小凤凰 那么执行自己的部分

            ----这里开始是自己的部分
            if self:CanBeHarvested() then
                local produce = self.produce
                self.produce = 0

                local pos = self.inst:GetPosition()

                if self.onharvestfn ~= nil then
                    self.onharvestfn(self.inst, picker, produce)
                end

                if self.product ~= nil then
                    if picker ~= nil and picker.components.container ~= nil then
                        picker:PushEvent("harvestsomething", { object = self.inst })
                    end

                    for i = 1, produce, 1 do
                        local loot = SpawnPrefab(self.product)
                        if loot ~= nil then
                            if loot.components.inventoryitem ~= nil then
                                loot.components.inventoryitem:InheritMoisture(TheWorld.state.wetness, TheWorld.state.iswet)
                            end
                            if picker ~= nil and picker.components.container ~= nil then
                                picker.components.container:GiveItem(loot)
                            else
                                LaunchAt(loot, self.inst, nil, 1, 1)
                            end
                        end
                    end
                end
                self:StartGrowing()
                return true
            end

            --========================这里结束


        else
            return oldHarvest(self, picker, ...)   --否则就用原版的
        end
    end
end)

function CropQWQ(self)
    local oldHarvest = self.Harvest
    self.Harvest = function(self, harvester, ...)
        if harvester and harvester:HasTag("yamcheb") then
            if self.matured or self.inst:HasTag("withered") then
                local product = nil
                if self.grower ~= nil and
                        (self.grower.components.burnable ~= nil and self.grower.components.burnable:IsBurning()) or
                        (self.inst.components.burnable ~= nil and self.inst.components.burnable:IsBurning()) then
                    local temp = SpawnPrefab(self.product_prefab)
                    product = SpawnPrefab(temp.components.cookable ~= nil and temp.components.cookable.product or "seeds_cooked")
                    temp:Remove()
                else
                    product = SpawnPrefab(self.product_prefab)
                end

                if self.onharvest ~= nil then
                    self.onharvest(self.inst, product, harvester)
                end

                if product ~= nil then
                    if product.components.inventoryitem ~= nil then
                        product.components.inventoryitem:InheritMoisture(TheWorld.state.wetness, TheWorld.state.iswet)
                    end
                    if harvester ~= nil and harvester.components.container ~= nil then
                        harvester.components.container:GiveItem(product, nil, self.inst:GetPosition())
                    else
                        product.Transform:SetPosition(self.inst.Transform:GetWorldPosition())
                    end
                    ProfileStatsAdd("grown_" .. product.prefab)
                end

                self.matured = false
                self.growthpercent = 0
                self.product_prefab = nil

                if self.grower ~= nil and self.grower:IsValid() and self.grower.components.grower ~= nil then
                    self.grower.components.grower:RemoveCrop(self.inst)
                    self.grower = nil
                else
                    self.inst:Remove()
                end

                return true, product
            end

        else

            return oldHarvest(self, harvester, ...)
        end
    end
end
--AddComponentPostInit("crop",CropQWQ)

function DryerQAQ(self)
    local olddryerHarvest = self.Harvest
    self.Harvest = function(self, harvester, ...)
        if harvester and harvester:HasTag("yamcheb") then
            if not self:IsDone() or harvester == nil or harvester.components.container == nil then
                return false
            end

            local loot = SpawnPrefab(self.product)
            if loot ~= nil then
                if loot.components.perishable ~= nil then
                    loot.components.perishable:SetPercent(self:GetTimeToSpoil() / TUNING.PERISH_PRESERVED)
                    loot.components.perishable:StartPerishing()
                end
                if loot.components.inventoryitem ~= nil and not self.protectedfromrain then
                    loot.components.inventoryitem:InheritMoisture(TheWorld.state.wetness, TheWorld.state.iswet)
                end
                harvester.components.container:GiveItem(loot)
            end

            self.ingredient = nil
            self.buildfile = nil
            self.product = nil
            self.foodtype = nil
            self.remainingtime = nil
            self.tasktotime = nil
            if self.task ~= nil then
                self.task:Cancel()
                self.task = nil
            end
            --StopWatchingRain(self)

            if self.onharvest ~= nil then
                self.onharvest(self.inst)
            end
            return true
        else
            return olddryerHarvest(self, harvester, ...)
        end
    end
end

AddComponentPostInit("dryer", DryerQAQ)  --不可以收肉架 因为里面有个事件 取消不了



function StewerQVQ(self)
    local oldStewerHarvest = self.Harvest
    self.Harvest = function(self, harvester, ...)
        if harvester and harvester:HasTag("yamcheb") then
            if self.done then
                if self.onharvest ~= nil then
                    self.onharvest(self.inst)
                end
                if self.product ~= nil then
                    local loot = SpawnPrefab(self.product)
                    if loot ~= nil then
                        local recipe = cooking.GetRecipe(self.inst.prefab, self.product)
                        local stacksize = recipe and recipe.stacksize or 1
                        if stacksize > 1 then
                            loot.components.stackable:SetStackSize(stacksize)
                        end

                        if self.spoiltime ~= nil and loot.components.perishable ~= nil then
                            local spoilpercent = self:GetTimeToSpoil() / self.spoiltime
                            loot.components.perishable:SetPercent(self.product_spoilage * spoilpercent)
                            loot.components.perishable:StartPerishing()
                        end
                        if harvester ~= nil and harvester.components.container ~= nil then
                            harvester.components.container:GiveItem(loot)
                        else
                            LaunchAt(loot, self.inst, nil, 1, 1)
                        end
                    end
                    self.product = nil
                end

                if self.task ~= nil then
                    self.task:Cancel()
                    self.task = nil
                end
                self.targettime = nil
                self.done = nil
                self.spoiltime = nil
                self.product_spoilage = nil

                if self.inst.components.container ~= nil then
                    self.inst.components.container.canbeopened = true
                end

                return true
            end
        else
            return oldStewerHarvest(self, harvester, ...)
        end
    end
end
AddComponentPostInit("stewer", StewerQVQ)



-- --拾取组件  太长不看了
ACTIONS.PICKUP.fn = function(act)
    if not act.doer:HasTag("yamcheb") then
        if act.doer.components.inventory ~= nil and
                act.target ~= nil and
                act.target.components.inventoryitem ~= nil and
                (act.target.components.inventoryitem.canbepickedup or
                        (act.target.components.inventoryitem.canbepickedupalive and not act.doer:HasTag("player"))) and
                not (act.target:IsInLimbo() or
                        (act.target.components.burnable ~= nil and act.target.components.burnable:IsBurning()) or
                        (act.target.components.projectile ~= nil and act.target.components.projectile:IsThrown())) then

            if act.doer.components.itemtyperestrictions ~= nil and not act.doer.components.itemtyperestrictions:IsAllowed(act.target) then
                return false, "restriction"
            elseif act.target.components.container ~= nil and act.target.components.container:IsOpen() and not act.target.components.container:IsOpenedBy(act.doer) then
                return false, "inuse"
            end

            act.doer:PushEvent("onpickupitem", { item = act.target })

            if act.target.components.equippable ~= nil and not act.target.components.equippable:IsRestricted(act.doer) then
                local equip = act.doer.components.inventory:GetEquippedItem(act.target.components.equippable.equipslot)
                if equip ~= nil and not act.target.components.inventoryitem.cangoincontainer then
                    --special case for trying to carry two backpacks
                    if equip.components.inventoryitem ~= nil and equip.components.inventoryitem.cangoincontainer then
                        --act.doer.components.inventory:SelectActiveItemFromEquipSlot(act.target.components.equippable.equipslot)
                        act.doer.components.inventory:GiveItem(act.doer.components.inventory:Unequip(act.target.components.equippable.equipslot))
                    else
                        act.doer.components.inventory:DropItem(equip)
                    end
                    act.doer.components.inventory:Equip(act.target)
                    return true
                elseif act.doer:HasTag("player") then
                    if equip == nil or act.doer.components.inventory:GetNumSlots() <= 0 then
                        act.doer.components.inventory:Equip(act.target)
                        return true
                    elseif GetGameModeProperty("non_item_equips") then
                        act.doer.components.inventory:DropItem(equip)
                        act.doer.components.inventory:Equip(act.target)
                        return true
                    end
                end
            end

            act.doer.components.inventory:GiveItem(act.target, nil, act.target:GetPosition())
            return true
        end
    elseif act.doer:HasTag("yamcheb") then
        if act.doer.components.container ~= nil and
                act.target ~= nil and
                act.target.components.inventoryitem ~= nil and
                (act.target.components.inventoryitem.canbepickedup or
                        (act.target.components.inventoryitem.canbepickedupalive and not act.doer:HasTag("player"))) and
                not (act.target:IsInLimbo() or
                        (act.target.components.burnable ~= nil and act.target.components.burnable:IsBurning()) or
                        (act.target.components.projectile ~= nil and act.target.components.projectile:IsThrown())) then

            if act.doer.components.itemtyperestrictions ~= nil and not act.doer.components.itemtyperestrictions:IsAllowed(act.target) then
                return false, "restriction"
            elseif act.target.components.container ~= nil and act.target.components.container:IsOpen() and not act.target.components.container:IsOpenedBy(act.doer) then
                return false, "inuse"
            end

            act.doer:PushEvent("onpickupitem", { item = act.target })

            act.doer.components.container:GiveItem(act.target, nil, act.target:GetPosition())
            --picker.components.container:GiveItem(loot, nil, self.inst:GetPosition())

            return true

        end
    end
end

function new_pickable_Pick(self)
    local oldPick = self.Pick
    self.Pick = function(self, picker)
        if picker and picker:HasTag("yamcheb") then
            return pickable.Pick(self, picker)
        else
            return oldPick(self, picker)
        end
    end
end
AddComponentPostInit("pickable", new_pickable_Pick)

function new_rider(self)
    --print("-----musha_new_rider self = " .. tostring(self))
    --print("------self.SetSaddle = " .. tostring(oldSetSaddle))
    self.inst.replica.rider.SetSaddle = function(self, saddle)
        --print("-----musha_SetSaddle")
        if self.classified ~= nil and saddle ~= self.classified.ridersaddle:value() then
            local old = self.classified.ridersaddle:value()
            if old ~= nil then
                assert(not old.components.inventoryitem:IsHeld())
                if old.components.inventoryitem ~= nil then
                    old.replica.inventoryitem:SetOwner(nil)
                else
                    old.Network:SetClassifiedTarget(nil)
                end
            end
            if saddle ~= nil then
                assert(not saddle.components.inventoryitem:IsHeld())
                if saddle.components.inventoryitem ~= nil and saddle.replica.inventoryitem ~= nil then
                    saddle.replica.inventoryitem:SetOwner(self.inst)
                else
                    saddle.Network:SetClassifiedTarget(self.inst)
                end
            end
            self.classified.ridersaddle:set(saddle)
        end
    end
end
AddComponentPostInit("rider", new_rider)

--AddComponentPostInit("drownable",)
