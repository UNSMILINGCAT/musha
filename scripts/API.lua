local fns = {}

AddIngredientValues({ "voltgoathorn" }, { inedible = 1 }) -- applicated for new cooking.lua code

function musha_move(btn, name)
    name = name or "default"
    TheSim:GetPersistentString(name, function(load_success, str)
        if load_success then
            local fn = loadstring(str)
            if type(fn) == "function" then
                local pos = fn()
                if type(pos) == "table" and pos.Get then
                    btn:SetPosition(pos:Get())
                end
            end
        end
    end)
    btn.OnMouseButton = function(self, button, down)

        if button == MOUSEBUTTON_RIGHT and down then
            --鼠标右键按下
            self:FollowMouse()     --开启控件的鼠标跟随
        elseif button == MOUSEBUTTON_RIGHT then
            --鼠标右键抬起
            self:StopFollowMouse()        --停止控件的跟随
            TheSim:SetPersistentString(name, string.format(
                    "return Vector3(%f,%f,%f)",
                    self:GetPosition():Get()), false)
        end
    end
end

local function OnPlayerDespawnAndDelete(_, player)
    mushaprint("=====ms_playerdespawnanddelete player = " .. tostring(player))
    player.pet_not_despawn = true
end
local function playerspawner(self)
    self.inst:ListenForEvent("ms_playerdespawnanddelete", OnPlayerDespawnAndDelete)
end
AddComponentPostInit("playerspawner", playerspawner)

if TUNING.MYTH_WORDS_MOD_OPEN then
    local myCloudData = {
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
                inst.components.mk_flyer:SetMyCloud(myCloudData)
            end
            if inst.components.builder then
                if inst.components.builder:KnowsRecipe("myth_flyskill") then
                    inst.components.builder:UnlockRecipe("musha_myth_flyskill")
                end
            end
        end)

        inst:ListenForEvent("unlockrecipe", function(_, data)
            if data and data.recipe and data.recipe == "myth_flyskill" then
                inst.components.builder:UnlockRecipe("musha_myth_flyskill")
            end
        end)
    end
    AddPrefabPostInit("musha", musha_fly)
end
local function musha_console(self)
    local old_Run = self.Run
    self.Run = function()
        local is_valid_time_to_use_remote = TheNet:GetIsClient() and (TheNet:GetIsServerAdmin() or IsConsole())
        local fnstr = self.console_edit:GetString()
        old_Run(self)
        if not is_valid_time_to_use_remote and string.find(fnstr, "m_") == 1 then
            local fn_arg = string.match(fnstr, "m_%a+%(\"([%a_%d]-)\"%)")
            local fn_str = string.match(fnstr, "(m_%a+)%(")
            if fnstr ~= nil then
                SendModRPCToServer(MOD_RPC.musha_consoleCommands[fn_str], fn_arg)
            end
        end
    end
end
AddClassPostConstruct("screens/consolescreen", musha_console)

local function alterGuardianHatEquipped(inst)
    local old_OnActivated = inst.OnActivated
    inst.OnActivated = function(self, owner, is_front)
        old_OnActivated(self, owner, is_front)
        if owner.prefab == "musha_yamche" then
            inst.Follower:FollowSymbol(owner.GUID, "head", 0, 0, 0) -- "swap_hat"
        end
    end
end
AddPrefabPostInit("alterguardian_hat_equipped", alterGuardianHatEquipped)

local function playercontroller(self)
    local old_GetMapActions = self.GetMapActions
    function self:GetMapActions(position)
        local LMBaction, RMBaction = old_GetMapActions(self, position)
        local inventory = self.inst.components.inventory or self.inst.replica.inventory
        if inventory and inventory:EquipHasTag("musha_portal") then
            local act = BufferedAction(self.inst, nil, ACTIONS.MUSHA_PORTAL)
            RMBaction = self:RemapMapAction(act, position)
            return LMBaction, RMBaction
        end
        return LMBaction, RMBaction
    end
    local old_OnMapAction = self.OnMapAction
    function self:OnMapAction(actioncode, position)
        old_OnMapAction(self, actioncode, position)
        local act = MOD_ACTIONS_BY_ACTION_CODE[STRINGS.MUSHA_MODNAME][actioncode]
        if act == nil or not act.map_action then
            return
        end
        if self.ismastersim then
            local LMBaction, RMBaction = self:GetMapActions(position)
            if act.rmb then
                if RMBaction then
                    self.locomotor:PushAction(RMBaction, true)
                end
            else
                if LMBaction then
                    self.locomotor:PushAction(LMBaction, true)
                end
            end
        elseif self.locomotor == nil and not self.inst.musha_portal then
            self.inst.musha_portal = true
            if self.inst.musha_task_portal == nil then
                self.inst.musha_task_portal = self.inst:DoTaskInTime(9, function()
                    self.inst.musha_portal = false
                    self.inst.musha_task_portal = nil
                end)
            end
            SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z)
        elseif self:CanLocomote() then
            local _, RMBaction = self:GetMapActions(position)
            RMBaction.preview_cb = function()
                SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z)
            end
            self.locomotor:PreviewAction(RMBaction, true)
        end
    end
