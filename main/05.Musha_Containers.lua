GLOBAL.setmetatable(
        env,
        {
            __index = function(t, k)
                return GLOBAL.rawget(GLOBAL, k)
            end
        }
)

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
        --side_align_tip = 160,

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
            mushaprint("-----equipitem = " .. tostring(equipitem))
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

---------------------------------------------------------------------------------------------------------
----------------------------------------------容器拖拽代码来自能力勋章---------------------------------------------------
---------------------------------------------------------------------------------------------------------
--获取拖拽坐标
local function GetDragTypePos(dragtype)
    local medaldargpos = nil
    if ThePlayer and ThePlayer.musha_drag_pos then
        medaldargpos = ThePlayer.musha_drag_pos:value()
    end
    if medaldargpos == nil then
        return
    end
    local i = string.find(medaldargpos, dragtype, 1, true)
    if i == nil then
        return
    end
    local allpos = string.split(medaldargpos, ";")--所有坐标
    for _, v in ipairs(allpos) do
        if string.find(v, dragtype, 1, true) then
            local posinfo = string.split(v, ",")--坐标信息
            return Vector3(posinfo[2], posinfo[3], posinfo[4])
        end
    end
    return
end
--拖拽坐标，局部变量存储，减少主客交互
local dragpos = {}
--更新同步拖拽坐标(如果容器没打开过，那么存储的坐标信息就没被赋值到dragpos里，这时候直接去存储就会导致之前存储的数据缺失，所以要主动取一下数据存到dragpos里)
local function RefreshDragPos()
    local medaldargpos = nil
    if ThePlayer and ThePlayer.medal_drag_pos then
        medaldargpos = ThePlayer.musha_drag_pos:value()
    end
    if medaldargpos and medaldargpos ~= "" then
        -- print(medaldargpos)
        local allpos = string.split(medaldargpos, ";")--所有坐标
        for _, v in ipairs(allpos) do
            local posinfo = string.split(v, ",")--坐标信息
            if posinfo[1] and dragpos[posinfo[1]] == nil then
                dragpos[posinfo[1]] = Vector3(posinfo[2], posinfo[3], posinfo[4])
            end
        end
    end

end
--记录拖拽坐标
local function SetDragTypePos()
    RefreshDragPos()
    local medal_drag_pos = ""
    if next(dragpos) then
        for k, v in pairs(dragpos) do
            medal_drag_pos = medal_drag_pos .. k .. "," .. v.x .. "," .. v.y .. "," .. v.z .. ";"
        end
    end
    if medal_drag_pos ~= "" then
        medal_drag_pos = string.sub(medal_drag_pos, 1, -2)
        SendModRPCToServer(MOD_RPC.musha_DragPos.SetDragPos, medal_drag_pos)
    end
end

