local MushaKeyHandler = Class(function(self, inst)
    self.inst = inst
    self.handler = TheInput:AddKeyHandler(function(key, down)
        self:OnRawKey(key, down)
    end)
end)

function MushaKeyHandler:OnRawKey(key, down)
    local player = ThePlayer
    if (key and not down) and not IsPaused() then
        player:PushEvent("musha_keypressed", { inst = self.inst, player = player, key = key })
    elseif key and down and not IsPaused() then
        player:PushEvent("keydown", { inst = self.inst, player = player, key = key })
    end
end

function MushaKeyHandler:AddActionListener(Namespace, Key, Action)
    self.inst:ListenForEvent("musha_keypressed", function(inst, data)
        if data.inst == ThePlayer then
            if data.key == Key or data.key == TUNING.MUSHA[Key] then
                if IsPaused() or TheFrontEnd.textProcessorWidget ~= nil then
                    return
                end
                if TheFrontEnd:GetActiveScreen() and TheFrontEnd:GetActiveScreen().name and type(TheFrontEnd:GetActiveScreen().name) == "string" and TheFrontEnd:GetActiveScreen().name == "HUD" then
                    SendModRPCToServer(MOD_RPC[Namespace][Action])
                end
            end
        end
    end)
end

return MushaKeyHandler