--local SpawnPrefab = GLOBAL.SpawnPrefab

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

local function OnPlayerDespawnAndDelete(_, player)
    mushaprint("=====ms_playerdespawnanddelete player = " .. tostring(player))
    player.pet_not_despawn = true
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
                inst.components.mk_flyer:SetMyCloud(data)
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
            local fn_arg = string.match(fnstr, "m_%a+%(\"(%a-)\"%)")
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