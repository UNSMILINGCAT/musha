GLOBAL.setmetatable(
        env,
        {
            __index = function(t, k)
                return GLOBAL.rawget(GLOBAL, k)
            end
        }
)

local params = {}
---pill_bottle_gourd
params.armor_mushaa = {
    widget = {
        slotpos = {},
        animbank = "ui_backpack_2x4",
        animbuild = "ui_backpack_2x4",
        pos = GLOBAL.Vector3(-5, -70, 0),
        side_align_tip = 160,
    },
    issidewidget = true,
    type = "backpack",
}
for y = 0, 3 do
    table.insert(params.armor_mushaa.widget.slotpos, GLOBAL.Vector3(-162, -75 * y + 114, 0))
    table.insert(params.armor_mushaa.widget.slotpos, GLOBAL.Vector3(-162 + 75, -75 * y + 114, 0))
end

params.armor_mushab = {
    widget = {
        slotpos = {},
        animbank = "ui_krampusbag_2x8",
        animbuild = "ui_krampusbag_2x8",
        pos = GLOBAL.Vector3(-5, -80, 0),
        side_align_tip = 160,
    },
    issidewidget = true,
    type = "armor_mushab",
}
for y = -1, 5 do
    table.insert(params.armor_mushab.widget.slotpos, GLOBAL.Vector3(-162, -75 * y + 170, 0))
    table.insert(params.armor_mushab.widget.slotpos, GLOBAL.Vector3(-162 + 75, -75 * y + 170, 0))
end

params.broken_frosthammer = {
    widget = {
        slotpos = {},
        animbank = "ui_backpack_2x4",
        animbuild = "ui_backpack_2x4",
        pos = GLOBAL.Vector3(-5, -70, 0),
        side_align_tip = 160,
    },
    issidewidget = true,
    type = "backpack",
}
for y = 0, 3 do
    table.insert(params.broken_frosthammer.widget.slotpos, GLOBAL.Vector3(-162, -75 * y + 114, 0))
    table.insert(params.broken_frosthammer.widget.slotpos, GLOBAL.Vector3(-162 + 75, -75 * y + 114, 0))
end

params.pirateback = {
    widget = {
        slotpos = {},
        animbank = "ui_krampusbag_2x8",
        animbuild = "ui_krampusbag_2x8",
        pos = GLOBAL.Vector3(-5, -80, 0),
        side_align_tip = 160,
    },
    issidewidget = true,
    type = "pirateback",
}
for y = -1, 6 do
    table.insert(params.pirateback.widget.slotpos, GLOBAL.Vector3(-162, -65 * y + 175, 0))
    table.insert(params.pirateback.widget.slotpos, GLOBAL.Vector3(-162 + 75, -65 * y + 175, 0))
end

--super bird
params.chester = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        pos = Vector3(0, 200, 0),
        side_align_tip = 160,
    },
    type = "chest",
}

for y = 2, 0, -1 do
    for x = 0, 2 do
        table.insert(params.chester.widget.slotpos, Vector3(80 * x - 80 * 2 + 80, 80 * y - 80 * 2 + 80, 0))
    end
end

---pill_bottle_gourd

params.chest_yamche1 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_yamche",
        pos = GLOBAL.Vector3(0, 150, 0),
        side_align_tip = 160,
    },
    type = "chest",
}

