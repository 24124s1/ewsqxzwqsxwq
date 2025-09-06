local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")

if CoreGui:FindFirstChild("CustomUILib") then
    CoreGui.CustomUILib:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomUILib"
ScreenGui.Parent = CoreGui

local Visible = true
local ToggleKey = Enum.KeyCode.RightShift

UIS.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == ToggleKey then
        Visible = not Visible
        ScreenGui.Enabled = Visible
    end
end)

local Library = {}
Library.Tabs = {}

function Library:SetToggleKey(key)
    ToggleKey = key
end

function Library:CreateTab(name)
    local Tab = {}
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 250, 0, 350)
    Frame.Position = UDim2.new(0, #self.Tabs * 260, 0, 50)
    Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    Frame.Parent = ScreenGui
    Frame.Name = name

    Tab.Frame = Frame
    Tab.Elements = {}
    table.insert(self.Tabs, Tab)

    function Tab:AddCheckbox(text, callback)
        local Button = Instance.new("TextButton", Frame)
        Button.Size = UDim2.new(0, 200, 0, 25)
        Button.Text = "[ ] " .. text
        Button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        local state = false
        Button.MouseButton1Click:Connect(function()
            state = not state
            Button.Text = (state and "[X] " or "[ ] ") .. text
            if callback then callback(state) end
        end)
    end

    function Tab:AddSlider(text, min, max, default, callback)
        local FrameSlider = Instance.new("Frame", Frame)
        FrameSlider.Size = UDim2.new(0, 200, 0, 40)
        FrameSlider.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        local Label = Instance.new("TextLabel", FrameSlider)
        Label.Size = UDim2.new(1, 0, 0.5, 0)
        Label.Text = text .. ": " .. tostring(default)
        Label.TextColor3 = Color3.new(1,1,1)
        Label.BackgroundTransparency = 1
        local Slider = Instance.new("TextButton", FrameSlider)
        Slider.Size = UDim2.new(1, 0, 0.5, 0)
        Slider.Position = UDim2.new(0,0,0.5,0)
        Slider.BackgroundColor3 = Color3.fromRGB(70,70,70)
        local value = default
        Slider.MouseButton1Down:Connect(function()
            local moveConn
            moveConn = UIS.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement then
                    local rel = math.clamp((input.Position.X - Slider.AbsolutePosition.X) / Slider.AbsoluteSize.X,0,1)
                    value = math.floor(min + (max - min) * rel)
                    Label.Text = text .. ": " .. tostring(value)
                    if callback then callback(value) end
                end
            end)
            UIS.InputEnded:Wait()
            moveConn:Disconnect()
        end)
    end

    function Tab:AddDropdown(text, list, callback)
        local Drop = Instance.new("TextButton", Frame)
        Drop.Size = UDim2.new(0,200,0,25)
        Drop.Text = text
        Drop.BackgroundColor3 = Color3.fromRGB(40,40,40)
        local Open = false
        Drop.MouseButton1Click:Connect(function()
            if Open then
                for _,v in ipairs(Drop:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
            else
                for i,v in ipairs(list) do
                    local Option = Instance.new("TextButton", Drop)
                    Option.Size = UDim2.new(1,0,0,20)
                    Option.Position = UDim2.new(0,0,0,25 + (i-1)*20)
                    Option.Text = v
                    Option.BackgroundColor3 = Color3.fromRGB(60,60,60)
                    Option.MouseButton1Click:Connect(function()
                        Drop.Text = text .. ": " .. v
                        if callback then callback(v) end
                        for _,x in ipairs(Drop:GetChildren()) do if x:IsA("TextButton") then x:Destroy() end end
                        Open = false
                    end)
                end
            end
            Open = not Open
        end)
    end

    function Tab:AddMultiDropdown(text, list, callback)
        local Drop = Instance.new("TextButton", Frame)
        Drop.Size = UDim2.new(0,200,0,25)
        Drop.Text = text
        Drop.BackgroundColor3 = Color3.fromRGB(40,40,40)
        local selections = {}
        local Open = false
        Drop.MouseButton1Click:Connect(function()
            if Open then
                for _,v in ipairs(Drop:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
            else
                for i,v in ipairs(list) do
                    local Option = Instance.new("TextButton", Drop)
                    Option.Size = UDim2.new(1,0,0,20)
                    Option.Position = UDim2.new(0,0,0,25 + (i-1)*20)
                    Option.Text = "[ ] " .. v
                    Option.BackgroundColor3 = Color3.fromRGB(60,60,60)
                    local state = false
                    Option.MouseButton1Click:Connect(function()
                        state = not state
                        Option.Text = (state and "[X] " or "[ ] ") .. v
                        selections[v] = state
                        if callback then callback(selections) end
                    end)
                end
            end
            Open = not Open
        end)
    end

    function Tab:AddPlayerList(callback)
        local ListFrame = Instance.new("Frame", Frame)
        ListFrame.Size = UDim2.new(0,200,0,150)
        ListFrame.BackgroundColor3 = Color3.fromRGB(40,40,40)
        local UIList = Instance.new("UIListLayout", ListFrame)
        local function Refresh()
            for _,v in ipairs(ListFrame:GetChildren()) do
                if v:IsA("TextButton") then v:Destroy() end
            end
            for _,plr in ipairs(Players:GetPlayers()) do
                local Btn = Instance.new("TextButton", ListFrame)
                Btn.Size = UDim2.new(1,0,0,20)
                Btn.Text = plr.Name
                Btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
                Btn.MouseButton1Click:Connect(function()
                    if callback then callback(plr) end
                end)
            end
        end
        Players.PlayerAdded:Connect(Refresh)
        Players.PlayerRemoving:Connect(Refresh)
        Refresh()
    end

    return Tab
end

return Library
