--[[

-- F3X Panel UI Library by vtd

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

-- dragginh
local function makeDraggable(handle, target)
	local dragging, dragStart, startPos, moved = false, nil, nil, false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 4 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)

	return function()
		return moved
	end
end

function Library.new(title)
	local self = setmetatable({}, Library)
	self.Buttons = {}

	local ScreenGui = Instance.new("ScreenGui")
	local Frame = Instance.new("Frame")
	local TextLabel = Instance.new("TextLabel")
	local searcjbar = Instance.new("TextBox")
	local scripts = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")
	local openclose = Instance.new("TextButton")
	local UICorner_2 = Instance.new("UICorner")

	ScreenGui.Name = "F3XPanelLib"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	Frame.Parent = ScreenGui
	Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	Frame.Size = UDim2.new(0, 372, 0, 253)
	Frame.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	Frame.BackgroundTransparency = 0.5
	Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Frame.Visible = false

	TextLabel.Parent = Frame
	TextLabel.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	TextLabel.BackgroundTransparency = 0.8
	TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TextLabel.Size = UDim2.new(0, 372, 0, 25)
	TextLabel.Font = Enum.Font.SourceSans
	TextLabel.Text = title or "F3X Panel"
	TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextLabel.TextScaled = true
	TextLabel.TextSize = 14
	TextLabel.TextWrapped = true

	searcjbar.Name = "searcjbar"
	searcjbar.Parent = Frame
	searcjbar.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	searcjbar.BackgroundTransparency = 8
	searcjbar.BorderColor3 = Color3.fromRGB(0, 0, 0)
	searcjbar.BorderSizePixel = 0
	searcjbar.Position = UDim2.new(0, 0, 0.8577075, 0)
	searcjbar.Size = UDim2.new(0, 372, 0, 36)
	searcjbar.Font = Enum.Font.SourceSans
	searcjbar.PlaceholderText = "created by @voiderthedestroyer,skidding this will result into blacklist from my server and also expose,use this shit at ur own risk and responsability"
	searcjbar.Text = ""
	searcjbar.TextColor3 = Color3.fromRGB(255,255,255)
	searcjbar.TextScaled = true
	searcjbar.TextSize = 14
	searcjbar.TextWrapped = true
	searcjbar.ClearTextOnFocus = false

	scripts.Name = "scripts"
	scripts.Parent = Frame
	scripts.Active = true
	scripts.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	scripts.BackgroundTransparency = 0.7
	scripts.BorderColor3 = Color3.fromRGB(0, 0, 0)
	scripts.BorderSizePixel = 0
	scripts.Position = UDim2.new(0, 0, 0.0988142267, 0)
	scripts.Size = UDim2.new(0, 372, 0, 193)
	scripts.CanvasSize = UDim2.new(0, 0, 0, 0)
	scripts.AutomaticCanvasSize = Enum.AutomaticSize.Y

	UIListLayout.Parent = scripts
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

	openclose.Name = "open/close"
	openclose.Parent = ScreenGui
	openclose.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	openclose.BackgroundTransparency = 0.5
	openclose.BorderColor3 = Color3.fromRGB(0, 0, 0)
	openclose.BorderSizePixel = 0
	openclose.Position = UDim2.new(0, 0, 0.852398515, 0)
	openclose.Size = UDim2.new(0, 68, 0, 50)
	openclose.Font = Enum.Font.SourceSans
	openclose.Text = "F3X"
	openclose.TextColor3 = Color3.fromRGB(255, 255, 255)
	openclose.TextScaled = true
	openclose.TextSize = 14
	openclose.TextWrapped = true
	UICorner_2.Parent = openclose

	self.ScreenGui = ScreenGui
	self.Frame = Frame
	self.Scripts = scripts
	self.SearchBar = searcjbar
	self.OpenClose = openclose

	makeDraggable(TextLabel, Frame)
	local buttonMoved = makeDraggable(openclose, openclose)

	openclose.Activated:Connect(function()
		if not buttonMoved() then
			self:Toggle()
		end
	end)

	-- search
	searcjbar:GetPropertyChangedSignal("Text"):Connect(function()
		self:Filter(searcjbar.Text)
	end)

	return self
end

function Library:Filter(query)
	query = string.lower(query or "")
	for _, entry in ipairs(self.Buttons) do
		entry.Button.Visible = query == "" or string.find(string.lower(entry.Name), query, 1, true) ~= nil
	end
end

function Library:AddScript(name, callback)
	local TextButton = Instance.new("TextButton")
	local UICorner = Instance.new("UICorner")

	TextButton.Name = name
	TextButton.Parent = self.Scripts
	TextButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	TextButton.BackgroundTransparency = 0.7
	TextButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TextButton.BorderSizePixel = 0
	TextButton.Size = UDim2.new(0, 358, 0, 31)
	TextButton.Font = Enum.Font.SourceSans
	TextButton.Text = name
	TextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextButton.TextScaled = true
	TextButton.TextSize = 14
	TextButton.TextWrapped = true
	UICorner.Parent = TextButton

	TextButton.Activated:Connect(function()
		if callback then
			task.spawn(callback)
		end
	end)

	table.insert(self.Buttons, { Name = name, Button = TextButton })
	self:Filter(self.SearchBar.Text)
	return TextButton
end

function Library:Open()
	self.Frame.Visible = true
end

function Library:Close()
	self.Frame.Visible = false
end

function Library:Toggle()
	self.Frame.Visible = not self.Frame.Visible
end

function Library:Destroy()
	self.ScreenGui:Destroy()
end

-- f3x panel itself
local Window = Library.new("F3X Panel")

Window:AddScript("old btools by vtd/32enz", function()
	local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local backpack = player:WaitForChild("Backpack")
local mouse = player:GetMouse()

local function getSyncEndpoint()
	for _, container in ipairs({player.Character, backpack}) do
		if container then
			for _, desc in ipairs(container:GetDescendants()) do
				if desc.Name == "SyncAPI" and desc:FindFirstChild("ServerEndpoint") then
					return desc.ServerEndpoint
				end
			end
		end
	end
	return nil
end

local endpoint = getSyncEndpoint()
assert(endpoint, "i didnt find your f3x stupid")

local function createSyncTool(name)
	local tool = Instance.new("Tool")
	tool.Name = name
	tool.RequiresHandle = false
	tool.CanBeDropped = false
	tool.Parent = backpack
	return tool
end

-- 1. hammer
local hammer = createSyncTool("Hammer")
hammer.Activated:Connect(function()
	local target = mouse.Target
	if target and not target.Locked then
		endpoint:InvokeServer("Remove", {target})
	end
end)

-- 2. clone
local cloneTool = createSyncTool("Clone")
cloneTool.Activated:Connect(function()
	local target = mouse.Target
	if target and not target.Locked then
		local clones = endpoint:InvokeServer("Clone", {target}, target.Parent)
		if clones and clones[1] then
			endpoint:InvokeServer("SyncMove", {
				{Part = clones[1], CFrame = clones[1].CFrame + Vector3.new(0, clones[1].Size.Y, 0)}
			})
		end
	end
end)

-- 3. grab
local grabTool = createSyncTool("Grab")
local grabbing = false
local grabbedPart = nil
local grabDistance = 0

grabTool.Activated:Connect(function()
	local target = mouse.Target
	if target and not target.Locked then
		grabbing = true
		grabbedPart = target
		grabDistance = (target.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
		mouse.TargetFilter = grabbedPart
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and grabbing then
		grabbing = false
		mouse.TargetFilter = nil
		if grabbedPart then
			endpoint:InvokeServer("SyncMove", {
				{Part = grabbedPart, CFrame = grabbedPart.CFrame}
			})
			grabbedPart = nil
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if grabbing and grabbedPart then
		local ray = mouse.UnitRay
		local targetPos = ray.Origin + (ray.Direction * grabDistance)
		grabbedPart.CFrame = CFrame.new(targetPos) * grabbedPart.CFrame.Rotation
	end
end)

end)

Window:AddScript("voiderz(s) gui", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/Scripts-archive/refs/heads/main/f3xguisbyme/voiderzsgui.lua"))()
end)

Window:AddScript("F3X fe haxixng panel by vtd/32enz", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/f3xguis/refs/heads/main/f3xfehaxxinggui.lua"))()
end)

Window:AddScript("Model inserter", function()
	 loadstring(game:HttpGet("https://pastebin.com/raw/q8vw5wwM"))()
end)

Window:AddScript("TrafficConeHax V8", function()
	 loadstring(game:HttpGet("https://pastefy.app/nyfTlRQ2/raw"))()
end)

Window:AddScript("Raining trolls", function()
    loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-raining-trolls-239169"))()
end)

Window:AddScript("Kitchen gun", function()
    loadstring(game:HttpGet("https://scriptblox.com/raw/F3X-Building-Tools-f3x-kitchen-gun-leak-237948"))()
end)

Window:AddScript("Toad rain", function()
    loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Toad-rain-f3x-235293"))()
end)

Window:AddScript("2D Char all by zl0ew(R6)", function()
    loadstring(game:HttpGet("https://pastebin.com/raw/c9xNqbdS"))()
end)


-- Window:Open()   -- starts as default off

return Library

]]-- a backup js in case

