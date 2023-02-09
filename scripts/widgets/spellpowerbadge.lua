local Badge = require "widgets/badge"
local UIAnim = require "widgets/uianim"
local Image = require "widgets/image"

local SpellpowerBadge = Class(Badge, function(self, owner)
    Badge._ctor(self, "health", owner)

    self.anim:GetAnimState():SetBuild("spellpower")

    self.spellpowerarrow = self.underNumber:AddChild(UIAnim())
    self.spellpowerarrow:GetAnimState():SetBank("sanity_arrow")
    self.spellpowerarrow:GetAnimState():SetBuild("sanity_arrow")
    self.spellpowerarrow:GetAnimState():PlayAnimation("neutral")
    self.spellpowerarrow:SetClickable(false)

    self.owner = owner

    owner.spellpowerarrow = self.spellpowerarrow

    self:StartUpdating()
end)

function SpellpowerBadge:OnUpdate()
    if TheNet:IsServerPaused() or not self.owner then
        return
    end
    local anim = "neutral"
    local up = self.owner ~= nil and (self.owner:HasTag("sleeping") or self.owner.sleep_on or self.owner.tiny_sleep or self.owner.active_valkyrie)
    anim = up and "arrow_loop_increase" or anim

    local down = self.owner.unstable_mana
    anim = down and "arrow_loop_decrease" or anim

    if self.arrowdir ~= anim then
        self.arrowdir = anim
        self.spellpowerarrow:GetAnimState():PlayAnimation(anim, true)
    end

end

return SpellpowerBadge