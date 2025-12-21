local isCh = locale == "zh" or locale == "zhr"

name = isCh and "精灵公主[修复版]" or "Musha[bug fix]"
version = "14.9.59"
description = isCh and
        "[ 版本 :  14.2.4 ]\n-------------------------\n[        信息       ]\n状态-(L)   技能-(K)  外观-(O,F5)\n[       主动技能       ]\n闪电/女武神-(R)  暗影-(G)  护盾-(C) \n音乐/嗅觉-(X)   睡眠/Wakeup-(T) \n[  凤凰  ]\n跟随-(Z)  战斗-(V)  收集-(B) \n[   Arong   ]: 跟随-(F1) [   Dall   ]: 跟随-(F2)" or
        "[ Version :  14.2.4 ]\n-------------------------\n[        Information       ]\nStat-(L)   Skill-(K)  Visual-(O,F5)\n[       Active Skills       ]\nLightning/Valkyrie-(R)  Shadow-(G)  Shield-(C) \nMusic/Sniff-(X)   Sleep/Wakeup-(T) \n[  Yamche  ]\nFollow-(Z)  Battle-(V)  Gather-(B) \n[   Arong   ]: Follow-(F1) [   Dall   ]: Follow-(F2)"
author = "原作者：Sunnyyyyholic"
--version_compatible = ""
--forumthread = "http://forums.kleientertainment.com/files/file/529-puppy-princess-full-version/"
forumthread = ""

-- This lets other players know if your mod is out of date, update it to match the current version in the game
api_version = 10
priority = -100000

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false

all_clients_require_mod = true
client_only_mod = false
server_only_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = { "musha", "musha_fix" }

local key_options = {
    { description = "TAB", data = 9 },
    { description = "KP_PERIOD", data = 266 },
    { description = "KP_DIVIDE", data = 267 },
    { description = "KP_MULTIPLY", data = 268 },
    { description = "KP_MINUS", data = 269 },
    { description = "KP_PLUS", data = 270 },
    { description = "KP_ENTER", data = 271 },
    { description = "KP_EQUALS", data = 272 },
    { description = "MINUS", data = 45 },
    { description = "EQUALS", data = 61 },
    { description = "SPACE", data = 32 },
    { description = "ENTER", data = 13 },
    { description = "ESCAPE", data = 27 },
    { description = "HOME", data = 278 },
    { description = "INSERT", data = 277 },
    { description = "DELETE", data = 127 },
    { description = "END", data = 279 },
    { description = "PAUSE", data = 19 },
    { description = "PRINT", data = 316 },
    { description = "CAPSLOCK", data = 301 },
    { description = "SCROLLOCK", data = 302 },
    { description = "RSHIFT", data = 303 }, -- use SHIFT instead
    { description = "LSHIFT", data = 304 }, -- use SHIFT instead
    { description = "RCTRL", data = 305 }, -- use CTRL instead
    { description = "LCTRL", data = 306 }, -- use CTRL instead
    { description = "RALT", data = 307 }, -- use ALT instead
    { description = "LALT", data = 308 }, -- use ALT instead
    { description = "ALT", data = 400 },
    { description = "CTRL", data = 401 },
    { description = "SHIFT", data = 402 },
    { description = "BACKSPACE", data = 8 },
    { description = "PERIOD", data = 46 },
    { description = "SLASH", data = 47 },
    { description = "LEFTBRACKET", data = 91 },
    { description = "BACKSLASH", data = 92 },
    { description = "RIGHTBRACKET", data = 93 },
    { description = "TILDE", data = 96 },
    { description = "A", data = 97 },
    { description = "B", data = 98 },
    { description = "C", data = 99 },
    { description = "D", data = 100 },
    { description = "E", data = 101 },
    { description = "F", data = 102 },
    { description = "G", data = 103 },
    { description = "H", data = 104 },
    { description = "I", data = 105 },
    { description = "J", data = 106 },
    { description = "K", data = 107 },
    { description = "L", data = 108 },
    { description = "M", data = 109 },
    { description = "N", data = 110 },
    { description = "O", data = 111 },
    { description = "P", data = 112 },
    { description = "Q", data = 113 },
    { description = "R", data = 114 },
    { description = "S", data = 115 },
    { description = "T", data = 116 },
    { description = "U", data = 117 },
    { description = "V", data = 118 },
    { description = "W", data = 119 },
    { description = "X", data = 120 },
    { description = "Y", data = 121 },
    { description = "Z", data = 122 },
    { description = "F1", data = 282 },
    { description = "F2", data = 283 },
    { description = "F3", data = 284 },
    { description = "F4", data = 285 },
    { description = "F5", data = 286 },
    { description = "F6", data = 287 },
    { description = "F7", data = 288 },
    { description = "F8", data = 289 },
    { description = "F9", data = 290 },
    { description = "F10", data = 291 },
    { description = "F11", data = 292 },
    { description = "F12", data = 293 },

    { description = "UP", data = 273 },
    { description = "DOWN", data = 274 },
    { description = "RIGHT", data = 275 },
    { description = "LEFT", data = 276 },
    { description = "PAGEUP", data = 280 },
    { description = "PAGEDOWN", data = 281 },

    { description = "0", data = 48 },
    { description = "1", data = 49 },
    { description = "2", data = 50 },
    { description = "3", data = 51 },
    { description = "4", data = 52 },
    { description = "5", data = 53 },
    { description = "6", data = 54 },
    { description = "7", data = 55 },
    { description = "8", data = 56 },
    { description = "9", data = 57 },
}
local function header(label)
    return { name = "", label = label, hover = "", options = { { description = "", data = false } }, default = false }