-- F3X Panel UI Library by vtd
--credits to robaxoba16 for some scripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

local function makeDraggable(handle, target)
	local dragging, dragStart, startPos, moved = false, nil, nil, false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 4 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)

	return function()
		return moved
	end
end

function Library.new(title)
	local self = setmetatable({}, Library)
	self.Buttons = {}

	local ScreenGui = Instance.new("ScreenGui")
	local Frame = Instance.new("Frame")
	local TextLabel = Instance.new("TextLabel")
	local searcjbar = Instance.new("TextBox")
	local scripts = Instance.new("ScrollingFrame")
	local UIListLayout = Instance.new("UIListLayout")
	local openclose = Instance.new("TextButton")
	local UICorner_2 = Instance.new("UICorner")

	ScreenGui.Name = "F3XPanelLib"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	Frame.Parent = ScreenGui
	Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	Frame.Size = UDim2.new(0, 372, 0, 253)
	Frame.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	Frame.BackgroundTransparency = 0.5
	Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Frame.Visible = false

	TextLabel.Parent = Frame
	TextLabel.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	TextLabel.BackgroundTransparency = 0.8
	TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TextLabel.Size = UDim2.new(0, 372, 0, 25)
	TextLabel.Font = Enum.Font.SourceSans
	TextLabel.Text = title or "F3X Panel"
	TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextLabel.TextScaled = true
	TextLabel.TextSize = 14
	TextLabel.TextWrapped = true

	searcjbar.Name = "searcjbar"
	searcjbar.Parent = Frame
	searcjbar.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	searcjbar.BackgroundTransparency = 8
	searcjbar.BorderColor3 = Color3.fromRGB(0, 0, 0)
	searcjbar.BorderSizePixel = 0
	searcjbar.Position = UDim2.new(0, 0, 0.8577075, 0)
	searcjbar.Size = UDim2.new(0, 372, 0, 36)
	searcjbar.Font = Enum.Font.SourceSans
	searcjbar.PlaceholderText = "created by @voiderthedestroyer,skidding this will result into blacklist from my server and also expose,use this shit at ur own risk and responsability"
	searcjbar.Text = ""
	searcjbar.TextColor3 = Color3.fromRGB(255,255,255)
	searcjbar.TextScaled = true
	searcjbar.TextSize = 14
	searcjbar.TextWrapped = true
	searcjbar.ClearTextOnFocus = false

	scripts.Name = "scripts"
	scripts.Parent = Frame
	scripts.Active = true
	scripts.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	scripts.BackgroundTransparency = 0.7
	scripts.BorderColor3 = Color3.fromRGB(0, 0, 0)
	scripts.BorderSizePixel = 0
	scripts.Position = UDim2.new(0, 0, 0.0988142267, 0)
	scripts.Size = UDim2.new(0, 372, 0, 193)
	scripts.CanvasSize = UDim2.new(0, 0, 0, 0)
	scripts.AutomaticCanvasSize = Enum.AutomaticSize.Y

	UIListLayout.Parent = scripts
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

	openclose.Name = "open/close"
	openclose.Parent = ScreenGui
	openclose.BackgroundColor3 = Color3.fromRGB(61, 61, 61)
	openclose.BackgroundTransparency = 0.5
	openclose.BorderColor3 = Color3.fromRGB(0, 0, 0)
	openclose.BorderSizePixel = 0
	openclose.Position = UDim2.new(0, 0, 0.852398515, 0)
	openclose.Size = UDim2.new(0, 68, 0, 50)
	openclose.Font = Enum.Font.SourceSans
	openclose.Text = "F3X"
	openclose.TextColor3 = Color3.fromRGB(255, 255, 255)
	openclose.TextScaled = true
	openclose.TextSize = 14
	openclose.TextWrapped = true
	UICorner_2.Parent = openclose

	self.ScreenGui = ScreenGui
	self.Frame = Frame
	self.Scripts = scripts
	self.SearchBar = searcjbar
	self.OpenClose = openclose

	makeDraggable(TextLabel, Frame)
	local buttonMoved = makeDraggable(openclose, openclose)

	openclose.Activated:Connect(function()
		if not buttonMoved() then
			self:Toggle()
		end
	end)

	searcjbar:GetPropertyChangedSignal("Text"):Connect(function()
		self:Filter(searcjbar.Text)
	end)

	return self
