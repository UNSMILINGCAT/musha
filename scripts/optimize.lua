require "musha_share"
local IsServer = GLOBAL.TheNet:GetIsServer()
--Add seting
local Dtired = GetModConfigData("difficulttired")
local Dsleep = GetModConfigData("difficultsleep")
local Dmana = GetModConfigData("difficultmana")
--Musha food
--other seting
--fix
local share_item = GetModConfigData("shareitems")
local musha_in_container = GetModConfigData("musha_incontainer")
--Game effect

--------------------------------------------------Musha Setting---------------------------------------
--Musha Add setting
function Mtired(inst)
    if IsServer then
        if Dtired == "dtired_veasy" then
            inst.dtired_veasy = true
        elseif Dtired == "dtired_easy" then
            inst.dtired_easy = true
        elseif Dtired == "dtired_normal" then
            inst.dtired_normal = true
        elseif Dtired == "dtired_hard" then
            inst.dtired_hard = true
        elseif Dtired == "dtired_hardcore" then
            inst.dtired_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Mtired)

function Msleep(inst)
    if IsServer then
        if Dsleep == "dsleep_veasy" then
            inst.dsleep_veasy = true
        elseif Dsleep == "dsleep_easy" then
            inst.dsleep_easy = true
        elseif Dsleep == "dsleep_normal" then
            inst.dsleep_normal = true
        elseif Dsleep == "dsleep_hard" then
            inst.dsleep_hard = true
        elseif Dsleep == "dsleep_hardcore" then
            inst.dsleep_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Msleep)

function Mmana(inst)
    if IsServer then
        if Dmana == "easy" then
            inst.dmana_veasy = true
        elseif Dmana == "normal" then
            inst.dmana_normal = true
        elseif Dmana == "hard" then
            inst.dmana_hard = true
        elseif Dmana == "hardcore" then
            inst.dmana_hardcore = true
        end
    end
end
AddPrefabPostInit("musha", Mmana)

--------------------------------------------------other setting---------------------------------------
--share
if share_item == 1 then
    setmushashare(true)
end
function share_items(inst)
    if IsServer then
        if share_item == 0 then
            inst:AddComponent("characterspecific_musha")
            inst.components.characterspecific_musha:SetOwner("musha")
            inst.components.characterspecific_musha:SetStorable(false)
        end
        if share_item == 1 then
            inst.share_item = true
        end
    end
end
AddPrefabPostInit("mushasword_base", share_items)
AddPrefabPostInit("mushasword", share_items)
AddPrefabPostInit("mushasword_frost", share_items)
AddPrefabPostInit("mushasword4", share_items)
AddPrefabPostInit("phoenixspear", share_items)
AddPrefabPostInit("bowm", share_items)
AddPrefabPostInit("frosthammer", share_items)

AddPrefabPostInit("hat_mbunny", share_items)
AddPrefabPostInit("hat_mbunnya", share_items)
AddPrefabPostInit("hat_mphoenix", share_items)
AddPrefabPostInit("hat_mprincess", share_items)
AddPrefabPostInit("hat_mwildcat", share_items)

AddPrefabPostInit("broken_frosthammer", share_items)
AddPrefabPostInit("armor_mushaa", share_items)
AddPrefabPostInit("armor_mushab", share_items)

function musha_incontainer(inst)
    if IsServer then
        if musha_in_container == 0 then
            if inst.components.inventoryitem then
                inst.components.inventoryitem.cangoincontainer = false
            end
        elseif musha_in_container == 1 then
            if inst.components.inventoryitem then
                inst.components.inventoryitem.cangoincontainer = true
            end
        end
    end
end
AddPrefabPostInit("armor_mushaa", musha_incontainer)
AddPrefabPostInit("armor_mushab", musha_incontainer)
AddPrefabPostInit("broken_frosthammer", musha_incontainer)
AddPrefabPostInit("pirateback", musha_incontainer)