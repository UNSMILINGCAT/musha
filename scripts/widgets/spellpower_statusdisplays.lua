local function Spellpower_statusdisplays(self)
    if self.owner:HasTag("musha") or self.owner:HasTag("spellpower") then
        local SpellpowerBadge = GLOBAL.require "widgets/spellpowerbadge"
        self.spellpower = self:AddChild(SpellpowerBadge(self.owner))
        self.owner.spellpowerbadge = self.spellpower
        self._custombadge = self.spellpower

        local boatmeterpos = self.boatmeter:GetPosition()
        local AlwaysOnStatus = false
        for k, v in ipairs(GLOBAL.KnownModIndex:GetModsToLoad()) do
            local Mod = GLOBAL.KnownModIndex:GetModInfo(v).name
            if Mod == "Combined Status" then
                AlwaysOnStatus = true
            end
        end
        if AlwaysOnStatus and not self.owner:HasTag("bearded") then
            self.spellpower:SetPosition(boatmeterpos.x - 60, boatmeterpos.y, 0)
        elseif AlwaysOnStatus and self.owner:HasTag("bearded") then
            self.spellpower:SetPosition(-125, -54, 0)
        elseif not AlwaysOnStatus and self.owner:HasTag("bearded") then
            self.spellpower:SetPosition(-125, 19, 0)

        else
            self.spellpower:SetPosition(boatmeterpos.x, boatmeterpos.y, 0)
            self.boatmeter:SetPosition(boatmeterpos.x - 80, boatmeterpos.y, 0)
        end

        local function OnSetPlayerMode(self)
            if self.onspellpowerdelta == nil then
                self.onspellpowerdelta = function(owner, data)
                    self:SpellpowerDelta(data)
                end
                self.inst:ListenForEvent("spellpowerdelta", self.onspellpowerdelta, self.owner)
                if self.owner.components.spellpower ~= nil then
                    self:SetSpellpowerPercent(self.owner.components.spellpower:GetPercent())
                end
            end
        end

        function self:SetSpellpowerPercent(pct)
            if self.owner.components.spellpower ~= nil then
                self.spellpower:SetPercent(pct, self.owner.components.spellpower.max)
            end
        end

        function self:SpellpowerDelta(data)
            self:SetSpellpowerPercent(data.newpercent)
        end

        OnSetPlayerMode(self)

        musha_move(self.spellpower, "musha_spellpower")
    end
end
AddClassPostConstruct("widgets/statusdisplays", Spellpower_statusdisplays)