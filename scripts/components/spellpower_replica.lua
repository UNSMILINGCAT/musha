local Spellpower = Class(function(self, inst)
    self.inst = inst

    if TheWorld.ismastersim then
        self.classified = inst.player_classified
    elseif self.classified == nil and inst.player_classified ~= nil then
        self:AttachClassified(inst.player_classified)
    end
end)

--------------------------------------------------------------------------

function Spellpower:OnRemoveFromEntity()
    if self.classified ~= nil then
        if TheWorld.ismastersim then
            self.classified = nil
        else
            self.inst:RemoveEventCallback("onremove", self.ondetachclassified, self.classified)
            self:DetachClassified()
        end
    end
end

Spellpower.OnRemoveEntity = Spellpower.OnRemoveFromEntity

function Spellpower:AttachClassified(classified)
    self.classified = classified
    self.ondetachclassified = function()
        self:DetachClassified()
    end
    self.inst:ListenForEvent("onremove", self.ondetachclassified, classified)
end

function Spellpower:DetachClassified()
    self.classified = nil
    self.ondetachclassified = nil
end

--------------------------------------------------------------------------

function Spellpower:SetCurrent(current)
    if self.classified ~= nil then
        self.classified:SetValue("musha_spellpower_current", current)
    end
end

function Spellpower:SetMax(max)
    if self.classified ~= nil then
        self.classified:SetValue("musha_spellpower_max", max)
    end
end

function Spellpower:Max()
    if self.inst.components.spellpower ~= nil then
        return self.inst.components.spellpower.max
    elseif self.classified ~= nil then
        return self.classified.musha_spellpower_max:value()
    else
        return 100
    end
end

function Spellpower:GetPercent()
    if self.inst.components.spellpower ~= nil then
        return self.inst.components.spellpower:GetPercent()
    elseif self.classified ~= nil then
        return self.classified.musha_spellpower_current:value() / self.classified.musha_spellpower_max:value()
    else
        return 1
    end
end

function Spellpower:GetCurrent()
    if self.inst.components.spellpower ~= nil then
        return self.inst.components.spellpower.current
    elseif self.classified ~= nil then
        return self.classified.musha_spellpower_current:value()
    else
        return 100
    end
end

return Spellpower