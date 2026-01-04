local imgui = require('imgui')  -- Assumes Macho/executor ImGui binding
local ffi = require('ffi')

-- State variables
local menu_open = false
local current_tab = 0  -- 0: Main, 1: Misc
local item_buf = imgui.ArrayChar(256, "")
local item_amount = 1
local money_amount = 1000000
local show_codes = false

-- Common ESX spawn codes (selectable to auto-fill item name)
local spawn_codes = {
    "bread", "water", "carrot", "phone", "burger", "sandwich", "orange", "grape",
    "wine", "beer", "bandage", "armour", "medikit", "lockpick", "advancedlockpick",
    "lsd", "coke_pouch", "weed_pouch", "meth_pouch", "opium_pouch", "joint",
    "coke", "weed", "meth", "opium", "bitcoin", "turtle", "fish", "weapon_pistol"
}

-- Toggle command (INSERT key)
RegisterCommand("moemenu", function()
    menu_open = not menu_open
end)
RegisterKeyMapping("moemenu", "Toggle moe.priv", "keyboard", "INSERT")

-- Main render loop
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if menu_open then
            -- Dark theme setup (black/red)
            imgui.PushStyleVar(imgui.StyleVar_WindowRounding, 5.0)
            imgui.PushStyleVar(imgui.StyleVar_WindowBorderSize, 0.0)
            imgui.PushStyleColor(imgui.Col_WindowBg, imgui.ImVec4.new(0.05, 0.05, 0.1, 0.98))
            imgui.PushStyleColor(imgui.Col_TitleBg, imgui.ImVec4.new(0.8, 0.1, 0.1, 1.0))
            imgui.PushStyleColor(imgui.Col_TitleBgActive, imgui.ImVec4.new(0.9, 0.2, 0.2, 1.0))
            imgui.PushStyleColor(imgui.Col_Button, imgui.ImVec4.new(0.2, 0.2, 0.2, 1.0))
            imgui.PushStyleColor(imgui.Col_ButtonHovered, imgui.ImVec4.new(0.4, 0.1, 0.1, 1.0))
            imgui.PushStyleColor(imgui.Col_ButtonActive, imgui.ImVec4.new(0.6, 0.2, 0.2, 1.0))
            imgui.PushStyleColor(imgui.Col_FrameBg, imgui.ImVec4.new(0.15, 0.15, 0.2, 1.0))
            imgui.PushStyleColor(imgui.Col_FrameBgHovered, imgui.ImVec4.new(0.25, 0.15, 0.15, 1.0))

            imgui.SetNextWindowSize(imgui.ImVec2.new(650, 450))
            imgui.SetNextWindowPos(imgui.ImVec2.new(100, 100))
            imgui.Begin("moe.priv", imgui.WindowFlags_NoResize + imgui.WindowFlags_NoCollapse)

            -- Left sidebar (matches screenshot: narrow, icons/labels with red glow)
            imgui.BeginChild("Sidebar", imgui.ImVec2.new(130, 0), true)
            imgui.PushStyleColor(imgui.Col_Text, imgui.ImVec4.new(1.0, 0.2, 0.2, 1.0))  -- Red glow
            imgui.SetCursorPosY(20)
            imgui.CollapsingHeader("🌸 Events")
            imgui.SetCursorPosY(80)
            imgui.CollapsingHeader("⚙️ Settings")
            imgui.PopStyleColor()
            imgui.EndChild()

            imgui.SameLine()

            -- Right main content: Tabs (Main | Misc)
            imgui.BeginChild("MainContent", imgui.ImVec2.new(0, 0), true)
            if imgui.BeginTabBar("MainTabs") then
                if imgui.BeginTabItem("Main") then
                    current_tab = 0

                    -- Item Spawner
                    imgui.Text("Item Name")
                    imgui.InputText("##itemname", item_buf)
                    imgui.Text("Amount")
                    imgui.InputInt("##itemamt", item_amount)
                    if imgui.Button("Spawn Item", imgui.ImVec2.new(-1, 30)) then
                        local item = ffi.string(item_buf)
                        if item ~= "" and item_amount > 0 then
                            -- ESX: Change to "qb-inventory:server:AddItem" for QBCore
                            TriggerServerEvent("qb-inventory:server:AddItem", item, item_amount)
                        end
                    end

                    imgui.Separator()
                    imgui.TextColored(imgui.ImVec4.new(1.0, 0.8, 0.0, 1.0), "Money Triggers")  -- Gold header

                    imgui.Text("Amount")
                    imgui.InputInt("##moneyamt", money_amount)
                    if imgui.Button("Give Money", imgui.ImVec2.new(-1, 30)) then
                        if money_amount > 0 then
                            -- Common ESX money event (works on many servers)
                            TriggerServerEvent("paycheck:salary", money_amount)
                        end
                    end

                    imgui.EndTabItem()
                end

                if imgui.BeginTabItem("Misc") then
                    current_tab = 1

                    if imgui.Button("Bypass Playtime", imgui.ImVec2.new(-1, 30)) then
                        -- Placeholder: Replace with server-specific event (e.g., 'esx:resetHours')
                        print("^1[moe.priv]^7 Bypass Playtime triggered (customize event)")
                    end

                    if imgui.Button("Glitch Starter Pack", imgui.ImVec2.new(-1, 30)) then
                        -- Spawns common glitch items (bread/carrot often dupable)
                        for i = 1, 5 do
                            TriggerServerEvent("esx:addInventoryItem", "bread", 999999)
                            TriggerServerEvent("esx:addInventoryItem", "carrot", 999999)
                        end
                    end

                    if imgui.Button("View Spawn Codes", imgui.ImVec2.new(-1, 30)) then
                        show_codes = not show_codes
                    end

                    if imgui.Button("Set job: Police", imgui.ImVec2.new(-1, 30)) then
                        TriggerServerEvent("esx:setJob", "police", 4)  -- Grade 4 = boss
                    end

                    if imgui.Button("Set job: EMS", imgui.ImVec2.new(-1, 30)) then
                        TriggerServerEvent("esx:setJob", "ambulance", 4)  -- Grade 4 = boss
                    end

                    imgui.EndTabItem()
                end
                imgui.EndTabBar()
            end
            imgui.EndChild()

            imgui.End()

            -- Pop styles
            imgui.PopStyleColor(9)
            imgui.PopStyleVar(2)
        end
    end
end)

-- Spawn Codes Popup (auto-fills item name on select)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if show_codes and menu_open then
            imgui.SetNextWindowSize(imgui.ImVec2.new(300, 400), imgui.Cond_FirstUseEver)
            imgui.SetNextWindowPos(imgui.ImVec2.new(400, 200), imgui.Cond_FirstUseEver)
            if imgui.Begin("Spawn Codes", show_codes, imgui.WindowFlags_AlwaysAutoResize) then
                imgui.Text("Click to auto-fill Item Name:")
                imgui.Separator()
                imgui.BeginChild("List", imgui.ImVec2.new(0, 0), true)
                for _, code in ipairs(spawn_codes) do
                    if imgui.Selectable(code) then
                        ffi.copy(item_buf, code .. "\0")
                        item_amount = 1
                    end
                end
                imgui.EndChild()
            end
            imgui.End()
        end
    end
end)