end

function Library:Filter(query)
	query = string.lower(query or "")
	for _, entry in ipairs(self.Buttons) do
		entry.Button.Visible = query == "" or string.find(string.lower(entry.Name), query, 1, true) ~= nil
	end
end

function Library:AddScript(name, callback)
	local TextButton = Instance.new("TextButton")
	local UICorner = Instance.new("UICorner")

	TextButton.Name = name
	TextButton.Parent = self.Scripts
	TextButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	TextButton.BackgroundTransparency = 0.7
	TextButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TextButton.BorderSizePixel = 0
	TextButton.Size = UDim2.new(0, 358, 0, 31)
	TextButton.Font = Enum.Font.SourceSans
	TextButton.Text = name
	TextButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextButton.TextScaled = true
	TextButton.TextSize = 14
	TextButton.TextWrapped = true
	UICorner.Parent = TextButton

	TextButton.Activated:Connect(function()
		if callback then
			task.spawn(callback)
		end
	end)

	table.insert(self.Buttons, { Name = name, Button = TextButton })
	self:Filter(self.SearchBar.Text)
	return TextButton
end

function Library:Open()
	self.Frame.Visible = true
end

function Library:Close()
	self.Frame.Visible = false
end

function Library:Toggle()
	self.Frame.Visible = not self.Frame.Visible
end

function Library:Destroy()
	self.ScreenGui:Destroy()
end

local Window = Library.new("F3X Panel")

