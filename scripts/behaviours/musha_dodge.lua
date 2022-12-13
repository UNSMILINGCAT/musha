Musha_Dodge = Class(BehaviourNode, function(self, inst)
    BehaviourNode._ctor(self, "Musha_Dodge")
    self.inst = inst
    self.waittime = 0
    self.angle = 0
end)

function Musha_Dodge:Visit()
    if self.status == READY then
        self:PickNewDirection()
        self.status = RUNNING
    else
        self:PickNewDirection()
        self:Sleep(.1)
    end
end

function Musha_Dodge:PickNewDirection()
    local target = self.inst.components.combat and self.inst.components.combat.target
    mushaprint("=====Musha_Dodge:PickNewDirection inst = ", self.inst, " target = ", target)
    local angle = target and self.inst:GetAngleToPoint(target:GetPosition())
    if angle then
        angle = angle + 180
        if angle > 360 then
            angle = angle - 360
        end
    end
    if angle then
        local random = math.random(180) - 90
        angle = angle + random
        mushaprint("=====Musha_Dodge:PickNewDirection 45 angle = ", angle)
    else
        angle = math.random() * 360
        mushaprint("=====Musha_Dodge:PickNewDirection 360 angle = ", angle)
    end
    if GetTime() > self.waittime then
        self.angle = angle
    end
    self.inst.components.locomotor:RunInDirection(self.angle)
    self.waittime = GetTime() + 0.25
end