end
AddComponentPostInit("playercontroller", playercontroller)

local GARDENING_CANT_TAGS = { "pickable", "stump", "withered", "barren", "INLIMBO" }

local function MaximizePlant(inst)
    if inst.components.farmplantstress ~= nil then
        if inst.components.farmplanttendable then
            inst.components.farmplanttendable:TendTo()
        end
        inst.magic_tending = true
        local _x, _y, _z = inst.Transform:GetWorldPosition()
        local x, y = TheWorld.Map:GetTileCoordsAtPoint(_x, _y, _z)

        local nutrient_consumption = inst.plant_def.nutrient_consumption
        TheWorld.components.farming_manager:AddTileNutrients(x, y, nutrient_consumption[1] * 6, nutrient_consumption[2] * 6, nutrient_consumption[3] * 6)
    end
end

local function RepeatMagicGrowth(inst)
    inst._magicgrowthtask = nil
    if inst.components.growable ~= nil then
        fns.domagicgrowthfn(inst)
    end
end

function fns.domagicgrowthfn(inst)
    if inst._magicgrowthtask ~= nil then
        inst._magicgrowthtask:Cancel()
        inst._magicgrowthtask = nil
    end

    if inst.magic_growth_delay ~= nil then
        inst:AddTag("magicgrowth")
        inst._magicgrowthtask = inst:DoTaskInTime(inst.magic_growth_delay, RepeatMagicGrowth)
        inst.magic_growth_delay = nil
        return true
    end

    if inst.components.burnable == nil or not inst.components.burnable:IsBurning() then
        --try resume for magic growth
        --night task will auto pause it again after
        inst.components.growable:Resume()
    end

    if inst.components.growable:IsGrowing() then

        if inst.components.farmsoildrinker ~= nil then
            local remaining_time = inst.components.growable.targettime - GetTime()
            local drink = remaining_time * inst.components.farmsoildrinker:GetMoistureRate()

            local x, y, z = inst.Transform:GetWorldPosition()
            TheWorld.components.farming_manager:AddSoilMoistureAtPoint(x, y, z, drink)
        end

        local magic_tending = inst.magic_tending

        inst.components.growable:DoGrowth()
        if inst.grew_into ~= nil then
            inst = inst.grew_into
        end
        if magic_tending and inst.components.farmplanttendable then
            inst.components.farmplanttendable:TendTo()
            inst.magic_tending = true
        end

        if inst.components.pickable == nil then
            inst:AddTag("magicgrowth")
            inst._magicgrowthtask = inst:DoTaskInTime(3 + math.random(), RepeatMagicGrowth)    -- we need a new function so that seeds grow into a weeds, it will call the right function
        else
            inst:RemoveTag("magicgrowth")
            inst.magic_tending = nil
        end

        return true
    end

    inst:RemoveTag("magicgrowth")
    inst.magic_tending = nil
    return false
end

local function trygrowth(inst, maximize)
    if not inst:IsValid()
            or inst:IsInLimbo()
            or (inst.components.witherable ~= nil and inst.components.witherable:IsWithered()) then

        return false
    end

    if inst:HasTag("leif") then
        inst.components.sleeper:GoToSleep(1000)
        return true
    end

    if maximize then
        MaximizePlant(inst)
    end

    if inst.components.growable ~= nil then
        -- If we're a tree and not a stump, or we've explicitly allowed magic growth, do the growth.
        if inst.components.growable.magicgrowable or ((inst:HasTag("tree") or inst:HasTag("winter_tree")) and not inst:HasTag("stump")) then
            if inst.components.simplemagicgrower ~= nil then
                inst.components.simplemagicgrower:StartGrowing()
                return true
            elseif inst.components.growable.domagicgrowthfn ~= nil then
                -- The upgraded horticulture book has a delayed start to make sure the plants get tended to first
                inst.magic_growth_delay = maximize and 2 or nil
                if inst.plant_def then
                    fns.domagicgrowthfn(inst)
                else
                    inst.components.growable:DoMagicGrowth()
                end
                return true
            else
                return inst.components.growable:DoGrowth()
            end
        end
    end

    if inst.components.pickable ~= nil then
        if inst.components.pickable:CanBePicked() and inst.components.pickable.caninteractwith then
            return false
        end
        if inst.components.pickable:FinishGrowing() then
            inst.components.pickable:ConsumeCycles(1) -- magic grow is hard on plants
            return true
        end
    end

    if inst.components.crop ~= nil and (inst.components.crop.rate or 0) > 0 then
        if inst.components.crop:DoGrow(1 / inst.components.crop.rate, true) then
            return true
        end
    end

    if inst.components.harvestable ~= nil and inst.components.harvestable:CanBeHarvested() and inst:HasTag("mushroom_farm") then
        if inst.components.harvestable:IsMagicGrowable() then
            inst.components.harvestable:DoMagicGrowth()
            return true
        else
            if inst.components.harvestable:Grow() then
                return true
            end
        end

    end

    return false