--设置UI可拖拽
local function MakeMedalDragableUI(self, dragtype)
    --添加拖拽提示
    if self.bganim then
        self.bganim:SetTooltip("按住F1拖拽")
    end

    --修改鼠标控制
    local oldOnControl = self.OnControl
    self.OnControl = function(self, control, down)
        -- 按下热键可拖动
        if TheInput:IsKeyDown(GLOBAL[TUNING.MEDAL_CONTAINERDRAG_SWITCH or "KEY_F1"]) then
            self:Passive_OnControl(control, down)
        end
        return oldOnControl(self, control, down)
    end

    self:MoveToBack()
    --被控制(控制状态，是否按下)
    function self:Passive_OnControl(control, down)
        if control == CONTROL_ACCEPT then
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
        self:SetPosition(pos + self.dragPosDiff)
        if dragtype then
            dragpos[dragtype] = pos + self.dragPosDiff--记录记录拖拽后坐标
        end
    end

    --开始拖动
    function self:StartDrag()
        if not self.followhandler then
            local mousepos = TheInput:GetScreenPosition()
            self.dragPosDiff = self:GetPosition() - mousepos
            self.followhandler = TheInput:AddMoveHandler(function(x, y)
                self:SetDragPosition(x, y, 0)
                --松开按键停止拖拽
                if not TheInput:IsKeyDown(GLOBAL[TUNING.MEDAL_CONTAINERDRAG_SWITCH or "KEY_F1"]) then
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
        self.dragPosDiff = nil
        self:MoveToBack()
        SetDragTypePos()--保存坐标
    end

    function self:Scale_DoDelta(delta)
        self.scale = math.max(self.scale + delta, 0.1)
        self:SetScale(self.scale, self.scale, self.scale)
        self:MoveToBack()
    end
end

GLOBAL.MakeMedalDragableUI = MakeMedalDragableUI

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
                    --设置容器坐标(可装备的容器第一次打开做个延迟，不然加载游戏进来位置读不到)
                    if self.container:HasTag("_equippable") and not self.container.isopended then
                        self.container:DoTaskInTime(0, function()
                            if dragpos[dragname] == nil then
                                dragpos[dragname] = GetDragTypePos(dragname)
                            end
                            local newpos = dragpos[dragname]
                            if newpos then
                                self:SetPosition(newpos)
                            end
                        end)
                        self.container.isopended = true
                    else
                        if dragpos[dragname] == nil then
                            dragpos[dragname] = GetDragTypePos(dragname)
                        end
                        local newpos = dragpos[dragname]
                        if newpos then
                            self:SetPosition(newpos)
                        end
                    end
                    --设置可拖拽
                    MakeMedalDragableUI(self, dragname)
                end
            end
        end
    end
end

if not TUNING.MEDAL_CONTAINERDRAG_SWITCH and false then
    AddClassPostConstruct("widgets/containerwidget", newcontainerwidget)

    AddPlayerPostInit(function(inst)
        --拖拽后坐标
        inst.musha_drag_pos = GLOBAL.net_string(inst.GUID, "musha_drag_pos", "musha_drag_posdirty")

        if GLOBAL.TheWorld.ismastersim then
            --存储拖拽坐标数据
            local oldOnSaveFn = inst.OnSave
            local oldOnLoadFn = inst.OnLoad
            inst.OnSave = function(inst, data)
                data.dragtypepos = inst.musha_drag_pos:value()
                if oldOnSaveFn then
                    oldOnSaveFn(inst, data)
                end
            end
            inst.OnLoad = function(inst, data)
                if data.dragtypepos then
                    inst.musha_drag_pos:set(data.dragtypepos)
                end
                if oldOnLoadFn then
                    oldOnLoadFn(inst, data)
                end
            end
        end

    end
    )

    --重置拖拽坐标
    local function MuhsaResetMedalUIPos()
        dragpos = {}
        SendModRPCToServer(MOD_RPC.musha_DragPos.SetDragPos, "")
    end
    GLOBAL.mushaResetMedalUIPos = MuhsaResetMedalUIPos

    --存储容器坐标RPC
    AddModRPCHandler(
            "musha_DragPos",
            "SetDragPos",
            function(player, musha_drag_pos)
                player.musha_drag_pos:set(musha_drag_pos)
                --重置容器位置
                if musha_drag_pos == "" and player.components.inventory and player.components.inventory.opencontainers then
                    for k, v in pairs(player.components.inventory.opencontainers) do
                        if k.components.container then
                            k.components.container:Close()
                            k.components.container:Open(player)
                        end
                    end
                end
            end
    )

end

if true then

    local InvSlot = require "widgets/invslot"
    local Inv = require "widgets/inventorybar"
    local Widget = require "widgets/widget"
    local Image = require "widgets/image"
    local HUD_ATLAS = "images/hud.xml"
    local ItemTile = require "widgets/itemtile"
    local EquipSlot = require "widgets/equipslot"

    local W = 68
    local SEP = 12
    local YSEP = 8
    local INTERSEP = 28

    local function BackpackGet(inst, data)
        local owner = ThePlayer
        if owner ~= nil and owner.HUD ~= nil and owner.replica.inventory:IsHolding(inst) then
            local inv = owner.HUD.controls.inv
            if inv ~= nil then
                inv:OnItemGet(data.item, inv.backpackinv[data.slot], data.src_pos, data.ignore_stacksize_anim)
            end
        end
    end

    local function BackpackLose(inst, data)
        local owner = ThePlayer
        if owner ~= nil and owner.HUD ~= nil and owner.replica.inventory:IsHolding(inst) then
            local inv = owner.HUD.controls.inv
            if inv ~= nil then
                inv:OnItemLose(inv.backpackinv[data.slot])
            end
        end
    end

    local function RebuildLayout(self, inventory, overflow, do_integrated_backpack, do_self_inspect)
        local y = overflow ~= nil and ((W + YSEP) / 2) or 0
        local eslot_order = {}

        local num_slots = inventory:GetNumSlots()
        local num_equip = #self.equipslotinfo
        local num_buttons = do_self_inspect and 1 or 0
        local num_slotintersep = math.ceil(num_slots / 5)
        local num_equipintersep = num_buttons > 0 and 1 or 0
        local total_w = (num_slots + num_equip + num_buttons) * W + (num_slots + num_equip + num_buttons - num_slotintersep - num_equipintersep - 1) * SEP + (num_slotintersep + num_equipintersep) * INTERSEP

        local x = (W - total_w) * .5 + num_slots * W + (num_slots - num_slotintersep) * SEP + num_slotintersep * INTERSEP
        for k, v in ipairs(self.equipslotinfo) do
            --local slot = EquipSlot(v.slot, v.atlas, v.image, self.owner)
            --self.equip[v.slot] = self.toprow:AddChild(slot)
            --slot:SetPosition(x, 0, 0)
            --table.insert(eslot_order, slot)

            --local item = inventory:GetEquippedItem(v.slot)
            --if item ~= nil then
            --    slot:SetTile(ItemTile(item))
            --end

            if v.slot == EQUIPSLOTS.HANDS then
                self.hudcompass:SetPosition(x, do_integrated_backpack and 80 or 40, 0)
                self.hand_inv:SetPosition(x, do_integrated_backpack and 80 or 40, 0)
            end

            x = x + W + SEP
        end

        x = (W - total_w) * .5
        --for k = 1, num_slots do
        --    local slot = InvSlot(k, HUD_ATLAS, "inv_slot.tex", self.owner, self.owner.replica.inventory)
        --    self.inv[k] = self.toprow:AddChild(slot)
        --    slot:SetPosition(x, 0, 0)
        --    slot.top_align_tip = W * .5 + YSEP
        --
        --    local item = inventory:GetItemInSlot(k)
        --    if item ~= nil then
        --        slot:SetTile(ItemTile(item))
        --    end
        --
        --    x = x + W + (k % 5 == 0 and INTERSEP or SEP)
        --end

        --local owner_prefab = self.owner.prefab
        --local image_name = "self_inspect_" .. owner_prefab .. ".tex"
        --local atlas_name = "images/avatars/self_inspect_" .. owner_prefab .. ".xml"
        --if softresolvefilepath(atlas_name) == nil then
        --    atlas_name = HUD_CHARACTERS[owner_prefab] or HUD_ATLAS
        --end

        --if do_self_inspect then
        --    self.bg:SetScale(1.22, 1, 1)
        --    self.bgcover:SetScale(1.22, 1, 1)
        --
        --    self.inspectcontrol = self.toprow:AddChild(TEMPLATES.IconButton(atlas_name, image_name, STRINGS.UI.HUD.INSPECT_SELF, false, false, function()
        --        self.owner.HUD:InspectSelf()
        --    end, nil, "self_inspect_mod.tex"))
        --    self.inspectcontrol.icon:SetScale(.7)
        --    self.inspectcontrol.icon:SetPosition(-4, 6)
        --    self.inspectcontrol:SetScale(1.25)
        --    self.inspectcontrol:SetPosition((total_w - W) * .5 + 3, -7, 0)
        --else
        --    self.bg:SetScale(1.15, 1, 1)
        --    self.bgcover:SetScale(1.15, 1, 1)
        --
        --    if self.inspectcontrol ~= nil then
        --        self.inspectcontrol:Kill()
        --        self.inspectcontrol = nil
        --    end
        --end

        --local hadbackpack = self.backpack ~= nil
        --if hadbackpack then
        --    self.inst:RemoveEventCallback("itemget", BackpackGet, self.backpack)
        --    self.inst:RemoveEventCallback("itemlose", BackpackLose, self.backpack)
        --    self.backpack = nil
        --end
        if do_integrated_backpack then
            local num = overflow:GetNumSlots()
            local x = -(num * (W + SEP) / 2)
            --local offset = #self.inv >= num and 1 or 0 --math.ceil((#self.inv - num)/2)
            local offset = 1 + #self.inv - num
            --local offset = 0

            self.integrated_arrow = self.bottomrow:AddChild(Image(HUD_ATLAS, "inventory_bg_arrow.tex"))
            self.integrated_arrow:SetPosition(self.inv[#self.inv]:GetPosition().x + W * 0.5 + INTERSEP + 61, 8)
            mushaprint("-----#self.inv = " .. tostring(#self.inv))
            for k = 1, num do
                local slot = InvSlot(k, HUD_ATLAS, "inv_slot.tex", self.owner, overflow)
                self.backpackinv[k] = self.bottomrow:AddChild(slot)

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
                            local slot = EquipSlot(equipslotinfo.slot, equipslotinfo.atlas, equipslotinfo.image, self.owner)
                            mushaprint("----- self.equip = " .. tostring(self.equip[equipslotinfo.slot]:GetPosition()) .. " self.equip[num] = " .. tostring(self.equip[1]))
                            --slot:SetPosition(self.equipslotinfo[num].slot:GetPosition().x, 0, 0)
                        end
                    end
                    x = x + W + SEP
                end

                local item = overflow:GetItemInSlot(k)
                if item ~= nil then
                    slot:SetTile(ItemTile(item))
                end
            end

            self.backpack = overflow.inst
            self.inst:ListenForEvent("itemget", BackpackGet, self.backpack)
            self.inst:ListenForEvent("itemlose", BackpackLose, self.backpack)
        end

        --if hadbackpack and self.backpack == nil then
        --    self:SelectDefaultSlot()
        --    self.current_list = self.inv
        --end

        --if self.bg.Flow ~= nil then
        --    -- note: Flow is a 3-slice function
        --    self.bg:Flow(total_w + 60, 256, true)
        --end

        if TheNet:GetServerGameMode() == "lavaarena" then
        elseif do_integrated_backpack then
            self.bg:SetPosition(0, -24)
            self.bgcover:SetPosition(0, -135)
            self.toprow:SetPosition(0, .5 * (W + YSEP))
            self.bottomrow:SetPosition(0, -.5 * (W + YSEP))

            if self.rebuild_snapping then
                self.root:CancelMoveTo()
                self.root:SetPosition(self.in_pos)
                self:UpdatePosition()
            else
                self.root:MoveTo(self.out_pos, self.in_pos, .5)
            end
        else
            --self.bg:SetPosition(0, -64)
            --self.bgcover:SetPosition(0, -100)
            --self.toprow:SetPosition(0, 0)
            --self.bottomrow:SetPosition(0, 0)
            --
            --if do_integrated_backpack and not self.rebuild_snapping then
            --    self.root:MoveTo(self.in_pos, self.out_pos, .2)
            --else
            --    self.root:CancelMoveTo()
            --    self.root:SetPosition(self.out_pos)
            --    self:UpdatePosition()
            --end
        end
    end

    AddGlobalClassPostConstruct("widgets/inventorybar", "Inv", function(self)
        --local inventory = self.owner.replica.inventory
        --local overflow = inventory:GetOverflowContainer()
        --mushaprint("-----overflow = " .. tostring(overflow))
        local IntegratedBackpack = Profile:GetIntegratedBackpack()
        local old_Rebuild = self.Rebuild
        self.Rebuild = function(self)
            local inventory = self.owner.replica.inventory
            local overflow = inventory:GetOverflowContainer()
            overflow = (overflow ~= nil and overflow:IsOpenedBy(self.owner)) and overflow or nil
            local equipitem = self.owner.replica.inventory and self.owner.replica.inventory:GetEquippedItem(EQUIPSLOTS.BACK or EQUIPSLOTS.PACK or EQUIPSLOTS.BODY)
            mushaprint("-----Rebuild inventory = " .. tostring(inventory) .. " overflow = " .. tostring(overflow))
            if equipitem and equipitem.prefab == "pirateback" and Profile:GetIntegratedBackpack() and overflow then
                Profile:SetIntegratedBackpack(false)
                old_Rebuild(self)
                --overflow = (overflow ~= nil and overflow:IsOpenedBy(self.owner)) and overflow or nil
                RebuildLayout(self, inventory, overflow, true)
                Profile:SetIntegratedBackpack(true)
                return
            end
            old_Rebuild(self)
        end
    end)
end