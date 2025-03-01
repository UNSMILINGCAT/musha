--Musha Menu 菜单栏组件
--STRINGS.UI.CRAFTING_FILTERS.MUSHA = "musha"
--local musha_filter = {
--    name = "MUSHA",
--    atlas = "images/mushatab.xml",
--    image = "mushatab.tex",
--}
--AddRecipeFilter(musha_filter)
local TechTree = require("techtree")

local Difficult_Recipe = GetModConfigData("difficultrecipe")
local Difficult_Recipe_lv = Difficult_Recipe == "easy" and 1 or 2
local Gem_Recipe = GetModConfigData("craftgems")
local science_bonus = GetModConfigData("smartmusha") or 0
science_bonus = science_bonus == "verysmart" and 2 or science_bonus == "smart" and 1 or science_bonus == "normal" and 0 or science_bonus
---------------------------------------------------------------
-----------[[--recipe--]]-----------

local bladeb = Ingredient("mushasword_base", 1)
bladeb.atlas = "images/inventoryimages/mushasword_base.xml"
local armora = Ingredient("armor_mushaa", 1)
armora.atlas = "images/inventoryimages/armor_mushaa.xml"
local phoenixb = Ingredient("mushasword", 1)
phoenixb.atlas = "images/inventoryimages/mushasword.xml"
local phoenixf = Ingredient("mushasword_frost", 1)
phoenixf.atlas = "images/inventoryimages/mushasword_frost.xml"

local phoenix_egg = Ingredient("musha_egg", 1)
phoenix_egg.atlas = "images/inventoryimages/musha_egg.xml"
local phoenix_egg1 = Ingredient("musha_egg1", 1)
phoenix_egg1.atlas = "images/inventoryimages/musha_egg1.xml"
local phoenix_egg2 = Ingredient("musha_egg2", 1)
phoenix_egg2.atlas = "images/inventoryimages/musha_egg2.xml"
local phoenix_egg3 = Ingredient("musha_egg3", 1)
phoenix_egg3.atlas = "images/inventoryimages/musha_egg3.xml"
local phoenix_egg4 = Ingredient("musha_egg4", 1)
phoenix_egg4.atlas = "images/inventoryimages/musha_egg4.xml"
local phoenix_egg5 = Ingredient("musha_egg5", 1)
phoenix_egg5.atlas = "images/inventoryimages/musha_egg5.xml"
local phoenix_egg6 = Ingredient("musha_egg6", 1)
phoenix_egg6.atlas = "images/inventoryimages/musha_egg6.xml"
local phoenix_egg7 = Ingredient("musha_egg7", 1)
phoenix_egg7.atlas = "images/inventoryimages/musha_egg7.xml"
local arong_egg = Ingredient("musha_egg_arong", 1)
arong_egg.atlas = "images/inventoryimages/musha_egg_arong.xml"
local glowdust = Ingredient("glowdust", 1)
glowdust.atlas = "images/inventoryimages/glowdust.xml"
local glowdust2 = Ingredient("glowdust", 2)
glowdust2.atlas = "images/inventoryimages/glowdust.xml"
local glowdust3 = Ingredient("glowdust", 3)
glowdust3.atlas = "images/inventoryimages/glowdust.xml"
local glowdust5 = Ingredient("glowdust", 5)
glowdust5.atlas = "images/inventoryimages/glowdust.xml"
local glowdust10 = Ingredient("glowdust", 10)
glowdust10.atlas = "images/inventoryimages/glowdust.xml"
local glowdust15 = Ingredient("glowdust", 15)
glowdust15.atlas = "images/inventoryimages/glowdust.xml"
local glowdust20 = Ingredient("glowdust", 20)
glowdust20.atlas = "images/inventoryimages/glowdust.xml"
local crystal = Ingredient("cristal", 1)
crystal.atlas = "images/inventoryimages/cristal.xml"
local crystal2 = Ingredient("cristal", 2)
crystal2.atlas = "images/inventoryimages/cristal.xml"
local crystal3 = Ingredient("cristal", 3)
crystal3.atlas = "images/inventoryimages/cristal.xml"
local greenf = Ingredient("green_fruit", 1)
greenf.atlas = "images/inventoryimages/green_fruit.xml"
local greenfk = Ingredient("green_fruit_cooked", 1)
greenfk.atlas = "images/inventoryimages/green_fruit_cooked.xml"
local broken_arrow = Ingredient("arrowm_broken", 1)
broken_arrow.atlas = "images/inventoryimages/arrowm_broken.xml"

