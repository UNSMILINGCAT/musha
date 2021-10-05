
local GARDENING_CANT_TAGS = { "pickable", "stump", "withered", "barren", "INLIMBO" }

local Old_Book_Gardening = Class(function(self, inst)
    self.inst = inst
	self.GARDENING_CANT_TAGS = GARDENING_CANT_TAGS

    self:Setup(inst)
end)


function Old_Book_Gardening:Setup(inst)
	if inst.components.book then
		inst.components.book.onread = self.New_OnRead
		inst.components.book.onperuse = self.New_OnPeruse
	end
end


-- the cord is copied from books.lua
function Old_Book_Gardening.New_OnRead(inst, reader)
	print("-------- Old_Book_Gardening.New_OnRead()")
	local self = reader.components.book
	if reader.components.sanity then
		reader.components.sanity:DoDelta(-TUNING.SANITY_LARGE)
	end

    local x, y, z = reader.Transform:GetWorldPosition()
    local range = 30
    local ents = TheSim:FindEntities(x, y, z, range, nil, self.GARDENING_CANT_TAGS)
    if #ents > 0 then
    	self.trygrowth(table.remove(ents, math.random(#ents)))
        if #ents > 0 then
            local timevar = 1 - 1 / (#ents + 1)
            for i, v in ipairs(ents) do
            	v:DoTaskInTime(timevar * math.random(), self.trygrowth)
            end
        end
            end
    return true
end


-- the cord is copied from books.lua
function Old_Book_Gardening.New_OnPeruse(inst,reader)
	if reader.peruse_gardening then
    	reader.peruse_gardening(reader)
    end
    reader.components.talker:Say(GetString(reader, "ANNOUNCE_READ_BOOK","BOOK_GARDENING"))           
    return true
end


-- the cord is copied from books.lua
function Old_Book_Gardening.trygrowth(inst)
    if not inst:IsValid()
		or inst:IsInLimbo()
        or (inst.components.witherable ~= nil and inst.components.witherable:IsWithered()) then

        return false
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

    if inst.components.growable ~= nil then
        -- If we're a tree and not a stump, or we've explicitly allowed magic growth, do the growth.
        if inst.components.growable.magicgrowable or ((inst:HasTag("tree") or inst:HasTag("winter_tree")) and not inst:HasTag("stump")) then
			if inst.components.growable.domagicgrowthfn ~= nil then
				return inst.components.growable:DoMagicGrowth()
			else
	            return inst.components.growable:DoGrowth()
			end
        end
    end

    if inst.components.harvestable ~= nil and inst.components.harvestable:CanBeHarvested() and inst:HasTag("mushroom_farm") then
        if inst.components.harvestable:Grow() then
			return true
		end
    end

	return false
end


return Old_Book_Gardening
