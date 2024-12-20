local DLC2 = 0
for _, moddir in ipairs(GLOBAL.KnownModIndex:GetModsToLoad()) do
    if GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Tropical Experience | The Volcano Biome" or GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Island Adventures" then
        DLC2 = 1
    end
end

local DLC2_fly = 0
for _, moddir in ipairs(GLOBAL.KnownModIndex:GetModsToLoad()) do
    if GLOBAL.KnownModIndex:GetModInfo(moddir).name == "Island Adventures" then
        DLC2_fly = 1
    end
end
--function
function SW_DLC2_fly(inst)
    inst.DLC2_fly = true
end

function SW_DLC2(inst)
    inst.DLC2 = true
end
--setting
if DLC2 == 1 then
    AddPrefabPostInit("mushasword_base", SW_DLC2)
    AddPrefabPostInit("mushasword", SW_DLC2)
    AddPrefabPostInit("mushasword_frost", SW_DLC2)
    AddPrefabPostInit("armor_mushaa", SW_DLC2)
    AddPrefabPostInit("armor_mushab", SW_DLC2)
    AddPrefabPostInit("broken_frosthammer", SW_DLC2)
    AddPrefabPostInit("pirateback", SW_DLC2)
    AddPrefabPostInit("musha", SW_DLC2)
    AddPrefabPostInit("musha_small", SW_DLC2)
    AddPrefabPostInit("musha_teen", SW_DLC2)
    AddPrefabPostInit("musha_tall", SW_DLC2)
    AddPrefabPostInit("musha_tall2", SW_DLC2)
    AddPrefabPostInit("musha_tall3", SW_DLC2)
    AddPrefabPostInit("musha_tall4", SW_DLC2)
    AddPrefabPostInit("musha_tall5", SW_DLC2)
    AddPrefabPostInit("musha_rpice", SW_DLC2)
    function hack_tool(inst)
        inst:AddComponent("tool")
        inst.components.tool:SetAction(ACTIONS.HACK)
    end

    AddPrefabPostInit("mushasword", hack_tool)
    AddPrefabPostInit("mushasword_frost", hack_tool)

end

if DLC2_fly == 1 then
    AddPrefabPostInit("mushasword_base", SW_DLC2_fly)
    AddPrefabPostInit("mushasword", SW_DLC2_fly)
    AddPrefabPostInit("mushasword_frost", SW_DLC2_fly)
    AddPrefabPostInit("armor_mushaa", SW_DLC2_fly)
    AddPrefabPostInit("armor_mushab", SW_DLC2_fly)
    AddPrefabPostInit("broken_frosthammer", SW_DLC2_fly)
    AddPrefabPostInit("pirateback", SW_DLC2_fly)
    AddPrefabPostInit("musha", SW_DLC2_fly)
    AddPrefabPostInit("musha_small", SW_DLC2_fly)
    AddPrefabPostInit("musha_teen", SW_DLC2_fly)
    AddPrefabPostInit("musha_tall", SW_DLC2_fly)
    AddPrefabPostInit("musha_tall2", SW_DLC2_fly)
    AddPrefabPostInit("musha_tall3", SW_DLC2_fly)
    AddPrefabPostInit("musha_tall4", SW_DLC2_fly)
    AddPrefabPostInit("musha_tall5", SW_DLC2_fly)
    AddPrefabPostInit("musha_rpice", SW_DLC2_fly)
end