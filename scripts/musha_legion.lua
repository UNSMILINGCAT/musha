---棱镜原始hook
local legion_hook
local legion_hook1
local legion_hook2
---棱镜原始hook函数
local legion_hook_fn

local function getHook(t, source)
    if type(t) == "table" then
        for _, v in pairs(t) do
            if v and type(v.fn) == "function" then
                local info = debug.getinfo(v.fn)
                if info.source and info.source:match(source) then
                    return v
                end
            end
        end
    end
end

local function FileDeal_swap(inst, symbol, build, file, ...)
    if inst.components.dressup ~= nil and inst.components.dressup.swaplist[symbol] ~= nil then
        local swapdata = inst.components.dressup.swaplist[symbol]
        if swapdata.type == "swap" and swapdata.buildskin ~= nil and not TheInventory:CheckOwnership(inst.userid, swapdata.buildskin) then
            if build ~= swapdata.buildskin or not Ents[swapdata.guid] or not Ents[swapdata.guid]:IsValid() then
                return true
            end
        end
    end
    if legion_hook_fn then
        return legion_hook_fn(inst, symbol, build, file, ...)
    end
end

local function player(inst)

    if legion_hook == nil or legion_hook1 == nil or legion_hook2 == nil or legion_hook_fn == nil then
        local hooks = inst.userdatahooks and inst.userdatahooks["AnimState"] and inst.userdatahooks["AnimState"]["OverrideSymbol"]
        local hooks1 = inst.userdatahooks and inst.userdatahooks["AnimState"] and inst.userdatahooks["AnimState"]["OverrideItemSkinSymbol"]
        local hooks2 = inst.userdatahooks and inst.userdatahooks["AnimState"] and inst.userdatahooks["AnimState"]["ClearOverrideSymbol"]

        if hooks and hooks1 and hooks2 then
            local hook = getHook(hooks, "scripts/dressup_legion.lua")
            local hook1 = getHook(hooks1, "scripts/dressup_legion.lua")
            local hook2 = getHook(hooks2, "scripts/dressup_legion.lua")

            if hook and hook1 and hook2 then
                legion_hook = legion_hook or hook
                legion_hook1 = legion_hook1 or hook1
                legion_hook2 = legion_hook2 or hook2
                legion_hook_fn = legion_hook_fn or hook.fn
            end
        end
    end

    if legion_hook and legion_hook1 and legion_hook2 and legion_hook_fn then

        legion_hook.fn = FileDeal_swap
        legion_hook1.fn = FileDeal_swap
        legion_hook2.fn = FileDeal_swap
    end
end
AddPlayerPostInit(player)