Window:AddScript("old btools by vtd/32enz", function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")

	local player = Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")
	local mouse = player:GetMouse()

	local function getSyncEndpoint()
		for _, container in ipairs({player.Character, backpack}) do
			if container then
				for _, desc in ipairs(container:GetDescendants()) do
					if desc.Name == "SyncAPI" and desc:FindFirstChild("ServerEndpoint") then
						return desc.ServerEndpoint
					end
				end
			end
		end
		return nil
	end

	local endpoint = getSyncEndpoint()
	assert(endpoint, "i didnt find your f3x stupid")

	local function createSyncTool(name)
		local tool = Instance.new("Tool")
		tool.Name = name
		tool.RequiresHandle = false
		tool.CanBeDropped = false
		tool.Parent = backpack
		return tool
	end

	local hammer = createSyncTool("Hammer")
	hammer.Activated:Connect(function()
		local target = mouse.Target
		if target and not target.Locked then
			endpoint:InvokeServer("Remove", {target})
		end
	end)

	local cloneTool = createSyncTool("Clone")
	cloneTool.Activated:Connect(function()
		local target = mouse.Target
		if target and not target.Locked then
			local clones = endpoint:InvokeServer("Clone", {target}, target.Parent)
			if clones and clones[1] then
				endpoint:InvokeServer("SyncMove", {
					{Part = clones[1], CFrame = clones[1].CFrame + Vector3.new(0, clones[1].Size.Y, 0)}
				})
			end
		end
	end)

	local grabTool = createSyncTool("Grab")
	local grabbing = false
	local grabbedPart = nil
	local grabDistance = 0

	grabTool.Activated:Connect(function()
		local target = mouse.Target
		if target and not target.Locked then
			grabbing = true
			grabbedPart = target
			grabDistance = (target.Position - workspace.CurrentCamera.CFrame.Position).Magnitude
			mouse.TargetFilter = grabbedPart
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and grabbing then
			grabbing = false
			mouse.TargetFilter = nil
			if grabbedPart then
				endpoint:InvokeServer("SyncMove", {
					{Part = grabbedPart, CFrame = grabbedPart.CFrame}
				})
				grabbedPart = nil
			end
		end
	end)

	RunService.RenderStepped:Connect(function()
		if grabbing and grabbedPart then
			local ray = mouse.UnitRay
			local targetPos = ray.Origin + (ray.Direction * grabDistance)
			grabbedPart.CFrame = CFrame.new(targetPos) * grabbedPart.CFrame.Rotation
		end
	end)
end)

Window:AddScript("voiderz(s) gui", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/Scripts-archive/refs/heads/main/f3xguisbyme/voiderzsgui.lua"))()
end)

Window:AddScript("F3X fe haxixng panel by vtd/32enz", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/voiderthedestroyerz/f3xguis/refs/heads/main/f3xfehaxxinggui.lua"))()
end)

Window:AddScript("Model inserter", function()
	loadstring(game:HttpGet("https://pastebin.com/raw/q8vw5wwM"))()
end)

Window:AddScript("TrafficConeHax V8", function()
	loadstring(game:HttpGet("https://pastefy.app/nyfTlRQ2/raw"))()
end)

Window:AddScript("Raining trolls", function()
	loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-raining-trolls-239169"))()
end)

Window:AddScript("Kitchen gun", function()
	loadstring(game:HttpGet("https://scriptblox.com/raw/F3X-Building-Tools-f3x-kitchen-gun-leak-237948"))()
end)

Window:AddScript("Toad rain", function()
	loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Toad-rain-f3x-235293"))()
end)

Window:AddScript("2D Char all by zl0ew(R6)", function()
	loadstring(game:HttpGet("https://pastebin.com/raw/c9xNqbdS"))()
end)

Window:AddScript("Disco", function()
	loadstring(game:HttpGet("https://pastefy.app/Xt7oQTrX/raw"))()
end)

Window:AddScript("Patrick", function()
	loadstring(game:HttpGet("https://pastefy.app/gXiit5tE/raw"))()
end)

Window:AddScript("Steve", function()
	loadstring(game:HttpGet("https://files.catbox.moe/4f3ld8.txt"))()
end)