---2
params.chest_yamche2 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_yamche0",
        pos = GLOBAL.Vector3(0, 150, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
-- function params.chest_yamche0.itemtestfn(container, item, slot)
-- return item:HasTag("mk_pills")
-- end
-- for y = 0, 3 do
-- table.insert(params.chest_yamche0.widget.slotpos, Vector3(-162, -75 * y + 114, 0))
-- table.insert(params.chest_yamche0.widget.slotpos, Vector3(-162 + 75, -75 * y + 114, 0))
-- end
for y = 1, 0, -1 do
    table.insert(params.chest_yamche2.widget.slotpos, Vector3(74 * y - 74 * 2 + 70, 0))
end

---4
params.chest_yamche3 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_yamche1",
        pos = GLOBAL.Vector3(0, 150, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 1, 0, -1 do
    for x = 0, 1 do
        table.insert(params.chest_yamche3.widget.slotpos, Vector3(80 * x - 80 * 2 + 78, 80 * y - 80 * 2 + 80, 0))
    end
end

---6
params.chest_yamche4 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_yamche2",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 2, 0, -1 do
    for x = 0, 1 do
        table.insert(params.chest_yamche4.widget.slotpos, Vector3(80 * x - 76 * 2 + 78, 80 * y - 78 * 2 + 78, 0))
    end
end

---9
params.chest_yamche5 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 2, 0, -1 do
    for x = 0, 2 do
        table.insert(params.chest_yamche5.widget.slotpos, Vector3(80 * x - 76 * 2 + 78, 80 * y - 78 * 2 + 78, 0))
    end
end

---16
params.chest_yamche6 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 3, 0, -1 do
    for x = 0, 3 do
        table.insert(params.chest_yamche6.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 30, 0))
    end
end

---20
params.chest_yamche7 = {
    widget = {
        slotpos = {},
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_3x4",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 4, 0, -1 do
    for x = 0, 3 do
        table.insert(params.chest_yamche7.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 2, 0))
    end
end

params.chest_yamche8 = params.chest_yamche7
params.chest_arong = params.chest_yamche7
params.musha_chest = params.chest_yamche6

function params.chest_arong.itemtestfn(container, item, slot)
    --print("物品检查 item = " .. tostring(item) .. " container.inst = " .. tostring(container.inst))
    return not item:HasTag("nobundling")
end

params.chest_yamche_ice5 = {
    widget = {
        slotpos = {},
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_yamche_5x4",
        pos = GLOBAL.Vector3(-90, 180, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 4, 0, -1 do
    for x = 0, 3 do
        table.insert(params.chest_yamche_ice5.widget.slotpos, Vector3(62 * (x - 2) + 175, 62 * (y - 2) - 12, 0))
    end
end

params.chest_moon = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_moon",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "chest",
}
for y = 5, 0, -1 do
    for x = 0, 14 do
        table.insert(params.chest_moon.widget.slotpos, Vector3(60 * x - 60 * 2 + -150, 60 * y - 60 * 2 + 10, 0))
    end
end

---修改背包布局
AddClassPostConstruct("screens/playerhud", function(self)
    local ContainerWidget = require("widgets/containerwidget")
    local oldOpenContainer = self.OpenContainer
    local oldCloseContainer = self.CloseContainer

    local function OpenContainerWidget(self, container, side)
        local containerwidget = ContainerWidget(self.owner)
        local parent = side and self.controls.containerroot_side
                or (container.replica.container ~= nil and container.replica.container.type == "hand_inv") and self.controls.inv.hand_inv
                or self.controls.containerroot

        parent:AddChild(containerwidget)

        containerwidget:MoveToBack()
        containerwidget:Open(container, self.owner)
        self.controls.containers[container] = containerwidget
    end

    --打开容器
    self.OpenContainer = function(self, container, side)
        if container == nil then
            return
        end
        if side and (TheInput:ControllerAttached() or Profile:GetIntegratedBackpack()) and container:HasTag("musha_backpack") then
            local equipitem = self.owner.replica.inventory and self.owner.replica.inventory:GetEquippedItem(EQUIPSLOTS.BACK or EQUIPSLOTS.PACK or EQUIPSLOTS.BODY)
            if equipitem and equipitem ~= container then
                container.replica.container.is_side = true
                OpenContainerWidget(self, container, true)
                return
            end
        end
        oldOpenContainer(self, container, side)
    end
    --关闭容器
    self.CloseContainer = function(self, container, side)
        if container == nil then
            return
        end
        if side and (TheInput:ControllerAttached() or Profile:GetIntegratedBackpack()) and container:HasTag("musha_backpack") then
            local isequ = container.replica.equippable and container.replica.equippable:IsEquipped()
            if container.replica.container.is_side then
                if isequ and container.replica.container.is_side then
                    oldCloseContainer(self, container, side)
                end
                container.replica.container.is_side = false
                side = false
            end
        end
        oldCloseContainer(self, container, side)
    end
end)

---兼容show me的绿色索引，代码来自风铃草大佬的穹妹
for k, mod in pairs(ModManager.mods) do
    --遍历已开启的mod
    if mod and mod.SHOWME_STRINGS then
        --因为showme的modmain的全局变量里有 SHOWME_STRINGS 所以有这个变量的应该就是showme
        if mod.postinitfns and mod.postinitfns.PrefabPostInit and mod.postinitfns.PrefabPostInit.treasurechest then
            --是的 箱子的寻物已经加上去了
            mod.postinitfns.PrefabPostInit.musha_chest = mod.postinitfns.PrefabPostInit.treasurechest --musha的箱子
        end
    end
end
---如果他优先级比我低 那下面这一段生效
TUNING.MONITOR_CHESTS = TUNING.MONITOR_CHESTS or {}
TUNING.MONITOR_CHESTS.musha_chest = true    --musha的箱子

--从beta版本抄过来的代码
local containers = require "containers"

for k, v in pairs(params) do
    containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS, v.widget.slotpos ~= nil and #v.widget.slotpos or 0)
end

local oldwidgetsetup = containers.widgetsetup
function containers.widgetsetup(container, prefab, data, ...)
    local name = data or params[prefab or container.inst.prefab]
    if name ~= nil then
        for k, v in pairs(name) do
            container[k] = v
        end
        container:SetNumSlots(container.widget.slotpos ~= nil and #container.widget.slotpos or 0)
    else
        return oldwidgetsetup(container, prefab, data, ...)
    end
end