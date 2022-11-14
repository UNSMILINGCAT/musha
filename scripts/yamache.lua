--The file need fix,But I can't write this,Can you tell me how to do?
--when the yamche follow for the the musha,Then will be lost the image on the maprevealer
--And I think we need the Shared vision,That will help players find lost birds.
--i do this,fix finish.but something time be happen the problem，maybe need to check yamache's code.


local function musha_wildness(inst)
    if inst:HasTag("musha") then
        if not inst.ghostenabled then
            inst.yamche_egg_hunted = true
        end
    end
end
AddPrefabPostInit("musha", musha_wildness)

local function init(inst)
    if inst.icon == nil then
        inst.icon = SpawnPrefab("globalmapicon")
        inst.icon.MiniMapEntity:SetIsFogRevealer(true)
        inst.icon:TrackEntity(inst)
    end
end
local function aaa(inst)
    if IA_CONFIG then
        inst:AddTag("flying")
    end
    if inst.components.maprevealable ~= nil then
        inst.components.maprevealable:AddRevealSource(inst, "compassbearer")
    end
    if not TheWorld.ismastersim then
        return inst
    end
    inst:DoTaskInTime(0, init)
end

AddPrefabPostInit("musha_yamche", aaa)

function electric_weapon(inst)
    if IsServer then
        inst:AddTag("electric_weapon")
    end
end
AddPrefabPostInit("nightstick", electric_weapon)
function no_target(inst)
    if IsServer then
        inst:AddTag("no_target")
    end
end
AddPrefabPostInit("slurtlehole", no_target)

function arms(inst)
    if IsServer then
        inst:AddTag("arm")
    end
end
AddPrefabPostInit("tentacle_pillar_arm", arms)

function green_mush(inst)
    inst:AddTag("mushrooms")
    if TheNet:GetIsServer() and not inst.components.follower then
        inst:AddComponent("follower")
    end
end
function veggie(inst)
    inst:AddTag("carrot")
    if TheNet:GetIsServer() and not inst.components.follower then
        inst:AddComponent("follower")
    end
end
AddPrefabPostInit("carrot_planted", veggie)
AddPrefabPostInit("green_mushroom", green_mush)