Window:AddScript("Mario exe", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RequestCommand = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	RequestCommand:InvokeServer(";music 844208899")
	RequestCommand:InvokeServer(";pitch 0.2")
	RequestCommand:InvokeServer(";volume inf")

	wait(4.8)

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RequestCommand = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	RequestCommand:InvokeServer(";music 133180219581309")
	RequestCommand:InvokeServer(";pitch 0.09")
	RequestCommand:InvokeServer(";volume inf")

	local player = game.Players.LocalPlayer
	local char = player.Character
	local tool
	for i,v in player:GetDescendants() do
		if v.Name == "SyncAPI" then
			tool = v.Parent
		end
	end
	for i,v in game.ReplicatedStorage:GetDescendants() do
		if v.Name == "SyncAPI" then
			tool = v.Parent
		end
	end
	remote = tool.SyncAPI.ServerEndpoint
	function _(args)
		remote:InvokeServer(unpack(args))
	end
	function SetCollision(part,boolean)
		local args = {
			[1] = "SyncCollision",
			[2] = {
				[1] = {
					["Part"] = part,
					["CanCollide"] = boolean
				}
			}
		}
		_(args)
	end
	function SetAnchor(boolean,part)
		local args = {
			[1] = "SyncAnchor",
			[2] = {
				[1] = {
					["Part"] = part,
					["Anchored"] = boolean
				}
			}
		}
		_(args)
	end
	function CreatePart(cf,parent)
		local args = {
			[1] = "CreatePart",
			[2] = "Normal",
			[3] = cf,
			[4] = parent
		}
		_(args)
	end
	function DestroyPart(part)
		local args = {
			[1] = "Remove",
			[2] = {
				[1] = part
			}
		}
		_(args)
	end
	function MovePart(part,cf)
		local args = {
			[1] = "SyncMove",
			[2] = {
				[1] = {
					["Part"] = part,
					["CFrame"] = cf
				}
			}
		}
		_(args)
	end
	function Resize(part,size,cf)
		local args = {
			[1] = "SyncResize",
			[2] = {
				[1] = {
					["Part"] = part,
					["CFrame"] = cf,
					["Size"] = size
				}
			}
		}
		_(args)
	end
	function AddMesh(part)
		local args = {
			[1] = "CreateMeshes",
			[2] = {
				[1] = {
					["Part"] = part
				}
			}
		}
		_(args)
	end

	function SetMesh(part,meshid)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["MeshId"] = "rbxassetid://"..meshid
				}
			}
		}
		_(args)
	end
	function SetTexture(part, texid)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["TextureId"] = "rbxassetid://"..texid
				}
			}
		}
		_(args)
	end
	function SetName(part, stringg)
		local args = {
			[1] = "SetName",
			[2] = {
				[1] = part
			},
			[3] = stringg
		}

		_(args)
	end
	function MeshResize(part,size)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["Scale"] = size
				}
			}
		}
		_(args)
	end
	function Weld(part1, part2,lead)
		local args = {
			[1] = "CreateWelds",
			[2] = {
				[1] = part1,
				[2] = part2
			},
			[3] = lead
		}
		_(args)

	end
	function SetLocked(part,boolean)
		local args = {
			[1] = "SetLocked",
			[2] = {
				[1] = part
			},
			[3] = boolean
		}
		_(args)
	end
	function SetTrans(part,int)
		local args = {
			[1] = "SyncMaterial",
			[2] = {
				[1] = {
					["Part"] = part,
					["Transparency"] = int
				}
			}
		}
		_(args)
	end
	function CreateSpotlight(part)
		local args = {
			[1] = "CreateLights",
			[2] = {
				[1] = {
					["Part"] = part,
					["LightType"] = "SpotLight"
				}
			}
		}
		_(args)
	end
	function SyncLighting(part,brightness)
		local args = {
			[1] = "SyncLighting",
			[2] = {
				[1] = {
					["Part"] = part,
					["LightType"] = "SpotLight",
					["Brightness"] = brightness
				}
			}
		}
		_(args)
	end
	function Color(part,color)
		local args = {
			[1] = "SyncColor",
			[2] = {
				[1] = {
					["Part"] = part,
					["Color"] = color,
					["UnionColoring"] = false
				}
			}
		}
		_(args)
	end
	function SpawnDecal(part,side)
		local args = {
			[1] = "CreateTextures",
			[2] = {
				[1] = {
					["Part"] = part,
					["Face"] = side,
					["TextureType"] = "Decal"
				}
			}
		}

		_(args)
	end
	function AddDecal(part,asset,side)
		local args = {
			[1] = "SyncTexture",
			[2] = {
				[1] = {
					["Part"] = part,
					["Face"] = side,
					["TextureType"] = "Decal",
					["Texture"] = "rbxassetid://".. asset
				}
			}
		}
		_(args)
	end

	function spam(id)
		for i,v in game.workspace:GetDescendants() do
			if v:IsA("BasePart") then
				spawn(function()
					SetLocked(v,false)
					SpawnDecal(v,Enum.NormalId.Front)
					AddDecal(v,id,Enum.NormalId.Front)

					SpawnDecal(v,Enum.NormalId.Back)
					AddDecal(v,id,Enum.NormalId.Back)

					SpawnDecal(v,Enum.NormalId.Right)
					AddDecal(v,id,Enum.NormalId.Right)

					SpawnDecal(v,Enum.NormalId.Left)
					AddDecal(v,id,Enum.NormalId.Left)

					SpawnDecal(v,Enum.NormalId.Bottom)
					AddDecal(v,id,Enum.NormalId.Bottom)

					SpawnDecal(v,Enum.NormalId.Top)
					AddDecal(v,id,Enum.NormalId.Top)
				end)
			end
		end
	end
	spam("120446277926674")

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RequestCommand = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	RequestCommand:InvokeServer(";time 17")

	wait (1)

	local player = game.Players.LocalPlayer
	local char = player.Character
	local tool
	for i,v in player:GetDescendants() do
		if v.Name == "SyncAPI" then
			tool = v.Parent
		end
	end
	for i,v in game.ReplicatedStorage:GetDescendants() do
		if v.Name == "SyncAPI" then
			tool = v.Parent
		end
	end
	remote = tool.SyncAPI.ServerEndpoint
	function _(args)
		remote:InvokeServer(unpack(args))
	end
	function SetCollision(part,boolean)
		local args = {
			[1] = "SyncCollision",
			[2] = {
				[1] = {
					["Part"] = part,
					["CanCollide"] = boolean
				}
			}
		}
		_(args)
	end
	function SetAnchor(boolean,part)
		local args = {
			[1] = "SyncAnchor",
			[2] = {
				[1] = {
					["Part"] = part,
					["Anchored"] = boolean
				}
			}
		}
		_(args)
	end
	function CreatePart(cf,parent)
		local args = {
			[1] = "CreatePart",
			[2] = "Normal",
			[3] = cf,
			[4] = parent
		}
		_(args)
	end
	function DestroyPart(part)
		local args = {
			[1] = "Remove",
			[2] = {
				[1] = part
			}
		}
		_(args)
	end
	function MovePart(part,cf)
		local args = {
			[1] = "SyncMove",
			[2] = {
				[1] = {
					["Part"] = part,
					["CFrame"] = cf
				}
			}
		}
		_(args)
	end
	function Resize(part,size,cf)
		local args = {
			[1] = "SyncResize",
			[2] = {
				[1] = {
					["Part"] = part,
					["CFrame"] = cf,
					["Size"] = size
				}
			}
		}
		_(args)
	end
	function AddMesh(part)
		local args = {
			[1] = "CreateMeshes",
			[2] = {
				[1] = {
					["Part"] = part
				}
			}
		}
		_(args)
	end

	function SetMesh(part,meshid)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["MeshId"] = "rbxassetid://"..meshid
				}
			}
		}
		_(args)
	end
	function SetTexture(part, texid)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["TextureId"] = "rbxassetid://"..texid
				}
			}
		}
		_(args)
	end
	function SetName(part, stringg)
		local args = {
			[1] = "SetName",
			[2] = {
				[1] = part
			},
			[3] = stringg
		}

		_(args)
	end
	function MeshResize(part,size)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["Scale"] = size
				}
			}
		}
		_(args)
	end
	function Weld(part1, part2,lead)
		local args = {
			[1] = "CreateWelds",
			[2] = {
				[1] = part1,
				[2] = part2
			},
			[3] = lead
		}
		_(args)

	end
	function SetLocked(part,boolean)
		local args = {
			[1] = "SetLocked",
			[2] = {
				[1] = part
			},
			[3] = boolean
		}
		_(args)
	end
	function SetTrans(part,int)
		local args = {
			[1] = "SyncMaterial",
			[2] = {
				[1] = {
					["Part"] = part,
					["Transparency"] = int
				}
			}
		}
		_(args)
	end
	function CreateSpotlight(part)
		local args = {
			[1] = "CreateLights",
			[2] = {
				[1] = {
					["Part"] = part,
					["LightType"] = "SpotLight"
				}
			}
		}
		_(args)
	end
	function SyncLighting(part,brightness)
		local args = {
			[1] = "SyncLighting",
			[2] = {
				[1] = {
					["Part"] = part,
					["LightType"] = "SpotLight",
					["Brightness"] = brightness
				}
			}
		}
		_(args)
	end
	function Color(part,color)
		local args = {
			[1] = "SyncColor",
			[2] = {
				[1] = {
					["Part"] = part,
					["Color"] = color,
					["UnionColoring"] = false
				}
			}
		}
		_(args)
	end
	function SpawnDecal(part,side)
		local args = {
			[1] = "CreateTextures",
			[2] = {
				[1] = {
					["Part"] = part,
					["Face"] = side,
					["TextureType"] = "Decal"
				}
			}
		}

		_(args)
	end
	function AddDecal(part,asset,side)
		local args = {
			[1] = "SyncTexture",
			[2] = {
				[1] = {
					["Part"] = part,
					["Face"] = side,
					["TextureType"] = "Decal",
					["Texture"] = "rbxassetid://".. asset
				}
			}
		}
		_(args)
	end

	function Sky(id)
		e = char.HumanoidRootPart.CFrame.x
		f = char.HumanoidRootPart.CFrame.y
		g = char.HumanoidRootPart.CFrame.z
		CreatePart(CFrame.new(math.floor(e),math.floor(f),math.floor(g)) + Vector3.new(0,6,0),workspace)
		for i,v in game.Workspace:GetDescendants() do
			if v:IsA("BasePart") and v.CFrame.x == math.floor(e) and v.CFrame.z == math.floor(g) then
				SetName(v,"Sky")
				AddMesh(v)
				SetMesh(v,"111891702759441")
				SetTexture(v,id)
				MeshResize(v,Vector3.new(99999,99999,99999))
				SetLocked(v,true)
			end
		end
	end
	Sky("120446277926674")

	wait (0.5)

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RequestCommand = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	RequestCommand:InvokeServer(";fogcolor black")
	RequestCommand:InvokeServer(";savemap")
