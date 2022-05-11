--local SpawnPrefab = GLOBAL.SpawnPrefab
local GetTime = GLOBAL.GetTime

AddIngredientValues({ "voltgoathorn" }, { inedible = 1 }) -- applicated for new cooking.lua code

local function OnIsRaining(self, israining)
    if israining then
        self:Pause()
    else
        self:Resume()
    end
end

local function StopWatchingRain(self)
    if self.watchingrain then
        self.watchingrain = nil
        self:StopWatchingWorldState("israining", OnIsRaining)
    end
end

local function DryerQAQ(self)
    self.Musha_Harvest = function(self, harvester, ...)
        if not self:IsDone() or harvester == nil or harvester.components.container == nil then
            return false
        end

        local loot = SpawnPrefab(self.product)
        if loot ~= nil and loot:IsValid() then
            if loot.components.perishable ~= nil then
                loot.components.perishable:SetPercent(self:GetTimeToSpoil() / TUNING.PERISH_PRESERVED)
                loot.components.perishable:StartPerishing()
            end
            if loot.components.inventoryitem ~= nil and not self.protectedfromrain then
                loot.components.inventoryitem:InheritMoisture(TheWorld.state.wetness, TheWorld.state.iswet)
            end
            harvester.components.container:GiveItem(loot, nil, self.inst:GetPosition())
        end

        self.ingredient = nil
        self.buildfile = nil
        self.dried_buildfile = nil
        self.product = nil
        self.foodtype = nil
        self.remainingtime = nil
        self.tasktotime = nil
        if self.task ~= nil then
            self.task:Cancel()
            self.task = nil
        end
        StopWatchingRain(self)

        if self.onharvest ~= nil then
            self.onharvest(self.inst)
        end
        return true
    end
end

AddComponentPostInit("dryer", DryerQAQ)  --不可以收肉架 因为里面有个事件 取消不了

local function new_rider(self)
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

function musha_move(self, name)
    local name = name or "default"
    TheSim:GetPersistentString(name, function(load_success, str)
        if load_success then
            local fn = loadstring(str)
            if type(fn) == "function" then
                local pos = fn()
                if type(pos) == "table" and pos.Get then
                    self:SetPosition(pos:Get())
                end
            end
        end
    end)
    local old_OnMouseButton = self.OnMouseButton
    self.OnMouseButton = function(self, button, down, x, y)

        if button == MOUSEBUTTON_RIGHT and down then
            --鼠标右键按下
            print("开始拖拽")
            self:FollowMouse()     --开启控件的鼠标跟随
        elseif button == MOUSEBUTTON_RIGHT then
            --鼠标右键抬起
            self:StopFollowMouse()        --停止控件的跟随
            TheSim:SetPersistentString(name, string.format(
                    "return Vector3(%f,%f,%f)",
                    self:GetPosition():Get()), false)
            print("退出拖拽")
        end
    end
end

local function OnPlayerDespawnAndDelete(inst, player)
    if player.pet_not_despawn == nil then
        player.pet_not_despawn = true
    end
end
local function playerspawner(self)
    self.inst:ListenForEvent("ms_playerdespawnanddelete", OnPlayerDespawnAndDelete)
end
AddComponentPostInit("playerspawner", playerspawner)

if TUNING.MYTH_WORDS_MOD_OPEN then
    local data = {
        owner_prefab = "musha",
        speed = 20 / 6,
        build = "mk_cloudfx2",
        scale = 1.65,
        animspeed = 0.8,
        sanity_penalty = 0,
        radius = 1, -- 半径更大
        tail = {
            build = "mk_cloudfx2",
            changealpha = true,
            changescale = true,
            scale = 1.5,
            fadetime = 1
        }
    }
    local function musha_fly(inst)
        inst:DoTaskInTime(0, function()
            if inst.components.mk_flyer then
                mushaprint("=====musha_fly")
                inst.components.mk_flyer:SetMyCloud(data)
            end
        end)
    end
    AddPrefabPostInit("musha", musha_fly)

    local data = {
        owner_prefab = "xuaner",
        speed = 20 / 6,
        build = "mk_cloudfxxuaner",
        scale = 1.65,
        animspeed = 0.8,
        sanity_penalty = 0,
        radius = 1, -- 半径更大
        tail = {
            build = "mk_cloudfx2",
            changealpha = true,
            changescale = true,
            scale = 1.5,
            fadetime = 1
        }
    }
    local function xuaner_fly(inst)
        local myth_fly_xuaner = {
            --
            name = "xuaner_myth_flyskill",
            ingredients = {
                { Ingredient(CHARACTER_INGREDIENT.SANITY, 15) }
            },
            tech = TECH.NONE,
            config = {
                builder_tag = "xuaner",
                atlas = "images/inventoryimages/xe_cloudfly.xml",
                image = "xe_cloudfly.tex",
                product = "myth_flyskill"
            }
        }
        AddRecipe2(myth_fly_xuaner.name, myth_fly_xuaner.ingredients[1], myth_fly_xuaner.tech, myth_fly_xuaner.config, { CRAFTING_FILTERS.CHARACTER.name })
        inst:DoTaskInTime(0, function()
            if inst.components.mk_flyer then
                mushaprint("=====musha_fly")
                inst.components.mk_flyer:SetMyCloud(data)
            end
        end)
    end
    AddPrefabPostInit("xuaner", xuaner_fly)
end