end

configuration_options = {
    {
        name = "modlanguage",
        label = isCh and "语言" or "Mod Language",
        hover = isCh and "选择语言" or "[*]If your server has a cave, you have to select a language.\n[*]케이브 포함 서버인 경우 언어를 선택해야합니다.               \n[*]如果你的服务器有一个洞穴，你必须选择一种语言.            \n[*]Если на вашем сервере есть пещера, вы должны выбрать язык.",
        options = {
            { description = "自动", data = "auto" },
            { description = "英语", data = "_en" },
            { description = "韩语", data = "_ko" },
            { description = "中文", data = "_cn" },
            { description = "俄语", data = "_ru" },
        },
        default = "auto",
    },
    {
        name = "key",
        label = isCh and "信息 : 等级" or "Infomation : Level",
        hover = isCh and "显示当前等级信息" or "Show current level",
        client = true,
        options = key_options,
        default = 108,
    },

    {
        name = "key5",
        label = isCh and "信息 : 技能" or "Infomation : Skill",
        hover = isCh and "显示当前技能信息" or "Show current skills",
        client = true,
        options = key_options,
        default = 107,
    },
    {
        name = "key2",
        label = isCh and "激活闪电和女武神" or "Active Lightning and Valkyrie",
        hover = isCh and "激活主动技与瓦尔基里状态" or "Power Lightning and Valkyrie",
        client = true,
        options = key_options,
        default = 114,
    },
    {
        name = "key11",
        label = isCh and "隐藏并偷袭" or "Hide and Sneak attack",
        hover = isCh and "隐藏在阴影中并暗杀敌人" or "Hide in shadow and assassinate enemy",
        client = true,
        options = key_options,
        default = 103,
    },
    {
        name = "key3",
        label = isCh and "激活护盾" or "Active Shield",
        hover = isCh and "激活一个无敌的护盾，这是临时的！" or "Spark Shield Spell",
        client = true,
        options = key_options,
        default = 99,
    },

    {
        name = "key4",
        label = isCh and "吹奏音乐" or "Active Performance",
        hover = isCh and "吹奏音乐，召唤你的朋友！" or "Performance and summon",
        client = true,
        options = key_options,
        default = 120,
    },
    {
        name = "key12",
        label = isCh and "激活睡眠" or "Active Sleep",
        hover = isCh and "睡觉或唤醒" or "Sleep or Wake",
        options = key_options,
        client = true,
        default = 116,
    },
    {
        name = "key7",
        label = isCh and "按住切换外观" or "Hold to Visual",
        hover = isCh and "更改精灵公主外观" or "Change Musha's appearance",
        client = true,
        options = key_options,
        default = 286, --F5
    },


    {
        name = "key15",
        label = isCh and "重置 [保持外观]" or "Resest [Hold Visual]",
        hover = isCh and "回到初始外观" or "return to base appearance.",
        client = true,
        options = key_options,
        default = 111,
    },

    {
        name = "key6",
        label = isCh and "凤凰命令: 跟随或停留" or "Yamche Order: Follow or Stay",
        hover = isCh and "命令：[跟随、停留或召回]" or "Command: [Follow or Stay and Retreat]",
        client = true,
        options = key_options,
        default = 122,
    },
    {
        name = "key8",
        label = isCh and "凤凰 命令：战斗命令" or "Yamche Order: Battle Command",
        hover = isCh and "命令：[追猎，防御，躲避]" or "Command: [Hunt,Guard,Avoid]",
        client = true,
        options = key_options,
        default = 118,
    },
    {
        name = "key9",
        label = isCh and "凤凰 命令：收集" or "Yamche-Order: Gethering",
        hover = isCh and "命令：[收集物品]" or "Command: [Gethering Stuffs]",
        client = true,
        options = key_options,
        default = 98,
    },
    {
        name = "yamche_worker",
        label = "凤凰 命令：工作",
        hover = "命令：[砍树，挖矿，铲树根]",
        client = true,
        options = key_options,
        default = 110,
    },
    {
        name = "key13",
        label = isCh and "牛的命令：跟随或停留" or "Arong Order: Follow or Stay",
        hover = isCh and "伙伴 Arong" or "Companion Arong",
        client = true,
        options = key_options,
        default = 282,
    },
    {
        name = "key14",
        label = isCh and "树人 命令：跟随或停留" or "Dall Order: Follow or Stay",
        hover = isCh and "伙伴 Dall" or "Companion Dall",
        client = true,
        options = key_options,
        default = 283,
    },
    {
        name = "difficultmana",
        label = isCh and "Musha法力值" or "Difficulty -Mana",
        hover = isCh and "Musha的法力值回复速度." or "difficulty of mana regen",
        options = {
            { description = isCh and "萌新" or "VeryEasy", data = "dmana_veasy" },
            { description = isCh and "简单" or "Easy", data = "dmana_easy" },
            { description = isCh and "正常" or "Normal", data = "dmana_normal" },
            { description = isCh and "困难" or "Hard", data = "dmana_hard" },
            { description = isCh and "地狱" or "Hardcore", data = "dmana_hardcore" },
        },
        default = "dmana_normal",
    },
    {
        name = "difficultysniff",
        label = isCh and "Musha宝藏" or "Difficulty -Sniff",
        hover = isCh and "Musha能更容易挖到宝藏吗？" or "treasure smell",
        options = {
            { description = isCh and "简单" or "Easy", data = "easy" },
            { description = isCh and "正常" or "Normal", data = "normal" },
            { description = isCh and "困难" or "Hard", data = "hard" },
            { description = isCh and "地狱" or "Hardcore", data = "hardcore" },
        },
        default = "normal",
    },
    {
        name = "difficulttired",
        label = isCh and "Musha疲劳值" or "Difficulty -Tired",
        hover = isCh and "是否更容易疲惫" or "difficulty of Tired",
        options = {
            { description = isCh and "萌新" or "VeryEasy", data = "dtired_veasy" },
            { description = isCh and "简单" or "Easy", data = "dtired_easy" },
            { description = isCh and "正常" or "Normal", data = "dtired_normal" },
            { description = isCh and "困难" or "Hard", data = "dtired_hard" },
            { description = isCh and "地狱" or "Hardcore", data = "dtired_hardcore" },
        },
        default = "dtired_normal",
    },
    {
        name = "difficultsleep",
        label = isCh and "Musha睡眠" or "Difficulty -Sleep",
        hover = isCh and "睡觉时回复多少体力？" or "how much regenerate [Sleep] during sleeping",
        options = {
            { description = isCh and "萌新" or "VeryEasy", data = "dsleep_veasy" },
            { description = isCh and "简单" or "Easy", data = "dsleep_easy" },
            { description = isCh and "正常" or "Normal", data = "dsleep_normal" },
            { description = isCh and "困难" or "Hard", data = "dsleep_hard" },
            { description = isCh and "地狱" or "Hardcore", data = "dsleep_hardcore" },
        },
        default = "dsleep_normal",
    },
    {
        name = "difficultmusic",
        label = isCh and "Musha演奏值" or "Difficulty -Music",
        hover = isCh and "睡觉时回复多少音乐？" or "how much regenerate [Music] during sleeping",
        options = {
            { description = isCh and "萌新" or "VeryEasy", data = "dmusic_veasy" },
            { description = isCh and "简单" or "Easy", data = "dmusic_easy" },
            { description = isCh and "正常" or "Normal", data = "dmusic_normal" },
            { description = isCh and "困难" or "Hard", data = "dmusic_hard" },
            { description = isCh and "地狱" or "Hardcore", data = "dmusic_hardcore" },
        },
        default = "dmusic_normal",
    },
    {
        name = "difficulthealth",
        label = isCh and "Musha状态" or "Difficulty -Status",
        hover = isCh and "Musha的血量/精神值" or "Musha Health/Sanity",
        options = {
            { description = isCh and "简单" or "Easy", data = "easy" },
            { description = isCh and "正常" or "Normal", data = "normal" },
            { description = isCh and "困难" or "Hard", data = "hard" },
            { description = isCh and "地狱" or "Hardcore", data = "hardcore" },
        },
        default = "normal",
    },
    {
        name = "difficultdamage",
        label = isCh and "Musha近战伤害" or "Difficulty -Melee",
        hover = isCh and "Musha基本近战伤害" or "Musha Basic Melee Damage",
        options = {
            { description = isCh and "新手" or "Newbie", data = 1.5, hover = "1.5倍伤害" },
            { description = isCh and "超级简单" or "Super Easy", data = 1.25, hover = "1.25倍伤害" },
            { description = isCh and "非常简单" or "Very Easy", data = 1, hover = "1倍伤害" },
            { description = isCh and "简单" or "Easy(75)", data = .75, hover = "0.75倍伤害" },
            { description = isCh and "正常" or "Normal(55)", data = .55, hover = "0.55倍伤害" },
            { description = isCh and "困难" or "Hard(40)", data = .4, hover = "0.4倍伤害" },
            { description = isCh and "地狱" or "Hardcore(25)", data = .25, hover = "0.25倍伤害" },
        },
        default = .55,
    },
    {
        name = "difficultdamage_range",
        label = isCh and "Musha远程伤害" or "Difficulty -Range",
        hover = isCh and "Musha基本远程伤害" or "Musha Basic Range Damage",
        options = {
            { description = isCh and "萌新" or "Veasy(250)", data = 2.5, hover = "2.5倍伤害" },
            { description = isCh and "简单" or "Easy(175)", data = 1.75, hover = "1.75倍伤害" },
            { description = isCh and "正常" or "Normal(125)", data = 1.25, hover = "1.25倍伤害" },
            { description = isCh and "困难" or "Hard(75)", data = .75, hover = "0.75倍伤害" },
            { description = isCh and "地狱" or "Hardcore(50)", data = .5, hover = "0.5倍伤害" },
        },
        default = 1.25,
    },
    {
        name = "difficultsanity",
        label = isCh and "Musha精神值" or "Difficulty -Sanity",
        hover = isCh and "Musha精神值回复" or "Musha Sanity Regen",
        options = {
            { description = isCh and "新手" or "Newbie", data = "newbie" },
            { description = isCh and "简单" or "Easy", data = "easy" },
            { description = isCh and "正常" or "Normal", data = "normal" },
            { description = isCh and "困难" or "Hard", data = "hard" },
            { description = isCh and "地狱" or "Hardcore", data = "hardcore" },
        },
        default = "normal",
    },
    {
        name = "difficultrecipe",
        label = "配方难度",
        hover = "musha物品配方",
        options = {
            { description = "Easy", data = "easy" },
            { description = "Normal", data = "normal" },

        },
        default = "normal",
    },
    {
        name = "craftgems",
        label = "宝石配方",
        hover = "是否添加宝石配方",
        options = {
            { description = "关闭", data = "off" },
            { description = "开启", data = "color" },

        },
        default = "color",
    },
    {
        name = "deathPenalty",
        label = "死亡惩罚",
        hover = "死亡后减少经验值",
        options = {
            { description = "开启", data = "on" },
            { description = "关闭", data = "off" },

        },
        default = "on",
    },
    {
        name = "smartmusha",
        label = "天赋/科学",
        hover = "自带一本？二本？还是疯狂的科学家？",
        options = {
            { description = "正常(+0)", data = 0 },
            { description = "聪明(+1)", data = 1 },
            { description = "天才(+2)", data = 2 },
        },
        default = 0,
    },
    {
        name = "princess_taste",
        label = "你是一位公主吗[暴食]",
        hover = "你想当猪人还是公主？",
        options = {
            { description = "猪人", data = "normal" },
            { description = "公主", data = "princess" },

        },

        default = "princess",
    },
    {
        name = "dietmusha",
        label = "食物类型",
        hover = "她能吃的食物类型\n饥饿度低于0时，她将无视本设置，可以吃任何东西",
        options = {
            { description = "全部", data = "normal" },
            { description = "仅肉类", data = "meat" },
            { description = "仅素食", data = "veggie" },

        },
        default = "normal",
    },
    {
        name = "favoritemusha",
        label = "讨厌的食物类型",
        hover = "讨厌的食物类型(精神值惩罚)\n不受该设置影响，她喜欢咖啡因苹果，不喜欢吃蝴蝶。",
        options = {
            { description = "正常", data = "normal" },
            { description = "讨厌肉类", data = "dis_meat" },
            { description = "讨厌蔬菜", data = "dis_veggie" },

        },
        default = "normal",
    },

    {
        name = "bodyguardwilson",
        label = "追随者威尔逊",
        hover = "如果你觉得寂寞的话。",
        options = {
            { description = "启用", data = 0 },
            { description = "禁用", data = 1 },
        },
        default = 0,
    },
    {
        name = "shareitems",
        label = "共享物品",
        hover = "其它玩家也能使用精灵公主的装备",
        options = {
            { description = "否", data = 0 },
            { description = "是", data = 1 },
        },
        default = 0,
    },

    {
        name = "avisual_musha",
        label = "Musha背包外观",
        hover = "更改背包外观",
        options = {
            { description = "无", data = false },
            { description = "背包-迷你", data = "musha_backpack5_mini" },
            { description = "背包-极小", data = "musha_backpack4_mini" },
            { description = "背包-小", data = "musha_backpack3" },
            { description = "背包-中等", data = "musha_backpack" },
            { description = "背包-大", data = "musha_backpack2" },
            { description = "羽翼-小-粉", data = "armor_butterfly_pink_s" },
            { description = "羽翼-小-红", data = "armor_butterfly_s" },
            { description = "羽翼-小-蓝", data = "armor_butterfly_blue_s" },
            { description = "羽翼-小-混合", data = "armor_butterfly_green_s" },
            { description = "羽翼-大-红", data = "armor_butterfly" },
            { description = "羽翼-大-蓝", data = "armor_butterfly_blue" },
        },
        default = "musha_backpack5_mini",
    },
    {
        name = "avisual_princess",
        label = "公主背包外观",
        hover = "更改背包外观",
        options = {
            { description = "无", data = "off" },
            { description = "背包-迷你", data = "Bmm" },
            { description = "背包-极小", data = "BT" },
            { description = "背包-小", data = "BS" },
            { description = "背包-中等", data = "BM" },
            { description = "背包-大", data = "BL" },
            { description = "羽翼-小-粉", data = "WSP" },
            { description = "羽翼-小-红", data = "WSR" },
            { description = "羽翼-小-蓝", data = "WSB" },
            { description = "羽翼-小-混合", data = "WSH" },
            { description = "羽翼-大-红", data = "WLR" },
            { description = "羽翼-大-蓝", data = "WLB" },
        },
        default = "WSP",
    },
    {
        name = "avisual_pirate",
        label = "海盗背包外观",
        hover = "更改背包外观",
        options = {
            { description = "无", data = "off" },
            { description = "背包-迷你", data = "Bmm" },
            { description = "背包-极小", data = "BT" },
            { description = "背包-小", data = "BS" },
            { description = "背包-中等", data = "BM" },
            { description = "背包-大", data = "BL" },
            { description = "羽翼-小-粉", data = "WSP" },
            { description = "羽翼-小-红", data = "WSR" },
            { description = "羽翼-小-蓝", data = "WSB" },
            { description = "羽翼-小-混合", data = "WSH" },
            { description = "羽翼-大-红", data = "WLR" },
            { description = "羽翼-大-蓝", data = "WLB" },
        },
        default = "BL",
    },
    {
        name = "avisual_pirate_armor",
        label = "海盗装甲部件",
        hover = "更改海盗装甲外观",
        options = {
            { description = "胸甲", data = "chest" },
            { description = "海盗", data = "pirate" },
            { description = "Musha", data = "green" },
            { description = "公主", data = "pink" },
            { description = "冰霜", data = "blue" },

        },
        default = "pirate",
    },
    {
        name = "musha_incontainer",
        label = "包中包中包模式",
        hover = "Musha的装甲可以放进容器里",
        options = {
            { description = "禁用", data = 0 },
            { description = "启用", data = 1 },
        },
        default = 1,
    },
    {
        name = "frostblade3rd",
        label = "[冰刃]：更改三段冲锋",
        hover = "[视觉效果]：更改冰刃三段冲锋的视效。\n[视效+范围]：修改视觉效果和攻击范围",
        options = {
            { description = "正常", data = 1 },
            { description = "视觉效果", data = 2 },
            { description = "视效+范围", data = 3 },
        },
        default = 3,
    },
    {
        name = "on_butterfly_shield",
        label = "冰霜装甲-防御形态",
        hover = "通过鼠标右击使用蝴蝶形态",
        options = {
            { description = "开启", data = 1 },
            { description = "关闭", data = 2 },

        },
        default = 1,
    },
    {
        name = "stop_spawning",
        label = "树人仆从",
        hover = "[不生成]：月亮树(Dall)不生成仆从和植物。\n[小范围]：植物只在小范围内被召唤。",
        options = {
            { description = "默认", data = 1 },
            { description = "小范围", data = 2 },
            { description = "不生成", data = 3 },

        },
        default = 2,
    },
    {
        name = "loudlightning",
        label = "雷声效果",
        hover = "建议单人游戏使用\n选项1：闪电充能时产生雷声(R键)\n选项2：给闪电充能和召唤时产生雷声(R键)\n选项3：所有含闪电技能都产生雷声(被动女武神闪电)",
        options = {
            { description = "默认", data = "off" },
            { description = "选项1", data = "loud1" },
            { description = "选项2", data = "loud2" },
            { description = "选项3", data = "loud3" },
        },
        default = "off",
    },
    {
        name = "musha_lightning_skill_bug",
        label = "闪电卡龙蝇",
        hover = "开启这个，你将成为龙蝇克星。",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    header("凤凰"),
    {
        name = "musha_yamche_enhance",
        label = "凤凰加强",
        hover = "凤凰加强",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    {
        name = "musha_yamche_container_slot",
        label = "凤凰容器格子加强",
        hover = "凤凰容器格子加强",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    {
        name = "musha_yamche_perishable",
        label = "凤凰卡永鲜",
        hover = "凤凰卡永鲜",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = true,
    },
    {
        name = "musha_yamche_equip",
        label = "凤凰装备",
        hover = "凤凰是否可以穿戴装备",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = true,
    },
    {
        name = "musha_yamche_crafting",
        label = "凤凰跟随状态容器内材料可直接用来制作",
        hover = "凤凰跟随状态容器内材料可直接用来制作",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    header("强化"),
    {
        name = "musha_book_gardening_enhance",
        label = "园艺学加强",
        hover = "园艺学也会给土地施肥自动和作物对话，并且不影响巨大化",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    {
        name = "musha_wortox",
        label = "小恶魔能力",
        hover = "小恶魔能力",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    {
        name = "musha_other_skill_max",
        label = "公主换人可以获得满技能所需的技能点",
        hover = "公主换人可以获得满技能所需的技能点",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    --{
    --    name = "musha_bernie",
    --    label = "伯尼军团",
    --    hover = "开启这个，可以制作伯尼军团。",
    --    options = {
    --        { description = "关闭", data = false },
    --        { description = "打开", data = true },
    --    },
    --    default = false,
    --},
    header("其它"),
    {
        name = "musha_tag",
        label = "标签上限",
        hover = "标签上限",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    {
        name = "musha_mk_flyer",
        label = "神话云",
        hover = "开启这个，提升驾云速度。",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = false,
    },
    {
        name = "musha_portal",
        label = "传送",
        hover = "是否开启传送",
        options = {
            { description = "关闭", data = false },
            { description = "打开", data = true },
        },
        default = true,
    },
    {
        name = "musha_portal_cd",
        label = "传送cd",
        hover = "设置传送cd",
        options = {
            { description = "9秒", data = 9 },
            { description = "30秒", data = 30 },
            { description = "60秒", data = 60 },
            { description = "120秒", data = 120 },
            { description = "240秒", data = 240 },
        },
        default = 9,
    },
    {
        name = "idleanim",
        label = "闲置动画",
        hover = "设置公主闲置动画",
        client = true,
        spinner = true,
        options = {
            { description = "默认", data = "default" },
            { description = "薇洛", data = "willow" },
            { description = "沃尔夫冈", data = "wolfgang" },
            { description = "温蒂", data = "wendy" },
            { description = "WX-78", data = "wx78" },
            --{ description = "微克巴顿", data = "wickerbottom" },
            { description = "吴迪", data = "woodie" },
            { description = "韦斯", data = "wes" },
            { description = "麦斯威尔", data = "waxwell" },
            --{ description = "薇格弗德", data = "" },
            { description = "韦伯", data = "webber" },
            { description = "薇诺娜", data = "winona" },
            { description = "沃利", data = "warly" },
            { description = "沃拓克斯", data = "wortox" },
            --{ description = "沃姆伍德", data = "wormwood" },
            { description = "沃特", data = "wurt" },
            { description = "沃尔特", data = "walter" },
            { description = "旺达", data = "wanda" },
        },
        default = "default",
    }
}