local bunny_scout = Ingredient("hat_mbunny", 1)
bunny_scout.atlas = "images/inventoryimages/hat_mbunny.xml"
local iron_cat = Ingredient("hat_mwildcat", 1)
iron_cat.atlas = "images/inventoryimages/hat_mwildcat.xml"

---公主初始科技点
local function musha_science_bonus(inst)
    if inst.components.builder then
        inst.components.builder.science_bonus = science_bonus
    end
end
AddPrefabPostInit("musha", musha_science_bonus)

--Leave it to Kiel, we shouldn't add too many recipes here, it looks crowded.
local musha_book_gardening = {
    --园艺学
    name = "book_gardening",
    ingredients = {
        { Ingredient("papyrus", 2), Ingredient("seeds", 1), Ingredient("poop", 1) }
    },
    tech = TECH.NONE,
    config = {
        builder_tag = "musha",
    }
}
AddRecipe2(musha_book_gardening.name, musha_book_gardening.ingredients[1], musha_book_gardening.tech, musha_book_gardening.config, { CRAFTING_FILTERS.CHARACTER.name })

local musha_nametag = {
    --命名项圈
    name = "musha_nametag",
    ingredients = {
        { Ingredient("charcoal", 1), Ingredient("papyrus", 1) }
    },
    tech = TECH.NONE,
    config = {
        atlas = "images/inventoryimages/musha_nametag.xml",
        image = "musha_nametag.tex",
    }
}
AddRecipe2(musha_nametag.name, musha_nametag.ingredients[1], musha_nametag.tech, musha_nametag.config)
local musha_recipe = {
    {
        --光尘
        name = "glowdust",
        ingredients = { { Ingredient("ash", 1), Ingredient("honey", 5), greenfk }, { Ingredient("ash", 1), Ingredient("honey", 5), greenfk } },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/glowdust.xml",
            image = "glowdust.tex",
            allowautopick = true
        }
    },
    {
        --能量饮料
        name = "portion_e",
        ingredients = { { glowdust, Ingredient("redgem", 1), Ingredient("nightmarefuel", 1) }, { glowdust3, Ingredient("redgem", 1), Ingredient("nightmarefuel", 1) } },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/portion_e.xml",
            image = "portion_e.tex",
            allowautopick = true
        }
    },
    {
        --箭
        name = "arrowm1",
        ingredients = {
            { Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_crow", 1) },
            { Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_crow", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            numtogive = 2,
            builder_tag = "musha",
            atlas = "images/inventoryimages/dummy_arrow0.xml",
            image = "dummy_arrow0.tex",
            product = "musha_arrow",
        }
    },
    {
        --箭
        name = "arrowm2",
        ingredients = {
            { Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_robin", 1) },
            { Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_robin", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            numtogive = 2,
            builder_tag = "musha",
            atlas = "images/inventoryimages/dummy_arrow1.xml",
            image = "dummy_arrow1.tex",
            product = "musha_arrow"
        }
    },
    {
        --箭
        name = "arrowm3",
        ingredients = {
            { Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_robin_winter", 1) },
            { Ingredient("stinger", 1), Ingredient("twigs", 1), Ingredient("feather_robin_winter", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            numtogive = 2,
            builder_tag = "musha",
            atlas = "images/inventoryimages/dummy_arrow2.xml",
            image = "dummy_arrow2.tex",
            product = "musha_arrow"
        }
    },
    {
        --箭
        name = "arrowm4",
        ingredients = {
            { Ingredient("stinger", 3), Ingredient("twigs", 3), Ingredient("feather_canary", 1) },
            { Ingredient("stinger", 3), Ingredient("twigs", 3), Ingredient("feather_canary", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            numtogive = 6,
            builder_tag = "musha",
            atlas = "images/inventoryimages/dummy_arrow4.xml",
            image = "dummy_arrow4.tex",
            product = "musha_arrow"
        }
    },
    {
        --箭
        name = "musha_arrow",
        ingredients = {
            { broken_arrow, Ingredient("twigs", 1) },
            { broken_arrow, Ingredient("twigs", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/dummy_arrow3.xml",
            image = "dummy_arrow3.tex",
            allowautopick = true
        }
    },
    {
        --金枪鱼罐头
        name = "tunacan_musha",
        ingredients = {
            { GLOBAL.Ingredient("fish_cooked", 1), GLOBAL.Ingredient("charcoal", 1) },
            { GLOBAL.Ingredient("fish_cooked", 1), GLOBAL.Ingredient("charcoal", 1) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/tunacan_musha.xml",
            image = "tunacan_musha.tex"
        }
    },
    {
        --茅草棚
        name = "musha_hut",
        ingredients = {
            { GLOBAL.Ingredient("log", 2), Ingredient("cutgrass", 3), Ingredient("rope", 2), },
            { GLOBAL.Ingredient("log", 4), Ingredient("cutgrass", 6), Ingredient("rope", 3), }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            placer = "musha_hut_placer",
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_hut.xml",
            image = "musha_hut.tex"
        }
    },
    --{
    --    --
    --    name = "shadowmusha_storage",
    --    ingredients = { { Ingredient("ash", 1), Ingredient("honey", 5) } },
    --    tech = TECH.NONE,
    --    config = {
    --        placer = "shadowmusha_storage_placer",
    --        builder_tag = "musha",
    --        atlas = "images/inventoryimages/musha_shadow.xml",
    --        image = "musha_shadow.tex",
    --    }
    --},
    {
        --桂树
        name = "moontree_musha",
        ingredients = {
            { glowdust10, GLOBAL.Ingredient("livinglog", 10), phoenix_egg },
            { glowdust20, GLOBAL.Ingredient("livinglog", 25), phoenix_egg }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            placer = "moontree_musha_placer",
            builder_tag = "musha",
            atlas = "images/inventoryimages/moontree_musha.xml",
            image = "moontree_musha.tex"
        }
    },
    {
        --Musha的青蛙火炉
        name = "musha_oven",
        ingredients = {
            { crystal, Ingredient("froglegs", 5), Ingredient("cutstone", 3), },
            { crystal2, Ingredient("froglegs", 10), Ingredient("cutstone", 6), }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            placer = "musha_oven_placer",
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_oven.xml",
            image = "musha_oven.tex"
        }
    },
    {
        --Musha的熔炉
        name = "forge_musha",
        ingredients = {
            { GLOBAL.Ingredient("gears", 1), GLOBAL.Ingredient("redgem", 3), GLOBAL.Ingredient("dragon_scales", 1), GLOBAL.Ingredient("rocks", 10) },
            { GLOBAL.Ingredient("gears", 2), GLOBAL.Ingredient("redgem", 6), GLOBAL.Ingredient("dragon_scales", 1), GLOBAL.Ingredient("rocks", 20) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            placer = "forge_musha_placer",
            builder_tag = "musha",
            atlas = "images/inventoryimages/forge_musha.xml",
            image = "forge_musha.tex"
        }
    },
    {
        --Musha的帐篷
        name = "tent_musha",
        ingredients = {
            { glowdust3, Ingredient("fireflies", 1), Ingredient("papyrus", 3), Ingredient("cutgrass", 15), },
            { glowdust5, Ingredient("fireflies", 1), Ingredient("papyrus", 6), Ingredient("cutgrass", 30), }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            placer = "tent_musha_placer",
            builder_tag = "musha",
            atlas = "images/inventoryimages/tent_musha.xml",
            image = "tent_musha.tex"
        }
    },
    {
        --损坏的剑刃
        name = "mushasword_base",
        ingredients = {
            { glowdust, GLOBAL.Ingredient("goldnugget", 1) },
            { glowdust, GLOBAL.Ingredient("goldnugget", 2) }
        },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/mushasword_base.xml",
            image = "mushasword_base.tex"
        }
    },
    {
        --凤凰剑
        name = "mushasword",
        ingredients = {
            { bladeb, GLOBAL.Ingredient("redgem", 2), glowdust },
            { bladeb, GLOBAL.Ingredient("redgem", 4), glowdust }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/mushasword.xml",
            image = "mushasword.tex"
        }
    },
    {
        --冰霜凤凰剑
        name = "mushasword_frost",
        ingredients = {
            { bladeb, GLOBAL.Ingredient("bluegem", 2), glowdust },
            { bladeb, GLOBAL.Ingredient("bluegem", 4), glowdust }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/mushasword_frost.xml",
            image = "mushasword_frost.tex"
        }
    },
    {
        --剑-弓
        name = "bowm",
        ingredients = {
            { phoenixb, GLOBAL.Ingredient("spidergland", 6), glowdust },
            { phoenixb, GLOBAL.Ingredient("spidergland", 12), glowdust3 }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/bowm.xml",
            image = "bowm.tex"
        }
    },
    {
        --凤凰长剑
        name = "phoenixspear",
        ingredients = {
            { phoenixb, phoenixf, GLOBAL.Ingredient("goldnugget", 20), glowdust2 },
            { phoenixb, phoenixf, GLOBAL.Ingredient("goldnugget", 30), glowdust3 }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/phoenixspear.xml",
            image = "phoenixspear.tex"
        }
    },
    {
        --凤凰斧
        name = "mushasword4",
        ingredients = {
            { Ingredient("goldnugget", 80), Ingredient("purplegem", 6), GLOBAL.Ingredient("greengem", 6), crystal },
            { Ingredient("goldnugget", 160), Ingredient("purplegem", 12), GLOBAL.Ingredient("greengem", 12), crystal }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/mushasword4.xml",
            image = "mushasword4.tex"
        }
    },
    {
        --冰霜之锤
        name = "frosthammer",
        ingredients = {
            { GLOBAL.Ingredient("deerclops_eyeball", 1), GLOBAL.Ingredient("bluegem", 12), GLOBAL.Ingredient("livinglog", 5), GLOBAL.Ingredient("gears", 3) },
            { GLOBAL.Ingredient("deerclops_eyeball", 1), GLOBAL.Ingredient("bluegem", 24), GLOBAL.Ingredient("livinglog", 10), GLOBAL.Ingredient("gears", 6) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/frosthammer.xml",
            image = "frosthammer.tex"
        }
    },
    {
        --Musha的盔甲
        name = "armor_mushaa",
        ingredients = {
            { glowdust, GLOBAL.Ingredient("goldnugget", 10), Ingredient("rope", 2) },
            { glowdust3, GLOBAL.Ingredient("goldnugget", 20), Ingredient("rope", 3) }
        },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/armor_mushaa.xml",
            image = "armor_mushaa.tex"
        }
    },
    {
        --冰霜战甲
        name = "broken_frosthammer",
        ingredients = {
            { armora, GLOBAL.Ingredient("bluegem", 5), GLOBAL.Ingredient("butterfly", 5), GLOBAL.Ingredient("gears", 2) },
            { armora, GLOBAL.Ingredient("bluegem", 10), GLOBAL.Ingredient("butterfly", 10), GLOBAL.Ingredient("gears", 4) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/broken_frosthammer.xml",
            image = "broken_frosthammer.tex"
        }
    },
    {
        --公主的盔甲
        name = "armor_mushab",
        ingredients = {
            { armora, GLOBAL.Ingredient("goose_feather", 10), GLOBAL.Ingredient("orangegem", 3), GLOBAL.Ingredient("bearger_fur", 2) },
            { armora, GLOBAL.Ingredient("goose_feather", 20), GLOBAL.Ingredient("orangegem", 5), GLOBAL.Ingredient("bearger_fur", 4) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/armor_mushab.xml",
            image = "armor_mushab.tex"
        }
    },
    {
        --海盗箱子
        name = "pirateback",
        ingredients = {
            { armora, GLOBAL.Ingredient("goldnugget", 30), GLOBAL.Ingredient("yellowgem", 2), GLOBAL.Ingredient("livinglog", 4) },
            { armora, GLOBAL.Ingredient("goldnugget", 60), GLOBAL.Ingredient("yellowgem", 3), GLOBAL.Ingredient("livinglog", 8) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/pirateback.xml",
            image = "pirateback.tex"
        }
    },
    {
        --兔子侦察帽
        name = "hat_mbunny",
        ingredients = {
            { GLOBAL.Ingredient("cutgrass", 8), GLOBAL.Ingredient("redgem", 1), GLOBAL.Ingredient("deserthat", 1) },
            { GLOBAL.Ingredient("cutgrass", 12), GLOBAL.Ingredient("redgem", 2), GLOBAL.Ingredient("deserthat", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/hat_mbunny.xml",
            image = "hat_mbunny.tex"
        }
    },
    {
        --钢铁猫头盔
        name = "hat_mwildcat",
        ingredients = {
            { bunny_scout, GLOBAL.Ingredient("purplegem", 2), GLOBAL.Ingredient("gears", 2) },
            { bunny_scout, GLOBAL.Ingredient("purplegem", 4), GLOBAL.Ingredient("gears", 4) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/hat_mwildcat.xml",
            image = "hat_mwildcat.tex"
        }
    },
    {
        --钢铁兔子帽
        name = "hat_mbunnya",
        ingredients = {
            { bunny_scout, GLOBAL.Ingredient("walrus_tusk", 1), GLOBAL.Ingredient("orangegem", 1) },
            { bunny_scout, GLOBAL.Ingredient("walrus_tusk", 2), GLOBAL.Ingredient("orangegem", 2) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/hat_mbunnya.xml",
            image = "hat_mbunnya.tex"
        }
    },
    {
        --精灵公主皇冠
        name = "hat_mprincess",
        ingredients = {
            { glowdust3, GLOBAL.Ingredient("redgem", 4), GLOBAL.Ingredient("amulet", 1) },
            { glowdust5, GLOBAL.Ingredient("redgem", 3), GLOBAL.Ingredient("amulet", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/hat_mprincess.xml",
            image = "hat_mprincess.tex"
        }
    },
    {
        --凤凰头盔
        name = "hat_mphoenix",
        ingredients = {
            { GLOBAL.Ingredient("panflute", 1), GLOBAL.Ingredient("dragon_scales", 1), GLOBAL.Ingredient("yellowgem", 1), GLOBAL.Ingredient("greengem", 1) },
            { GLOBAL.Ingredient("panflute", 1), GLOBAL.Ingredient("dragon_scales", 1), GLOBAL.Ingredient("yellowgem", 2), GLOBAL.Ingredient("greengem", 2) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/hat_mphoenix.xml",
            image = "hat_mphoenix.tex"
        }
    },
    {
        --Musha短笛
        name = "musha_flute",
        ingredients = {
            { glowdust5, GLOBAL.Ingredient("horn", 1), GLOBAL.Ingredient("spidergland", 20) },
            { glowdust10, GLOBAL.Ingredient("horn", 1), GLOBAL.Ingredient("spidergland", 40) }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_flute.xml",
            image = "musha_flute.tex"
        }
    },
    {
        --水晶糖果
        name = "cristal",
        ingredients = {
            { glowdust3, GLOBAL.Ingredient("bluegem", 1) },
            { glowdust5, GLOBAL.Ingredient("purplegem", 1) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/cristal.xml",
            image = "cristal.tex",
            allowautopick = true
        }
    },
    {
        --毛茸茸的蛋
        name = "musha_egg_arong",
        ingredients = {
            { glowdust5, Ingredient("amulet", 1), Ingredient("beefalowool", 30), Ingredient("purplegem", 4) },
            { glowdust5, Ingredient("amulet", 1), Ingredient("beefalowool", 60), Ingredient("purplegem", 8) }
        },
        tech = TECH.SCIENCE_ONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg_arong.xml",
            image = "musha_egg_arong.tex"
        }
    },
    {
        --超级凤凰蛋
        name = "musha_egg_random",
        ingredients = {
            { phoenix_egg, glowdust3 },
            { phoenix_egg, glowdust5 }
        },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg_random.xml",
            image = "musha_egg_random.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg",
        ingredients = {
            { GLOBAL.Ingredient("amulet", 1), GLOBAL.Ingredient("redgem", 7), GLOBAL.Ingredient("bluegem", 7) },
            { GLOBAL.Ingredient("amulet", 1), GLOBAL.Ingredient("redgem", 15), GLOBAL.Ingredient("bluegem", 15) }
        },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg.xml",
            image = "musha_egg.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg1",
        ingredients = {
            { phoenix_egg, GLOBAL.Ingredient("goldnugget", 2) },
            { phoenix_egg, GLOBAL.Ingredient("goldnugget", 4), glowdust }
        },
        tech = TECH.NONE,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg1.xml",
            image = "musha_egg1.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg2",
        ingredients = {
            { phoenix_egg1, GLOBAL.Ingredient("goldnugget", 5) },
            { phoenix_egg1, GLOBAL.Ingredient("goldnugget", 10), glowdust }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg2.xml",
            image = "musha_egg2.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg3",
        ingredients = {
            { phoenix_egg2, GLOBAL.Ingredient("goldnugget", 10) },
            { phoenix_egg2, GLOBAL.Ingredient("goldnugget", 20), glowdust }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg3.xml",
            image = "musha_egg3.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg4",
        ingredients = {
            { phoenix_egg3, GLOBAL.Ingredient("goldnugget", 15), glowdust },
            { phoenix_egg3, GLOBAL.Ingredient("goldnugget", 30), glowdust3 }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg4.xml",
            image = "musha_egg4.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg5",
        ingredients = {
            { phoenix_egg4, GLOBAL.Ingredient("goldnugget", 20), GLOBAL.Ingredient("purplegem", 1), glowdust3 },
            { phoenix_egg4, GLOBAL.Ingredient("goldnugget", 40), GLOBAL.Ingredient("purplegem", 1), glowdust10 }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg5.xml",
            image = "musha_egg5.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg6",
        ingredients = {
            { phoenix_egg5, GLOBAL.Ingredient("goldnugget", 30), GLOBAL.Ingredient("purplegem", 2), glowdust5 },
            { phoenix_egg5, GLOBAL.Ingredient("goldnugget", 60), GLOBAL.Ingredient("purplegem", 5), glowdust15 }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg6.xml",
            image = "musha_egg6.tex"
        }
    },
    {
        --凤凰蛋
        name = "musha_egg7",
        ingredients = {
            { phoenix_egg6, GLOBAL.Ingredient("goldnugget", 40), GLOBAL.Ingredient("purplegem", 5), glowdust10 },
            { phoenix_egg6, GLOBAL.Ingredient("goldnugget", 80), GLOBAL.Ingredient("purplegem", 10), glowdust20 }
        },
        tech = TECH.SCIENCE_TWO,
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/musha_egg7.xml",
            image = "musha_egg7.tex"
        }
    },
}
if Gem_Recipe == "color" then
    local gem_color = {
        {
            --
            name = "bluegem",
            ingredients = {
                { Ingredient("redgem", 1), glowdust }
            },
            tech = TECH.NONE,
            config = {
                builder_tag = "musha",
                allowautopick = true
            }
        },
        {
            --
            name = "redgem",
            ingredients = {
                { Ingredient("bluegem", 1), glowdust }
            },
            tech = TECH.NONE,
            config = {
                builder_tag = "musha",
                allowautopick = true
            }
        },
        {
            --
            name = "greengem",
            ingredients = {
                { Ingredient("purplegem", 8), Ingredient("goldnugget", 15), glowdust5 }
            },
            tech = TECH.SCIENCE_TWO,
            config = {
                builder_tag = "musha",
                allowautopick = true
            }
        },
        {
            --
            name = "yellowgem",
            ingredients = {
                { Ingredient("purplegem", 8), Ingredient("goldnugget", 15), glowdust5 }
            },
            tech = TECH.SCIENCE_TWO,
            config = {
                builder_tag = "musha",
                allowautopick = true
            }
        },
        {
            --
            name = "orangegem",
            ingredients = {
                { Ingredient("purplegem", 8), Ingredient("goldnugget", 15), glowdust5 }
            },
            tech = TECH.SCIENCE_TWO,
            config = {
                builder_tag = "musha",
                allowautopick = true
            }
        },
    }
    for _, v in ipairs(gem_color) do
        local ingredientId = #v.ingredients >= Difficult_Recipe_lv and Difficult_Recipe_lv or 1
        AddRecipe2(v.name, v.ingredients[ingredientId], v.tech, v.config, { CRAFTING_FILTERS.CHARACTER.name })
    end
end
if TUNING.MYTH_WORDS_MOD_OPEN then
    local myth_fly = {
        --
        name = "musha_myth_flyskill",
        ingredients = {
            { Ingredient(CHARACTER_INGREDIENT.SANITY, 15) }
        },
        tech = TechTree.Create(TECH.LOST),
        config = {
            builder_tag = "musha",
            atlas = "images/inventoryimages/myth_flyskill.xml",
            image = "myth_flyskill.tex",
            product = "myth_flyskill"
        }
    }
    AddRecipe2(myth_fly.name, myth_fly.ingredients[1], myth_fly.tech, myth_fly.config, { CRAFTING_FILTERS.CHARACTER.name })
end
for _, v in ipairs(musha_recipe) do
    local ingredientId = 1
    if #v.ingredients >= Difficult_Recipe_lv then
        ingredientId = Difficult_Recipe_lv
    end
    AddRecipe2(v.name, v.ingredients[ingredientId], v.tech, v.config, { CRAFTING_FILTERS.CHARACTER.name })
end