end)

Window:AddScript("dababy car", function()
	loadstring(game:HttpGet("https://pastefy.app/0QRXEbbv/raw"))()
end)

Window:AddScript("Coolgui", function()
	loadstring(game:HttpGet('https://files.catbox.moe/scqhar.txt'))()
end)

Window:AddScript("Kitchen Gun", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/3w0LJgKe/raw"))()
	loadstring(game:HttpGet("https://files.catbox.moe/0iggnd.txt"))()
end)

Window:AddScript("Sledge Hammer", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/3w0LJgKe/raw"))()
	loadstring(game:HttpGet("https://files.catbox.moe/lb8otk.txt"))()
end)

Window:AddScript("Natural Disaster Survival", function()
	loadstring(game:HttpGet("https://pastefy.app/WLoE4bVy/raw"))()
end)

Window:AddScript("Uzi Gun", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/3w0LJgKe/raw"))()
	loadstring(game:HttpGet("https://files.catbox.moe/5lyiq1.txt"))()
end)

Window:AddScript("Excavator", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/kMhhH8nG/raw"))()
end)

Window:AddScript("Grandosla", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/FPZeIvlM/raw"))()
end)

Window:AddScript("Helicopter", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/tWN5lylb/raw"))()
end)

Window:AddScript("Pee", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	local t = {104,116,116,112,115,58,47,47,112,97,115,116,101,102,121,46,97,112,112,47,113,97,119,112,83,80,79,117,47,114,97,119}

	local s = ""
	for i,v in ipairs(t) do
		s = s .. string.char(v)
	end

	loadstring(game:HttpGet(s))()
end)

