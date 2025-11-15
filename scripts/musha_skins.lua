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
local musha_yamche_skin_data = {
    basebuild = "musha_small",
    rarity = "Loyal",
    type = "item",
    name = STRINGS.MUSHA_RIPCE_SKIN,
    baseatlas = "images/inventoryimages/musha_yamche.xml",
    baseimage = "musha_yamche",
    atlas = "images/inventoryimages/musha_yamche.xml",
    image = "musha_yamche",
}
local musha_yamche_skin_data_polly = {
    basebuild = "musha_small",
    basebank = "smallbird",
    bank = "polly_rogers",
    rarity = "Loyal",
    type = "item",
    name = STRINGS.MUSHA_RIPCE_SKIN,
    baseatlas = "images/inventoryimages/musha_yamche.xml",
    baseimage = "musha_yamche",
    atlas = "images/inventoryimages/musha_yamche.xml",
    image = "musha_yamche",
}
local musha_yamche_skin_list = {
    { "musha_teen", shallowcopy(musha_yamche_skin_data) },
    { "musha_tall", shallowcopy(musha_yamche_skin_data) },
    { "musha_tall2", shallowcopy(musha_yamche_skin_data) },
    { "musha_tall3", shallowcopy(musha_yamche_skin_data) },
    { "musha_tall4", shallowcopy(musha_yamche_skin_data) },
    { "musha_tall5", shallowcopy(musha_yamche_skin_data) },
    { "musha_ice", shallowcopy(musha_yamche_skin_data) },
    { "musha_small_polly", shallowcopy(musha_yamche_skin_data_polly) },
    { "musha_polly", shallowcopy(musha_yamche_skin_data_polly) },
}
local musha_yamche_skins = {
    musha_yamche = deepcopy(musha_yamche_skin_list),
    musha_yamche_super = deepcopy(musha_yamche_skin_list)
}
for k, v in pairs(musha_yamche_skins) do
    for _, j in pairs(v) do
        MakeItemSkin(k, j[1], j[2])
    end
end

--local function CreateData(data)
--    return {
--        baseprefab = "musha_amulet",
--        basebuild = "amulets",
--        baseanim = "yellowamulet",
--        baseimage = "yellowamulet",
--        build = data.name,
--        image = data.name,
--        base_prefab = data.base_prefab,
--        type = data.type,
--        rarity = data.rarity,
--        skin_tags = data.skin_tags,
--        release_group = data.release_group,
--        init_fn = data.init_fn
--    }
--end
--
----加载官方所有皮肤，并放入到Prefabs里面
--local Prefabs = {}
--local fn, _ = loadfile("prefabs/skinprefabs.lua")
--local ret = { fn() }
--for _, v in pairs(ret) do
--    Prefabs[v.name] = v
--end
----
--local a = {
--    pirateback = "treasurechest",
--    pirateback_chest = "treasurechest",
--}
--for k, v in pairs(a) do
--    local skins = PREFAB_SKINS[v]
--    if skins then
--        for i, j in pairs(skins) do
--            local data = Prefabs[v]
--            if data then
--                --MakeItemSkin("musha_amulet", v, CreateData(data))
--            end
--        end
--    end
--end
--海盗箱子皮肤


--MakeItemSkin("musha_yamche", "musha_teen",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_tall",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_tall2",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_tall3",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_tall4",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_tall5",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_ice",
--        {
--            basebuild = "musha_small",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_yamche.xml",
--            image = "musha_yamche",
--        })
--
--MakeItemSkin("musha_yamche", "musha_small_polly",
--        {
--            basebuild = "musha_small",
--            basebank = "smallbird",
--            bank = "polly_rogers",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_rpice.xml",
--            image = "musha_rpice",
--        })
--
--MakeItemSkin("musha_yamche", "musha_polly",
--        {
--            basebuild = "musha_small",
--            basebank = "smallbird",
--            bank = "polly_rogers",
--            rarity = "Loyal",
--            type = "item",
--            name = STRINGS.MUSHA_RIPCE_SKIN,
--            atlas = "images/inventoryimages/musha_rpice.xml",
--            image = "musha_rpice",
--        })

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
