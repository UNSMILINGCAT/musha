--Musha Menu 菜单栏组件
GLOBAL.STRINGS.TABS.MUSHA = "musha"
GLOBAL.RECIPETABS["MUSHA"] = {
    str = "MUSHA",
    sort = 143,
    icon = "mushatab.tex",
    icon_atlas = "images/mushatab.xml",
    owner_tag = "musha"
}

--读取配方参数
local recipes_Normal = GetModConfigData("recipes_All")
local recipes_gem = GetModConfigData("recipes_gem")
local rabbit_recipe_change = GetModConfigData("rabbitrecipe")
local Archer = GetModConfigData("BOW")
local DLC = GetModConfigData("DLC")

--atlas, image,
--增加快速写入函数
local function AddModRecipe(prefab, ingredients, level, placer, item, ...)
    return AddRecipe(prefab, ingredients, RECIPETABS["MUSHA"], level, placer or nil, nil, nil, nil, "musha", "images/inventoryimages/" .. prefab .. ".xml", prefab .. ".tex", nil, item or nil)
end

local function AddOriginalRecipe(name, prefab, ingredients, level, give, ...)
    return AddRecipe(name, ingredients, RECIPETABS["MUSHA"], level, nil, nil, nil, give, "musha", nil, nil, nil, prefab)
end

local function AddModRecipe_CHARACTER(prefab, ingredients, level, placer, min_spacing, ...)
    return AddRecipe(prefab, ingredients, RECIPETABS["MUSHA"], level, placer or nil, min_spacing or nil, nil, nil, "musha", "images/inventoryimages/" .. prefab .. ".xml", prefab .. ".tex")
end

local function AddModRecipe_Arrow(prefab, ingredients, level, give, ...)
    return AddRecipe(prefab, ingredients, RECIPETABS["MUSHA"], level, nil, nil, nil, give, "musha", "images/inventoryimages/" .. "arrowm.xml", "arrowm.tex", nil, "arrowm")
end

--write the Recipe.We can do any more.
--Three recipe bars,I'm a genius ----by Ciel
--Rewriting is my Obsessive(ocd)
--Start work

--插入一些配方参数
local a = 2
local glowdust01 = Ingredient("glowdust", 1, "images/inventoryimages/glowdust.xml")
local musha_armor_prototype = Ingredient("armor_mushaa", 1, "images/inventoryimages/armor_mushaa.xml")

--测算配方配置数据
if recipes_Normal then
    a = 1
end

--测算配方材料数里
local NA, NB, NC, ND, NE, NF, NG, NH, NJ, NK, NL, NM, NN, NO, NP, NQ, NR = a * 1, a * 1 + 1, a * 2, a * 2 + 1, a * 3, a * 4, a * 5, a * 6, a * 7 + 1, a * 10, a * 12, a * 15, a * 20, a * 30, a * 40, a * 80, a * 12 + 1