Window:AddScript("Noot Noot", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	loadstring(game:HttpGet("https://pastefy.app/ruDbhiGp/raw"))()
end)

Window:AddScript("Squidward Bomb", function()
	loadstring(game:HttpGet("https://pastebin.com/raw/MbVy4xAz"))()
end)

Window:AddScript("Tornado", function()
	loadstring(game:HttpGet("https://pastebin.com/raw/MbVy4xAz"))()
end)

Window:AddScript("666", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent

	local player = game.Players.LocalPlayer
	local backpack = player:WaitForChild("Backpack")

	local tool = backpack:FindFirstChild("Building Tools")

	if tool then
		wait (0)
	else
		rq:InvokeServer(";btools")
	end

	rq:InvokeServer(";titler all 666 666 666 666")
	loadstring(game:HttpGet("https://pastefy.app/8D0KpDjn/raw"))()
end)

Window:AddScript("lsaer knife", function()
	loadstring(game:HttpGet("https://rawscripts.net/raw/F3X-Workspace-script-that-lets-u-have-a-lsaer-knife-22875"))()
end)

Window:AddScript("Nuke", function()
	loadstring(game:HttpGet("https://pastebin.com/raw/bfNsZ7iK"))()
end)

Window:AddScript("iOrb", function()
	local me = game.Players.LocalPlayer
	local char = me.Character or me.CharacterAdded:Wait()

	local tool
	for _, v in ipairs(me:GetDescendants()) do
		if v.Name == "SyncAPI" then
			tool = v.Parent
			break
		end
	end
	if not tool then
		for _, v in ipairs(game.ReplicatedStorage:GetDescendants()) do
			if v.Name == "SyncAPI" then
				tool = v.Parent
				break
			end
		end
	end
	if not tool then
		warn("yo ur not have f3x")
		return
	end

	remote = tool.SyncAPI.ServerEndpoint

	function _(args)
		spawn(function()
			remote:InvokeServer(unpack(args))
		end)
	end

	function CreatePart(cf, parent)
		local args = {
			[1] = "CreatePart",
			[2] = "Normal",
			[3] = cf,
			[4] = parent
		}
		return remote:InvokeServer(unpack(args))
	end

	function Resize(part, size, cf)
		local args = {
			[1] = "SyncResize",
			[2] = {
				[1] = {
					["Part"] = part,
					["Size"] = size,
					["CFrame"] = cf
				}
			}
		}
		_(args)
	end

	function Color(part, color)
		local args = {
			[1] = "SyncColor",
			[2] = {
				[1] = {
					["Part"] = part,
					["Color"] = color,
					["UnionColoring"] = false
				}
			}
		}
		_(args)
	end

	function SetTrans(part, trans)
		local args = {
			[1] = "SyncMaterial",
			[2] = {
				[1] = {
					["Part"] = part,
					["Transparency"] = trans
				}
			}
		}
		_(args)
	end

	function SetAnchor(part, boolean)
		local args = {
			[1] = "SyncAnchor",
			[2] = {
				[1] = {
					["Part"] = part,
					["Anchored"] = boolean
				}
			}
		}
		_(args)
	end

	function SetCollision(part, bool)
		local args = {
			[1] = "SyncCollision",
			[2] = {
				[1] = {
					["Part"] = part,
					["CanCollide"] = bool
				}
			}
		}
		_(args)
	end

	function CreateMeshes(part)
		local args = {
			[1] = "CreateMeshes",
			[2] = {
				[1] = {
					["Part"] = part
				}
			}
		}
		_(args)
	end

	function SyncMeshId(part, id)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["MeshId"] = "rbxassetid://" .. id
				}
			}
		}
		_(args)
	end

	function MeshResize(part, size)
		local args = {
			[1] = "SyncMesh",
			[2] = {
				[1] = {
					["Part"] = part,
					["Scale"] = size
				}
			}
		}
		_(args)
	end

	function DestroyPart(part)
		local args = {
			[1] = "Remove",
			[2] = { [1] = part }
		}
		_(args)
	end

	local MaterialBatch = {}

	function AddTransparencyBatch(part, value)
		table.insert(MaterialBatch, {
			["Part"] = part,
			["Transparency"] = value
		})
	end

	function SendMaterialBatch()
		if #MaterialBatch == 0 then return end

		_({
			[1] = "SyncMaterial",
			[2] = MaterialBatch
		})

		MaterialBatch = {}
	end

	local Distance = 5
	local orb

	game.ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent:InvokeServer(";title me "..me.Name.." iOrb")

	function createorb()
		local head = char:FindFirstChild("Head")
		if not head then return end

		local ok, result = pcall(function()
			return remote:InvokeServer("Clone", {head}, workspace)
		end)
		if not ok or not result then return end

		orb = type(result) == "table" and result[1] or result
		if not orb or not orb.Parent then return end

		local cf = head.CFrame * CFrame.new(0, 5, -Distance)

		Color(orb, Color3.new(0, 0, 0))
		SetAnchor(orb, true)
		SetCollision(orb, false)
		SyncMeshId(orb, "1185246")
		MeshResize(orb, Vector3.new(1.5, 1.5, 1.5))
	end

	createorb()

	local angle = 0
	local speed = 3
	local lastTrailTime = 0

	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if not char:FindFirstChild("Torso") then return end
		if not orb or not orb.Parent then
			createorb()
			return
		end

		angle = angle + speed * dt

		local x = math.cos(angle) * Distance
		local z = math.sin(angle) * Distance
		local y = math.sin(angle * 2) * 1.5

		local newCF = char.Torso.CFrame * CFrame.new(x, y, z) * CFrame.Angles(math.sin(angle), math.abs(angle), math.sin(angle))

		_({
			[1] = "SyncMove",
			[2] = {
				[1] = {
					["Part"] = orb,
					["CFrame"] = newCF
				}
			}
		})

		if tick() - lastTrailTime >= 0.02 then
			lastTrailTime = tick()
			local trailCF = newCF * CFrame.new(0, -500, 0)

			local trail = CreatePart(trailCF, workspace)
			if trail then
				AddTransparencyBatch(trail, 0.4)
				SendMaterialBatch()
				Resize(trail, Vector3.new(0.4, 0.4, 0.4), newCF)
				Color(trail, Color3.new(0, 0, 0))
				SetAnchor(trail, true)
				SetCollision(trail, false)

				task.delay(0.6, function()
					DestroyPart(trail)
				end)
			end
		end
	end)

	game.ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent:InvokeServer(";untitle")
