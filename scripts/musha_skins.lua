modimport("scripts/musha_skinsapi.lua")

MakeCharacterSkin("musha", "musha_none", {
    name = "musha",
    base_prefab = "musha",
    type = "base",
    rarity = "Character",
    skin_tags = { "BASE", "MUSHA", },
    skins = { ghost_skin = "ghost_musha_build", normal_skin = "musha_normal", },
    share_bigportrait_name = "musha_none",
    build_name_override = "musha",
})

MakeCharacterSkin("musha", "musha_normal_k", {
    name = "暗夜精灵",
    base_prefab = "musha",
    type = "base",
    rarity = "Elegant",
    skin_tags = { "SHADOW", "BASE", "MUSHA", },
    skins = { ghost_skin = "ghost_musha_build", normal_skin = "musha_normal_k", },
    share_bigportrait_name = "musha_none",
    build_name_override = "musha",
})

MakeCharacterSkin("musha", "musha_normal_old", {
    name = "黄金公主",
    base_prefab = "musha",
    type = "base",
    rarity = "Elegant",
    skin_tags = { "HALLOWED", "BASE", "MUSHA", },
    skins = { ghost_skin = "ghost_musha_build", normal_skin = "musha_normal_old", },
    share_bigportrait_name = "musha_none",
    build_name_override = "musha",
})

MakeCharacterSkin("musha", "musha_qiya", {
    name = "奇犽",
    base_prefab = "musha",
    type = "base",
    rarity = "Elegant",
    skin_tags = { "COSTUME", "BASE", "MUSHA", },
    skins = { ghost_skin = "ghost_musha_build", normal_skin = "musha_qiya", },
    share_bigportrait_name = "musha_none",
    build_name_override = "musha",
})

MakeItemSkin("musha_yamche", "musha_teen",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_tall",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_tall2",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_tall3",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_tall4",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_tall5",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_ice",
        {
            basebuild = "musha_small",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_yamche.xml",
            image = "musha_yamche",
        })

MakeItemSkin("musha_yamche", "musha_small_polly",
        {
            basebuild = "musha_small",
            basebank = "smallbird",
            bank = "polly_rogers",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_rpice.xml",
            image = "musha_rpice",
        })

MakeItemSkin("musha_yamche", "musha_polly",
        {
            basebuild = "musha_small",
            basebank = "smallbird",
            bank = "polly_rogers",
            rarity = "Loyal",
            type = "item",
            name = STRINGS.MUSHA_RIPCE_SKIN,
            atlas = "images/inventoryimages/musha_rpice.xml",
            image = "musha_rpice",
        })

MakeItemSkin("mushasword_frost", "musha_sickle",
        {
            basebuild = "mushasword_frost",
            basebank = "nightmaresword",
            bank = "musha_sickle",
            rarity = "Loyal",
            type = "item",
            atlas = "images/inventoryimages/musha_sickle.xml",
            image = "musha_sickle",
        })
