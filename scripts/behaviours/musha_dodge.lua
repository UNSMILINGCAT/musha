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

function Musha_Dodge:GetAngle(notNear)
    local target = self.inst.components.combat and self.inst.components.combat.target
    local leader = self.inst.components.follower and self.inst.components.follower.leader
    --mushaprint("=====Musha_Dodge:PickNewDirection inst = ", self.inst, " target = ", target)
    local angleLeader = leader and self.inst:GetAngleToPoint(leader:GetPosition())
    local angle = target and self.inst:GetAngleToPoint(target:GetPosition())
    if angle then
        if notNear then
            --mushaprint("=====超出范围 angle = ", angle, " angleLeader = ", angleLeader)
            local calc = angleLeader - angle
            if math.abs(calc) < 45 then
                angle = angleLeader + calc
            else
                angle = angleLeader
            end
            --mushaprint("=====超出范围 angle = ", angle)
        else
            angle = angle + 180
            if angle > 360 then
                angle = angle - 360
            end
            local random = math.random(180) - 90
            angle = angle + random
            --mushaprint("=====Musha_Dodge:PickNewDirection 45 angle = ", angle)
        end
    else
        angle = math.random() * 360
        --mushaprint("=====Musha_Dodge:PickNewDirection 360 angle = ", angle)
    end
    return angle
end

function Musha_Dodge:PickNewDirection()
    local leader = self.inst.components.follower and self.inst.components.follower.leader

    if leader and not self.inst:IsNear(leader, 40) then
        self.angle = self:GetAngle(true)
    else
        if GetTime() > self.waittime then
            self.angle = self:GetAngle()
        end
    end
    self.inst.components.locomotor:RunInDirection(self.angle)
    self.waittime = GetTime() + 0.25
end
