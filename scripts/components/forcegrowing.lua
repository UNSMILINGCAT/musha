
local ForceGrowing = Class(function(self, inst)
    self.inst = inst

    -- So, there are many pickable ofjects in the world, they call Setup() randomy.
    local time = 1.0 + 480*math.random()
    inst:DoTaskInTime(time, self.Setup)
end)


function ForceGrowing.Setup(inst)
    local pickable = inst.components.pickable
    if not pickable then return end

	-- Transpalnted plants might have a bug? Sometimes they stop to grow.
    if pickable.transplanted then
	    -- Checking status regularly, force to start growing
    	inst:ListenForEvent("phasechanged", function() inst.components.forcegrowing.StartGrowing(inst) end, TheWorld)
    end

    -- When the server is rebooted, all plants should call the function
    inst.components.forcegrowing.StartGrowing(inst)
end


-- The cord is cpied of pickable:Pick()
local function OnRegen(inst)
    inst.components.pickable:Regen()
end
function ForceGrowing.StartGrowing(inst)
	if not inst:IsValid() then return end

    local self = inst.components.pickable
    if self and not self:CanBePicked() and not self.useexternaltimer and not self.targettime then
        if self.baseregentime ~= nil and not (self.paused or self:IsBarren() or inst:HasTag("withered")) then
            if TheWorld.state.isspring then
                self.regentime = self.baseregentime * TUNING.SPRING_GROWTH_MODIFIER
            end

            if not self.useexternaltimer then
                if self.task ~= nil then
                    self.task:Cancel()
                end
                self.task = self.inst:DoTaskInTime(self.regentime, OnRegen)
                self.targettime = GetTime() + self.regentime
                print("-------- ForceGrowing.StartGrowing(), 01, "..inst.prefab)
            else
                self.stopregentimer(self.inst)
                self.startregentimer(self.inst, self.regentime)
                print("-------- ForceGrowing.StartGrowing(), 02, "..inst.prefab)
            end
        end
    end
end


return ForceGrowing