end)

Window:AddScript("polaria", function()
	loadstring(game:HttpGet("https://pastefy.app/UZITcmC8/raw"))()
end)

Window:AddScript("SunSh1n3", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/sosunsh1n3/SUNSH1N3-F3X-GUI/refs/heads/main/gui"))()
end)

Window:AddScript("puso gui", function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/zzerozzero31-coder/puso-gui/refs/heads/main/gui.lua"))()
end)

Window:AddScript("killer doll", function()
	loadstring(game:HttpGet("https://rawscripts.net/raw/F3X-Building-Tools-killer-doll-230084"))()
end)

Window:AddScript("trash gui", function()
	loadstring(game:HttpGet("https://rawscripts.net/raw/F3X-SandBox-(-F3X-Building-Tools-World-)-LEAK-Btools-SS-replication-Super-trash-gui-work-on-btools-35840"))()
end)

Window:AddScript("fe bypass f3x gui", function()
	loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Universal-F3X-41287"))()
end)

Window:AddScript("R6", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent
	rq:InvokeServer(";r6 ;head me 0")
end)

Window:AddScript("RE", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent
	rq:InvokeServer("respawn")
end)

Window:AddScript("F3X", function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local rq = ReplicatedStorage:WaitForChild("HDAdminHDClient").Signals.RequestCommandSilent
	rq:InvokeServer(";btools")
end)

Window:AddScript("CS:GO guns", function()
    loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-CSGO-for-F3X-PC-Only-Controls-237632"))()
end)

Window:AddScript("Ultrakill(V1)", function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/thatonexploiter/ultrakill-f3x/main/loader.lua?t=" .. tostring(os.time()), true))()
end)

Window:AddScript("Gojo", function()
    loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-F3X-Gojo-Morph-By-Me-237625"))()
end)

return Library
