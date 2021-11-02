--The file need fix,But I can't write this,Can you tell me how to do?
--when the yamche follow for the the musha,Then will be lost the image on the maprevealer
--And I think we need the Shared vision,That will help players find lost birds.
--i do this,fix finish.but something time be happen the problem，maybe need to check yamache's code.

--funciton
function follower(inst)
    --inst.components.locomotor:SetAllowPlatformHopping(true)
    --inst:AddComponent("embarker")
end

function yamche_blue(inst)
    if IsServer then
        inst:AddTag("icecream")
    end
end
AddPrefabPostInit("icecream", yamche_blue)

function musha_wildness(inst)
    if inst:HasTag("musha") then
        if not inst.ghostenabled then
            inst.yamche_egg_hunted = true
        end
    end
end
AddPrefabPostInit("musha", musha_wildness)

local function init(inst)
    if inst.icon == nil and not inst:HasTag("burnt") then
        inst.icon = SpawnPrefab("globalmapicon")
        inst.icon.MiniMapEntity:SetIsFogRevealer(true)
        inst.icon:TrackEntity(inst)
    end
end
local function aaa(inst)
    if inst.prefab ~= nil then
    end
    inst:AddTag("compassbearer")
    inst:AddTag("maprevealer")
    inst:AddComponent("maprevealer")
    if inst.components.maprevealable ~= nil then
        inst.components.maprevealable:AddRevealSource(inst, "compassbearer")
    end
    if not TheWorld.ismastersim then
        return inst
    end
    inst:DoTaskInTime(0, init)
end

---命令凤凰
function order_yamche(inst)
    if inst.musha_pet.yamche then
        if inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_STAY)
        else
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_STAY)
        end
        inst.musha_pet.yamche.sleepn = true
        inst.musha_pet.yamche.yamche = true
        inst.musha_pet.yamche.fightn = true
        inst.musha_pet.yamche.slave = false
        inst.musha_pet.yamche.active_hunt = false
        inst:DoTaskInTime(0, init)
        inst.MiniMapEntity:SetDrawOverFogOfWar(true)
        if inst.musha_pet.yamche.pick1 then
            inst.musha_pet.yamche.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_GATHER_STOP)
            inst.musha_pet.yamche.pick1 = false
            inst.musha_pet.yamche.working_food = false
        end
        inst.components.leader:RemoveFollowersByTag("yamcheb")
        inst.musha_pet.yamche.isremove = false
        inst.musha_pet.yamche = nil
        return
    else
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, 25, { "yamcheb" })
        for k, v in pairs(ents) do
            if not v.house and v.components.follower and not v.components.follower.leader then
                if inst:HasTag("playerghost") then
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_FOLLOW)
                else
                    inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_FOLLOW)
                end
                inst.components.leader:AddFollower(v)
                inst.musha_pet.yamche = v
                v.isremove = true
                v.yamche = true
                v.sleepn = false
                v.fightn = false
                v.slave = true
                inst:DoTaskInTime(0, init)
                inst.MiniMapEntity:SetDrawOverFogOfWar(true)
                return
            end
        end
        if inst:HasTag("playerghost") then
            inst.components.talker:Say(STRINGS.MUSHA_TALK_GHOST_OOOOH)
        else
            inst.components.talker:Say(STRINGS.MUSHA_TALK_ORDER_YAMCHE_LOST)
        end
    end
end

AddModRPCHandler("musha", "yamche", order_yamche)

AddPrefabPostInit("musha_small", aaa)
AddPrefabPostInit("musha_teen", aaa)
AddPrefabPostInit("musha_teenr1", aaa)
AddPrefabPostInit("musha_teenr2", aaa)
AddPrefabPostInit("musha_teenr3", aaa)
AddPrefabPostInit("musha_teenr4", aaa)
AddPrefabPostInit("musha_teenice", aaa)
AddPrefabPostInit("musha_tall", aaa)
AddPrefabPostInit("musha_tallr1", aaa)
AddPrefabPostInit("musha_tallr2", aaa)
AddPrefabPostInit("musha_tallr3", aaa)
AddPrefabPostInit("musha_tallr4", aaa)
AddPrefabPostInit("musha_tallrice", aaa)
AddPrefabPostInit("musha_tall2", aaa)
AddPrefabPostInit("musha_tallrr1", aaa)
AddPrefabPostInit("musha_tallrr2", aaa)
AddPrefabPostInit("musha_tallrr3", aaa)
AddPrefabPostInit("musha_tallrr4", aaa)
AddPrefabPostInit("musha_tallrr5", aaa)
AddPrefabPostInit("musha_tallrrice", aaa)
AddPrefabPostInit("musha_tall3", aaa)
AddPrefabPostInit("musha_tallrrr1", aaa)
AddPrefabPostInit("musha_tallrrr2", aaa)
AddPrefabPostInit("musha_tallrrr3", aaa)
AddPrefabPostInit("musha_tallrrr4", aaa)
AddPrefabPostInit("musha_tallrrr5", aaa)
AddPrefabPostInit("musha_tallrrrice", aaa)
AddPrefabPostInit("musha_tall4", aaa)
AddPrefabPostInit("musha_tallrrrr1", aaa)
AddPrefabPostInit("musha_tallrrrr2", aaa)
AddPrefabPostInit("musha_tallrrrr3", aaa)
AddPrefabPostInit("musha_tallrrrr4", aaa)
AddPrefabPostInit("musha_tallrrrr5", aaa)
AddPrefabPostInit("musha_tallrrrr6", aaa)
AddPrefabPostInit("musha_tallrrrrice", aaa)
AddPrefabPostInit("musha_tall5", aaa)
AddPrefabPostInit("musha_tallrrrrr1", aaa)
AddPrefabPostInit("musha_tallrrrrr2", aaa)
AddPrefabPostInit("musha_tallrrrrr3", aaa)
AddPrefabPostInit("musha_tallrrrrr4", aaa)
AddPrefabPostInit("musha_tallrrrrr5", aaa)
AddPrefabPostInit("musha_tallrrrrr6", aaa)
AddPrefabPostInit("musha_tallrrrrrice", aaa)
AddPrefabPostInit("musha_rp1", aaa)
AddPrefabPostInit("musha_rp2", aaa)
AddPrefabPostInit("musha_rp3", aaa)
AddPrefabPostInit("musha_rp4", aaa)
AddPrefabPostInit("musha_rp5", aaa)
AddPrefabPostInit("musha_rp6", aaa)
AddPrefabPostInit("musha_rp7", aaa)
AddPrefabPostInit("musha_rpice", aaa)
--AddPrefabPostInit( "arong", aaa)
--AddPrefabPostInit( "arom", aaa)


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

--[[
function green_mush(inst)
if IsServer then
	 inst:AddComponent("follower")
	 inst:AddTag("mushrooms")
end end
function veggie(inst)
if IsServer then
	 inst:AddComponent("follower")
	 inst:AddTag("carrot")
end end
]]
function green_mush(inst)
    inst:AddTag("mushrooms")
    if TheNet:GetIsServer() then
        inst:AddComponent("follower")
    end
end
function veggie(inst)
    inst:AddTag("carrot")
    if TheNet:GetIsServer() then
        inst:AddComponent("follower")
    end
end
AddPrefabPostInit("carrot_planted", veggie)
AddPrefabPostInit("green_mushroom", green_mush)