end

local function onread(_, reader)
    local x, y, z = reader.Transform:GetWorldPosition()
    local range = 30
    local ents = TheSim:FindEntities(x, y, z, range, nil, GARDENING_CANT_TAGS)
    if #ents > 0 then
        trygrowth(table.remove(ents, math.random(#ents)), true)
        if #ents > 0 then
            local timevar = 1 - 1 / (#ents + 1)
            for _, v in ipairs(ents) do
                v:DoTaskInTime(timevar * math.random(), trygrowth, true)
            end
        end
    end
    return true
end

local function book_gardening(inst)
    if inst.components.book ~= nil then
        inst.components.book:SetOnRead(onread)
    end
end
AddPrefabPostInit("book_gardening", book_gardening)

local function cookable(self)
    function self:GetProduct()
        local prefab
        if self.product then
            prefab = self.product
            if type(self.product) == "function" then
                prefab = self.product(self.inst)
            end
        end
        return prefab
    end
end
AddComponentPostInit("cookable", cookable)

local function get_beefalo(inst)
    for beef, v in pairs(inst.components.leader.followers) do
        if v and beef and beef.prefab == "arong" then
            return beef
        end
    end

    return nil
end
local function mushaPostInit(inst)
    if not TheWorld.ismastersim then
        return inst
    end

    if inst.GetBeefalo == nil then
        inst.GetBeefalo = get_beefalo
    end
end
AddPrefabPostInit("musha", mushaPostInit)

local function reskin_tool(inst)
    if inst.components.spellcaster then
        local old_spell = inst.components.spellcaster.spell
        inst.components.spellcaster:SetSpellFn(function(tool, target, pos)
            if target and target:IsValid() and tool:IsValid() and tool.parent and tool.parent:IsValid() and tool.parent:HasTag("legion_reskin") and target.components.skinedlegion then
                local fx_prefab = "explode_reskin"
                local skin_fx = SKIN_FX_PREFAB[tool:GetSkinName()]
                if skin_fx ~= nil and skin_fx[1] ~= nil then
                    fx_prefab = skin_fx[1]
                end

                local fx = SpawnPrefab(fx_prefab)

                local fx_info = {}

                local scale_override = fx_info.scale or 1
                fx.Transform:SetScale(scale_override, scale_override, scale_override)

                local fx_pos_x, fx_pos_y, fx_pos_z = target.Transform:GetWorldPosition()
                fx_pos_y = fx_pos_y + (fx_info.offset or 0)
                fx.Transform:SetPosition(fx_pos_x, fx_pos_y, fx_pos_z)

                tool:DoTaskInTime(0, function()

                    local prefab_to_skin = target.prefab

                    if target:IsValid() and tool:IsValid() and tool.parent and tool.parent:IsValid() then
                        local curr_skin = target.skinname
                        local cached_skin = tool._cached_reskinname[prefab_to_skin]
                        local search_for_skin = cached_skin ~= nil --also check if it's owned
                        if curr_skin == cached_skin then
                            local new_reskinname

                            if PREFAB_SKINS[prefab_to_skin] ~= nil then
                                for _, item_type in pairs(PREFAB_SKINS[prefab_to_skin]) do
                                    if search_for_skin then
                                        if cached_skin == item_type then
                                            search_for_skin = false
                                        end
                                    else
                                        new_reskinname = item_type
                                        break
                                    end
                                end
                            end
                            tool._cached_reskinname[prefab_to_skin] = new_reskinname
                            cached_skin = new_reskinname
                        end
                        target.components.skinedlegion:SetSkin(cached_skin)
                    end
                end)
            else
                old_spell(tool, target, pos)
            end

        end)
    end

end
AddPrefabPostInit("reskin_tool", reskin_tool)