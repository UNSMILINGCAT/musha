local KeyHandler = Class(function(self, inst)
    self.inst = inst
    self.handler = TheInput:AddKeyHandler(function(key, down)
        self:OnRawKey(key, down)
    end)
end)

function KeyHandler:OnRawKey(key, down)
    local player = ThePlayer
    if (key and not down) and not IsPaused() then
        player:PushEvent("musha_keypressed", { inst = self.inst, player = player, key = key })
    elseif key and down and not IsPaused() then
        player:PushEvent("keydown", { inst = self.inst, player = player, key = key })
    end
end

function KeyHandler:AddActionListener(Namespace, Key, Action, Event)
    if Event == nil then
        self.inst:ListenForEvent(
                "musha_keypressed",
                function(inst, data)
                    if data.inst == ThePlayer then
                        if data.key == Key or data.key == TUNING.MUSHA[Key] then
                            if IsPaused() or TheFrontEnd.textProcessorWidget ~= nil then
                                return
                            end
                            if TheFrontEnd:GetActiveScreen() and TheFrontEnd:GetActiveScreen().name and type(TheFrontEnd:GetActiveScreen().name) == "string" and TheFrontEnd:GetActiveScreen().name == "HUD" then
                                if TheWorld.ismastersim then
                                    --print("keyaction" .. Namespace .. Action)
                                    ThePlayer:PushEvent("keyaction" .. Namespace .. Action, { Namespace = Namespace, Action = Action, Fn = MOD_RPC_HANDLERS[Namespace][MOD_RPC[Namespace][Action].id] })
                                else
                                    SendModRPCToServer(MOD_RPC[Namespace][Action])
                                end
                            end
                        end
                    end
                end
        )
    elseif Event ~= nil then
        self.inst:ListenForEvent(
                string.lower(Event),
                function(inst, data)
                    if data.inst == ThePlayer then
                        if data.key == Key then
                            if TheFrontEnd:GetActiveScreen() and TheFrontEnd:GetActiveScreen().name and type(TheFrontEnd:GetActiveScreen().name) == "string" and TheFrontEnd:GetActiveScreen().name == "HUD" then
                                if TheWorld.ismastersim then
                                    ThePlayer:PushEvent("keyaction" .. Namespace .. Action, { Namespace = Namespace, Action = Action, Fn = MOD_RPC_HANDLERS[Namespace][MOD_RPC[Namespace][Action].id] })
                                else
                                    SendModRPCToServer(MOD_RPC[Namespace][Action])
                                end
                            end
                        end
                    end
                end
        )
    end

    if TheWorld.ismastersim then
        self.inst:ListenForEvent("keyaction" .. Namespace .. Action, function(inst, data)
            if not data.Action == Action and not data.Namespace == Namespace then
                return
            end

            data.Fn(inst)
        end, self.inst)
    end
end

return KeyHandler