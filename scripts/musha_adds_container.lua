local ImageButton = require "widgets/imagebutton"
local _scrnw, _scrnh = TheSim:GetScreenSize()--屏幕宽高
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
    table.insert(params.armor_mushab.widget.slotpos, GLOBAL.Vector3(-162, -75 * y + 165, 0))
    table.insert(params.armor_mushab.widget.slotpos, GLOBAL.Vector3(-162 + 75, -75 * y + 165, 0))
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
        --side_align_tip = 160,

    },
    issidewidget = true,
    type = "pirateback",
}
for y = -1, 6 do
    table.insert(params.pirateback.widget.slotpos, GLOBAL.Vector3(-162, -65 * y + 175, 0))
    table.insert(params.pirateback.widget.slotpos, GLOBAL.Vector3(-162 + 75, -65 * y + 175, 0))
end

function params.pirateback.itemtestfn(container, item, slot)
    return container and container.inst ~= item
end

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
        animbuild = "ui_chest_3x3",
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        pos = GLOBAL.Vector3(0, 150, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
for _ = 1, 9 do
    table.insert(params.chest_yamche1.widget.slotpos, Vector3(0, 0, 0))
end
---2
params.chest_yamche2 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        pos = GLOBAL.Vector3(0, 150, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
-- function params.chest_yamche0.itemtestfn(container, item, slot)
-- return item:HasTag("mk_pills")
-- end
-- for y = 0, 3 do
-- table.insert(params.chest_yamche0.widget.slotpos, Vector3(-162, -75 * y + 114, 0))
-- table.insert(params.chest_yamche0.widget.slotpos, Vector3(-162 + 75, -75 * y + 114, 0))
-- end
--for x = 0, 1 do
--    table.insert(params.chest_yamche2.widget.slotpos, Vector3(80 * x - 40, 0, 0))
--end
for _ = 1, 18 do
    table.insert(params.chest_yamche2.widget.slotpos, Vector3(0, 0, 0))
end

---4
params.chest_yamche3 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        pos = GLOBAL.Vector3(0, 150, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
--for y = 1, 0, -1 do
--    for x = 0, 1 do
--        table.insert(params.chest_yamche3.widget.slotpos, Vector3(80 * x - 40, 80 * y - 40, 0))
--    end
--end
for _ = 1, 27 do
    table.insert(params.chest_yamche3.widget.slotpos, Vector3(0, 0, 0))
end

---6
params.chest_yamche4 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
--for y = 2, 0, -1 do
--    for x = 0, 1 do
--        table.insert(params.chest_yamche4.widget.slotpos, Vector3(80 * x - 40, 80 * y - 80 * 2 + 80, 0))
--    end
--end
for _ = 1, 36 do
    table.insert(params.chest_yamche4.widget.slotpos, Vector3(0, 0, 0))
end

---9
params.chest_yamche5 = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
--for y = 2, 0, -1 do
--    for x = 0, 2 do
--        table.insert(params.chest_yamche5.widget.slotpos, Vector3(80 * x - 80 * 2 + 80, 80 * y - 80 * 2 + 80, 0))
--    end
--end
for _ = 1, 45 do
    table.insert(params.chest_yamche5.widget.slotpos, Vector3(0, 0, 0))
end

function params.chest_yamche5.itemtestfn(container, item, slot)
    return container and container.inst ~= item
end

---16
params.chest_yamche6 = {
    widget = {
        slotpos = {},
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_3x4",
        musha_scroll = { num_columns = 3, num_visible_rows = 4, widget_width = 75, widget_height = 75 },
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
--for y = 3, 0, -1 do
--    for x = 0, 3 do
--        table.insert(params.chest_yamche6.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 30, 0))
--    end
--end
for _ = 1, 72 do
    table.insert(params.chest_yamche6.widget.slotpos, Vector3(0, 0, 0))
end

function params.chest_yamche6.itemtestfn(container, item, slot)
    return container and container.inst ~= item
end

---20
params.chest_yamche7 = {
    widget = {
        slotpos = {},
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_3x4",
        musha_scroll = { num_columns = 3, num_visible_rows = 4, widget_width = 75, widget_height = 75 },
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
--for y = 4, 0, -1 do
--    for x = 0, 3 do
--        table.insert(params.chest_yamche7.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 2, 0))
--    end
--end
for _ = 1, 84 do
    table.insert(params.chest_yamche7.widget.slotpos, Vector3(0, 0, 0))
end

function params.chest_yamche7.itemtestfn(container, item, slot)
    return container and container.inst ~= item
end

params.chest_yamche8 = {
    widget = {
        slotpos = {},
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_3x4",
        musha_scroll = { num_columns = 3, num_visible_rows = 4, widget_width = 75, widget_height = 75 },
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}

--for y = 4, 0, -1 do
--    for x = 0, 3 do
--local y = 1
--for x = 1, 100 do
--    table.insert(params.chest_yamche8.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 2, 0))
--end
--end
--end

for _ = 1, 96 do
    table.insert(params.chest_yamche8.widget.slotpos, Vector3(0, 0, 0))
end

function params.chest_yamche8.itemtestfn(container, item, slot)
    return container and container.inst ~= item
end

params.chest_yamche_super = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        --musha_pos = Vector3(0, -10, 0),
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "yamche",
}
--for y = 2, 0, -1 do
--    for x = 0, 2 do
--        table.insert(params.chest_yamche_super.widget.slotpos, Vector3(80 * x - 80 * 2 + 80, 80 * y - 80 * 2 + 80, 0))
--    end
--end

for _ = 1, 45 do
    table.insert(params.chest_yamche_super.widget.slotpos, Vector3(0, 0, 0))
end

function params.chest_yamche_super.itemtestfn(container, item, slot)
    return container and container.inst ~= item
end

params.chest_arong = {
    widget = {
        slotpos = {},
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_3x4",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
    },
    type = "arong",
}
for y = 4, 0, -1 do
    for x = 0, 3 do
        table.insert(params.chest_arong.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 2, 0))
    end
end

function params.chest_arong.itemtestfn(container, item, slot)
    --print("物品检查 item = " .. tostring(item) .. " container.inst = " .. tostring(container.inst))
    return not item:HasTag("nobundling")
end

---海盗箱子
params.musha_chest = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        pos = GLOBAL.Vector3(0, 180, 0),
        side_align_tip = 160,
        dragtype = "musha_chest",
    },
    issidewidget = false,
    type = "chest",
}
for y = 3, 0, -1 do
    for x = 0, 3 do
        table.insert(params.musha_chest.widget.slotpos, Vector3(60 * x - 60 * 2 + 30, 60 * y - 60 * 2 + 30, 0))
    end
end

---青蛙烤箱
params.musha_oven = {
    widget = {
        slotpos = {},
        animbank = "ui_chest_3x3",
        animbuild = "ui_chest_3x3",
        pos = GLOBAL.Vector3(0, 180, 0),
        musha_scroll = { num_columns = 3, num_visible_rows = 3, widget_width = 80, widget_height = 80 },
        side_align_tip = 160,
        buttoninfos = {
            {
                position = Vector3(0, -160, 0),
            }
        }
    },
    type = "chest",
}
--for y = 2, 0, -1 do
--    for x = 0, 2 do
--        table.insert(params.musha_oven.widget.slotpos, Vector3(80 * x - 80 * 2 + 80, 80 * y - 80 * 2 + 80, 0))
--    end
--end
for x = 1, 27 do
    table.insert(params.musha_oven.widget.slotpos, Vector3(0, 0, 0))
end

params.musha_oven.widget.musha_strfn = function(inst)
    return inst.on_cold:value() and "冰火" or "热火"
end

params.musha_oven.widget.buttoninfos[1].fn = function(inst, doer)
    local isCold = not inst.on_cold:value()
    for _, v in ipairs(inst.replica.container.openers) do
        if v.HUD then
            v.HUD.controls.containers[inst].buttons[1]:SetText(isCold and "冰火" or "热火")
        end
    end
    if doer.HUD then
        doer.HUD.controls.containers[inst].buttons[1]:SetText(isCold and "冰火" or "热火")
    end
    SendModRPCToServer(MOD_RPC.musha_oven.is_cold, inst)
end

---桂树
params.chest_moon = {
    widget = {
        slotpos = {},
        animbank = "ui_fish_box_5x4",
        animbuild = "ui_fish_box_5x4",
        pos = GLOBAL.Vector3(0, 180, 0),
        musha_scroll = { num_columns = 5, num_visible_rows = 4, widget_width = 70, widget_height = 70 },
        side_align_tip = 160,
        buttoninfos = {
            {
                position = Vector3(0, -200, 0),
            }
        }
    },
    type = "chest",
}
for y = 5, 0, -1 do
    for x = -5, 9 do
        table.insert(params.chest_moon.widget.slotpos, Vector3(70 * x - 70 * 2 + 30, 70 * y - 70 * 2 + 30, 0))
    end
end

params.chest_moon.widget.buttoninfos[1].fn = function(inst, doer)
    inst.stop_spawning = inst.stop_spawning == nil and true or not inst.stop_spawning
    for _, v in ipairs(inst.replica.container.openers) do
        if v.HUD then
            v.HUD.controls.containers[inst].buttons[1]:SetText(inst.stop_spawning and "不生成" or "生成")
        end
    end
    if doer.HUD then
        doer.HUD.controls.containers[inst].buttons[1]:SetText(inst.stop_spawning and "不生成" or "生成")
    end
    SendModRPCToServer(MOD_RPC.musha_moontree.is_spawn, inst, inst.stop_spawning)
end

--------------------------------------------------------------------------
--[[ musha_bundle_container ]]
--------------------------------------------------------------------------

params.musha_bundle_container = {
    widget = {
        slotpos = {
            --Vector3(-37.5, 32 + 4, 0),
            --Vector3(37.5, 32 + 4, 0),
            --Vector3(-37.5, -(32 + 4), 0),
            --Vector3(37.5, -(32 + 4), 0),
        },
        animbank = "ui_chester_shadow_3x4",
        animbuild = "ui_chester_shadow_3x4",
        pos = Vector3(200, 0, 0),
        side_align_tip = 120,
        buttoninfo = {
            text = STRINGS.ACTIONS.WRAPBUNDLE,
            position = Vector3(0, -120, 0),
        }
    },
    type = "cooker",
}

for y = 2, 0, -1 do
    for x = 0, 2 do
        table.insert(params.musha_bundle_container.widget.slotpos, Vector3(80 * x - 80 * 2 + 80, 80 * y - 80 * 2 + 110, 0))
    end
end

function params.musha_bundle_container.itemtestfn(container, item, slot)
    return not (item:HasTag("irreplaceable") or item:HasTag("_container"))
end

function params.musha_bundle_container.widget.buttoninfo.fn(inst, doer)
    if inst.components.container ~= nil then
        BufferedAction(doer, inst, ACTIONS.WRAPBUNDLE):Do()
    elseif inst.replica.container ~= nil and not inst.replica.container:IsBusy() then
        SendRPCToServer(RPC.DoWidgetButtonAction, ACTIONS.WRAPBUNDLE.code, inst, ACTIONS.WRAPBUNDLE.mod_name)
    end
end

function params.musha_bundle_container.widget.buttoninfo.validfn(inst)
    return inst.replica.container ~= nil and not inst.replica.container:IsEmpty()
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
            local overflowContainer = self.owner.replica.inventory and self.owner.replica.inventory:GetOverflowContainer()
            if (not overflowContainer and not TheNet:GetIsServer()) or overflowContainer and overflowContainer ~= container.replica.container then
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
            local overflowContainer = self.owner.replica.inventory and self.owner.replica.inventory:GetOverflowContainer()
            if container.replica.container.is_side then
                oldCloseContainer(self, container, false)
                container.replica.container.is_side = false
                if (not overflowContainer and not TheNet:GetIsServer()) or overflowContainer and overflowContainer ~= container.replica.container then
                    return
                end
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
            mod.postinitfns.PrefabPostInit.pirateback = mod.postinitfns.PrefabPostInit.treasurechest --musha的箱子
        end
    end
end
---如果他优先级比我低 那下面这一段生效
TUNING.MONITOR_CHESTS = TUNING.MONITOR_CHESTS or {}
TUNING.MONITOR_CHESTS.musha_chest = true    --musha的箱子
TUNING.MONITOR_CHESTS.pirateback = true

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

--睡觉等特殊情况不关闭亡灵宝藏
AddComponentPostInit("inventory", function(self)
    local old_hide = self.Hide
    self.Hide = function(self)
        local musha_pirateback = {}
        for k, v in pairs(self.opencontainers) do
            if k:HasTag("musha_backpack") then
                table.insert(musha_pirateback, k)
            end
        end

        if old_hide then
            old_hide(self)
        end

        if #musha_pirateback > 0 then
            for k, v in ipairs(musha_pirateback) do
                if not v.components.container:IsOpen() then
                    v.components.container:Open(self.inst)
                end
            end
        end

    end
end)
---------------------------------------------------------------------------------------------------------
----------------------------------------------容器拖拽代码来自能力勋章---------------------------------------------------
---------------------------------------------------------------------------------------------------------

local uiloot = {}--UI列表，方便重置

--拖拽坐标，局部变量存储，减少io操作
local dragpos = {}

local persistentString = TUNING.MEDAL_CONTAINERDRAG_SETTING and "medal_drag_pos" or "musha_drag_pos"
--更新同步拖拽坐标(如果容器没打开过，那么存储的坐标信息就没被赋值到dragpos里，这时候直接去存储就会导致之前存储的数据缺失，所以要主动取一下数据存到dragpos里)
local function loadDragPos()
    TheSim:GetPersistentString(persistentString, function(load_success, data)
        if load_success and data ~= nil then
            local success, allpos = RunInSandbox(data)
            if success and allpos then
                for k, v in pairs(allpos) do
                    if dragpos[k] == nil then
                        dragpos[k] = Vector3(v.x or 0, v.y or 0, v.z or 0)
                    end
                end
            end
        end
    end)
end

--存储拖拽后坐标
local function saveDragPos(dragtype, pos)
    if next(dragpos) then
        local str = DataDumper(dragpos, nil, true)
        TheSim:SetPersistentString(persistentString, str, false)
    end
end

--获取拖拽坐标
local function GetMedalDragPos(dragtype)
    if dragpos[dragtype] == nil then
        loadDragPos()
    end
    return dragpos[dragtype]
end


--设置UI可拖拽
local function MakeMushaDragableUI(self, dragtarget, dragtype, dragdata)
    self.candrag = true--可拖拽标识(防止重复添加拖拽功能)
    uiloot[self] = self:GetPosition()--存储UI默认坐标
    --给拖拽目标添加拖拽提示
    if dragtarget then
        dragtarget:SetTooltip("按住右键可拖拽")
        local oldOnControl = dragtarget.OnControl
        dragtarget.OnControl = function(self, control, down)
            local parentwidget = self:GetParent()--控制它爹的坐标,而不是它自己
            --按下右键可拖动
            if parentwidget and parentwidget.Passive_OnControl then
                parentwidget:Passive_OnControl(control, down)
            end
            return oldOnControl and oldOnControl(self, control, down)
        end
    end

    --被控制(控制状态，是否按下)
    function self:Passive_OnControl(control, down)
        if self.focus and control == CONTROL_SECONDARY then
            if down then
                self:StartDrag()
            else
                self:EndDrag()
            end
        end
    end
    --设置拖拽坐标
    function self:SetDragPosition(x, y, z)
        local pos
        if type(x) == "number" then
            pos = Vector3(x, y, z)
        else
            pos = x
        end

        local self_scale = self:GetScale()
        local offset = dragdata and dragdata.drag_offset or 1--偏移修正(容器是0.6)
        local newpos = self.p_startpos + (pos - self.m_startpos) / (self_scale.x / offset)--修正偏移值
        self:SetPosition(newpos)--设定新坐标
    end

    --开始拖动
    function self:StartDrag()
        if not self.followhandler then
            local mousepos = TheInput:GetScreenPosition()
            self.m_startpos = mousepos--鼠标初始坐标
            self.p_startpos = self:GetPosition()--面板初始坐标
            self.followhandler = TheInput:AddMoveHandler(function(x, y)
                self:SetDragPosition(x, y, 0)
                if not Input:IsMouseDown(MOUSEBUTTON_RIGHT) then
                    self:EndDrag()
                end
            end)
            self:SetDragPosition(mousepos)
        end
    end

    --停止拖动
    function self:EndDrag()
        if self.followhandler then
            self.followhandler:Remove()
        end
        self.followhandler = nil
        self.m_startpos = nil
        self.p_startpos = nil
        local newpos = self:GetPosition()
        if dragtype then
            dragpos[dragtype] = newpos--记录记录拖拽后坐标
        end
        saveDragPos()--存储坐标
    end
end

--重置拖拽坐标
function ResetMedalUIPos()
    dragpos = {}
    TheSim:SetPersistentString(persistentString, "", false)
    for k, v in pairs(uiloot) do
        if k.inst and k.inst:IsValid() then
            k:SetPosition(v)--重置坐标
        else
            uiloot[k] = nil--失效了的就清掉吧
        end
    end
end

local function Musha_Dragable(self, dragtype)
    --拖拽坐标标签，有则用标签，无则用容器名
    local dragname = dragtype
    if dragname then
        --设置可拖拽
        if not self.candrag then
            if TUNING.MEDAL_CONTAINERDRAG_SETTING and MakeMedalDragableUI then
                MakeMedalDragableUI(self, self.bganim, dragname, { drag_offset = 0.4 })
            else
                MakeMushaDragableUI(self, self.bganim, dragname, { drag_offset = 0.4 })
            end
        end
        --设置容器坐标(可装备的容器第一次打开做个延迟，不然加载游戏进来位置读不到)
        local newpos = GetMedalDragPos(dragname)
        if newpos then
            self:SetPosition(newpos)
        end
    end
end

GLOBAL.Musha_Dragable = Musha_Dragable

--给容器添加拖拽功能
local function newcontainerwidget(self)
    local oldOpen = self.Open
    self.Open = function(self, ...)
        oldOpen(self, ...)
        if self.container and self.container.replica.container then
            local widget = self.container.replica.container:GetWidget()
            if widget then
                --拖拽坐标标签，有则用标签，无则用容器名
                local dragname = widget.dragtype or (self.container and self.container.prefab)
                if dragname then
                    --设置可拖拽
                    if not self.candrag then
                        MakeMushaDragableUI(self, self.bganim, dragname, { drag_offset = 0.6 })
                    end
                    --设置容器坐标(可装备的容器第一次打开做个延迟，不然加载游戏进来位置读不到)
                    local newpos = GetMedalDragPos(dragname)
                    if newpos then
                        if self.container:HasTag("_equippable") and not self.container.isopended then
                            self.container:DoTaskInTime(0, function()
                                self:SetPosition(newpos)
                            end)
                            self.container.isopended = true
                        else
                            self:SetPosition(newpos)
                        end
                    end
                end
            end
        end
    end
end

if not TUNING.MEDAL_CONTAINERDRAG_SETTING then
    AddClassPostConstruct("widgets/containerwidget", newcontainerwidget)
end

-----调整融合背包布局下,大于14格的排列
if true then

    local W = 68
    local YSEP = 8

    local function RebuildLayout(self, inventory, overflow, do_integrated_backpack, do_self_inspect)
        if do_integrated_backpack then
            local num = overflow:GetNumSlots()
            local offset = 1 + #self.inv - num

            for k = 1, num do
                local slot = self.backpackinv[k]

                slot.top_align_tip = W * 1.5 + YSEP * 2

                if offset > 0 then
                    slot:SetPosition(self.inv[offset + k - 1]:GetPosition().x, 0, 0)
                else
                    if k <= #self.inv then
                        slot:SetPosition(self.inv[k]:GetPosition().x, 0, 0)
                    else
                        local num = k - #self.inv
                        if num <= #self.equipslotinfo then
                            local equipslotinfo = self.equipslotinfo[num]
                            slot:SetPosition(self.equip[equipslotinfo.slot]:GetPosition().x, 0, 0)
                        end
                    end
                end

            end

        end

    end

    AddGlobalClassPostConstruct("widgets/inventorybar", "Inv", function(self)
        local old_Rebuild = self.Rebuild
        self.Rebuild = function(self)
            local inventory = self.owner.replica.inventory
            local overflow = inventory:GetOverflowContainer()
            overflow = (overflow ~= nil and overflow:IsOpenedBy(self.owner)) and overflow or nil
            local equipitem = self.owner.replica.inventory and self.owner.replica.inventory:GetEquippedItem(EQUIPSLOTS.BACK or EQUIPSLOTS.PACK or EQUIPSLOTS.BODY)
            old_Rebuild(self)
            if equipitem and equipitem.prefab == "pirateback" and Profile:GetIntegratedBackpack() and overflow then
                RebuildLayout(self, inventory, overflow, true)
                return
            end

        end
    end)
end

local function newcontainerwidgetbutton(self)

    local Widget = require "widgets/widget"
    local TEMPLATES = require "widgets/redux/templates"

    local oldOpen = self.Open
    self.Open = function(self, container, doer)
        local widget = container.replica.container:GetWidget()
        if widget.buttoninfos ~= nil then
            for k, v in pairs(widget.buttoninfos) do
                if self.buttons == nil then
                    self.buttons = {}
                end
                self.buttons[k] = self:AddChild(ImageButton("images/ui.xml", "button_small.tex", "button_small_over.tex", "button_small_disabled.tex", nil, nil, { 1, 1 }, { 0, 0 }))
                self.buttons[k].image:SetScale(1.07)
                self.buttons[k].text:SetPosition(2, -2)
                self.buttons[k]:SetPosition(v.position)
                self.buttons[k]:SetText(v.text or widget.musha_strfn and widget.musha_strfn(container) or container.stop_spawning and "不生成" or "生成")
                if v.fn ~= nil then
                    self.buttons[k]:SetOnClick(function()
                        if doer ~= nil then
                            if doer:HasTag("busy") then
                                --Ignore button click when doer is busy
                                return
                            elseif doer.components.playercontroller ~= nil then
                                local iscontrolsenabled, ishudblocking = doer.components.playercontroller:IsEnabled()
                                if not (iscontrolsenabled or ishudblocking) then
                                    --Ignore button click when controls are disabled
                                    --but not just because of the HUD blocking input
                                    return
                                end
                            end
                        end
                        v.fn(container, doer)
                    end)
                end
                self.buttons[k]:SetFont(BUTTONFONT)
                self.buttons[k]:SetDisabledFont(BUTTONFONT)
                self.buttons[k]:SetTextSize(33)
                self.buttons[k].text:SetVAlign(ANCHOR_MIDDLE)
                self.buttons[k].text:SetColour(0, 0, 0, 1)

                if v.validfn ~= nil then
                    if v.validfn(container) then
                        self.buttons[k]:Enable()
                    else
                        self.buttons[k]:Disable()
                    end
                end

                if TheInput:ControllerAttached() then
                    self.buttons[k]:Hide()
                end

                self.buttons[k].inst:ListenForEvent("continuefrompause", function()
                    if TheInput:ControllerAttached() then
                        self.buttons[k]:Hide()
                    else
                        self.buttons[k]:Show()
                    end
                end, TheWorld)
            end
        end
        oldOpen(self, container, doer)

        if widget.musha_scroll and self.options_scroll_list == nil then

            local num_visible_rows = widget.musha_scroll.num_visible_rows or 5
            local num_columns = widget.musha_scroll.num_columns or 5
            local widget_width = widget.musha_scroll.widget_width or 75
            local widget_height = widget.musha_scroll.widget_height or 75

            for k, v in pairs(self.inv) do
                v:SetPosition(Vector3(0, 0, 0))
                v:Hide()
            end

            local function ScrollWidgetsCtor(context, idx)
                local widget = Widget("option" .. idx)
                if self.inv[idx] then
                    widget:AddChild(self.inv[idx])
                    widget.inv = self.inv[idx]
                    widget.inv:Show()
                end

                return widget
            end
            local function ApplyDataToWidget(context, widget, data, idx)
                if data then
                    local inv = widget.inv
                    if inv then
                        inv:ClearFocus()
                    end

                    widget:AddChild(data)
                    widget.inv = data
                    widget.inv:Show()
                end
            end
            self.options_scroll_list = self:AddChild(TEMPLATES.ScrollingGrid(
                    self.inv,
                    {
                        scroll_context = {
                        },
                        peek_height = 0,
                        peek_percent = nil,
                        widget_width = widget_width,
                        widget_height = widget_height,
                        num_visible_rows = num_visible_rows,
                        num_columns = num_columns,
                        end_offset = 0,
                        allow_bottom_empty_row = true,
                        item_ctor_fn = ScrollWidgetsCtor,
                        apply_fn = ApplyDataToWidget,
                        scrollbar_offset = 20,
                        scrollbar_height_offset = -60
                    }
            ))
            local old_OnFocusMove = self.options_scroll_list.OnFocusMove
            function self.options_scroll_list:OnFocusMove(dir, down)
                if dir == MOVE_UP or dir == MOVE_DOWN then
                    return false
                end
                return old_OnFocusMove(self, dir, down)
            end

            if ThePlayer and ThePlayer.components.playercontroller then
                local old_OnControl = self.options_scroll_list.OnControl
                function self.options_scroll_list:OnControl(control, down)
                    local time = GetStaticTime()
                    local result = old_OnControl(self, control, down)
                    if down and (self.focus or FunctionOrValue(self.custom_focus_check)) and self.scroll_bar:IsVisible() then
                        if control == self.control_up then
                            ThePlayer.components.playercontroller.lastzoomtime = time
                        elseif control == self.control_down then
                            ThePlayer.components.playercontroller.lastzoomtime = time
                        end
                    end
                    return result
                end
            end

            if widget.musha_pos then
                self.options_scroll_list:SetPosition(widget.musha_pos)
            end

            self.musha_scroll_onitemgetfn = function(inst, data)
                if self.options_scroll_list then
                    self.options_scroll_list:RefreshView()
                end
            end
            self.inst:ListenForEvent("itemget", self.musha_scroll_onitemgetfn, container)
        end
    end

    local function RefreshButton(inst, self)
        if self.isopen then
            local widget = self.container.replica.container:GetWidget()
            if widget ~= nil and widget.buttoninfos ~= nil then
                for k, v in pairs(widget.buttoninfos) do
                    if v and v.validfn ~= nil then
                        if v.validfn(self.container) then
                            self.buttons[k]:Enable()
                        else
                            self.buttons[k]:Disable()
                        end
                    end
                end
            end
        end
    end

    local oldOnItemGet = self.OnItemGet
    self.OnItemGet = function(self, data)
        oldOnItemGet(self, data)
        if self.buttons ~= nil and next(self.buttons) and self.container ~= nil then
            RefreshButton(self.inst, self)
            self.inst:DoTaskInTime(0, RefreshButton, self)
        end
    end

    local oldOnItemLose = self.OnItemLose
    self.OnItemLose = function(self, data)
        oldOnItemLose(self, data)
        if self.buttons ~= nil and next(self.buttons) and self.container ~= nil then
            RefreshButton(self.inst, self)
            self.inst:DoTaskInTime(0, RefreshButton, self)
        end
    end

    local oldClose = self.Close
    self.Close = function(self)
        if self.isopen then
            if self.buttons ~= nil then
                for k, v in pairs(self.buttons) do
                    if v then
                        v:Kill()
                        self.buttons[k] = nil
                    end
                end
            end

            if self.container ~= nil then
                if self.musha_scroll_onitemgetfn ~= nil then
                    self.inst:RemoveEventCallback("itemget", self.musha_scroll_onitemgetfn, self.container)
                    self.musha_scroll_onitemgetfn = nil
                end
            end

            if self.options_scroll_list then
                self.options_scroll_list:Kill()
                self.options_scroll_list = nil
            end
        end
        oldClose(self)
    end
end
AddClassPostConstruct("widgets/containerwidget", newcontainerwidgetbutton)

---调整容器优先级
local function FindBestContainer(self, item, containers, exclude_containers)
    if item == nil or containers == nil then
        return
    end

    --Construction containers
    --NOTE: reusing containerwithsameitem variable
    local containerwithsameitem = self.owner ~= nil and self.owner.components.constructionbuilderuidata ~= nil and self.owner.components.constructionbuilderuidata:GetContainer() or nil
    if containerwithsameitem ~= nil then
        if containers[containerwithsameitem] ~= nil and (exclude_containers == nil or not exclude_containers[containerwithsameitem]) then
            local slot = self.owner.components.constructionbuilderuidata:GetSlotForIngredient(item.prefab)
            if slot ~= nil then
                local container = containerwithsameitem.replica.container
                if container ~= nil and container:CanTakeItemInSlot(item, slot) then
                    local existingitem = container:GetItemInSlot(slot)
                    if existingitem == nil or (container:AcceptsStacks() and existingitem.replica.stackable ~= nil and not existingitem.replica.stackable:IsFull()) then
                        return containerwithsameitem
                    end
                end
            end
        end
        containerwithsameitem = nil
    end

    --local containerwithsameitem = nil --reused with construction containers code above
    local containerwithemptyslot
    local containerwithnonstackableslot
    local current_container = self.container.inst
    for k, v in pairs(containers) do
        if current_container ~= k then
            local container = k.replica.container or k.replica.inventory
            if container ~= nil and container:CanTakeItemInSlot(item) then
                local isfull = container:IsFull()
                if container:AcceptsStacks() then
                    if not isfull and containerwithemptyslot == nil and (exclude_containers == nil or not exclude_containers[k]) then
                        containerwithemptyslot = k
                    end
                    if item.replica.equippable ~= nil and container == k.replica.inventory then
                        local equip = container:GetEquippedItem(item.replica.equippable:EquipSlot())
                        if equip ~= nil and equip.prefab == item.prefab and equip.skinname == item.skinname then
                            if equip.replica.stackable ~= nil and not equip.replica.stackable:IsFull() then
                                return k
                            elseif not isfull and (containerwithsameitem == nil or exclude_containers and exclude_containers[containerwithsameitem] and not exclude_containers[k]) then
                                containerwithsameitem = k
                            end
                        end
                    end
                    for _, v1 in pairs(container:GetItems()) do
                        if v1.prefab == item.prefab and v1.skinname == item.skinname then
                            if (not isfull or v1.replica.stackable ~= nil and not v1.replica.stackable:IsFull()) and (containerwithsameitem == nil or exclude_containers and exclude_containers[containerwithsameitem] and not exclude_containers[k]) then
                                containerwithsameitem = k
                                break
                            end
                        end
                    end
                elseif not isfull and containerwithnonstackableslot == nil and (exclude_containers == nil or not exclude_containers[k]) then
                    containerwithnonstackableslot = k
                end
            end
        end
    end

    if exclude_containers and exclude_containers[containerwithsameitem] then
        return containerwithnonstackableslot or containerwithemptyslot or containerwithsameitem
    end

    local container = containerwithnonstackableslot and containerwithnonstackableslot.replica.container

    local isInBody = containerwithnonstackableslot and containerwithnonstackableslot.replica.inventoryitem and containerwithnonstackableslot.replica.inventoryitem:IsGrandOwner(ThePlayer)

    if isInBody and container and container.usespecificslotsforitems and (containerwithemptyslot or containerwithsameitem) then
        containerwithnonstackableslot = nil
    end

    return containerwithnonstackableslot or containerwithsameitem or containerwithemptyslot
end
AddClassPostConstruct("widgets/invslot", function(self)
    local oldTradeItem = self.TradeItem
    if oldTradeItem then
        function self:TradeItem(stack_mod)
            local slot_number = self.num
            local character = ThePlayer
            local inventory = character and character.replica.inventory or nil
            local container = self.container
            local container_item = container and container:GetItemInSlot(slot_number) or nil

            if character ~= nil and inventory ~= nil and container_item ~= nil then
                local opencontainers = inventory:GetOpenContainers()
                if next(opencontainers) == nil then
                    return
                end
                local musha_container = {}
                for k in pairs(opencontainers) do
                    if k:HasTag("musha_backpack") or k.replica.inventoryitem and k.replica.inventoryitem:IsGrandOwner(character) and k.replica.container and k.replica.container.issidewidget then
                        musha_container[k] = true
                    end
                end
                if next(musha_container) then
                    local overflow = inventory:GetOverflowContainer()
                    local backpack
                    if overflow ~= nil and overflow:IsOpenedBy(character) then
                        backpack = overflow.inst
                        overflow = backpack.replica.container
                        if overflow == nil then
                            backpack = nil
                        end
                    else
                        overflow = nil
                    end

                    --find our destination container
                    local dest_inst
                    if container == inventory then
                        local playercontainers = backpack ~= nil and { [backpack] = true } or nil
                        if backpack ~= nil then
                            musha_container[backpack] = true
                        end
                        dest_inst = FindBestContainer(self, container_item, opencontainers, musha_container)
                                or FindBestContainer(self, container_item, musha_container, playercontainers)
                                or FindBestContainer(self, container_item, playercontainers)
                    elseif container == overflow then
                        if backpack ~= nil then
                            musha_container[backpack] = true
                        end
                        dest_inst = FindBestContainer(self, container_item, opencontainers, musha_container)
                                or FindBestContainer(self, container_item, musha_container, { [backpack] = true })
                                or (inventory:IsOpenedBy(character) and FindBestContainer(self, container_item, { [character] = true }) or nil)
                    else
                        local exclude_containers = { [container.inst] = true }
                        musha_container[container.inst] = true
                        if backpack ~= nil then
                            exclude_containers[backpack] = true
                            musha_container[backpack] = true
                        end
                        dest_inst = FindBestContainer(self, container_item, opencontainers, musha_container)
                                or inventory:IsOpenedBy(character) and FindBestContainer(self, container_item, { [character] = true })
                                or backpack ~= nil and FindBestContainer(self, container_item, { [backpack] = true })
                                or FindBestContainer(self, container_item, musha_container, exclude_containers)
                    end

                    --if a destination container/inv is found...
                    if dest_inst ~= nil then
                        if stack_mod and
                                container_item.replica.stackable ~= nil and
                                container_item.replica.stackable:IsStack() then
                            container:MoveItemFromHalfOfSlot(slot_number, dest_inst)
                        else
                            container:MoveItemFromAllOfSlot(slot_number, dest_inst)
                        end
                        TheFocalPoint.SoundEmitter:PlaySound("dontstarve/HUD/click_object")
                    else
                        TheFocalPoint.SoundEmitter:PlaySound("dontstarve/HUD/click_negative")
                    end

                else
                    oldTradeItem(self, stack_mod)
                end
            end
        end
    end
end)