--测定宝石配方变化
local redgem_recipe = {Ingredient("bluegem", 1), Ingredient("glowdust", 1, "images/inventoryimages/glowdust.xml")}
local bluegem_recipe = {Ingredient("redgem", 1), Ingredient("glowdust", 1, "images/inventoryimages/glowdust.xml")}
local allgem_recipe = {Ingredient("purplegem", NC), Ingredient("goldnugget", NG), Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml")}

if recipes_gem == "more" or recipes_gem == "moregem" then
    redgem_recipe = {Ingredient("goldnugget", NG), Ingredient("glowdust", 1, "images/inventoryimages/glowdust.xml"), Ingredient("feather_robin_winter", 1)}
    bluegem_recipe = {Ingredient("goldnugget", NG), Ingredient("glowdust", 1, "images/inventoryimages/glowdust.xml"), Ingredient("feather_robin", 1)}
	AddOriginalRecipe("Musha_greengem", "greengem", allgem_recipe, TECH.SCIENCE_TWO, 1)
    AddOriginalRecipe("Musha_yellowgem", "yellowgem", allgem_recipe, TECH.SCIENCE_TWO, 1)
    AddOriginalRecipe("Musha_orangegem", "orangegem", allgem_recipe, TECH.SCIENCE_TWO, 1)
end

AddOriginalRecipe("Musha_bluegem", "bluegem", bluegem_recipe, TECH.NONE, 1)
AddOriginalRecipe("Musha_redgem", "redgem", redgem_recipe, TECH.NONE, 1)

local IsShipwrecked = false
for _, v in ipairs(KnownModIndex:GetModsToLoad()) do
    local MOD = KnownModIndex:GetModInfo(v).name
    if MOD == "Island Adventures" or MOD == " Tropical Experience Return of Them" then
        -- IsShipwrecked = true
    end
end

--DST Recipe
local DST_Musha_Tent = {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("fireflies", 1), Ingredient("papyrus", NC), Ingredient("cutgrass", NM)}
local DST_Musha_Forge = {Ingredient("cristal", 1, "images/inventoryimages/cristal.xml"), Ingredient("gears", ND), Ingredient("transistor", ND), Ingredient("livinglog", NG)}
local Prototype_Recipe = {Ingredient("glowdust", NB, "images/inventoryimages/glowdust.xml"), Ingredient("goldnugget", NK), Ingredient("rope", NB)}
local Pricess_Recipe = {musha_armor_prototype, Ingredient("goose_feather", NK), Ingredient("orangegem", ND), Ingredient("bearger_fur", NC)}
local Pirate_Recipe = {musha_armor_prototype, Ingredient("goldnugget", NO), Ingredient("yellowgem", NB), Ingredient("livinglog", NF)}
local Rabbit_Recipe = {Ingredient("cutgrass", NH), Ingredient("redgem", NA), Ingredient("deserthat", 1)}
local Axe_Recipe = {Ingredient("goldnugget", NQ), Ingredient("purplegem", NH), Ingredient("greengem", NH)}
local Arong_Egg_Recipe = {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("amulet", 1), Ingredient("beefalowool", NO), Ingredient("purplegem", NF)}
local Fulte_Recipe = {Ingredient("glowdust", NG, "images/inventoryimages/glowdust.xml"), Ingredient("horn", 1), Ingredient("spidergland", NN)}
local PHOXIE_Hat_Recipe = {Ingredient("panflute", 1), Ingredient("dragon_scales", 1), Ingredient("yellowgem", NA), Ingredient("greengem", NA)}
local Cat_Hat_Recipe = {Ingredient("hat_mbunny", 1, "images/inventoryimages/hat_mbunny.xml"), Ingredient("purplegem", NC), Ingredient("gears", NC)}
local SCat_Hat_Recipe = {Ingredient("hat_mbunny", 1, "images/inventoryimages/hat_mbunny.xml"), Ingredient("walrus_tusk", NA), Ingredient("orangegem", NA)}

--Change Hat recipe
if rabbit_recipe_change and not IsShipwrecked then
    Rabbit_Recipe = {Ingredient("manrabbit_tail", NH), Ingredient("redgem", NA), Ingredient("pigskin", 1)}
end

--SW Recipe
if IsShipwrecked then
    DST_Musha_Tent = {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("bottlelantern", 1), Ingredient("palmleaf", NH), Ingredient("bamboo", NH)}
    DST_Musha_Forge = {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("gears", ND), Ingredient("transistor", NC), Ingredient("livinglog", NG)}
    Prototype_Recipe = {Ingredient("glowdust", NB, "images/inventoryimages/glowdust.xml"), Ingredient("goldnugget", NK), Ingredient("boneshard", NC)}
    Pricess_Recipe = {musha_armor_prototype, Ingredient("tigereye", NC), Ingredient("orangegem", NG), Ingredient("shark_gills", NF)}
    Pirate_Recipe = {musha_armor_prototype, Ingredient("dragoonheart", ND), Ingredient("dubloon", NO)}
    Fulte_Recipe = {Ingredient("glowdust", NB, "images/inventoryimages/glowdust.xml"), Ingredient("bamboo", NC), Ingredient("antivenom", NC), Ingredient("amulet", NB)}
    Rabbit_Recipe = {Ingredient("glowdust", NG, "images/inventoryimages/glowdust.xml"), Ingredient("redgem", NA), Ingredient("blubber", ND)}
    Axe_Recipe = {Ingredient("obsidian", NP), Ingredient("purplegem", NH), Ingredient("greengem", NH), Ingredient("cristal", 1, "images/inventoryimages/cristal.xml")}
    Arong_Egg_Recipe = {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("amulet", 1), Ingredient("yellowgem", NM), Ingredient("purplegem", NF)}
    Cat_Hat_Recipe = {Ingredient("yellowgem", NC), Ingredient("gears", NC), Ingredient("bottlelantern", ND)}
    PHOXIE_Hat_Recipe = {Ingredient("obsidian", NO), Ingredient("yellowgem", NC), Ingredient("greengem", NC)}
    SCat_Hat_Recipe = {Ingredient("hat_mwildcat", 1, "images/inventoryimages/hat_mwildcat.xml"), Ingredient("bottlelantern", NC), Ingredient("orangegem", NA)}
end

--musha_gem
AddModRecipe("glowdust", {Ingredient("ash", 1), Ingredient("honey", ND), Ingredient("green_fruit_cooked", 1, "images/inventoryimages/green_fruit_cooked.xml")}, TECH.NONE)
AddModRecipe("cristal", {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("purplegem", 1)}, TECH.SCIENCE_ONE)
-- AddModRecipe("musha_fish_can", {Ingredient("seafoodgumbo", 1), Ingredient("charcoal", 2), Ingredient("log", 2)}, TECH.SCIENCE_TWO, nil, "musha_fish_can")
-- AddModRecipe("musha_new_can", {Ingredient("surfnturf", 1), Ingredient("charcoal", 2), Ingredient("log", 2)}, TECH.SCIENCE_TWO, nil, "musha_new_can")
AddModRecipe("musha_flute", Fulte_Recipe, TECH.SCIENCE_TWO)

--Musha_archer
if Archer then
    AddModRecipe_Arrow("arrowm", {Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_crow", 1)}, TECH.SCIENCE_ONE, 1)
    AddModRecipe_Arrow("musha_arrowr", {Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_robin", 1)}, TECH.SCIENCE_ONE, 1)
    AddModRecipe_Arrow("musha_arrowf", {Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_robin_winter", 1)}, TECH.SCIENCE_ONE, 1)
    AddModRecipe_Arrow("musha_arrowc", {Ingredient("stinger", 1), Ingredient("twigs", NB), Ingredient("feather_canary", 1)}, TECH.SCIENCE_ONE, 1)
    AddModRecipe_Arrow("musha_arrowb", {Ingredient("arrowm_broken", 1, "images/inventoryimages/arrowm_broken.xml"), Ingredient("twigs", 1)}, TECH.SCIENCE_ONE, 1)
end

--musha_building

AddModRecipe_CHARACTER("musha_moon_tree", {Ingredient("glowdust", NG, "images/inventoryimages/glowdust.xml"), Ingredient("livinglog", NG), Ingredient("musha_egg_arong", 1,  "images/inventoryimages/musha_egg_arong.xml")}, TECH.SCIENCE_TWO, "musha_moon_tree_placer")
-- AddModRecipe_CHARACTER("musha_oven", {Ingredient("rocks", NE), Ingredient("froglegs", NC)}, TECH.SCIENCE_TWO, "musha_oven", 1.2)

-- if DLC then
AddModRecipe_CHARACTER("musha_oven", {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("rocks", NM), Ingredient("froglegs", NG), Ingredient("purplegem", NA)}, TECH.SCIENCE_TWO, "musha_oven_placer")
-- end
AddModRecipe_CHARACTER("tent_musha", DST_Musha_Tent, TECH.SCIENCE_TWO, "tent_musha_placer")
AddModRecipe_CHARACTER("forge_musha", DST_Musha_Forge, TECH.SCIENCE_TWO, "forge_musha_placer")

--musha_weapon
AddModRecipe_CHARACTER("mushasword_base", {glowdust01, Ingredient("goldnugget", NA)}, TECH.NONE)
AddModRecipe_CHARACTER("mushasword", {Ingredient("mushasword_base", 1, "images/inventoryimages/mushasword_base.xml"), Ingredient("goldnugget", NA), Ingredient("glowdust", NA, "images/inventoryimages/glowdust.xml")}, TECH.NONE)
AddModRecipe_CHARACTER("mushasword_frost", {Ingredient("mushasword_base", 1, "images/inventoryimages/mushasword_base.xml"), Ingredient("bluegem", NC), Ingredient("glowdust", NA, "images/inventoryimages/glowdust.xml")}, TECH.NONE)
AddModRecipe_CHARACTER("bowm", {Ingredient("mushasword", 1, "images/inventoryimages/mushasword.xml"), Ingredient("spidergland", NH), Ingredient("glowdust", NB, "images/inventoryimages/glowdust.xml")}, TECH.SCIENCE_ONE)
AddModRecipe_CHARACTER("frosthammer", {Ingredient("deerclops_eyeball", 1), Ingredient("bluegem", NL), Ingredient("livinglog", NG), Ingredient("gears", NE)}, TECH.SCIENCE_TWO)
AddModRecipe_CHARACTER("phoenixspear", {Ingredient("mushasword", 1, "images/inventoryimages/mushasword.xml"), Ingredient("mushasword_frost", 1, "images/inventoryimages/mushasword_frost.xml"), Ingredient("goldnugget", NM), Ingredient("glowdust", NB, "images/inventoryimages/glowdust.xml")}, TECH.SCIENCE_TWO)
AddModRecipe_CHARACTER("mushasword4", Axe_Recipe, TECH.SCIENCE_TWO)

--musha_armor
AddModRecipe_CHARACTER("armor_mushaa", Prototype_Recipe, TECH.NONE)
AddModRecipe_CHARACTER("armor_mushab", Pricess_Recipe, TECH.SCIENCE_TWO)
AddModRecipe_CHARACTER("broken_frosthammer", {musha_armor_prototype, Ingredient("bluegem", NG), Ingredient("butterfly", NG), Ingredient("gears", NC)}, TECH.SCIENCE_ONE)
AddModRecipe_CHARACTER("pirateback", Pirate_Recipe, TECH.SCIENCE_TWO)

--musha_hat
AddModRecipe_CHARACTER("hat_mbunny", Rabbit_Recipe, TECH.SCIENCE_ONE)
AddModRecipe_CHARACTER("hat_mwildcat", Cat_Hat_Recipe, TECH.SCIENCE_TWO)
AddModRecipe_CHARACTER("hat_mbunnya", SCat_Hat_Recipe, TECH.SCIENCE_TWO)
AddModRecipe_CHARACTER("hat_mprincess", {Ingredient("glowdust", ND, "images/inventoryimages/glowdust.xml"), Ingredient("redgem", NB), Ingredient("amulet", 1)}, TECH.SCIENCE_ONE)
AddModRecipe_CHARACTER("hat_mphoenix", PHOXIE_Hat_Recipe, TECH.SCIENCE_ONE)



--Yamache's Egg 凤凰蛋
AddModRecipe("musha_egg_arong", Arong_Egg_Recipe, TECH.SCIENCE_ONE)
AddModRecipe("musha_egg_random", {Ingredient("musha_egg", 1, "images/inventoryimages/musha_egg.xml"), Ingredient("glowdust", NC, "images/inventoryimages/glowdust.xml")}, TECH.NONE)
AddModRecipe("musha_egg", {Ingredient("amulet", 1), Ingredient("redgem", NJ), Ingredient("bluegem", NJ)}, TECH.NONE)
AddModRecipe("musha_eggs1", {Ingredient("musha_egg", 1, "images/inventoryimages/musha_egg.xml"), Ingredient("goldnugget", NC), glowdust01}, TECH.NONE)
AddModRecipe("musha_eggs2", {Ingredient("musha_eggs1", 1, "images/inventoryimages/musha_eggs1.xml"), Ingredient("goldnugget", NG), glowdust01}, TECH.SCIENCE_TWO)
AddModRecipe("musha_eggs3", {Ingredient("musha_eggs2", 1, "images/inventoryimages/musha_eggs2.xml"), Ingredient("goldnugget", NK), glowdust01}, TECH.SCIENCE_TWO)
AddModRecipe("musha_egg1", {Ingredient("musha_eggs3", 1, "images/inventoryimages/musha_eggs3.xml"), Ingredient("goldnugget", NM), Ingredient("glowdust", NC, "images/inventoryimages/glowdust.xml")}, TECH.SCIENCE_TWO)
AddModRecipe("musha_egg2", {Ingredient("musha_egg1", 1, "images/inventoryimages/musha_egg1.xml"), Ingredient("goldnugget", NN), Ingredient("purplegem", 1), Ingredient("glowdust", NG, "images/inventoryimages/glowdust.xml")}, TECH.MAGIC_TWO)
AddModRecipe("musha_egg3", {Ingredient("musha_egg2", 1, "images/inventoryimages/musha_egg2.xml"), Ingredient("goldnugget", NO), Ingredient("purplegem", ND), Ingredient("glowdust", NJ, "images/inventoryimages/glowdust.xml")}, TECH.MAGIC_TWO)
AddModRecipe("musha_egg8", {Ingredient("musha_egg3", 1, "images/inventoryimages/musha_egg3.xml"), Ingredient("goldnugget", NP), Ingredient("purplegem", NG), Ingredient("glowdust", NK, "images/inventoryimages/glowdust.xml")}, TECH.MAGIC_THREE)

--musha_book
--Leave it to Kiel, we shouldn't add too many recipes here, it looks crowded.
AddOriginalRecipe("Musha_book_birds", "book_birds", {Ingredient("papyrus", NA), Ingredient("bird_egg", NA)}, TECH.NONE, 1)
AddOriginalRecipe("Musha_book_gardening", "book_gardening", {Ingredient("papyrus", NA), Ingredient("seeds", 1), Ingredient("poop", 1)}, TECH.NONE, 1)
AddOriginalRecipe("Musha_book_sleep", "book_sleep", {Ingredient("papyrus", NA), Ingredient("nightmarefuel", NA)}, TECH.NONE, 1)
AddOriginalRecipe("Musha_book_brimstone", "book_brimstone", {Ingredient("papyrus", NA), Ingredient("redgem", 1)}, TECH.NONE, 1)
AddOriginalRecipe("Musha_book_tentacles", "book_tentacles", {Ingredient("papyrus", NA), Ingredient("tentaclespots", 1)}, TECH.NONE, 1)
