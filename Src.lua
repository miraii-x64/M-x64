local CloneRef = type(cloneref) == "function" and cloneref or nil

local Clone = function(Object)
	if (CloneRef) then
		local Success, Result = pcall(CloneRef, Object)

		if (Success and typeof(Result) == "Instance") then
			return Result
		end
	end

	return Object
end

local Game = Clone(game)

local GetService = function(Name)
	local Success, Result = pcall(function()
		return Game:GetService(Name)
	end)

	if (not Success or typeof(Result) ~= "Instance") then
		Success, Result = pcall(function()
			return Game:FindService(Name)
		end)
	end

	if (not Success or typeof(Result) ~= "Instance") then
		error("Service unavailable: " .. tostring(Name), 2)
	end

	return Clone(Result)
end

local PlayersService = GetService("Players")
local InputService = GetService("UserInputService")
local TweenService = GetService("TweenService")
local LightingService = GetService("Lighting")
local RunService = GetService("RunService")
local HttpService = GetService("HttpService")

local M = {}
M.Version = "0.30.0"

local DefaultTheme = {
	Background = Color3.fromRGB(10, 9, 11),
	Surface = Color3.fromRGB(24, 20, 23),
	Raised = Color3.fromRGB(46, 39, 43),
	Border = Color3.fromRGB(70, 56, 62),
	Text = Color3.fromRGB(236, 230, 232),
	Muted = Color3.fromRGB(168, 156, 161),
	Accent = Color3.fromRGB(142, 20, 48),
	Danger = Color3.fromRGB(176, 28, 60),
	Success = Color3.fromRGB(70, 140, 95),
	Error = Color3.fromRGB(225, 85, 45),
}

local Presets = {
	["Red Velvet"] = {
		Background = Color3.fromRGB(10, 9, 11),
		Surface = Color3.fromRGB(24, 20, 23),
		Raised = Color3.fromRGB(46, 39, 43),
		Border = Color3.fromRGB(70, 56, 62),
		Text = Color3.fromRGB(236, 230, 232),
		Muted = Color3.fromRGB(168, 156, 161),
		Accent = Color3.fromRGB(142, 20, 48),
		Danger = Color3.fromRGB(176, 28, 60),
	},

	["Gold"] = {
		Background = Color3.fromRGB(12, 11, 8),
		Surface = Color3.fromRGB(26, 23, 16),
		Raised = Color3.fromRGB(48, 42, 27),
		Border = Color3.fromRGB(78, 67, 38),
		Text = Color3.fromRGB(242, 236, 220),
		Muted = Color3.fromRGB(176, 164, 132),
		Accent = Color3.fromRGB(184, 140, 28),
		Danger = Color3.fromRGB(224, 176, 52),
	},

	["Emerald Green"] = {
		Background = Color3.fromRGB(8, 12, 10),
		Surface = Color3.fromRGB(16, 25, 20),
		Raised = Color3.fromRGB(28, 45, 36),
		Border = Color3.fromRGB(42, 72, 56),
		Text = Color3.fromRGB(226, 238, 230),
		Muted = Color3.fromRGB(144, 172, 154),
		Accent = Color3.fromRGB(16, 128, 84),
		Danger = Color3.fromRGB(32, 168, 112),
	},
}

local PresetNames = { "Red Velvet", "Gold", "Emerald Green" }

local FontFamily = "rbxasset://fonts/families/BuilderSans.json"

local Fonts = {
	Regular = Font.new(FontFamily, Enum.FontWeight.Regular),
	Medium = Font.new(FontFamily, Enum.FontWeight.Medium),
	Bold = Font.new(FontFamily, Enum.FontWeight.Bold),
}

local Width = 560
local Height = 370
local BarHeight = 28
local BlurSize = 18

local Motion = {
	Fast = TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.26, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Exit = TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
}

local Animate = true
local Instant = TweenInfo.new(0)

local Tween = function(Object, Info, Properties)
	local Animation = TweenService:Create(Object, Animate and Info or Instant, Properties)

	Animation:Play()

	return Animation
end

local Stroke = function(Parent, Color)
	local UIStroke = Instance.new("UIStroke", Parent)
	UIStroke.Color = Color
	UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	return UIStroke
end

local Glass = function(Parent, Rotation, Fade, Tint)
	local Gradient = Instance.new("UIGradient", Parent)
	Gradient.Rotation = Rotation
	Gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(Tint, Tint, Tint))
	Gradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, Fade) })

	return Gradient
end

local Style = function(Object, Text, FontFace, TextSize, Color)
	Object.Text = Text
	Object.FontFace = FontFace
	Object.TextSize = TextSize
	Object.TextColor3 = Color
	Object.BorderSizePixel = 0
end

local Janitor = {}
Janitor.__index = Janitor

Janitor.New = function()
	return setmetatable({ Connections = {} }, Janitor)
end

Janitor.Connect = function(self, Signal, Callback)
	local Connection = Signal:Connect(Callback)

	table.insert(self.Connections, Connection)

	return Connection
end

Janitor.Clean = function(self)
	for _, Connection in ipairs(self.Connections) do
		Connection:Disconnect()
	end

	table.clear(self.Connections)
end

local Rect = function(Parent, Color, Size, Position)
	local Frame = Instance.new("Frame", Parent)

	Frame.BackgroundColor3 = Color
	Frame.BorderSizePixel = 0
	Frame.Size = Size
	Frame.Position = Position or UDim2.new()

	return Frame
end

local Round = function(Object, Radius)
	local Corner = Instance.new("UICorner", Object)
	Corner.CornerRadius = Radius >= 1 and UDim.new(0, Radius) or UDim.new(Radius, 0)

	return Corner
end

local Property = function(Object, Key)
	return {
		Set = function(Value)
			Object[Key] = tostring(Value)
		end,

		Get = function()
			return Object[Key]
		end,
	}
end

local Shared = _G

do
	local Success, Environment = pcall(function()
		return type(getgenv) == "function" and getgenv() or nil
	end)

	if (Success and type(Environment) == "table") then
		Shared = Environment
	end
end

local Alias = function()
	local Characters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local Result = {}

	for Index = 1, math.random(8, 14) do
		local Pick = math.random(1, #Characters)

		Result[Index] = string.sub(Characters, Pick, Pick)
	end

	return table.concat(Result)
end

local CreateStub = function()
	local Stub = {}

	return setmetatable(Stub, {
		__index = function()
			return Stub
		end,

		__call = function()
			return Stub
		end,
	})
end

M.Create = function(Options)
	Options = Options or {}

	local Theme = table.clone(DefaultTheme)

	for Name, Color in pairs(Options.Theme or {}) do
		if (Theme[Name] and typeof(Color) == "Color3") then
			Theme[Name] = Color
		end
	end

	local ThemeKeys = { "Background", "Surface", "Raised", "Border", "Text", "Muted", "Accent", "Danger", "Success", "Error" }

	local Near = function(A, B)
		return math.abs(A.R - B.R) < 0.002 and math.abs(A.G - B.G) < 0.002 and math.abs(A.B - B.B) < 0.002
	end

	local Distinct = function()
		for Index = 2, #ThemeKeys do
			local Key = ThemeKeys[Index]

			for _ = 1, 8 do
				local Clash = false

				for Other = 1, Index - 1 do
					if (Near(Theme[Key], Theme[ThemeKeys[Other]])) then
						Clash = true
					end
				end

				if (not Clash) then
					break
				end

				local Color = Theme[Key]

				Theme[Key] = Color3.new(math.clamp(Color.R + (Color.R > 0.5 and -0.008 or 0.008), 0, 1), Color.G, Color.B)
			end
		end
	end

	Distinct()

	local InitialTheme = table.clone(Theme)

	local Brand = {
		Name = tostring(Options.Title or "M-x64"),
		Subtitle = Options.Subtitle == nil and "BETA" or (Options.Subtitle and tostring(Options.Subtitle) or nil),
		Version = Options.Version == nil and M.Version or (Options.Version and (string.gsub(tostring(Options.Version), "^[vV]", "")) or nil),
	}

	local Escape = function(Value)
		return (string.gsub(tostring(Value), "[&<>\"']", {
			["&"] = "&amp;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			["\""] = "&quot;",
			["'"] = "&apos;",
		}))
	end

	local Markdown = function(Value)
		local Codes = {}

		local Source = Escape((string.gsub(tostring(Value), "[\1\r]", "")))

		Source = string.gsub(Source, "`([^`\n]+)`", function(Code)
			table.insert(Codes, Code)

			return "\1" .. tostring(#Codes) .. "\1"
		end)

		local Lines = string.split(Source, "\n")

		for Index, Line in ipairs(Lines) do
			local Hashes, Heading = string.match(Line, "^(#+)%s+(.+)$")
			local Indent, Entry = string.match(Line, "^(%s*)[%-%*]%s+(.+)$")
			local Quote = string.match(Line, "^&gt;%s?(.*)$")

			if (Hashes) then
				Line = '<font size="' .. tostring(math.max(18 - (#Hashes - 1) * 2, 13)) .. '"><b>' .. Heading .. "</b></font>"
			elseif (Entry) then
				Line = Indent .. "  •  " .. Entry
			elseif (Quote) then
				Line = "<i>|  " .. Quote .. "</i>"
			end

			Line = string.gsub(Line, "%[([^%]]+)%]%(([^%)%s]+)%)", function(Caption)
				return '<u><font color="#' .. Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.35):ToHex() .. '">' .. Caption .. "</font></u>"
			end)

			Line = string.gsub(Line, "%*%*%*(.-)%*%*%*", "<b><i>%1</i></b>")
			Line = string.gsub(Line, "%*%*(.-)%*%*", "<b>%1</b>")
			Line = string.gsub(Line, "__(.-)__", "<u>%1</u>")
			Line = string.gsub(Line, "~~(.-)~~", "<s>%1</s>")
			Line = string.gsub(Line, "%*([^%*]+)%*", function(Inner)
				if (string.match(Inner, "^%s") or string.match(Inner, "%s$")) then
					return nil
				end

				return "<i>" .. Inner .. "</i>"
			end)

			Lines[Index] = Line
		end

		return (string.gsub(table.concat(Lines, "\n"), "\1(%d+)\1", function(Index)
			return '<font face="RobotoMono">' .. Codes[tonumber(Index)] .. "</font>"
		end))
	end

	local LogoMarkup = function()
		return 'M<font color="#' .. Theme.Accent:ToHex() .. '">x</font>'
	end

	local BrandMarkup = function(ShowVersion)
		local Markup = Escape(Brand.Name)

		if (ShowVersion and Brand.Version) then
			Markup = Markup .. '  <font color="#' .. Theme.Muted:ToHex() .. '" size="11">v' .. Escape(Brand.Version) .. '</font>'
		end

		if (Brand.Subtitle) then
			Markup = Markup .. '  <font color="#' .. Theme.Accent:ToHex() .. '" size="11">' .. Escape(Brand.Subtitle) .. '</font>'
		end

		return Markup
	end

	local Player = PlayersService.LocalPlayer
	local PlayerGui = Player:WaitForChild("PlayerGui")
	local Container = PlayerGui

	if (type(gethui) == "function") then
		local Success, Hidden = pcall(gethui)

		if (Success and typeof(Hidden) == "Instance") then
			Container = Hidden
		end
	end

	local Previous = Shared.__Mx64Session

	if (type(Previous) == "table") then
		for _, Object in ipairs({ Previous.Screen, Previous.Blur }) do
			if (typeof(Object) == "Instance") then
				pcall(Object.Destroy, Object)
			end
		end
	end

	for _, Parent in ipairs({ PlayerGui, Container }) do
		local OldScreen = Parent:FindFirstChild("M-x64")

		if (OldScreen) then
			OldScreen:Destroy()
		end
	end

	local ScreenName = Alias()
	local BlurName = Alias()

	local Cleaner = Janitor.New()
	local Closed = false
	local CloseCallbacks = {}

	local Connect = function(Signal, Callback)
		return Cleaner:Connect(Signal, Callback)
	end

	local OnHover = function(Source, Target, Enter, Leave)
		Connect(Source.MouseEnter, function()
			Tween(Target, Motion.Fast, type(Enter) == "function" and Enter() or Enter)
		end)

		Connect(Source.MouseLeave, function()
			Tween(Target, Motion.Fast, type(Leave) == "function" and Leave() or Leave)
		end)
	end

	local Hover = function(Button, Key)
		local Hovering = false
		local Pressed = false

		local Refresh = function()
			local Base = type(Key) == "string" and Theme[Key] or Key
			local Color = Base

			if (Pressed) then
				Color = Base:Lerp(Color3.new(0, 0, 0), 0.22)
			elseif (Hovering) then
				Color = Base:Lerp(Color3.new(1, 1, 1), 0.1)
			end

			Tween(Button, Motion.Fast, { BackgroundColor3 = Color })
		end

		Connect(Button.MouseEnter, function()
			Hovering = true

			Refresh()
		end)

		Connect(Button.MouseLeave, function()
			Hovering = false
			Pressed = false

			Refresh()
		end)

		Connect(Button.MouseButton1Down, function()
			Pressed = true

			Refresh()
		end)

		Connect(Button.MouseButton1Up, function()
			Pressed = false

			Refresh()
		end)
	end

	local Screen = Instance.new("ScreenGui", Container)
	Screen.Name = ScreenName
	Screen.ResetOnSpawn = false
	Screen.IgnoreGuiInset = true
	Screen.DisplayOrder = 10
	Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local ShadowHolder = Instance.new("Frame", Screen)
	ShadowHolder.Name = "Shadow"
	ShadowHolder.BackgroundTransparency = 1
	ShadowHolder.BorderSizePixel = 0
	ShadowHolder.ZIndex = 0

	local ShadowScale = Instance.new("UIScale", ShadowHolder)

	for Index = 1, 3 do
		local Grow = Index * 4

		local Layer = Rect(ShadowHolder, Color3.new(0, 0, 0), UDim2.new(1, Grow * 2, 1, Grow * 2), UDim2.new(0.5, 0, 0.5, 4))
		Round(Layer, 10 + Grow)
		Layer.AnchorPoint = Vector2.new(0.5, 0.5)
		Layer.BackgroundTransparency = ({ 0.88, 0.92, 0.96 })[Index]
		Layer.ZIndex = 0
	end

	local Main = Rect(Screen, Theme.Background, UDim2.fromOffset(Width, Height), UDim2.fromScale(0.5, 0.5))
	Round(Main, 10)
	Main.Name = "Main"
	Main.AnchorPoint = Vector2.new(0.5, 0.5)
	Main.BackgroundTransparency = 0.2
	Main.ClipsDescendants = true
	Main.Active = true

	Stroke(Main, Theme.Border).Transparency = 0.35
	Glass(Main, 135, 0.22, 190)

	local Sheen = Rect(Main, Color3.new(1, 1, 1), UDim2.new(1, -20, 0, 1), UDim2.fromOffset(10, 0))
	Sheen.BackgroundTransparency = 0.86
	Sheen.ZIndex = 8

	local Scale = Instance.new("UIScale", Main)

	local ActivePopup = nil
	local DialogCurrent = nil

	local SyncShadow = function()
		ShadowHolder.AnchorPoint = Main.AnchorPoint
		ShadowHolder.Position = Main.Position
		ShadowHolder.Size = Main.Size
		ShadowHolder.Visible = Main.Visible
		ShadowScale.Scale = Scale.Scale
	end

	Main:GetPropertyChangedSignal("Position"):Connect(SyncShadow)
	Main:GetPropertyChangedSignal("Size"):Connect(SyncShadow)
	Main:GetPropertyChangedSignal("Visible"):Connect(SyncShadow)
	Scale:GetPropertyChangedSignal("Scale"):Connect(SyncShadow)
	SyncShadow()

	local ClosePopup = function()
		local Close = ActivePopup

		ActivePopup = nil

		if (Close) then
			Close()
		end
	end

	local Catcher = Instance.new("TextButton", Screen)
	Catcher.Name = "Catcher"
	Catcher.Size = UDim2.fromScale(1, 1)
	Catcher.BackgroundTransparency = 1
	Catcher.Text = ""
	Catcher.AutoButtonColor = false
	Catcher.Visible = false
	Catcher.ZIndex = 19

	Connect(Catcher.Activated, ClosePopup)

	local OldBlur = LightingService:FindFirstChild("M-x64Blur")

	if (OldBlur) then
		OldBlur:Destroy()
	end

	local BlurEnabled = true
	local Blur = Instance.new("BlurEffect", LightingService)
	Blur.Name = BlurName
	Blur.Size = 0

	local Session = { Screen = Screen, Blur = Blur }

	Shared.__Mx64Session = Session


	local TitleBar = Instance.new("Frame", Main)
	TitleBar.Name = "TitleBar"
	TitleBar.Size = UDim2.new(1, 0, 0, BarHeight)
	TitleBar.BackgroundTransparency = 1
	TitleBar.BorderSizePixel = 0
	TitleBar.ZIndex = 2


	local Divider = Rect(Main, Theme.Border, UDim2.new(1, 0, 0, 1), UDim2.fromOffset(0, BarHeight - 1))
	Divider.ZIndex = 3

	local DragArea = Instance.new("TextButton", TitleBar)
	DragArea.Name = "DragArea"
	DragArea.Size = UDim2.fromScale(1, 1)
	DragArea.BackgroundTransparency = 1
	DragArea.Text = ""
	DragArea.ZIndex = 3

	local Logo = Instance.new("TextLabel", TitleBar)
	Logo.Name = "Logo"
	Logo.Position = UDim2.fromOffset(10, 0)
	Logo.Size = UDim2.fromOffset(28, BarHeight)
	Logo.TextXAlignment = Enum.TextXAlignment.Center
	Logo.BackgroundTransparency = 1
	Logo.RichText = true
	Logo.ZIndex = 4

	Style(Logo, LogoMarkup(), Fonts.Bold, 17, Theme.Text)

	local LogoLine = Rect(TitleBar, Theme.Border, UDim2.fromOffset(1, 12), UDim2.fromOffset(44, 8))
	LogoLine.ZIndex = 4

	local Title = Instance.new("TextLabel", TitleBar)
	Title.Name = "Title"
	Title.Position = UDim2.fromOffset(54, 0)
	Title.Size = UDim2.new(1, -124, 1, 0)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.BackgroundTransparency = 1
	Title.RichText = true
	Title.ZIndex = 4

	Style(Title, BrandMarkup(true), Fonts.Bold, 14, Theme.Text)

	local Painted = table.clone(Theme)
	local ThemeScheduled = false

	local Remap = function(Value, Old)
		for _, Key in ipairs(ThemeKeys) do
			if (Near(Value, Old[Key])) then
				return Theme[Key]
			end
		end

		return nil
	end

	local Repaint = function()
		local Old = Painted

		Painted = table.clone(Theme)

		for _, Object in ipairs(Screen:GetDescendants()) do
			if (Object:IsA("GuiObject")) then
				local Background = Remap(Object.BackgroundColor3, Old)

				if (Background) then
					Object.BackgroundColor3 = Background
				end

				if (Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox")) then
					local Color = Remap(Object.TextColor3, Old)

					if (Color) then
						Object.TextColor3 = Color
					end
				end

				if (Object:IsA("TextBox")) then
					local Placeholder = Remap(Object.PlaceholderColor3, Old)

					if (Placeholder) then
						Object.PlaceholderColor3 = Placeholder
					end
				end

				if (Object:IsA("ImageLabel")) then
					local Tint = Remap(Object.ImageColor3, Old)

					if (Tint) then
						Object.ImageColor3 = Tint
					end
				end

				if (Object:IsA("ScrollingFrame")) then
					local Bar = Remap(Object.ScrollBarImageColor3, Old)

					if (Bar) then
						Object.ScrollBarImageColor3 = Bar
					end
				end
			elseif (Object:IsA("UIStroke")) then
				local Line = Remap(Object.Color, Old)

				if (Line) then
					Object.Color = Line
				end
			end
		end

		Title.Text = BrandMarkup(true)
		Logo.Text = LogoMarkup()
	end

	local ApplyTheme = function(Colors)
		for Key, Color in pairs(Colors) do
			if (Theme[Key] ~= nil and typeof(Color) == "Color3") then
				Theme[Key] = Color
			end
		end

		Distinct()

		if (not ThemeScheduled) then
			ThemeScheduled = true

			task.defer(function()
				ThemeScheduled = false

				if (Screen.Parent) then
					Repaint()
				end
			end)
		end
	end

	local CreateControl = function(Name, Offset, Kind, Key, Parent)
		local Control = Instance.new("TextButton", Parent or TitleBar)
		Round(Control, 5)
		Control.Name = Name
		Control.Position = UDim2.new(1, -Offset - 2, 0, 3)
		Control.Size = UDim2.fromOffset(26, BarHeight - 7)
		Control.BackgroundColor3 = Theme[Key]
		Control.BackgroundTransparency = 1
		Control.BorderSizePixel = 0
		Control.AutoButtonColor = false
		Control.Text = ""
		Control.ZIndex = 5

		local Tints = {}

		local Part = function(Size, Rotation, Outline)
			local Piece = Rect(Control, Theme.Muted, Size, UDim2.fromScale(0.5, 0.5))
			Piece.AnchorPoint = Vector2.new(0.5, 0.5)
			Piece.Rotation = Rotation or 0
			Piece.ZIndex = 6

			if (Outline) then
				Piece.BackgroundTransparency = 1

				table.insert(Tints, { Stroke(Piece, Theme.Muted), "Color" })
			else
				table.insert(Tints, { Piece, "BackgroundColor3" })
			end
		end

		if (Kind == "Close") then
			Part(UDim2.fromOffset(13, 1), 45)
			Part(UDim2.fromOffset(13, 1), -45)
		elseif (Kind == "Minimize") then
			Part(UDim2.fromOffset(10, 1))
		else
			Part(UDim2.fromOffset(9, 9), 0, true)
		end

		local Paint = function(Hot)
			Tween(Control, Motion.Fast, { BackgroundTransparency = Hot and (Key == "Danger" and 0.1 or 0.45) or 1 })

			for _, Tint in ipairs(Tints) do
				Tween(Tint[1], Motion.Fast, { [Tint[2]] = Hot and Theme.Text or Theme.Muted })
			end
		end

		Connect(Control.MouseEnter, function()
			Paint(true)
		end)

		Connect(Control.MouseLeave, function()
			Paint(false)
		end)

		return Control
	end

	local CloseButton = CreateControl("Close", 28, "Close", "Danger")
	local MaximizeButton = CreateControl("Maximize", 56, "Maximize", "Raised")
	local MinimizeButton = CreateControl("Minimize", 84, "Minimize", "Raised")

	local Confirming = false
	local Ready = false
	local Closing = false

	local Content = Instance.new("Frame", Main)
	Content.Name = "Content"
	Content.Position = UDim2.fromOffset(0, BarHeight)
	Content.Size = UDim2.new(1, 0, 1, -BarHeight)
	Content.BackgroundTransparency = 1
	Content.ClipsDescendants = true

	local Sidebar = Instance.new("ScrollingFrame", Content)
	Sidebar.Size = UDim2.new(0, 132, 1, 0)
	Sidebar.BackgroundTransparency = 1
	Sidebar.BorderSizePixel = 0
	Sidebar.CanvasSize = UDim2.new()
	Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Sidebar.ScrollBarThickness = 0

	local Pages = Instance.new("Frame", Content)
	Pages.Position = UDim2.fromOffset(132, 0)
	Pages.Size = UDim2.new(1, -132, 1, 0)
	Pages.BackgroundTransparency = 1
	Pages.ClipsDescendants = true

	local List = function(Parent, Gap, Inset)
		local Layout = Instance.new("UIListLayout", Parent)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Padding = UDim.new(0, Gap)

		local Padding = Instance.new("UIPadding", Parent)
		Padding.PaddingTop = UDim.new(0, Inset)
		Padding.PaddingBottom = UDim.new(0, Inset)
		Padding.PaddingLeft = UDim.new(0, Inset)
		Padding.PaddingRight = UDim.new(0, Inset)
	end

	List(Sidebar, 3, 8)

	local SearchBox = Instance.new("TextBox", Sidebar)
	SearchBox.Name = "Search"
	SearchBox.LayoutOrder = 0
	SearchBox.Size = UDim2.new(1, 0, 0, 28)
	SearchBox.BackgroundColor3 = Theme.Raised
	SearchBox.PlaceholderText = "Search"
	SearchBox.PlaceholderColor3 = Theme.Muted
	SearchBox.ClearTextOnFocus = false
	SearchBox.ClipsDescendants = true

	Style(SearchBox, "", Fonts.Regular, 12, Theme.Text)
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left

	local SearchPadding = Instance.new("UIPadding", SearchBox)
	SearchPadding.PaddingLeft = UDim.new(0, 8)
	SearchPadding.PaddingRight = UDim.new(0, 8)

	local SearchStroke = Stroke(SearchBox, Theme.Border)
	Round(SearchBox, 5)

	local SearchGap = Instance.new("Frame", Sidebar)
	SearchGap.Name = "Gap"
	SearchGap.LayoutOrder = 0
	SearchGap.BackgroundTransparency = 1
	SearchGap.BorderSizePixel = 0
	SearchGap.Size = UDim2.new(1, 0, 0, 4)

	local Line = Rect(Content, Theme.Border, UDim2.new(0, 1, 1, 0), UDim2.fromOffset(132, 0))
	Line.BackgroundTransparency = 0.4

	local Grip = Instance.new("TextButton", Main)
	Grip.Name = "Grip"
	Grip.Size = UDim2.fromOffset(16, 16)
	Grip.Position = UDim2.new(1, -16, 1, -16)
	Grip.BackgroundTransparency = 1
	Grip.Text = ""
	Grip.AutoButtonColor = false
	Grip.ZIndex = 6

	for _, Offset in ipairs({ { 10, 4 }, { 10, 8 }, { 10, 12 }, { 6, 8 }, { 6, 12 }, { 2, 12 } }) do
		local Dot = Rect(Grip, Theme.Muted, UDim2.fromOffset(2, 2), UDim2.fromOffset(Offset[1], Offset[2]))
		Dot.BackgroundTransparency = 0.4
		Dot.ZIndex = 6
	end

	local ConfigName = Options.Config == true and tostring(Game.PlaceId) or (type(Options.Config) == "string" and Options.Config or nil)
	local FilesSupported = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" and type(makefolder) == "function" and type(isfolder) == "function"
	local SafeName = string.gsub(ConfigName or tostring(Game.PlaceId), "[^%w%-_]", "_")
	local ConfigPath = "M-x64/" .. SafeName .. ".json"
	local KeyPath = "M-x64/" .. SafeName .. ".key"
	local ConfigEnabled = ConfigName ~= nil and FilesSupported
	local Saved = {}
	local Entries = {}
	local Pending = {}
	local LastWritten = nil

	local ReadFile = function(Path)
		if (not FilesSupported) then
			return nil
		end

		local Success, Body = pcall(function()
			if (isfile(Path)) then
				return readfile(Path)
			end

			return nil
		end)

		return Success and Body or nil
	end

	local WriteFile = function(Path, Body)
		if (not FilesSupported) then
			return false
		end

		return (pcall(function()
			if (not isfolder("M-x64")) then
				makefolder("M-x64")
			end

			writefile(Path, Body)
		end))
	end

	local ProfilesSupported = ConfigEnabled and type(listfiles) == "function"
	local ProfileSuffix = ".profile.json"
	local AutoPath = "M-x64/" .. SafeName .. ".auto"

	local CleanName = function(Name)
		Name = string.gsub(tostring(Name or ""), "^%s+", "")
		Name = string.gsub(Name, "%s+$", "")
		Name = string.gsub(Name, "[^%w%-_ ]", "")

		return string.sub(Name, 1, 24)
	end

	local ProfilePath = function(Name)
		return "M-x64/" .. SafeName .. "." .. Name .. ProfileSuffix
	end

	local GetAuto = function()
		local Name = CleanName(ReadFile(AutoPath))

		return Name ~= "" and Name or nil
	end

	local ReadProfile = function(Name)
		Name = CleanName(Name)

		if (Name == "") then
			return nil
		end

		local Body = ReadFile(ProfilePath(Name))

		if (not Body) then
			return nil
		end

		local Success, Data = pcall(function()
			return HttpService:JSONDecode(Body)
		end)

		return Success and type(Data) == "table" and Data or nil
	end
	if (ConfigEnabled) then
		local Body = ReadFile(ConfigPath)
		local Success, Data = pcall(function()
			return HttpService:JSONDecode(Body)
		end)

		if (Success and type(Data) == "table") then
			Saved = Data
		end

		local Auto = GetAuto()
		local Profile = Auto and ReadProfile(Auto) or nil

		if (Profile) then
			for Id, Value in pairs(Profile) do
				Saved[Id] = Value
			end
		end
	end

	local Serialize = function(Entry)
		local Value = Entry.Element.Get()

		if (Entry.Kind == "Keybind") then
			return Value and Value.Name or ""
		end

		if (Entry.Kind == "ColorPicker") then
			local Alpha = Entry.Element.GetAlpha and Entry.Element.GetAlpha() or 1

			if (Alpha < 1) then
				return Value:ToHex() .. string.format("%02X", math.round(Alpha * 255))
			end

			return Value:ToHex()
		end

		return Value
	end

	local Restore = function(Entry, Value)
		local Kind = Entry.Kind
		local Set = Entry.Element.Set

		if (Kind == "Toggle" and type(Value) == "boolean") then
			Set(Value)
		elseif (Kind == "Slider" and type(Value) == "number") then
			Set(Value)
		elseif (Kind == "Segmented" and Value ~= nil) then
			Set(Value)
		elseif (Kind == "RangeSlider" and type(Value) == "table") then
			Set(Value)
		elseif (Kind == "Textbox" and type(Value) == "string") then
			Set(Value)
		elseif (Kind == "Dropdown" and Value ~= nil) then
			Set(Value)
		elseif (Kind == "ColorPicker" and type(Value) == "string") then
			local Success, Color = pcall(Color3.fromHex, string.sub(Value, 1, 6))

			if (Success and typeof(Color) == "Color3") then
				local Tail = tonumber(string.sub(Value, 7, 8), 16)

				Set(Color, nil, Tail and Tail / 255 or 1)
			end
		elseif ((Kind == "Theme" or Kind == "Window") and type(Value) == "table") then
			Set(Value)
		elseif (Kind == "Keybind" and type(Value) == "string") then
			if (Value == "") then
				Set(nil)
			else
				local Success, KeyCode = pcall(function()
					return Enum.KeyCode[Value]
				end)

				if (Success) then
					Set(KeyCode)
				end
			end
		end
	end

	local Track = function(Kind, Flag, Element, Save)
		if (not ConfigEnabled or Save == false) then
			return Element
		end

		local Id = Flag
		local Count = 1

		while (Entries[Id]) do
			Count = Count + 1
			Id = tostring(Flag) .. "#" .. tostring(Count)
		end

		local Entry = { Kind = Kind, Element = Element }
		Entry.Default = Serialize(Entry)
		Entries[Id] = Entry

		local Load = function()
			if (Saved[Id] ~= nil) then
				Restore(Entry, Saved[Id])
			end
		end

		if (Ready) then
			Load()
		else
			table.insert(Pending, Load)
		end

		return Element, Id
	end

	local Untrack = function(Id)
		Entries[Id] = nil
	end

	local SaveConfig = function()
		if (not ConfigEnabled or not Ready) then
			return
		end

		for Id, Entry in pairs(Entries) do
			Saved[Id] = Serialize(Entry)
		end

		local Success, Body = pcall(function()
			return HttpService:JSONEncode(Saved)
		end)

		if (Success and Body ~= LastWritten and WriteFile(ConfigPath, Body)) then
			LastWritten = Body
		end
	end

	local Profiles = {}

	Profiles.List = function()
		local Names = {}

		if (not ProfilesSupported) then
			return Names
		end

		local Success, Files = pcall(listfiles, "M-x64")

		if (not Success or type(Files) ~= "table") then
			return Names
		end

		local Head = SafeName .. "."

		for _, Path in ipairs(Files) do
			local Base = string.match(tostring(Path), "([^/\\]+)$")

			if (Base and string.sub(Base, 1, #Head) == Head and string.sub(Base, -#ProfileSuffix) == ProfileSuffix) then
				local Name = string.sub(Base, #Head + 1, #Base - #ProfileSuffix)

				if (Name ~= "") then
					table.insert(Names, Name)
				end
			end
		end

		table.sort(Names)

		return Names
	end

	Profiles.Save = function(Name)
		Name = CleanName(Name)

		if (not ProfilesSupported or not Ready or Name == "") then
			return false
		end

		local Data = {}

		for Id, Entry in pairs(Entries) do
			if (Entry.Kind ~= "Window") then
				Data[Id] = Serialize(Entry)
			end
		end

		local Success, Body = pcall(function()
			return HttpService:JSONEncode(Data)
		end)

		return Success and WriteFile(ProfilePath(Name), Body) or false
	end

	Profiles.Load = function(Name)
		local Data = ReadProfile(Name)

		if (not Ready or not Data) then
			return false
		end

		for Id, Value in pairs(Data) do
			local Entry = Entries[Id]

			if (Entry) then
				Restore(Entry, Value)
			end
		end

		SaveConfig()

		return true
	end

	Profiles.GetAuto = GetAuto

	Profiles.SetAuto = function(Name)
		if (not ProfilesSupported) then
			return false
		end

		Name = CleanName(Name)

		if (Name ~= "" and not ReadProfile(Name)) then
			return false
		end

		return WriteFile(AutoPath, Name)
	end

	Profiles.Delete = function(Name)
		Name = CleanName(Name)

		if (not ProfilesSupported or Name == "" or type(delfile) ~= "function") then
			return false
		end

		local Success = pcall(function()
			if (isfile(ProfilePath(Name))) then
				delfile(ProfilePath(Name))
			end
		end)

		if (Success and GetAuto() == Name) then
			WriteFile(AutoPath, "")
		end

		return Success
	end
	local Keybinds = {}
	local KeybindListing = {}
	local Order = 0

	local NextOrder = function()
		Order = Order + 1

		return Order
	end

	local Secure = Options.Secure == true
	local Quiet = Options.Silent == true or Secure

	Animate = Options.Animations ~= false

	local IconProvider = nil
	local IconLoaded = false
	local IconCache = {}
	local IconUrl = "https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"

	local LoadIcons = function()
		if (IconLoaded) then
			return IconProvider
		end

		IconLoaded = true

		local Source = Options.IconLibrary

		if (type(Source) == "table" and type(Source.GetAsset) == "function") then
			IconProvider = Source

			return IconProvider
		end

		local Success, Result = pcall(function()
			return loadstring(game:HttpGet(type(Source) == "string" and Source or IconUrl))()
		end)

		if (Success and type(Result) == "table" and type(Result.GetAsset) == "function") then
			IconProvider = Result
		elseif (not Quiet) then
			warn("[" .. Brand.Name .. "] Lucide icons unavailable: " .. tostring(Success and "invalid module" or Result))
		end

		return IconProvider
	end

	local ResolveIcon = function(Value)
		if (type(Value) == "number") then
			if (Secure or Value <= 0) then
				return nil
			end

			return { Image = "rbxassetid://" .. tostring(math.floor(Value)) }
		end

		if (type(Value) ~= "string" or Value == "") then
			return nil
		end

		if (string.sub(Value, 1, 11) == "rbxasset://") then
			return { Image = Value }
		end

		if (Secure) then
			return nil
		end

		if (string.match(Value, "^%d+$")) then
			return { Image = "rbxassetid://" .. Value }
		end

		if (string.sub(Value, 1, 3) == "rbx") then
			return { Image = Value }
		end

		local Name = string.gsub(string.lower(string.match(Value, "^%s*(.-)%s*$")), "[%s_]+", "-")
		local Cached = IconCache[Name]

		if (Cached ~= nil) then
			return Cached or nil
		end

		local Resolved = nil
		local Provider = LoadIcons()

		if (Provider) then
			local Success, Asset = pcall(Provider.GetAsset, Name, 48)

			if (Success and type(Asset) == "table" and Asset.Url) then
				Resolved = { Image = Asset.Url, Size = Asset.ImageRectSize, Offset = Asset.ImageRectOffset }
			end
		end

		IconCache[Name] = Resolved or false

		return Resolved
	end

	local ApplyIcon = function(Image, Resolved)
		if (not Resolved) then
			Image.Image = ""
			Image.Visible = false

			return false
		end

		Image.Image = Resolved.Image
		Image.ImageRectSize = Resolved.Size or Vector2.new(0, 0)
		Image.ImageRectOffset = Resolved.Offset or Vector2.new(0, 0)
		Image.Visible = true

		return true
	end

	local Run = function(Callback, ...)
		if (Callback) then
			if (Quiet) then
				task.spawn(function(...)
					pcall(Callback, ...)
				end, ...)
			else
				task.spawn(Callback, ...)
			end
		end
	end

	local IsPress = function(Input)
		return Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
	end

	local Text = function(Parent, Value, FontFace, Size, Color)
		local Label = Instance.new("TextLabel", Parent)
		Label.BackgroundTransparency = 1
		Label.TextXAlignment = Enum.TextXAlignment.Left

		Style(Label, Value, FontFace, Size, Color)

		return Label
	end

	local Button = function(Parent, Value, Color)
		local Object = Instance.new("TextButton", Parent)
		Object.BackgroundColor3 = Color
		Object.AutoButtonColor = false

		Style(Object, Value, Fonts.Medium, 12, Theme.Text)
		Round(Object, 5)

		return Object
	end

	local LastCard = nil
	local CardCount = 0

	local Card = function(Page, CardHeight)
		local Frame = Rect(Page, Theme.Surface, UDim2.new(1, 0, 0, CardHeight))

		LastCard = Frame
		CardCount = CardCount + 1
		Frame.LayoutOrder = NextOrder()
		Frame.BackgroundTransparency = 0.42
		Stroke(Frame, Color3.new(1, 1, 1)).Transparency = 0.94
		Round(Frame, 6)

		OnHover(Frame, Frame, function()
			return { BackgroundColor3 = Theme.Raised }
		end, function()
			return { BackgroundColor3 = Theme.Surface }
		end)

		return Frame
	end

	local Row = function(Page, Name)
		local Frame = Card(Page, 36)

		local Label = Text(Frame, Name, Fonts.Medium, 14, Theme.Text)
		Label.Position = UDim2.fromOffset(10, 0)
		Label.Size = UDim2.new(1, -150, 0, 36)
		Label.TextTruncate = Enum.TextTruncate.AtEnd

		return Frame, Label
	end

	local ActiveSlider = nil
	local SearchQuery = ""
	local Tabs = {}
	local InfoCreated = false
	local HasUserTab = false
	local Current = nil
	local TabNames = {}

	local AddTab = function(Name, Icon)
		Name = tostring(Name or "Tab")
		local BaseName = Name
		local Suffix = 1
		while TabNames[Name] do
			Suffix = Suffix + 1
			Name = BaseName .. " " .. tostring(Suffix)
		end
		TabNames[Name] = true
		local Resolved = ResolveIcon(Icon)

		local Page = Instance.new("ScrollingFrame", Pages)
		Page.Size = UDim2.fromScale(1, 1)
		Page.BackgroundTransparency = 1
		Page.BorderSizePixel = 0
		Page.CanvasSize = UDim2.new()
		Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Page.ScrollingDirection = Enum.ScrollingDirection.Y
		Page.ScrollBarThickness = 3
		Page.ScrollBarImageColor3 = Theme.Border
		Page.Visible = false

		List(Page, 5, 10)

		local Registry = {}

		local RefreshPage = function()
			local Query = SearchQuery
			local Searching = Query ~= ""
			local Section = nil
			local Found = false

			for _, Item in ipairs(Registry) do
				Item.Hit = false

				if (Searching and Item.Kind ~= "Divider" and not Item.Hidden) then
					Item.Hit = string.find(string.lower(Item.Text), Query, 1, true) ~= nil
				end

				if (Item.Kind == "Section") then
					Section = Item
					Item.ChildHit = false
				elseif (Item.Hit and Section) then
					Section.ChildHit = true
				end
			end

			Section = nil

			for _, Item in ipairs(Registry) do
				local Visible = true

				if (Item.Kind == "Section") then
					Section = Item
					Visible = not Searching or Item.Hit or Item.ChildHit
				elseif (Searching) then
					Visible = Item.Hit or (Section ~= nil and Section.Hit)
				elseif (Section and Section.Open == false) then
					Visible = false
				end

				Visible = Visible and not Item.Hidden
				Item.Object.Visible = Visible

				for _, Extra in ipairs(Item.Extras) do
					Extra.Visible = Visible
				end

				if (Item.Hit or (Item.Kind == "Section" and Item.ChildHit)) then
					Found = true
				end
			end

			return not Searching or Found
		end

		local Register = function(Object, Value, Kind)
			local Item = {
				Object = Object,
				Text = Value ~= nil and tostring(Value) or "",
				Kind = Kind,
				Hit = false,
				ChildHit = false,
				Extras = {},
				Cleanups = {},
			}

			table.insert(Registry, Item)
			RefreshPage()

			return Item
		end

		local Extend = function(Element, Item, Label, Cleanup)
			Element = Element or {}

			if (Cleanup) then
				table.insert(Item.Cleanups, Cleanup)
			end

			Element.SetVisible = function(State)
				Item.Hidden = State == false

				RefreshPage()
			end

			Element.Destroy = function()
				if (Item.Dead) then
					return
				end

				Item.Dead = true

				local Index = table.find(Registry, Item)

				if (Index) then
					table.remove(Registry, Index)
				end

				for _, Clean in ipairs(Item.Cleanups) do
					pcall(Clean)
				end

				for _, Extra in ipairs(Item.Extras) do
					Extra:Destroy()
				end

				Item.Object:Destroy()

				RefreshPage()
			end

			if (Label) then
				Element.SetText = function(NewText)
					NewText = tostring(NewText)
					Label.Text = NewText
					Item.Text = NewText

					if (SearchQuery ~= "") then
						RefreshPage()
					end
				end
			end

			return Element
		end

		local TabButton = Button(Sidebar, "", Theme.Raised)
		TabButton.LayoutOrder = NextOrder()
		TabButton.Size = UDim2.new(1, 0, 0, 30)
		TabButton.BackgroundTransparency = 1
		TabButton.BackgroundColor3 = Theme.Accent

		local Indicator = Rect(TabButton, Theme.Danger, UDim2.fromOffset(3, 0), UDim2.new(0, 3, 0.5, 0))
		Indicator.AnchorPoint = Vector2.new(0, 0.5)
		Round(Indicator, 2)
		local Caption = Text(TabButton, Name, Fonts.Medium, 12, Theme.Muted)
		Caption.Position = UDim2.fromOffset(Resolved and 30 or 10, 0)
		Caption.Size = UDim2.new(1, Resolved and -34 or -14, 1, 0)
		Caption.TextTruncate = Enum.TextTruncate.AtEnd

		local Image = Instance.new("ImageLabel", TabButton)
		Image.Position = UDim2.new(0, 9, 0.5, -7)
		Image.Size = UDim2.fromOffset(14, 14)
		Image.BackgroundTransparency = 1
		Image.Image = ""
		Image.ImageColor3 = Theme.Muted
		Image.Visible = false

		ApplyIcon(Image, Resolved)

		local Loading = false
		local Dead = false
		local Pulse = nil

		local Spinner = Rect(TabButton, Theme.Danger, UDim2.fromOffset(6, 6), UDim2.new(1, -14, 0.5, -3))
		Spinner.Visible = false

		local Loader = Rect(Pages, Theme.Background, UDim2.fromScale(1, 1))
		Round(Loader, 10)
		Loader.Name = "Loader"
		Loader.BackgroundTransparency = 0.04
		Loader.Visible = false
		Loader.Active = true
		Loader.ZIndex = 8

		local Ring = Instance.new("Frame", Loader)
		Ring.BackgroundTransparency = 1
		Ring.BorderSizePixel = 0
		Ring.AnchorPoint = Vector2.new(0.5, 0.5)
		Ring.Position = UDim2.new(0.5, 0, 0.5, -14)
		Ring.Size = UDim2.fromOffset(28, 28)
		Ring.ZIndex = 9
		Round(Ring, 0.5)

		local RingStroke = Stroke(Ring, Theme.Accent)
		RingStroke.Thickness = 3

		local Sweep = Instance.new("UIGradient", RingStroke)
		Sweep.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.75, 0.85),
			NumberSequenceKeypoint.new(1, 1),
		})

		local LoaderText = Text(Loader, "Loading...", Fonts.Medium, 12, Theme.Muted)
		LoaderText.AnchorPoint = Vector2.new(0.5, 0.5)
		LoaderText.Position = UDim2.new(0.5, 0, 0.5, 18)
		LoaderText.Size = UDim2.new(1, -24, 0, 20)
		LoaderText.TextXAlignment = Enum.TextXAlignment.Center
		LoaderText.ZIndex = 9

		local Tab = {}

		Tab.SetLoading = function(State, Message)
			if (Dead) then
				return
			end

			State = State == true

			if (State) then
				LoaderText.Text = tostring(Message or "Loading...")
			end

			if (State == Loading) then
				return
			end

			Loading = State
			Spinner.Visible = State
			Loader.Visible = State and Current ~= nil and Current.Page == Page

			if (State) then
				Pulse = Connect(RunService.Heartbeat, function()
					local Time = os.clock()

					Spinner.BackgroundTransparency = 0.6 * (1 - (math.sin(Time * 6) + 1) / 2)

					Sweep.Rotation = (Time * 360) % 360
				end)
			elseif (Pulse) then
				Pulse:Disconnect()

				Pulse = nil
			end
		end

		Tab.IsLoading = function()
			return Loading
		end

		Tab.Select = function()
			if (Dead) then
				return
			end

			ClosePopup()

			if (Current and Current.Page == Page) then
				return
			end

			if (Current) then
				Current.Page.Visible = false
				Current.Loader.Visible = false

				Tween(Current.Button, Motion.Fast, { BackgroundTransparency = 1 })
				Tween(Current.Caption, Motion.Fast, { TextColor3 = Theme.Muted })
				Tween(Current.Image, Motion.Fast, { ImageColor3 = Theme.Muted })
				Tween(Current.Indicator, Motion.Fast, { Size = UDim2.fromOffset(3, 0) })
			end

			Current = { Page = Page, Button = TabButton, Indicator = Indicator, Caption = Caption, Image = Image, Loader = Loader }
			Loader.Visible = Loading
			Page.Visible = true
			Page.Position = UDim2.fromOffset(0, 12)

			Tween(Page, Motion.Smooth, { Position = UDim2.new() })
			Tween(TabButton, Motion.Fast, { BackgroundTransparency = 0.75 })
			Tween(Caption, Motion.Fast, { TextColor3 = Theme.Text })
			Tween(Image, Motion.Fast, { ImageColor3 = Theme.Text })
			Tween(Indicator, Motion.Smooth, { Size = UDim2.new(0, 3, 0.5, 0) })
		end

		Tab.AddSection = function(Value, Collapsible, Open)
			local Label = Instance.new(Collapsible and "TextButton" or "TextLabel", Page)
			Label.BackgroundTransparency = 1
			Label.TextXAlignment = Enum.TextXAlignment.Left
			Label.LayoutOrder = NextOrder()
			Label.Size = UDim2.new(1, 0, 0, 24)
			Label.TextYAlignment = Enum.TextYAlignment.Bottom

			if (Collapsible) then
				Label.AutoButtonColor = false
			end

			Style(Label, "", Fonts.Bold, 11, Theme.Muted)

			local Raw = tostring(Value)
			local Base = string.upper(Raw)
			local Item = Register(Label, Value, "Section")

			if (Collapsible) then
				Item.Open = Open ~= false
			end

			local Arrow = nil

			if (Collapsible) then
				Arrow = Instance.new("Frame", Label)
				Arrow.BackgroundTransparency = 1
				Arrow.BorderSizePixel = 0
				Arrow.AnchorPoint = Vector2.new(0.5, 0.5)
				Arrow.Position = UDim2.new(1, -9, 1, -8)
				Arrow.Size = UDim2.fromOffset(8, 8)
				Arrow.Rotation = Open == false and -90 or 0

				local Bars = {}

				for Side = 1, 2 do
					local Bar = Rect(Arrow, Theme.Muted, UDim2.fromOffset(5, 1), UDim2.fromOffset(Side == 1 and 2.5 or 5.5, 4))
					Bar.AnchorPoint = Vector2.new(0.5, 0.5)
					Bar.Rotation = Side == 1 and 45 or -45

					table.insert(Bars, Bar)
				end

				Connect(Label.MouseEnter, function()
					Tween(Label, Motion.Fast, { TextColor3 = Theme.Text })

					for _, Bar in ipairs(Bars) do
						Tween(Bar, Motion.Fast, { BackgroundColor3 = Theme.Text })
					end
				end)

				Connect(Label.MouseLeave, function()
					Tween(Label, Motion.Fast, { TextColor3 = Theme.Muted })

					for _, Bar in ipairs(Bars) do
						Tween(Bar, Motion.Fast, { BackgroundColor3 = Theme.Muted })
					end
				end)
			end

			local Paint = function()
				Label.Text = Base

				if (Arrow) then
					Tween(Arrow, Motion.Smooth, { Rotation = Item.Open and 0 or -90 })
				end
			end

			Paint()
			RefreshPage()

			if (Collapsible) then
				Connect(Label.Activated, function()
					Item.Open = not Item.Open

					Paint()
					RefreshPage()
				end)
			end

			local Element = {}

			Element.Set = function(NewValue)
				Raw = tostring(NewValue)
				Base = string.upper(Raw)
				Item.Text = Raw

				Paint()
				RefreshPage()
			end

			Element.SetText = Element.Set

			Element.Get = function()
				return Raw
			end

			Element.SetOpen = function(NewOpen)
				if (Collapsible) then
					Item.Open = NewOpen == true

					Paint()
					RefreshPage()
				end
			end

			return Extend(Element, Item, nil)
		end

		Tab.AddDivider = function()
			local Rule = Rect(Page, Theme.Border, UDim2.new(1, 0, 0, 1))
			Rule.LayoutOrder = NextOrder()
			Rule.BackgroundTransparency = 0.4

			local Item = Register(Rule, "", "Divider")

			return Extend({}, Item, nil)
		end

		Tab.AddText = function(Value, Icon, Rich)
			local Resolved = ResolveIcon(Icon)
			local Label = Text(Page, Value, Fonts.Regular, 12, Theme.Muted)
			Label.LayoutOrder = NextOrder()
			Label.Size = UDim2.new(1, 0, 0, 0)
			Label.AutomaticSize = Enum.AutomaticSize.Y
			Label.TextWrapped = true

			local Object = Label

			if (Resolved) then
				Object = Instance.new("Frame", Page)
				Object.BackgroundTransparency = 1
				Object.BorderSizePixel = 0
				Object.LayoutOrder = Label.LayoutOrder
				Object.Size = UDim2.new(1, 0, 0, 0)
				Object.AutomaticSize = Enum.AutomaticSize.Y

				Label.Parent = Object
				Label.Position = UDim2.fromOffset(20, 0)
				Label.Size = UDim2.new(1, -20, 0, 0)

				local Image = Instance.new("ImageLabel", Object)
				Image.BackgroundTransparency = 1
				Image.Position = UDim2.fromOffset(0, 1)
				Image.Size = UDim2.fromOffset(14, 14)
				Image.ImageColor3 = Theme.Muted

				ApplyIcon(Image, Resolved)
			end

			local Item = Register(Object, Value, "Text")
			local Element = Extend({}, Item, Label)
			local Raw = tostring(Value)

			if (Rich) then
				Label.RichText = true
				Label.Text = Markdown(Raw)
			end

			local Write = Element.SetText

			Element.SetText = function(NewText)
				Raw = tostring(NewText)

				Write(Raw)

				if (Rich) then
					Label.Text = Markdown(Raw)
				end
			end

			Element.Set = Element.SetText

			Element.Get = function()
				return Raw
			end

			Element.SetColor = function(Color)
				if (typeof(Color) == "Color3") then
					Label.TextColor3 = Color
				elseif (type(Color) == "string") then
					local Map = {
						Success = Theme.Success,
						Error = Theme.Error,
						Danger = Theme.Danger,
						Muted = Theme.Muted,
						Text = Theme.Text,
						Accent = Theme.Accent,
					}

					if (Map[Color]) then
						Label.TextColor3 = Map[Color]
					end
				end
			end

			return Element
		end

		Tab.AddParagraph = function(Title, Content, Icon, Rich)
			local Resolved = ResolveIcon(Icon)
			local Offset = Resolved and 22 or 0
			local Frame = Card(Page, 0)
			Frame.AutomaticSize = Enum.AutomaticSize.Y

			local Item = Register(Frame, tostring(Title or "") .. " " .. tostring(Content or ""), "Row")

			local Image = Instance.new("ImageLabel", Frame)
			Image.Name = "Icon"
			Image.BackgroundTransparency = 1
			Image.Position = UDim2.fromOffset(10, 9)
			Image.Size = UDim2.fromOffset(14, 14)
			Image.ImageColor3 = Theme.Muted

			ApplyIcon(Image, Resolved)

			local Heading = Text(Frame, Title or "", Fonts.Medium, 13, Theme.Text)
			Heading.TextTruncate = Enum.TextTruncate.AtEnd

			local Body = Text(Frame, Content or "", Fonts.Regular, 12, Theme.Muted)
			Body.AutomaticSize = Enum.AutomaticSize.Y
			Body.TextWrapped = true

			local Raw = tostring(Content or "")

			local Write = function()
				Body.RichText = Rich == true
				Body.Text = Rich and Markdown(Raw) or Raw
			end

			Write()

			local Pad = Instance.new("UIPadding", Frame)
			Pad.PaddingBottom = UDim.new(0, 10)

			local Layout = function()
				local HasTitle = Heading.Text ~= ""

				Heading.Visible = HasTitle
				Heading.Position = UDim2.fromOffset(10 + Offset, 8)
				Heading.Size = UDim2.new(1, -20 - Offset, 0, 18)

				Body.Position = UDim2.fromOffset(10 + Offset, HasTitle and 28 or 8)
				Body.Size = UDim2.new(1, -20 - Offset, 0, 0)

				Item.Text = Heading.Text .. " " .. Raw

				if (SearchQuery ~= "") then
					RefreshPage()
				end
			end

			Layout()

			local Element = {}

			Element.Set = function(NewTitle, NewContent)
				if (NewTitle ~= nil) then
					Heading.Text = tostring(NewTitle)
				end

				if (NewContent ~= nil) then
					Raw = tostring(NewContent)

					Write()
				end

				Layout()
			end

			Element.SetTitle = function(NewTitle)
				Heading.Text = tostring(NewTitle)

				Layout()
			end

			Element.SetText = function(NewContent)
				Raw = tostring(NewContent)

				Write()

				Layout()
			end

			Element.SetIcon = function(NewIcon)
				Resolved = ResolveIcon(NewIcon)
				Offset = Resolved and 22 or 0

				ApplyIcon(Image, Resolved)
				Layout()
			end

			Element.Get = function()
				return Heading.Text, Raw
			end

			Element.SetColor = function(Color)
				if (typeof(Color) == "Color3") then
					Body.TextColor3 = Color
				end
			end

			return Extend(Element, Item, nil)
		end

		Tab.AddButton = function(Value, Callback, Description)
			local Object = Button(Page, Description and "" or Value, Theme.Accent)
			Object.LayoutOrder = NextOrder()
			Object.Size = UDim2.new(1, 0, 0, Description and 44 or 30)

			Hover(Object, "Accent")

			Connect(Object.Activated, function()
				Run(Callback)
			end)

			local Item = Register(Object, Value, "Button")

			if (Description) then
				local Heading = Text(Object, Value, Fonts.Medium, 12, Theme.Text)
				Heading.Position = UDim2.fromOffset(10, 5)
				Heading.Size = UDim2.new(1, -20, 0, 16)
				Heading.TextTruncate = Enum.TextTruncate.AtEnd

				local Detail = Text(Object, Description, Fonts.Regular, 11, Theme.Text)
				Detail.Position = UDim2.fromOffset(10, 22)
				Detail.Size = UDim2.new(1, -20, 0, 16)
				Detail.TextTransparency = 0.35
				Detail.TextTruncate = Enum.TextTruncate.AtEnd

				local Element = Extend(Property(Heading, "Text"), Item, Heading)

				Element.Set = Element.SetText

				return Element
			end

			local Element = Extend(Property(Object, "Text"), Item, Object)

			Element.Set = Element.SetText

			return Element
		end

		Tab.AddToggle = function(Value, Default, Callback)
			local Frame, Label = Row(Page, Value)
			local Item = Register(Frame, Value, "Row")
			local State = Default == true

			local Track = Button(Frame, "", Theme.Raised)
			Track.Position = UDim2.new(1, -44, 0, 10)
			Track.Size = UDim2.fromOffset(34, 16)
			Track:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.5, 0)



			local Knob = Rect(Track, Theme.Text, UDim2.fromOffset(12, 12))
			Round(Knob, 6)


			local Set = function(NewState, Silent)
				State = NewState == true

				Tween(Track, Motion.Fast, { BackgroundColor3 = State and Theme.Accent or Theme.Raised })
				Tween(Knob, Motion.Fast, { Position = UDim2.fromOffset(State and 20 or 2, 2) })

				if (not Silent) then
					Run(Callback, State)
				end
			end

			Connect(Track.Activated, function()
				Set(not State)
			end)

			Set(State, true)

			local Get = function()
				return State
			end

			return Extend({ Set = Set, Get = Get }, Item, Label)
		end

		Tab.AddSlider = function(Value, Min, Max, Default, Step, Callback, Owner, Suffix)
			local Frame = Card(Page, 42)

			local Item = nil

			if (Owner) then
				table.insert(Owner.Extras, Frame)
				RefreshPage()
			else
				Item = Register(Frame, Value, "Row")
			end
			local Range = Max > Min and Max - Min or 1
			Step = (type(Step) == "number" and Step > 0) and Step or 1
			Suffix = type(Suffix) == "string" and Suffix or ""

			local Label = Text(Frame, Value, Fonts.Medium, 14, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 4)
			Label.Size = UDim2.new(1, -90, 0, 20)

			local Number = Instance.new("TextBox", Frame)
			Number.BackgroundTransparency = 1
			Number.ClearTextOnFocus = false

			Style(Number, "", Fonts.Regular, 12, Theme.Muted)
			Number.Position = UDim2.new(1, -70, 0, 4)
			Number.Size = UDim2.fromOffset(60, 20)
			Number.TextXAlignment = Enum.TextXAlignment.Right

			local Hitbox = Button(Frame, "", Theme.Raised)
			Hitbox.Position = UDim2.fromOffset(10, 23)
			Hitbox.Size = UDim2.new(1, -20, 0, 16)
			Hitbox.BackgroundTransparency = 1

			local Track = Rect(Hitbox, Theme.Raised, UDim2.new(1, 0, 0, 4), UDim2.fromOffset(0, 6))
			Round(Track, 2)



			local Fill = Instance.new("Frame", Track)
			Fill.BackgroundColor3 = Theme.Accent
			Fill.BorderSizePixel = 0
			Round(Fill, 2)

			local Knob = Rect(Track, Theme.Text, UDim2.fromOffset(6, 12), UDim2.fromScale(0, 0.5))
			Round(Knob, 3)
			Knob.AnchorPoint = Vector2.new(0.5, 0.5)
			Knob.ZIndex = 2

			OnHover(Hitbox, Knob, { Size = UDim2.fromOffset(6, 16) }, { Size = UDim2.fromOffset(6, 12) })

			local Amount = nil
			local Visual = 0
			local Target = 0

			local Paint = function()
				Fill.Size = UDim2.fromScale(Visual, 1)
				Knob.Position = UDim2.fromScale(Visual, 0.5)
			end

			local Beat = Connect(RunService.Heartbeat, function(Delta)
				if (Visual == Target) then
					return
				end

				Visual = Visual + (Target - Visual) * (1 - math.exp(-Delta * 34))

				if (math.abs(Target - Visual) < 0.0005) then
					Visual = Target
				end

				Paint()
			end)

			local Cleanup = function()
				Beat:Disconnect()
			end

			if (Owner) then
				table.insert(Owner.Cleanups, Cleanup)
			end

			local Set = function(NewAmount, Silent)
				NewAmount = Min + math.round((NewAmount - Min) / Step) * Step
				NewAmount = tonumber(string.format("%.10g", math.clamp(NewAmount, Min, Max)))

				if (NewAmount == Amount) then
					return
				end

				Amount = NewAmount
				Number.Text = tostring(Amount) .. Suffix
				Target = (Amount - Min) / Range

				if (Silent) then
					Visual = Target

					Paint()
				end

				if (not Silent) then
					Run(Callback, Amount)
				end
			end

			local Move = function(Input)
				local Ratio = (Input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1)

				Set(Min + math.clamp(Ratio, 0, 1) * (Max - Min))
			end

			Connect(Hitbox.InputBegan, function(Input)
				if (IsPress(Input) and not ActiveSlider) then
					ActiveSlider = { Input = Input, Move = Move, Page = Page }
					Page.ScrollingEnabled = false

					Move(Input)
				end
			end)

			Connect(Number.FocusLost, function()
				local Typed = tonumber(string.match(Number.Text, "^%s*(%-?%d*%.?%d+)"))

				if (Typed and Typed == Typed) then
					Set(Typed)
				end

				Number.Text = tostring(Amount)
			end)

			Set(Default or Min, true)

			local Get = function()
				return Amount
			end

			local Element = { Set = Set, Get = Get }

			if (Item) then
				Extend(Element, Item, Label, Cleanup)
			end

			return Element
		end

		Tab.AddSegmented = function(Value, Options, Default, Callback)
			Options = table.clone(Options)

			local Frame = Card(Page, 66)
			local Item = Register(Frame, Value, "Row")
			local Count = math.max(#Options, 1)
			local Selected = nil

			local Label = Text(Frame, Value, Fonts.Medium, 14, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 4)
			Label.Size = UDim2.new(1, -20, 0, 20)
			Label.TextTruncate = Enum.TextTruncate.AtEnd

			local Strip = Rect(Frame, Theme.Raised, UDim2.new(1, -20, 0, 26), UDim2.fromOffset(10, 31))
			Strip.BackgroundTransparency = 0.35

			Stroke(Strip, Theme.Border)
			Round(Strip, 6)

			local Pill = Rect(Strip, Theme.Accent, UDim2.new(1 / Count, -4, 1, -4), UDim2.new(0, 2, 0, 2))
			Pill.BackgroundTransparency = 0.15
			Round(Pill, 4)
			Pill.Visible = false

			local Buttons = {}

			local Paint = function()
				for Index, Choice in ipairs(Buttons) do
					Tween(Choice, Motion.Fast, { TextColor3 = Options[Index] == Selected and Theme.Text or Theme.Muted })
				end
			end

			local Set = function(Option, Silent)
				local Index = table.find(Options, Option)

				if (not Index or Option == Selected) then
					return
				end

				Selected = Option

				if (Pill.Visible) then
					Tween(Pill, Motion.Smooth, { Position = UDim2.new((Index - 1) / Count, 2, 0, 2) })
				else
					Pill.Position = UDim2.new((Index - 1) / Count, 2, 0, 2)
					Pill.Visible = true
				end

				Paint()

				if (not Silent) then
					Run(Callback, Selected)
				end
			end

			for Index, Option in ipairs(Options) do
				local Choice = Button(Strip, tostring(Option), Theme.Raised)
				Choice.BackgroundTransparency = 1
				Choice.TextColor3 = Theme.Muted
				Choice.TextTruncate = Enum.TextTruncate.AtEnd
				Choice.Size = UDim2.fromScale(1 / Count, 1)
				Choice.Position = UDim2.fromScale((Index - 1) / Count, 0)
				Choice.ZIndex = 2

				Connect(Choice.MouseEnter, function()
					if (Options[Index] ~= Selected) then
						Tween(Choice, Motion.Fast, { TextColor3 = Theme.Text })
					end
				end)

				Connect(Choice.MouseLeave, function()
					if (Options[Index] ~= Selected) then
						Tween(Choice, Motion.Fast, { TextColor3 = Theme.Muted })
					end
				end)

				Connect(Choice.Activated, function()
					Set(Option)
				end)

				Buttons[Index] = Choice
			end

			if (Default ~= nil and table.find(Options, Default)) then
				Set(Default, true)
			elseif (#Options > 0) then
				Set(Options[1], true)
			end

			local Get = function()
				return Selected
			end

			return Extend({ Set = Set, Get = Get }, Item, Label)
		end		Tab.AddRangeSlider = function(Value, Min, Max, Low, High, Step, Callback, Suffix)
			local Frame = Card(Page, 42)
			local Item = Register(Frame, Value, "Row")
			local Span = Max > Min and Max - Min or 1
			Step = (type(Step) == "number" and Step > 0) and Step or 1
			Suffix = type(Suffix) == "string" and Suffix or ""

			local Label = Text(Frame, Value, Fonts.Medium, 14, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 4)
			Label.Size = UDim2.new(1, -130, 0, 20)
			Label.TextTruncate = Enum.TextTruncate.AtEnd

			local Readout = Text(Frame, "", Fonts.Regular, 12, Theme.Muted)
			Readout.Position = UDim2.new(1, -120, 0, 4)
			Readout.Size = UDim2.fromOffset(110, 20)
			Readout.TextXAlignment = Enum.TextXAlignment.Right

			local Hitbox = Button(Frame, "", Theme.Raised)
			Hitbox.Position = UDim2.fromOffset(10, 23)
			Hitbox.Size = UDim2.new(1, -20, 0, 16)
			Hitbox.BackgroundTransparency = 1

			local Track = Rect(Hitbox, Theme.Raised, UDim2.new(1, 0, 0, 4), UDim2.fromOffset(0, 6))
			Round(Track, 2)

			local Fill = Instance.new("Frame", Track)
			Fill.BackgroundColor3 = Theme.Accent
			Fill.BorderSizePixel = 0
			Round(Fill, 2)

			local Knobs = {}

			for Index = 1, 2 do
				local Knob = Rect(Track, Theme.Text, UDim2.fromOffset(6, 12), UDim2.fromScale(0, 0.5))
				Round(Knob, 3)
				Knob.AnchorPoint = Vector2.new(0.5, 0.5)
				Knob.ZIndex = 2 + Index

				OnHover(Hitbox, Knob, { Size = UDim2.fromOffset(6, 16) }, { Size = UDim2.fromOffset(6, 12) })

				Knobs[Index] = Knob
			end

			local CurrentLow = nil
			local CurrentHigh = nil
			local Visual = { 0, 1 }
			local Target = { 0, 1 }
			local Which = 1

			local Paint = function()
				Fill.Position = UDim2.fromScale(Visual[1], 0)
				Fill.Size = UDim2.fromScale(math.max(Visual[2] - Visual[1], 0), 1)
				Knobs[1].Position = UDim2.fromScale(Visual[1], 0.5)
				Knobs[2].Position = UDim2.fromScale(Visual[2], 0.5)
			end

			local Beat = Connect(RunService.Heartbeat, function(Delta)
				if (Visual[1] == Target[1] and Visual[2] == Target[2]) then
					return
				end

				local Blend = 1 - math.exp(-Delta * 34)

				for Index = 1, 2 do
					Visual[Index] = Visual[Index] + (Target[Index] - Visual[Index]) * Blend

					if (math.abs(Target[Index] - Visual[Index]) < 0.0005) then
						Visual[Index] = Target[Index]
					end
				end

				Paint()
			end)

			local Cleanup = function()
				Beat:Disconnect()
			end

			local Snap = function(Amount)
				Amount = Min + math.round((Amount - Min) / Step) * Step

				return tonumber(string.format("%.10g", math.clamp(Amount, Min, Max)))
			end

			local Set = function(NewLow, NewHigh, Silent)
				if (type(NewLow) == "table") then
					Silent = NewHigh
					NewHigh = NewLow[2] or NewLow.High
					NewLow = NewLow[1] or NewLow.Low
				end

				if (type(NewLow) ~= "number" or type(NewHigh) ~= "number") then
					return
				end

				NewLow = Snap(NewLow)
				NewHigh = Snap(NewHigh)

				if (NewLow > NewHigh) then
					NewLow, NewHigh = NewHigh, NewLow
				end

				if (NewLow == CurrentLow and NewHigh == CurrentHigh) then
					return
				end

				CurrentLow = NewLow
				CurrentHigh = NewHigh
				Readout.Text = tostring(CurrentLow) .. Suffix .. " - " .. tostring(CurrentHigh) .. Suffix
				Target = { (CurrentLow - Min) / Span, (CurrentHigh - Min) / Span }

				if (Silent) then
					Visual = { Target[1], Target[2] }

					Paint()
				else
					Run(Callback, { CurrentLow, CurrentHigh })
				end
			end

			local Ratio = function(Input)
				return math.clamp((Input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
			end

			local Move = function(Input)
				local Amount = Min + Ratio(Input) * (Max - Min)

				if (Which == 1) then
					Set(math.min(Amount, CurrentHigh), CurrentHigh)
				else
					Set(CurrentLow, math.max(Amount, CurrentLow))
				end
			end

			Connect(Hitbox.InputBegan, function(Input)
				if (IsPress(Input) and not ActiveSlider) then
					local Point = Ratio(Input)
					local LowRatio = (CurrentLow - Min) / Span
					local HighRatio = (CurrentHigh - Min) / Span

					if (LowRatio == HighRatio) then
						Which = Point < LowRatio and 1 or 2
					else
						Which = math.abs(Point - LowRatio) <= math.abs(Point - HighRatio) and 1 or 2
					end

					ActiveSlider = { Input = Input, Move = Move, Page = Page }
					Page.ScrollingEnabled = false

					Move(Input)
				end
			end)

			Set(Low or Min, High or Max, true)

			local Get = function()
				return { CurrentLow, CurrentHigh }
			end

			return Extend({ Set = Set, Get = Get }, Item, Label, Cleanup)
		end		Tab.AddDropdown = function(Value, Options, Callback, Multi)
			local Frame, Label = Row(Page, Value)
			local Open = false
			local Selected = nil
			local Chosen = {}
			local Items = {}
			local Paints = {}
			local ItemCleaner = Janitor.New()
			local ListHeight = 0
			local SearchHeight = 0
			Options = table.clone(Options)

			local Handle = Register(Frame, Value, "Row")

			local Header = Button(Frame, "Select", Theme.Raised)
			Header.Position = UDim2.new(1, -136, 0, 7)
			Header.Size = UDim2.fromOffset(130, 22)
			Header.BackgroundTransparency = 0.35
			Header.TextTruncate = Enum.TextTruncate.AtEnd
			Header.TextXAlignment = Enum.TextXAlignment.Left
			Header.TextColor3 = Theme.Muted

			local HeaderPadding = Instance.new("UIPadding", Header)
			HeaderPadding.PaddingLeft = UDim.new(0, 8)
			HeaderPadding.PaddingRight = UDim.new(0, 24)

			local HeaderStroke = Stroke(Header, Theme.Border)

			local Arrow = Instance.new("Frame", Header)
			Arrow.BackgroundTransparency = 1
			Arrow.BorderSizePixel = 0
			Arrow.AnchorPoint = Vector2.new(0.5, 0.5)
			Arrow.Position = UDim2.new(1, 15, 0.5, 0)
			Arrow.Size = UDim2.fromOffset(8, 8)

			local Bars = {}

			for Side = 1, 2 do
				local Bar = Rect(Arrow, Theme.Muted, UDim2.fromOffset(5, 1), UDim2.fromOffset(Side == 1 and 2.5 or 5.5, 4))
				Bar.AnchorPoint = Vector2.new(0.5, 0.5)
				Bar.Rotation = Side == 1 and 45 or -45
				Bar.BackgroundTransparency = 0.15

				table.insert(Bars, Bar)
			end

			local Hovering = false

			local Tone = function()
				Tween(HeaderStroke, Motion.Fast, { Color = Open and Theme.Accent or (Hovering and Theme.Muted or Theme.Border), Transparency = Open and 0.35 or 0 })

				for _, Bar in ipairs(Bars) do
					Tween(Bar, Motion.Fast, { BackgroundColor3 = Hovering and Theme.Text or Theme.Muted })
				end
			end

			Connect(Header.MouseEnter, function()
				Hovering = true

				Tone()
			end)

			Connect(Header.MouseLeave, function()
				Hovering = false

				Tone()
			end)

			Frame.ClipsDescendants = true

			local Search = Instance.new("TextBox", Frame)
			Search.Position = UDim2.fromOffset(10, 42)
			Search.Size = UDim2.new(1, -20, 0, 22)
			Search.BackgroundColor3 = Theme.Raised
			Search.PlaceholderText = "Search"
			Search.PlaceholderColor3 = Theme.Muted
			Search.ClearTextOnFocus = false
			Search.ClipsDescendants = true
			Search.Visible = false

			Style(Search, "", Fonts.Regular, 12, Theme.Text)
			Stroke(Search, Theme.Border)
			Round(Search, 5)

			local Holder = Instance.new("ScrollingFrame", Frame)
			Holder.BackgroundColor3 = Theme.Background
			Holder.BackgroundTransparency = 0.3
			Holder.BorderSizePixel = 0
			Holder.ScrollBarThickness = 3
			Holder.ScrollBarImageColor3 = Theme.Border
			Holder.Position = UDim2.fromOffset(10, 42)
			Holder.Size = UDim2.new(1, -20, 0, 0)

			Stroke(Holder, Theme.Border).Transparency = 0.5
			Round(Holder, 6)

			local Get = function()
				if (Multi) then
					local List = {}

					for _, Option in ipairs(Options) do
						if (Chosen[Option]) then
							table.insert(List, Option)
						end
					end

					return List
				end

				return Selected
			end

			local IsOn = function(Option)
				if (Multi) then
					return Chosen[Option] == true
				end

				return Selected ~= nil and Selected == Option
			end

			local Describe = function()
				if (Multi) then
					local Names = {}

					for _, Option in ipairs(Options) do
						if (Chosen[Option]) then
							table.insert(Names, tostring(Option))
						end
					end

					return #Names == 0 and "Select" or table.concat(Names, ", ")
				end

				return Selected == nil and "Select" or tostring(Selected)
			end

			local Refresh = function()
				local Summary = Describe()

				Header.Text = Summary
				Header.TextColor3 = ((Multi and next(Chosen) == nil) or (not Multi and Selected == nil)) and Theme.Muted or Theme.Text

				for _, Paint in ipairs(Paints) do
					Paint()
				end
			end

			local Set = function(Option, Silent)
				if (Multi) then
					Chosen = {}

					if (type(Option) == "table") then
						for _, Entry in ipairs(Option) do
							if (table.find(Options, Entry)) then
								Chosen[Entry] = true
							end
						end
					end
				else
					if (Option ~= nil and not table.find(Options, Option)) then
						return
					end

					Selected = Option
				end

				Refresh()

				if (not Silent) then
					Run(Callback, Get())
				end
			end

			local Layout = function()
				local Query = string.lower(Search.Text)
				local Count = 0

				for _, Item in ipairs(Items) do
					Item.Visible = Query == "" or string.find(string.lower(Item.Name), Query, 1, true) ~= nil

					if (Item.Visible) then
						Item.Position = UDim2.fromOffset(3, 3 + Count * 24)
						Count = Count + 1
					end
				end

				SearchHeight = #Options > 6 and 28 or 0
				ListHeight = math.min(math.max(Count, 1) * 24 + 4, 124)
				Search.Visible = SearchHeight > 0
				Holder.Position = UDim2.fromOffset(10, 42 + SearchHeight)
				Holder.Size = UDim2.new(1, -20, 0, ListHeight)
				Holder.CanvasSize = UDim2.fromOffset(0, Count * 24 + 4)
			end

			local Fit = function()
				if (Open) then
					Layout()
				end

				Tween(Frame, Motion.Smooth, { Size = UDim2.new(1, 0, 0, Open and (42 + SearchHeight + ListHeight + 8) or 36) })
			end

			local Arrows = function(State)
				Tween(Arrow, Motion.Smooth, { Rotation = State and 180 or 0 })

				Tone()
			end

			local Close = nil

			Close = function()
				if (not Open) then
					return
				end

				Open = false
				Search.Text = ""

				if (ActivePopup == Close) then
					ActivePopup = nil
				end

				Arrows(false)
				Fit()
			end

			local OpenList = function()
				ClosePopup()

				Open = true
				ActivePopup = Close

				Fit()
				Arrows(true)

				task.delay(Motion.Smooth.Time, function()
					if (not Open or not Page.Parent) then
						return
					end

					local Overflow = Frame.AbsolutePosition.Y + Frame.AbsoluteSize.Y - Page.AbsolutePosition.Y - Page.AbsoluteSize.Y + 8 * Scale.Scale

					if (Overflow > 0) then
						Tween(Page, Motion.Smooth, { CanvasPosition = Vector2.new(0, Page.CanvasPosition.Y + Overflow / Scale.Scale) })
					end
				end)
			end

			local Build = function()
				ItemCleaner:Clean()

				for _, Item in ipairs(Items) do
					Item:Destroy()
				end

				table.clear(Items)

				table.clear(Paints)

				for _, Option in ipairs(Options) do
					local Item = Button(Holder, "", Theme.Raised)
					Item.Name = tostring(Option)
					Item.Size = UDim2.new(1, -6, 0, 22)
					Item.BackgroundTransparency = 1

					local Offset = Multi and 28 or 10
					local Caption = Text(Item, tostring(Option), Fonts.Medium, 12, Theme.Text)
					Caption.Position = UDim2.fromOffset(Offset, 0)
					Caption.Size = UDim2.new(1, -Offset - 6, 1, 0)
					Caption.TextTruncate = Enum.TextTruncate.AtEnd

					local Box = nil
					local BoxStroke = nil
					local Check = nil
					local Bar = nil

					if (Multi) then
						Box = Rect(Item, Theme.Raised, UDim2.fromOffset(12, 12), UDim2.new(0, 8, 0.5, 0))
						Box.AnchorPoint = Vector2.new(0, 0.5)
						Box.BackgroundTransparency = 0.4
						BoxStroke = Stroke(Box, Theme.Border)
						Round(Box, 3)

						Check = Rect(Box, Theme.Text, UDim2.fromOffset(4, 4), UDim2.fromScale(0.5, 0.5))
						Check.AnchorPoint = Vector2.new(0.5, 0.5)
						Check.BackgroundTransparency = 1
					else
						Bar = Rect(Item, Theme.Accent, UDim2.fromOffset(3, 14), UDim2.new(0, 2, 0.5, 0))
						Bar.AnchorPoint = Vector2.new(0, 0.5)
						Bar.BackgroundTransparency = 1
					end

					local Over = false

					local Paint = function()
						local On = IsOn(Option)

						Caption.FontFace = On and Fonts.Bold or Fonts.Medium

						Tween(Item, Motion.Fast, {
							BackgroundColor3 = On and Theme.Accent or Theme.Raised,
							BackgroundTransparency = On and 0.6 or (Over and 0.5 or 1),
						})

						if (Box) then
							Tween(Box, Motion.Fast, { BackgroundColor3 = On and Theme.Accent or Theme.Raised, BackgroundTransparency = On and 0 or 0.4 })
							Tween(BoxStroke, Motion.Fast, { Color = On and Theme.Accent or Theme.Border })
							Tween(Check, Motion.Fast, { BackgroundTransparency = On and 0 or 1 })
						else
							Tween(Bar, Motion.Fast, { BackgroundTransparency = On and 0 or 1 })
						end
					end

					ItemCleaner:Connect(Item.MouseEnter, function()
						Over = true

						Paint()
					end)

					ItemCleaner:Connect(Item.MouseLeave, function()
						Over = false

						Paint()
					end)

					ItemCleaner:Connect(Item.Activated, function()
						if (Multi) then
							Chosen[Option] = not Chosen[Option] or nil

							Refresh()
							Run(Callback, Get())
						else
							ClosePopup()
							Set(Option)
						end
					end)

					table.insert(Items, Item)
					table.insert(Paints, Paint)
				end
			end
			local SetOptions = function(NewOptions)
				Options = table.clone(NewOptions)

				if (Multi) then
					for Option in pairs(Chosen) do
						if (not table.find(Options, Option)) then
							Chosen[Option] = nil
						end
					end
				elseif (Selected ~= nil and not table.find(Options, Selected)) then
					Selected = nil
				end

				Build()
				Refresh()

				if (Open) then
					Fit()
				end
			end

			Build()
			Refresh()

			Connect(Search:GetPropertyChangedSignal("Text"), function()
				if (Open) then
					Fit()
				end
			end)

			Connect(Header.Activated, function()
				if (Open) then
					ClosePopup()
				else
					OpenList()
				end
			end)

			Connect(Screen.Destroying, function()
				ItemCleaner:Clean()
			end)

			local Clear = function()
				SetOptions({})
			end

			local Add = function(Option)
				if Option == nil then
					return
				end
				Option = tostring(Option)
				if not table.find(Options, Option) then
					table.insert(Options, Option)
					Build()
					Refresh()
					if Open then
						Fit()
					end
				end
			end

			local Remove = function(Option)
				if Option == nil then
					return
				end
				Option = tostring(Option)
				local Index = table.find(Options, Option)
				if Index then
					table.remove(Options, Index)
					if Multi then
						Chosen[Option] = nil
					elseif Selected == Option then
						Selected = nil
					end
					Build()
					Refresh()
					if Open then
						Fit()
					end
				end
			end

			local GetOptions = function()
				return table.clone(Options)
			end

			local Cleanup = function()
				if (ActivePopup == Close) then
					ActivePopup = nil
				end

				ItemCleaner:Clean()
			end

			return Extend({
				Set = Set,
				Get = Get,
				SetOptions = SetOptions,
				Clear = Clear,
				Add = Add,
				Remove = Remove,
				Refresh = SetOptions,
				GetOptions = GetOptions,
			}, Handle, Label, Cleanup)
		end

		Tab.AddTextbox = function(Value, Placeholder, Callback, Multiline, Numeric)
			Multiline = Multiline == true
			Numeric = Numeric == true

			local FrameHeight = Multiline and 72 or 36
			local Frame = Card(Page, FrameHeight)
			local Item = Register(Frame, Value, "Row")

			local Label = Text(Frame, Value, Fonts.Medium, 14, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 4)
			Label.Size = UDim2.new(1, -20, 0, 18)
			Label.TextTruncate = Enum.TextTruncate.AtEnd

			local Box = Instance.new("TextBox", Frame)
			Box.BackgroundColor3 = Theme.Raised
			Box.PlaceholderText = Placeholder or ""
			Box.PlaceholderColor3 = Theme.Muted
			Box.ClearTextOnFocus = false
			Box.ClipsDescendants = true
			Box.TextXAlignment = Enum.TextXAlignment.Center
			Box.TextYAlignment = Multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
			Box.MultiLine = Multiline
			Box.TextWrapped = Multiline

			if Multiline then
				Box.Position = UDim2.fromOffset(10, 24)
				Box.Size = UDim2.new(1, -20, 0, 40)
			else
				Box.Position = UDim2.new(1, -136, 0, 7)
				Box.Size = UDim2.fromOffset(130, 22)
				Label.Size = UDim2.new(1, -150, 0, 36)
				Label.Position = UDim2.fromOffset(10, 0)
			end

			Style(Box, "", Fonts.Regular, 12, Theme.Text)

			local BoxStroke = Stroke(Box, Theme.Border)
			Round(Box, 5)

			if Numeric then
				Box:GetPropertyChangedSignal("Text"):Connect(function()
					local Clean = string.gsub(Box.Text, "[^%d%.%-]", "")
					if Clean ~= Box.Text then
						local Cursor = Box.CursorPosition
						Box.Text = Clean
						Box.CursorPosition = math.min(Cursor, #Clean + 1)
					end
				end)
			end

			Connect(Box.Focused, function()
				Tween(BoxStroke, Motion.Fast, { Color = Theme.Accent })
			end)

			Connect(Box.FocusLost, function(EnterPressed)
				Tween(BoxStroke, Motion.Fast, { Color = Theme.Border })
				local Out = Box.Text
				if Numeric then
					Out = tonumber(Out) or 0
				end
				Run(Callback, Out, EnterPressed)
			end)

			local Set = function(NewText, Silent)
				if Numeric and type(NewText) == "number" then
					Box.Text = tostring(NewText)
				else
					Box.Text = tostring(NewText or "")
				end

				if (not Silent) then
					local Out = Box.Text
					if Numeric then
						Out = tonumber(Out) or 0
					end
					Run(Callback, Out, false)
				end
			end

			local Get = function()
				if Numeric then
					return tonumber(Box.Text) or 0
				end
				return Box.Text
			end

			return Extend({ Set = Set, Get = Get }, Item, Label)
		end

		Tab.AddKeybind = function(Value, Default, Callback, Mode, OnChanged)
			local Frame, Label = Row(Page, Value)
			local Item = Register(Frame, Value, "Row")
			local Key = Default
			local Listening = false
			local Dead = false
			Mode = (Mode == "Hold" or Mode == "Always" or Mode == "Toggle") and Mode or "Toggle"
			local Active = false

			local KeyButton = Button(Frame, Key and Key.Name or "None", Theme.Raised)
			KeyButton.Position = UDim2.new(1, -96, 0, 7)
			KeyButton.Size = UDim2.fromOffset(90, 22)

			local Assign = function(NewKey, Silent)
				local Changed = Key ~= NewKey

				Key = NewKey
				KeyButton.Text = Key and Key.Name or "None"

				if (Changed) then
					Active = false

					if (not Silent) then
						Run(OnChanged, Key)
					end
				end
			end

			Connect(KeyButton.Activated, function()
				Listening = true
				KeyButton.Text = "..."
			end)

			Connect(KeyButton.MouseButton2Click, function()
				Listening = false

				Assign(nil)
			end)

			local Handler = function(Input, Processed)
				if (Dead) then
					return
				end

				if (Listening) then
					if (Processed or InputService:GetFocusedTextBox()) then
						return
					end

					Listening = false

					if (Input.KeyCode ~= Enum.KeyCode.Escape) then
						Assign(Input.KeyCode)
					else
						Assign(Key)
					end

					return
				end

				if (Processed or not Key or Input.KeyCode ~= Key) then
					return
				end

				if (Mode == "Toggle") then
					Active = not Active
					Run(Callback, Active, Key)
				elseif (Mode == "Hold") then
					Active = true
					Run(Callback, true, Key)
				elseif (Mode == "Always") then
					Run(Callback, true, Key)
				end
			end

			table.insert(Keybinds, Handler)

			local Listing = {
				Name = function()
					return Item.Text
				end,
				State = function()
					return Key, Mode, Active
				end,
			}

			table.insert(KeybindListing, Listing)

			local Release = Connect(InputService.InputEnded, function(Input)
				if (not Dead and Mode == "Hold" and Key and Input.KeyCode == Key and Active) then
					Active = false
					Run(Callback, false, Key)
				end
			end)

			local Cleanup = function()
				Dead = true

				Release:Disconnect()

				local Position = table.find(KeybindListing, Listing)

				if (Position) then
					table.remove(KeybindListing, Position)
				end

				task.defer(function()
					local Index = table.find(Keybinds, Handler)

					if (Index) then
						table.remove(Keybinds, Index)
					end
				end)
			end

			local Set = function(NewKey, Silent)
				Listening = false
				Active = false

				Assign(NewKey, Silent)
			end

			local Get = function()
				return Key
			end

			local SetMode = function(NewMode)
				if (NewMode == "Hold" or NewMode == "Always" or NewMode == "Toggle") then
					Mode = NewMode
					Active = false
				end
			end

			return Extend({
				Set = Set,
				Get = Get,
				SetMode = SetMode,
				GetMode = function()
					return Mode
				end,
			}, Item, Label, Cleanup)
		end

		Tab.AddProgress = function(Value, Default)
			local Frame = Card(Page, 40)
			local Item = Register(Frame, Value, "Row")
			local Amount = 0

			local Label = Text(Frame, Value, Fonts.Medium, 14, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 5)
			Label.Size = UDim2.new(1, -70, 0, 20)

			local Percent = Text(Frame, "", Fonts.Regular, 12, Theme.Muted)
			Percent.Position = UDim2.new(1, -60, 0, 5)
			Percent.Size = UDim2.fromOffset(50, 20)
			Percent.TextXAlignment = Enum.TextXAlignment.Right

			local Track = Rect(Frame, Theme.Raised, UDim2.new(1, -20, 0, 3), UDim2.fromOffset(10, 30))
			Round(Track, 2)
			local Fill = Rect(Track, Theme.Accent, UDim2.fromScale(0, 1))
			Round(Fill, 2)

			local Set = function(NewAmount)
				Amount = math.clamp(NewAmount, 0, 100)
				Percent.Text = tostring(math.round(Amount)) .. "%"

				Tween(Fill, Motion.Smooth, { Size = UDim2.fromScale(Amount / 100, 1) })
			end

			local Get = function()
				return Amount
			end

			Set(Default or 0)

			return Extend({ Set = Set, Get = Get }, Item, Label)
		end

		Tab.AddColorPicker = function(Value, Default, Callback, UseAlpha, DefaultAlpha)
			local Frame, Label = Row(Page, Value)
			local Owner = Register(Frame, Value, "Row")
			local Current = typeof(Default) == "Color3" and Default or Color3.new(1, 1, 1)
			local Open = false
			local PanelHeight = 100
			UseAlpha = UseAlpha == true
			local Alpha = UseAlpha and math.clamp(tonumber(DefaultAlpha) or 1, 0, 1) or 1
			local PanelTotal = UseAlpha and 174 or 154
			local Hue, Saturation, Brightness = Current:ToHSV()

			Frame.ClipsDescendants = true

			local Toggle = Button(Frame, "", Theme.Raised)
			Toggle.BackgroundTransparency = 1
			Toggle.Size = UDim2.new(1, -136, 0, 36)

			local Checker = function(Parent, Columns, Rows)
				local Base = Instance.new("CanvasGroup", Parent)
				Base.BackgroundColor3 = Color3.fromRGB(61, 61, 64)
				Base.BorderSizePixel = 0
				Base.Size = UDim2.fromScale(1, 1)
				Round(Base, 4)

				for Column = 0, Columns - 1 do
					for Row = 0, Rows - 1 do
						if ((Column + Row) % 2 == 0) then
							Rect(Base, Color3.fromRGB(104, 104, 108), UDim2.fromScale(1 / Columns, 1 / Rows), UDim2.fromScale(Column / Columns, Row / Rows))
						end
					end
				end

				return Base
			end

			if (UseAlpha) then
				local Backdrop = Rect(Frame, Color3.fromRGB(61, 61, 64), UDim2.fromOffset(34, 22), UDim2.new(1, -44, 0, 7))
				Round(Backdrop, 4)

				Checker(Backdrop, 4, 2)
			end			local Swatch = Button(Frame, "", Current)
			Swatch.Position = UDim2.new(1, -44, 0, 7)
			Swatch.Size = UDim2.fromOffset(34, 22)

			local SwatchStroke = Stroke(Swatch, Theme.Border)

			local Hex = Instance.new("TextBox", Frame)
			Hex.Position = UDim2.new(1, -126, 0, 7)
			Hex.Size = UDim2.fromOffset(76, 22)
			Hex.BackgroundColor3 = Theme.Raised
			Hex.PlaceholderText = "#RRGGBB"
			Hex.PlaceholderColor3 = Theme.Muted
			Hex.ClearTextOnFocus = false
			Hex.ClipsDescendants = true

			Style(Hex, "", Fonts.Regular, 12, Theme.Text)

			local HexStroke = Stroke(Hex, Theme.Border)
			Round(Hex, 5)

			local Field = Rect(Frame, Color3.fromHSV(Hue, 1, 1), UDim2.new(1, -44, 0, PanelHeight), UDim2.fromOffset(10, 44))
			Round(Field, 6)
			Field.Active = true

			Stroke(Field, Theme.Border)

			local White = Rect(Field, Color3.new(1, 1, 1), UDim2.fromScale(1, 1))
			Round(White, 6)
			local WhiteFade = Instance.new("UIGradient", White)
			WhiteFade.Transparency = NumberSequence.new(0, 1)

			local Black = Rect(Field, Color3.new(0, 0, 0), UDim2.fromScale(1, 1))
			Round(Black, 6)
			local BlackFade = Instance.new("UIGradient", Black)
			BlackFade.Rotation = 90
			BlackFade.Transparency = NumberSequence.new(1, 0)

			local Cursor = Rect(Field, Color3.new(1, 1, 1), UDim2.fromOffset(10, 10), UDim2.fromScale(0, 0))
			Cursor.AnchorPoint = Vector2.new(0.5, 0.5)
			Cursor.BackgroundTransparency = 1
			Cursor.ZIndex = 3

			local CursorShape = Instance.new("UICorner", Cursor)
			CursorShape.CornerRadius = UDim.new(1, 0)

			local CursorRing = Stroke(Cursor, Color3.new(1, 1, 1))
			CursorRing.Thickness = 2

			local Strip = Rect(Frame, Color3.new(1, 1, 1), UDim2.new(0, 14, 0, PanelHeight), UDim2.new(1, -24, 0, 44))
			Round(Strip, 4)
			Strip.Active = true

			Stroke(Strip, Theme.Border)

			local Rainbow = Instance.new("UIGradient", Strip)
			Rainbow.Rotation = 90
			Rainbow.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
				ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
				ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
				ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
				ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
				ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
			})

			local Marker = Rect(Strip, Theme.Text, UDim2.new(1, 4, 0, 3), UDim2.fromScale(0.5, 0))
			Round(Marker, 2)
			Marker.AnchorPoint = Vector2.new(0.5, 0.5)
			Marker.ZIndex = 3

			Stroke(Marker, Theme.Background)

			local Ribbon = nil
			local Tint = nil
			local AlphaMarker = nil

			if (UseAlpha) then
				local Backdrop = Rect(Frame, Color3.fromRGB(61, 61, 64), UDim2.new(1, -20, 0, 12), UDim2.fromOffset(10, 44 + PanelHeight + 8))
				Round(Backdrop, 4)

				Checker(Backdrop, 28, 2)
				Stroke(Backdrop, Theme.Border)

				Ribbon = Rect(Backdrop, Current, UDim2.fromScale(1, 1))
				Round(Ribbon, 4)
				Ribbon.Active = true

				local Fade = Instance.new("UIGradient", Ribbon)
				Fade.Transparency = NumberSequence.new(1, 0)

				AlphaMarker = Rect(Ribbon, Theme.Text, UDim2.new(0, 3, 1, 4), UDim2.fromScale(Alpha, 0.5))
				Round(AlphaMarker, 2)
				AlphaMarker.AnchorPoint = Vector2.new(0.5, 0.5)
				AlphaMarker.ZIndex = 3

				Stroke(AlphaMarker, Theme.Background)
			end			local Paint = function()
				Field.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
				Cursor.Position = UDim2.fromScale(Saturation, 1 - Brightness)
				Marker.Position = UDim2.fromScale(0.5, Hue)
				Swatch.BackgroundTransparency = 1 - Alpha

				if (Ribbon) then
					Ribbon.BackgroundColor3 = Current
					AlphaMarker.Position = UDim2.fromScale(Alpha, 0.5)
				end
			end

			local Apply = function(Color)
				Current = Color
				Swatch.BackgroundColor3 = Color
				Hex.Text = "#" .. Color:ToHex()

				Paint()
			end

			local Fire = function()
				if (UseAlpha) then
					Run(Callback, Current, Alpha)
				else
					Run(Callback, Current)
				end
			end

			local Set = function(Color, Silent, NewAlpha)
				if (typeof(Color) ~= "Color3") then
					return
				end

				if (UseAlpha and type(NewAlpha) == "number") then
					Alpha = math.clamp(NewAlpha, 0, 1)
				end

				local NewHue, NewSaturation, NewBrightness = Color:ToHSV()

				if (NewSaturation > 0 and NewBrightness > 0) then
					Hue = NewHue
				end

				Saturation = NewSaturation
				Brightness = NewBrightness

				Apply(Color)

				if (not Silent) then
					Fire()
				end
			end

			local Get = function()
				return Current
			end

			local Commit = function()
				Apply(Color3.fromHSV(Hue, Saturation, Brightness))
				Fire()
			end

			local MoveField = function(Input)
				Saturation = math.clamp((Input.Position.X - Field.AbsolutePosition.X) / math.max(Field.AbsoluteSize.X, 1), 0, 1)
				Brightness = 1 - math.clamp((Input.Position.Y - Field.AbsolutePosition.Y) / math.max(Field.AbsoluteSize.Y, 1), 0, 1)

				Commit()
			end

			local MoveStrip = function(Input)
				Hue = math.clamp((Input.Position.Y - Strip.AbsolutePosition.Y) / math.max(Strip.AbsoluteSize.Y, 1), 0, 1)

				Commit()
			end

			local Grab = function(Target, Move)
				Connect(Target.InputBegan, function(Input)
					if (IsPress(Input) and not ActiveSlider and Open) then
						ActiveSlider = { Input = Input, Move = Move, Page = Page }
						Page.ScrollingEnabled = false

						Move(Input)
					end
				end)
			end

			Grab(Field, MoveField)
			Grab(Strip, MoveStrip)

			local SetAlpha = function(NewAlpha, Silent)
				if (not UseAlpha or type(NewAlpha) ~= "number") then
					return
				end

				Alpha = math.clamp(NewAlpha, 0, 1)

				Paint()

				if (not Silent) then
					Fire()
				end
			end

			if (Ribbon) then
				Grab(Ribbon, function(Input)
					SetAlpha(math.round(math.clamp((Input.Position.X - Ribbon.AbsolutePosition.X) / math.max(Ribbon.AbsoluteSize.X, 1), 0, 1) * 100) / 100)
				end)
			end

			local Close = nil

			local Fit = function()
				Tween(Frame, Motion.Smooth, { Size = UDim2.new(1, 0, 0, Open and PanelTotal or 36) })
			end

			Close = function()
				if (not Open) then
					return
				end

				Open = false

				if (ActivePopup == Close) then
					ActivePopup = nil
				end

				Fit()
			end

			local OpenPanel = function()
				ClosePopup()

				Open = true
				ActivePopup = Close

				Fit()

				task.delay(Motion.Smooth.Time, function()
					if (not Open or not Page.Parent) then
						return
					end

					local Overflow = Frame.AbsolutePosition.Y + Frame.AbsoluteSize.Y - Page.AbsolutePosition.Y - Page.AbsoluteSize.Y + 8 * Scale.Scale

					if (Overflow > 0) then
						Tween(Page, Motion.Smooth, { CanvasPosition = Vector2.new(0, Page.CanvasPosition.Y + Overflow / Scale.Scale) })
					end
				end)
			end

			local Flip = function()
				if (Open) then
					ClosePopup()
				else
					OpenPanel()
				end
			end

			Connect(Toggle.Activated, Flip)
			Connect(Swatch.Activated, Flip)

			Connect(Swatch.MouseEnter, function()
				Tween(SwatchStroke, Motion.Fast, { Color = Theme.Muted })
			end)

			Connect(Swatch.MouseLeave, function()
				Tween(SwatchStroke, Motion.Fast, { Color = Theme.Border })
			end)

			Connect(Hex.Focused, function()
				Tween(HexStroke, Motion.Fast, { Color = Theme.Accent })
			end)

			Connect(Hex.FocusLost, function()
				Tween(HexStroke, Motion.Fast, { Color = Theme.Border })

				local Typed = string.match(string.gsub(Hex.Text, "^%s*#?", ""), "^(%x%x%x%x%x%x)%s*$")

				if (Typed) then
					Set(Color3.fromHex(Typed))
				else
					Hex.Text = "#" .. Current:ToHex()
				end
			end)

			local Cleanup = function()
				if (ActivePopup == Close) then
					ActivePopup = nil
				end
			end

			Apply(Current)

			local Element = { Set = Set, Get = Get }

			if (UseAlpha) then
				Element.SetAlpha = SetAlpha
				Element.GetAlpha = function()
					return Alpha
				end
			end

			return Extend(Element, Owner, Label, Cleanup)
		end
		Tab.AddConfirmButton = function(Value, Callback)
			local Object = Button(Page, Value, Theme.Raised)
			Object.LayoutOrder = NextOrder()
			Object.Size = UDim2.new(1, 0, 0, 30)
			local Item = Register(Object, Value, "Button")

			local Armed = false
			local Token = 0

			Hover(Object, "Raised")

			local Reset = function()
				Armed = false
				Object.Text = Value
				Object.TextColor3 = Theme.Text
			end

			Connect(Object.Activated, function()
				Token = Token + 1

				if (Armed) then
					Reset()
					Run(Callback)

					return
				end

				Armed = true
				Object.Text = "Click again to confirm"
				Object.TextColor3 = Theme.Danger

				local ArmedAt = Token

				task.delay(2.5, function()
					if (ArmedAt == Token) then
						Reset()
					end
				end)
			end)

			local Element = Extend({
				Get = function()
					return Value
				end,
			}, Item, nil)

			Element.SetText = function(NewValue)
				Value = tostring(NewValue)
				Item.Text = Value

				if (not Armed) then
					Object.Text = Value
				end
			end

			Element.Set = Element.SetText

			return Element
		end

		local Entry = nil

		Tab.SetText = function(Value)
			Value = tostring(Value or "Tab")

			if (Value == Name) then
				return
			end

			local Candidate = Value
			local Count = 1

			while (TabNames[Candidate]) do
				Count = Count + 1
				Candidate = Value .. " " .. tostring(Count)
			end

			TabNames[Name] = nil
			Name = Candidate
			TabNames[Name] = true
			Caption.Text = Name
		end

		Tab.SetIcon = function(Value)
			Resolved = ResolveIcon(Value)

			ApplyIcon(Image, Resolved)

			Caption.Position = UDim2.fromOffset(Resolved and 30 or 10, 0)
			Caption.Size = UDim2.new(1, Resolved and -34 or -14, 1, 0)
		end

		Tab.SetVisible = function(State)
			if (Dead or not Entry) then
				return
			end

			Entry.Hidden = State == false
			TabButton.Visible = not Entry.Hidden and RefreshPage()

			if (Entry.Hidden and Current and Current.Page == Page) then
				for _, Other in ipairs(Tabs) do
					if (Other ~= Entry and not Other.Hidden) then
						Other.Select()

						break
					end
				end
			end
		end

		Tab.Destroy = function()
			if (Dead) then
				return
			end

			Dead = true

			ClosePopup()

			if (ActiveSlider and ActiveSlider.Page == Page) then
				ActiveSlider = nil
			end

			local Items = table.clone(Registry)

			table.clear(Registry)

			for _, Item in ipairs(Items) do
				Item.Dead = true

				for _, Clean in ipairs(Item.Cleanups) do
					pcall(Clean)
				end
			end

			if (Pulse) then
				Pulse:Disconnect()

				Pulse = nil
			end

			TabNames[Name] = nil

			local Index = table.find(Tabs, Entry)

			if (Index) then
				table.remove(Tabs, Index)
			end

			local WasCurrent = Current ~= nil and Current.Page == Page

			if (WasCurrent) then
				Current = nil
			end

			Page:Destroy()
			Loader:Destroy()
			TabButton:Destroy()

			if (WasCurrent) then
				for _, Other in ipairs(Tabs) do
					if (not Other.Hidden) then
						Other.Select()

						break
					end
				end
			end
		end

		Tab.Button = TabButton

		if (not HasUserTab) then
			Tab.Select()

			HasUserTab = InfoCreated
		end

		Connect(TabButton.Activated, Tab.Select)

		Connect(TabButton.MouseEnter, function()
			if (not Current or Current.Page ~= Page) then
				Tween(TabButton, Motion.Fast, { BackgroundTransparency = 0.9 })
				Tween(Caption, Motion.Fast, { TextColor3 = Theme.Text })
			end
		end)

		Connect(TabButton.MouseLeave, function()
			if (not Current or Current.Page ~= Page) then
				Tween(TabButton, Motion.Fast, { BackgroundTransparency = 1 })
				Tween(Caption, Motion.Fast, { TextColor3 = Theme.Muted })
			end
		end)

		Entry = { Select = Tab.Select, Button = TabButton, Refresh = RefreshPage, Hidden = false }

		table.insert(Tabs, Entry)

		return Tab
	end

	Connect(InputService.InputBegan, function(Input, Processed)
		if (Input.UserInputType ~= Enum.UserInputType.Keyboard or Confirming or Closing or not Ready or DialogCurrent ~= nil) then
			return
		end

		for _, Handler in ipairs(Keybinds) do
			Handler(Input, Processed)
		end
	end)

	Connect(InputService.InputChanged, function(Input)
		if (not ActiveSlider) then
			return
		end

		if (Input == ActiveSlider.Input or Input.UserInputType == Enum.UserInputType.MouseMovement) then
			ActiveSlider.Move(Input)
		end
	end)

	Connect(InputService.InputEnded, function(Input)
		if (ActiveSlider and IsPress(Input)) then
			ActiveSlider.Page.ScrollingEnabled = true
			ActiveSlider = nil
		end
	end)

	local Overlay = Instance.new("TextButton", Main)
	Round(Overlay, 10)
	Overlay.Name = "Confirm"
	Overlay.Size = UDim2.fromScale(1, 1)
	Overlay.BackgroundColor3 = Theme.Background
	Overlay.BackgroundTransparency = 1
	Overlay.BorderSizePixel = 0
	Overlay.AutoButtonColor = false
	Overlay.Text = ""
	Overlay.Visible = false
	Overlay.ZIndex = 10


	local Modal = Instance.new("CanvasGroup", Overlay)
	Modal.Size = UDim2.fromOffset(240, 100)
	Modal.Position = UDim2.fromScale(0.5, 0.5)
	Modal.AnchorPoint = Vector2.new(0.5, 0.5)
	Modal.BackgroundColor3 = Theme.Surface
	Modal.BorderSizePixel = 0
	Modal.GroupTransparency = 1
	Modal.Active = true
	Round(Modal, 8)


	local ModalStroke = Stroke(Modal, Theme.Border)
	ModalStroke.Transparency = 1

	local ModalScale = Instance.new("UIScale", Modal)
	ModalScale.Scale = 0.92

	local Question = Instance.new("TextLabel", Modal)
	Question.Position = UDim2.fromOffset(12, 12)
	Question.Size = UDim2.new(1, -24, 0, 30)
	Question.BackgroundTransparency = 1
	Question.TextWrapped = true

	Style(Question, "Close " .. Brand.Name .. "?", Fonts.Bold, 14, Theme.Text)

	local CreateModalButton = function(Text, Offset, Color)
		local Button = Instance.new("TextButton", Modal)
		Round(Button, 6)
		Button.Position = UDim2.fromOffset(Offset, 60)
		Button.Size = UDim2.fromOffset(102, 28)
		Button.BackgroundColor3 = Theme[Color]
		Button.AutoButtonColor = false

		Style(Button, Text, Fonts.Medium, 14, Theme.Text)
		Hover(Button, Color)

		return Button
	end

	local CancelButton = CreateModalButton("Cancel", 12, "Raised")
	local ConfirmButton = CreateModalButton("Close", 126, "Danger")

	local MinWidth = 380
	local MinHeight = 260
	local WinW = Width
	local WinH = Height
	local Home = Main.Position
	local Minimized = false
	local Maximized = false
	local FitScale = 1

	local MinimizeOffset = function()
		return UDim2.fromOffset(0, (WinH - BarHeight) / 2 * FitScale)
	end

	local ApplyLayout = function(Instant)
		local Viewport = Screen.AbsoluteSize

		if (Viewport.X <= 0 or Viewport.Y <= 0) then
			return
		end

		FitScale = math.min(1, (Viewport.X - 24) / WinW, (Viewport.Y - 24) / WinH)

		local Size = UDim2.fromOffset(WinW, WinH)
		local Position = Home

		if (Maximized) then
			Size = UDim2.fromOffset((Viewport.X - 48) / FitScale, (Viewport.Y - 48) / FitScale)
			Position = UDim2.fromScale(0.5, 0.5)
		elseif (Minimized) then
			Size = UDim2.fromOffset(WinW, BarHeight)
			Position = Home - MinimizeOffset()
		end

		if (Instant) then
			Main.Size = Size
			Main.Position = Position
			Scale.Scale = FitScale
		else
			Tween(Main, Motion.Smooth, { Size = Size, Position = Position })
			Tween(Scale, Motion.Smooth, { Scale = FitScale })
		end
	end

	local SetBodyVisible = function(Visible)
		Content.Visible = Visible
		Divider.Visible = Visible
	end

	local SetState = function(NewMinimized, NewMaximized)
		ClosePopup()

		Minimized = NewMinimized
		Maximized = NewMaximized
		Grip.Visible = not (NewMinimized or NewMaximized)

		if (not Minimized) then
			SetBodyVisible(true)
		end

		ApplyLayout()
		Tween(Blur, Motion.Smooth, { Size = (Minimized or not BlurEnabled) and 0 or BlurSize })

		if (Minimized) then
			task.delay(Motion.Smooth.Time, function()
				if (Minimized and Screen.Parent) then
					SetBodyVisible(false)
				end
			end)
		end
	end

	local ModalToken = 0

	local SetConfirm = function(Show)
		if (Closing or Confirming == Show) then
			return
		end

		Confirming = Show
		ModalToken = ModalToken + 1

		local Token = ModalToken

		if (Show and Minimized) then
			SetState(false, false)
		end

		Overlay.Visible = true

		local Info = Show and Motion.Smooth or Motion.Exit

		Tween(Overlay, Info, { BackgroundTransparency = Show and 0.4 or 1 })
		Tween(ModalStroke, Info, { Transparency = Show and 0 or 1 })
		Tween(ModalScale, Info, { Scale = Show and 1 or 0.92 })

		local Fade = Tween(Modal, Info, { GroupTransparency = Show and 0 or 1 })

		if (not Show) then
			Fade.Completed:Once(function()
				if (Token == ModalToken) then
					Overlay.Visible = false
				end
			end)
		end
	end

	local Close = function()
		if (Closing) then
			return
		end

		Closing = true

		Tween(Blur, Motion.Exit, { Size = 0 })

		Tween(Scale, Motion.Exit, { Scale = 0 }).Completed:Once(function()
			Screen:Destroy()
		end)
	end

	Connect(InputService.InputBegan, function(Input)
		if (Input.UserInputType ~= Enum.UserInputType.Keyboard or Closing or not Ready) then
			return
		end

		if (Input.KeyCode == Enum.KeyCode.Escape) then
			if (ActivePopup) then
				ClosePopup()
			elseif (Confirming) then
				SetConfirm(false)
			elseif (SearchBox:IsFocused()) then
				SearchBox.Text = ""
				SearchBox:ReleaseFocus()
			end
		elseif (Input.KeyCode == Enum.KeyCode.F and (InputService:IsKeyDown(Enum.KeyCode.LeftControl) or InputService:IsKeyDown(Enum.KeyCode.RightControl)) and Main.Visible and not Minimized and not Confirming) then
			task.defer(function()
				SearchBox:CaptureFocus()
			end)
		end
	end)

	Connect(CloseButton.Activated, function()
		SetConfirm(true)
	end)

	Connect(CancelButton.Activated, function()
		SetConfirm(false)
	end)

	Connect(ConfirmButton.Activated, function()
		if (Confirming) then
			Close()
		end
	end)

	Connect(MinimizeButton.Activated, function()
		if (not (Confirming or Closing)) then
			SetState(not Minimized, false)
		end
	end)

	Connect(MaximizeButton.Activated, function()
		if (not (Confirming or Closing)) then
			SetState(false, not Maximized)
		end
	end)

	local DragInput
	local DragStart
	local StartHome
	local DragMotion = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	Connect(DragArea.InputBegan, function(Input)
		if (DragInput or Confirming or Closing or Maximized) then
			return
		end

		if (
			Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			) then
			DragInput = Input
			DragStart = Input.Position
			StartHome = Home
		end
	end)

	Connect(InputService.InputChanged, function(Input)
		if (not DragInput or Confirming or Maximized) then
			return
		end

		local IsMouse = DragInput.UserInputType == Enum.UserInputType.MouseButton1
			and Input.UserInputType == Enum.UserInputType.MouseMovement

		if (not (IsMouse or Input == DragInput)) then
			return
		end

		local Delta = Input.Position - DragStart
		local Viewport = Screen.AbsoluteSize
		local BaseX = StartHome.X.Scale * Viewport.X + StartHome.X.Offset
		local BaseY = StartHome.Y.Scale * Viewport.Y + StartHome.Y.Offset
		local Half = WinH / 2 * FitScale
		local X = math.clamp(BaseX + Delta.X, 40, math.max(40, Viewport.X - 40))
		local Y = math.clamp(BaseY + Delta.Y, Half, math.max(Half, Viewport.Y + Half - BarHeight * FitScale))

		Home = UDim2.new(0.5, X - Viewport.X / 2, 0.5, Y - Viewport.Y / 2)

		Tween(Main, DragMotion, { Position = Minimized and Home - MinimizeOffset() or Home })
	end)

	Connect(InputService.InputEnded, function(Input)
		if (not DragInput) then
			return
		end

		if (Input == DragInput or Input.UserInputType == Enum.UserInputType.MouseButton1) then
			DragInput = nil
		end
	end)

	local ResizeInput = nil
	local ResizeStart = nil
	local ResizeBase = nil
	local ResizeSize = nil

	Connect(Grip.InputBegan, function(Input)
		if (ResizeInput or Confirming or Closing or Minimized or Maximized or not IsPress(Input)) then
			return
		end

		ClosePopup()

		ResizeInput = Input
		ResizeStart = Input.Position
		ResizeBase = Home
		ResizeSize = Vector2.new(WinW, WinH)
	end)

	Connect(InputService.InputChanged, function(Input)
		if (not ResizeInput) then
			return
		end

		local IsMouse = ResizeInput.UserInputType == Enum.UserInputType.MouseButton1
			and Input.UserInputType == Enum.UserInputType.MouseMovement

		if (not (IsMouse or Input == ResizeInput)) then
			return
		end

		local Viewport = Screen.AbsoluteSize
		local Delta = (Input.Position - ResizeStart) / FitScale
		local NewWidth = math.clamp(ResizeSize.X + Delta.X, MinWidth, math.max(MinWidth, (Viewport.X - 24) / FitScale))
		local NewHeight = math.clamp(ResizeSize.Y + Delta.Y, MinHeight, math.max(MinHeight, (Viewport.Y - 24) / FitScale))

		WinW = NewWidth
		WinH = NewHeight
		Home = UDim2.new(
			ResizeBase.X.Scale,
			ResizeBase.X.Offset + (WinW - ResizeSize.X) * FitScale / 2,
			ResizeBase.Y.Scale,
			ResizeBase.Y.Offset + (WinH - ResizeSize.Y) * FitScale / 2
		)

		ApplyLayout(true)
	end)

	Connect(InputService.InputEnded, function(Input)
		if (ResizeInput and (Input == ResizeInput or Input.UserInputType == Enum.UserInputType.MouseButton1)) then
			ResizeInput = nil
		end
	end)

	Connect(Screen:GetPropertyChangedSignal("AbsoluteSize"), function()
		if (not Closing) then
			ApplyLayout(true)
		end
	end)

	Connect(Screen.Destroying, function()
		if (Shared.__Mx64Session == Session) then
			Shared.__Mx64Session = nil
		end

		SaveConfig()
		Closed = true
		Cleaner:Clean()
		Blur:Destroy()

		for _, Callback in ipairs(CloseCallbacks) do
			Run(Callback)
		end

		table.clear(CloseCallbacks)
	end)

	ApplyLayout(true)

	Main.Visible = false

	local Splash = Instance.new("CanvasGroup", Screen)
	Round(Splash, 10)
	Splash.Name = "Splash"
	Splash.Size = UDim2.fromOffset(260, 140)
	Splash.Position = UDim2.new(0.5, 0, 0.5, 10)
	Splash.AnchorPoint = Vector2.new(0.5, 0.5)
	Splash.BackgroundColor3 = Theme.Background
	Splash.BackgroundTransparency = 0.18
	Splash.BorderSizePixel = 0
	Splash.GroupTransparency = 1

	Stroke(Splash, Theme.Border).Transparency = 0.5

	local SplashText = function(Value, FontFace, Size, Color, Position)
		local Label = Instance.new("TextLabel", Splash)
		Label.Position = Position
		Label.Size = UDim2.new(1, -32, 0, 22)
		Label.BackgroundTransparency = 1
		Label.TextXAlignment = Enum.TextXAlignment.Center
		Label.RichText = true

		Style(Label, Value, FontFace, Size, Color)

		return Label
	end

	SplashText(BrandMarkup(false), Fonts.Bold, 22, Theme.Text, UDim2.fromOffset(16, 28))

	local Status = SplashText("", Fonts.Regular, 12, Theme.Muted, UDim2.fromOffset(16, 58))

	local SplashTrack = Rect(Splash, Theme.Raised, UDim2.new(1, -48, 0, 4), UDim2.fromOffset(24, 96))
	Round(SplashTrack, 2)

	local SplashFill = Rect(SplashTrack, Theme.Accent, UDim2.fromScale(0, 1))
	Round(SplashFill, 2)

	local SplashPercent = SplashText("0%", Fonts.Regular, 11, Theme.Muted, UDim2.fromOffset(16, 104))

	local WaitUntil = function(Check, Timeout)
		local Deadline = os.clock() + Timeout

		while (not Check() and os.clock() < Deadline and Screen.Parent) do
			task.wait(0.1)
		end
	end

	local Steps = {
		{ "Waiting for the game", function()
			if (not Game:IsLoaded()) then
				Game.Loaded:Wait()
			end
		end },
		{ "Waiting for your character", function()
			WaitUntil(function()
				local Character = Player.Character

				return Character ~= nil
					and Character:FindFirstChild("HumanoidRootPart") ~= nil
					and Character:FindFirstChildOfClass("Humanoid") ~= nil
			end, 15)
		end },
		{ "Preparing the interface", function()
			task.wait(0.25)
		end },
	}

	local AskKey = function(System)
		local Hidden = {}

		for _, Child in ipairs(Splash:GetChildren()) do
			if (Child:IsA("GuiObject") and Child.Visible) then
				Child.Visible = false
				table.insert(Hidden, Child)
			end
		end

		local HasLink = typeof(System.GetKey) == "function"
		local CanPaste = type(getclipboard) == "function"
		local PanelWidth = 360
		local FieldY = 108
		local FeedbackY = FieldY + 42
		local ButtonsY = FeedbackY + 26
		local FooterY = ButtonsY + 44
		local PanelHeight = System.Remember and (FooterY + 26) or (ButtonsY + 48)

		Tween(Splash, Motion.Smooth, { Size = UDim2.fromOffset(PanelWidth, PanelHeight) })

		local Panel = Rect(Splash, Theme.Background, UDim2.fromScale(1, 1))
		Panel.BackgroundTransparency = 1

		local Border = Stroke(Splash, Theme.Border)
		Splash.BackgroundTransparency = 0.2

		local SplashScale = Instance.new("UIScale", Splash)
		local Viewport = Screen.AbsoluteSize
		SplashScale.Scale = math.min(1, (Viewport.X - 24) / PanelWidth, (Viewport.Y - 24) / PanelHeight)

		local Sheen = Rect(Panel, Color3.new(1, 1, 1), UDim2.new(1, 0, 0, 1))
		Sheen.BackgroundTransparency = 0.86

		Rect(Panel, Theme.Border, UDim2.new(1, 0, 0, 1), UDim2.fromOffset(0, BarHeight - 1))

		local Logo = Text(Panel, LogoMarkup(), Fonts.Bold, 17, Theme.Text)
		Logo.Position = UDim2.fromOffset(10, 0)
		Logo.Size = UDim2.fromOffset(28, BarHeight)
		Logo.TextXAlignment = Enum.TextXAlignment.Center
		Logo.RichText = true

		Rect(Panel, Theme.Border, UDim2.fromOffset(1, 12), UDim2.fromOffset(44, 8))

		local Heading = Text(Panel, BrandMarkup(true), Fonts.Bold, 14, Theme.Text)
		Heading.Position = UDim2.fromOffset(54, 0)
		Heading.Size = UDim2.new(1, -150, 0, BarHeight)
		Heading.RichText = true

		local Badge = Text(Panel, "LOCKED", Fonts.Medium, 11, Theme.Muted)
		Badge.Position = UDim2.new(1, -96, 0, 0)
		Badge.Size = UDim2.fromOffset(60, BarHeight)
		Badge.TextXAlignment = Enum.TextXAlignment.Right

		local Cancel = CreateControl("Cancel", 28, "Close", "Danger", Panel)

		local Title = Text(Panel, tostring(System.Title or "Access key"), Fonts.Bold, 16, Theme.Text)
		Title.Position = UDim2.fromOffset(16, 44)
		Title.Size = UDim2.new(1, -32, 0, 22)

		local Subtitle = Text(Panel, System.Note or "Enter your access key to continue", Fonts.Regular, 12, Theme.Muted)
		Subtitle.Position = UDim2.fromOffset(16, 68)
		Subtitle.Size = UDim2.new(1, -32, 0, 30)
		Subtitle.TextWrapped = true
		Subtitle.TextYAlignment = Enum.TextYAlignment.Top

		local Field = Rect(Panel, Theme.Surface, UDim2.new(1, -32, 0, 36), UDim2.fromOffset(16, FieldY))
		Field.BackgroundTransparency = 0.3
		Round(Field, 6)

		local FieldStroke = Stroke(Field, Theme.Border)

		local Prefix = Text(Field, "KEY", Fonts.Bold, 10, Theme.Muted)
		Prefix.Position = UDim2.fromOffset(10, 0)
		Prefix.Size = UDim2.fromOffset(28, 36)

		Rect(Field, Theme.Border, UDim2.fromOffset(1, 16), UDim2.fromOffset(40, 10))

		local Box = Instance.new("TextBox", Field)
		Box.Position = UDim2.fromOffset(50, 0)
		Box.Size = UDim2.new(1, -108, 1, 0)
		Box.BackgroundTransparency = 1
		Box.PlaceholderText = "Paste your key"
		Box.PlaceholderColor3 = Theme.Muted
		Box.ClearTextOnFocus = false
		Box.ClipsDescendants = true
		Box.TextXAlignment = Enum.TextXAlignment.Left

		Style(Box, "", Fonts.Regular, 12, Theme.Text)

		local Side = Button(Field, "", Theme.Raised)
		Side.Position = UDim2.new(1, -52, 0, 6)
		Side.Size = UDim2.fromOffset(46, 24)
		Side.Visible = CanPaste

		Hover(Side, "Raised")

		local Pip = Rect(Panel, Theme.Muted, UDim2.fromOffset(6, 6), UDim2.fromOffset(18, FeedbackY + 5))
		Pip.Visible = false

		local Feedback = Text(Panel, "", Fonts.Regular, 11, Theme.Muted)
		Feedback.Position = UDim2.fromOffset(30, FeedbackY)
		Feedback.Size = UDim2.new(1, -46, 0, 16)
		Feedback.TextTruncate = Enum.TextTruncate.AtEnd

		local Action = function(Value, Position, Size, Color)
			local Object = Button(Panel, Value, Theme[Color])
			Object.Position = Position
			Object.Size = Size
			Object.TextSize = 13

			Hover(Object, Color)

			return Object
		end

		local Submit = nil
		local Link = nil

		if (HasLink) then
			Link = Action("Get a key", UDim2.fromOffset(16, ButtonsY), UDim2.fromOffset(110, 32), "Raised")
			Submit = Action("Unlock", UDim2.fromOffset(134, ButtonsY), UDim2.new(1, -150, 0, 32), "Accent")
		else
			Submit = Action("Unlock", UDim2.fromOffset(16, ButtonsY), UDim2.new(1, -32, 0, 32), "Accent")
		end

		if (System.Remember) then
			local Footer = Text(Panel, "Your key is remembered on this device", Fonts.Regular, 11, Theme.Muted)
			Footer.Position = UDim2.fromOffset(16, FooterY)
			Footer.Size = UDim2.new(1, -32, 0, 14)
			Footer.TextTransparency = 0.25
		end

		local Accepted = false
		local Busy = false
		local Attempt = 0

		local SyncSide = function()
			if (Busy) then
				Side.Visible = false
			elseif (Box.Text ~= "") then
				Side.Text = "Clear"
				Side.Visible = true
			elseif (CanPaste) then
				Side.Text = "Paste"
				Side.Visible = true
			else
				Side.Visible = false
			end
		end

		SyncSide()

		local Show = function(Message, Color, StrokeColor)
			Feedback.Text = Message
			Feedback.TextColor3 = Color
			Pip.BackgroundColor3 = Color
			Pip.Visible = Message ~= ""

			Tween(FieldStroke, Motion.Fast, { Color = StrokeColor })
		end

		local Shake = function()
			task.spawn(function()
				for _, X in ipairs({ 23, 10, 20, 13, 16 }) do
					if (not Field.Parent) then
						return
					end

					Tween(Field, TweenInfo.new(0.05), { Position = UDim2.fromOffset(X, FieldY) }).Completed:Wait()
				end
			end)
		end

		local Trim = function(Value)
			return (string.match(tostring(Value), "^%s*(.-)%s*$"))
		end

		local Fetch = function(Url)
			local Done = false
			local Success = false
			local Body = nil

			local Thread = task.spawn(function()
				Success, Body = pcall(function()
					return game:HttpGet(Url)
				end)
				Done = true
			end)

			local Deadline = os.clock() + (System.Timeout or 10)

			while (not Done and os.clock() < Deadline and Screen.Parent) do
				task.wait(0.1)
			end

			if (not Done) then
				pcall(task.cancel, Thread)

				return false, nil
			end

			return Success and type(Body) == "string", Body
		end

		local Decode = function(Body)
			local Success, Data = pcall(function()
				return HttpService:JSONDecode(Body)
			end)

			if (Success) then
				return Data
			end

			return nil
		end

		local CheckUrl = function(Key)
			local IsApi = string.find(System.Url, "{Key}", 1, true) ~= nil
			local Url = string.gsub(System.Url, "{Key}", function()
				return HttpService:UrlEncode(Key)
			end)

			local Reached, Body = Fetch(Url)

			if (not Reached) then
				return false, false
			end

			local Data = Decode(Body)

			if (IsApi) then
				if (type(Data) == "table") then
					return Data.valid == true or Data.Valid == true, true
				end

				local Answer = string.lower(Trim(Body))

				return Answer == "true" or Answer == "valid", true
			end

			local Entries = type(Data) == "table" and Data or string.split(Body, "\n")

			for _, Entry in pairs(Entries) do
				if ((type(Entry) == "string" or type(Entry) == "number") and Trim(Entry) == Key) then
					return true, true
				end
			end

			return false, true
		end

		local IsValid = function(Key)
			if (System.Validate) then
				local Success, Result = pcall(System.Validate, Key)

				return Success and Result == true, Success
			end

			if ((System.Key ~= nil and Key == System.Key) or table.find(System.Keys or {}, Key)) then
				return true, true
			end

			if (type(System.Url) == "string") then
				return CheckUrl(Key)
			end

			return false, true
		end

		local Try = function()
			if (Busy or Accepted) then
				return
			end

			local Key = string.match(Box.Text, "^%s*(.-)%s*$")

			if (Key == "") then
				Show("Please enter a key", Theme.Danger, Theme.Danger)
				Shake()

				return
			end

			Busy = true
			Attempt = Attempt + 1
			Box.TextEditable = false

			SyncSide()
			Show("", Theme.Muted, Theme.Muted)

			local Current = Attempt

			task.spawn(function()
				local Dots = 0

				while (Busy and not Accepted and Current == Attempt and Submit.Parent) do
					Dots = Dots % 3 + 1
					Submit.Text = "Checking" .. string.rep(".", Dots)
					task.wait(0.3)
				end
			end)

			local Valid, Reached = IsValid(Key)

			if (not Screen.Parent) then
				return
			end

			Attempt = Attempt + 1

			if (Valid) then
				if (System.Remember) then
					WriteFile(KeyPath, Key)
				end

				Submit.Text = "Unlocked"
				Badge.Text = "OPEN"
				Badge.TextColor3 = Theme.Success

				Show("Key accepted", Theme.Success, Theme.Success)
				task.wait(0.7)

				Accepted = true

				return
			end

			if (Reached and System.Remember and ReadFile(KeyPath) == Key) then
				WriteFile(KeyPath, "")
			end

			Submit.Text = "Unlock"
			Box.TextEditable = true
			Busy = false

			SyncSide()
			Show(Reached and "Invalid key, try again" or "Couldn't verify the key, try again later", Theme.Danger, Theme.Danger)
			Shake()
		end

		Connect(Submit.Activated, Try)

		Connect(Box.FocusLost, function(EnterPressed)
			if (EnterPressed) then
				Try()
			elseif (not Busy and not Accepted) then
				Tween(FieldStroke, Motion.Fast, { Color = Theme.Border })
			end
		end)

		Connect(Box.Focused, function()
			if (not Busy and not Accepted) then
				Show("", Theme.Muted, Theme.Accent)
			end
		end)

		Connect(Box:GetPropertyChangedSignal("Text"), SyncSide)

		Connect(Side.Activated, function()
			if (Busy or Accepted) then
				return
			end

			if (Box.Text ~= "") then
				Box.Text = ""

				return
			end

			local Success, Clip = pcall(getclipboard)

			if (Success and type(Clip) == "string") then
				Box.Text = Trim(Clip)
			end
		end)

		if (Link) then
			local Opening = false

			Connect(Link.Activated, function()
				if (Opening or Busy) then
					return
				end

				Opening = true

				local Success, Message = pcall(System.GetKey)

				if (not Busy and Feedback.Parent) then
					if (Success) then
						Show(type(Message) == "string" and Message or "Done", Theme.Muted, Theme.Border)
					else
						Show("Couldn't get the link", Theme.Danger, Theme.Border)
					end
				end

				Opening = false
			end)
		end

		Connect(Cancel.Activated, function()
			Screen:Destroy()
		end)

		Connect(InputService.InputBegan, function(Input)
			if (Input.KeyCode ~= Enum.KeyCode.Escape or Accepted or Busy) then
				return
			end

			if (Box:IsFocused()) then
				Box:ReleaseFocus()
			elseif (Panel.Parent) then
				Screen:Destroy()
			end
		end)

		local Remembered = System.Remember and ReadFile(KeyPath) or nil

		if (type(Remembered) == "string" and Remembered ~= "") then
			Box.Text = Remembered
			task.spawn(Try)
		end

		while (not Accepted and Screen.Parent) do
			task.wait(0.1)
		end

		if (not Screen.Parent) then
			return false
		end

		Panel:Destroy()
		Border:Destroy()
		Splash.BackgroundTransparency = 0.18
		SplashScale:Destroy()

		for _, Child in ipairs(Hidden) do
			Child.Visible = true
		end

		Tween(Splash, Motion.Smooth, { Size = UDim2.fromOffset(260, 140) })

		return true
	end

	task.spawn(function()
		Tween(Splash, Motion.Smooth, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })

		for Index, Step in ipairs(Steps) do
			if (not Screen.Parent or Closing) then
				return
			end

			Status.Text = Step[1]
			Step[2]()

			SplashPercent.Text = tostring(math.floor(Index / #Steps * 100 + 0.5)) .. "%"

			Tween(SplashFill, Motion.Smooth, { Size = UDim2.fromScale(Index / #Steps, 1) }).Completed:Wait()
		end

		if (not Screen.Parent or Closing) then
			return
		end

		if (Options.KeySystem and not AskKey(Options.KeySystem)) then
			return
		end

		Status.Text = "Ready"

		task.wait(0.25)

		Tween(Splash, Motion.Exit, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, -10) }).Completed:Wait()

		if (not Screen.Parent or Closing) then
			return
		end

		Splash:Destroy()

		Ready = true

		for _, Load in ipairs(Pending) do
			task.spawn(Load)
		end

		table.clear(Pending)

		if (ConfigEnabled) then
			task.spawn(function()
				while (Screen.Parent) do
					task.wait(1)

					if (Screen.Parent) then
						SaveConfig()
					end
				end
			end)
		end

		Main.Visible = true

		Tween(Blur, Motion.Smooth, { Size = BlurEnabled and BlurSize or 0 })
		Scale.Scale = FitScale * 0.94
		Tween(Scale, Motion.Spring, { Scale = FitScale })
	end)

	local Toasts = Instance.new("Frame", Screen)

	Toasts.Position = UDim2.new(1, -252, 0, 12)
	Toasts.Size = UDim2.new(0, 240, 1, -24)
	Toasts.BackgroundTransparency = 1

	local ToastLayout = Instance.new("UIListLayout", Toasts)

	ToastLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	ToastLayout.Padding = UDim.new(0, 6)

	local ActiveToasts = {}

	local Notify = function(Title, Message, Duration, Type, Actions, Icon, Rich)
		if (Closing) then
			return
		end

		local Colors = { Success = Theme.Success, Error = Theme.Error, Warning = Theme.Danger }
		local HasActions = type(Actions) == "table" and #Actions > 0
		local Slot = Instance.new("Frame", Toasts)

		Slot.LayoutOrder = NextOrder()
		Slot.Size = UDim2.new(1, 0, 0, 54)
		Slot.BackgroundTransparency = 1

		local Toast = Instance.new("CanvasGroup", Slot)

		Toast.Size = UDim2.fromScale(1, 1)
		Toast.Position = UDim2.fromScale(1.1, 0)
		Toast.BackgroundColor3 = Theme.Background
		Toast.BackgroundTransparency = 0.25
		Toast.BorderSizePixel = 0
		Round(Toast, 8)

		Rect(Toast, Colors[Type] or Theme.Accent, UDim2.new(0, 2, 1, 0))

		local Heading = Text(Toast, Title, Fonts.Bold, 13, Theme.Text)

		Heading.Position = UDim2.fromOffset(12, 8)
		Heading.Size = UDim2.new(1, -20, 0, 18)
		Heading.TextTruncate = Enum.TextTruncate.AtEnd

		local Resolved = ResolveIcon(Icon)

		if (Resolved) then
			local Image = Instance.new("ImageLabel", Toast)
			Image.BackgroundTransparency = 1
			Image.Position = UDim2.fromOffset(12, 10)
			Image.Size = UDim2.fromOffset(14, 14)
			Image.ImageColor3 = Colors[Type] or Theme.Accent

			ApplyIcon(Image, Resolved)

			Heading.Position = UDim2.fromOffset(32, 8)
			Heading.Size = UDim2.new(1, -40, 0, 18)
		end

		local Body = Text(Toast, Message, Fonts.Regular, 12, Theme.Muted)

		Body.Position = UDim2.fromOffset(12, 28)
		Body.Size = UDim2.new(1, -20, 0, 300)
		Body.TextWrapped = true
		Body.TextYAlignment = Enum.TextYAlignment.Top

		if (Rich) then
			Body.RichText = true
			Body.Text = Markdown(Message)
		end

		local ActionRow = nil
		local ActionButtons = {}

		if HasActions then
			ActionRow = Instance.new("Frame", Toast)
			ActionRow.BackgroundTransparency = 1
			ActionRow.Size = UDim2.new(1, -24, 0, 26)
			ActionRow.Position = UDim2.fromOffset(12, 0)

			local Layout = Instance.new("UIListLayout", ActionRow)
			Layout.FillDirection = Enum.FillDirection.Horizontal
			Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			Layout.Padding = UDim.new(0, 6)
			Layout.SortOrder = Enum.SortOrder.LayoutOrder
		end

		local Resize = function()
			local BodyH = math.max(Body.TextBounds.Y, 16)
			local Extra = HasActions and 34 or 0
			Slot.Size = UDim2.new(1, 0, 0, math.max(54, 38 + BodyH + Extra))
			if ActionRow then
				ActionRow.Position = UDim2.fromOffset(12, 28 + BodyH + 4)
			end
		end

		Body:GetPropertyChangedSignal("TextBounds"):Connect(Resize)
		Resize()

		local Dismissed = false

		local Dismiss = function()
			if (Dismissed or not Slot.Parent) then
				return
			end

			Dismissed = true

			Tween(Toast, Motion.Exit, { Position = UDim2.fromScale(1.1, 0), GroupTransparency = 1 }).Completed:Once(function()
				Slot:Destroy()
			end)
		end

		if HasActions then
			for Index, Action in ipairs(Actions) do
				local Label = type(Action) == "table" and (Action.Text or Action.Title or "Action") or tostring(Action)
				local Callback = type(Action) == "table" and Action.Callback or nil
				local ColorKey = type(Action) == "table" and (Action.Type or Action.Color) or nil
				local Bg = (ColorKey and Colors[ColorKey]) or Theme.Raised

				local Btn = Button(ActionRow, Label, Bg)
				Btn.Size = UDim2.fromOffset(math.max(56, #Label * 7 + 16), 24)
				Btn.LayoutOrder = Index
				Btn.ZIndex = 6
				Hover(Btn, (ColorKey and Colors[ColorKey]) and ColorKey or "Raised")

				Connect(Btn.Activated, function()
					Dismiss()
					if Callback then
						Run(Callback)
					end
				end)

				table.insert(ActionButtons, Btn)
			end
		else
			local Hit = Button(Toast, "", Theme.Background)
			Hit.Size = UDim2.fromScale(1, 1)
			Hit.BackgroundTransparency = 1
			Hit.ZIndex = 5
			Hit.Activated:Connect(Dismiss)
		end

		table.insert(ActiveToasts, { Slot = Slot, Dismiss = Dismiss })

		local Alive = {}

		for _, Entry in ipairs(ActiveToasts) do
			if (Entry.Slot.Parent) then
				table.insert(Alive, Entry)
			end
		end

		ActiveToasts = Alive

		while (#ActiveToasts > 4) do
			table.remove(ActiveToasts, 1).Dismiss()
		end

		local Bar = Rect(Toast, Colors[Type] or Theme.Accent, UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -2))

		Bar.BackgroundTransparency = 0.45

		local Life = Duration or (HasActions and 8 or 3)

		Tween(Bar, TweenInfo.new(Life, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
		Tween(Toast, Motion.Smooth, { Position = UDim2.new() })

		task.delay(Life, Dismiss)
	end

	local DialogQueue = {}
	local NextDialog = nil

	NextDialog = function()
		if (DialogCurrent or Closing or not Screen.Parent) then
			return
		end

		local Job = table.remove(DialogQueue, 1)

		if (not Job) then
			return
		end

		local Props = Job.Props
		local Local = Janitor.New()
		local Specs = {}

		if (type(Props.Buttons) == "table") then
			for Index, Entry in ipairs(Props.Buttons) do
				if (Index <= 3) then
					table.insert(Specs, type(Entry) == "table" and Entry or { Text = tostring(Entry) })
				end
			end
		end

		if (#Specs == 0) then
			Specs[1] = { Text = "OK" }
		end

		local Count = #Specs
		local Tone = Props.Type == "Danger" and "Danger" or "Accent"
		local Dismissable = Props.Dismissable ~= false
		local Width = 300

		ClosePopup()

		local Overlay = Instance.new("TextButton", Screen)
		Overlay.Name = "Dialog"
		Overlay.Size = UDim2.fromScale(1, 1)
		Overlay.BackgroundColor3 = Theme.Background
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.AutoButtonColor = false
		Overlay.Text = ""
		Overlay.ZIndex = 30

		local Modal = Instance.new("CanvasGroup", Overlay)
		Modal.Name = "Modal"
		Modal.AnchorPoint = Vector2.new(0.5, 0.5)
		Modal.Position = UDim2.fromScale(0.5, 0.5)
		Modal.Size = UDim2.fromOffset(Width, 0)
		Modal.AutomaticSize = Enum.AutomaticSize.Y
		Modal.BackgroundColor3 = Theme.Surface
		Modal.BorderSizePixel = 0
		Modal.GroupTransparency = 1
		Modal.Active = true
		Round(Modal, 10)

		local ModalStroke = Stroke(Modal, Theme.Border)
		ModalStroke.Transparency = 1

		local ModalScale = Instance.new("UIScale", Modal)
		ModalScale.Scale = 0.92

		local Fit = math.min(1, (Screen.AbsoluteSize.X - 24) / Width)

		local Bar = Rect(Modal, Theme[Tone], UDim2.new(1, 0, 0, 2))
		Bar.ZIndex = 2

		local Holder = Instance.new("Frame", Modal)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.Size = UDim2.new(1, 0, 0, 0)
		Holder.AutomaticSize = Enum.AutomaticSize.Y

		List(Holder, 10, 16)

		local Heading = Text(Holder, tostring(Props.Title or Brand.Name), Fonts.Bold, 14, Theme.Text)
		Heading.LayoutOrder = 1
		Heading.Size = UDim2.new(1, 0, 0, 0)
		Heading.AutomaticSize = Enum.AutomaticSize.Y
		Heading.TextWrapped = true

		if (Props.Text ~= nil and tostring(Props.Text) ~= "") then
			local Body = Text(Holder, tostring(Props.Text), Fonts.Regular, 12, Theme.Muted)
			Body.RichText = Props.Markdown == true
			Body.Text = Props.Markdown and Markdown(Props.Text) or tostring(Props.Text)
			Body.LayoutOrder = 2
			Body.Size = UDim2.new(1, 0, 0, 0)
			Body.AutomaticSize = Enum.AutomaticSize.Y
			Body.TextWrapped = true
		end

		local Actions = Instance.new("Frame", Holder)
		Actions.BackgroundTransparency = 1
		Actions.BorderSizePixel = 0
		Actions.LayoutOrder = 3
		Actions.Size = UDim2.new(1, 0, 0, 30)

		local Layout = Instance.new("UIListLayout", Actions)
		Layout.FillDirection = Enum.FillDirection.Horizontal
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Padding = UDim.new(0, 8)

		local Done = false

		local Close = function(Index)
			if (Done) then
				return
			end

			Done = true
			DialogCurrent = nil

			Local:Clean()

			Tween(Overlay, Motion.Exit, { BackgroundTransparency = 1 })
			Tween(ModalStroke, Motion.Exit, { Transparency = 1 })
			Tween(ModalScale, Motion.Exit, { Scale = 0.92 })

			Tween(Modal, Motion.Exit, { GroupTransparency = 1 }).Completed:Once(function()
				Overlay:Destroy()
				NextDialog()
			end)

			local Spec = Index and Specs[Index] or nil

			if (Spec and Spec.Callback) then
				Run(Spec.Callback)
			end

			if (Props.Callback) then
				Run(Props.Callback, Index, Spec and tostring(Spec.Text) or nil)
			end
		end

		for Index, Spec in ipairs(Specs) do
			local Key = "Raised"

			if (Spec.Type == "Danger" or Spec.Type == "Accent" or Spec.Type == "Raised") then
				Key = Spec.Type
			elseif (Count == 1 or Index == Count) then
				Key = Tone
			end

			local Choice = Button(Actions, tostring(Spec.Text or "OK"), Theme[Key])
			Choice.LayoutOrder = Index
			Choice.Size = UDim2.new(1 / Count, -8 * (Count - 1) / Count, 1, 0)

			Local:Connect(Choice.MouseEnter, function()
				Tween(Choice, Motion.Fast, { BackgroundColor3 = Theme[Key]:Lerp(Color3.new(1, 1, 1), 0.1) })
			end)

			Local:Connect(Choice.MouseLeave, function()
				Tween(Choice, Motion.Fast, { BackgroundColor3 = Theme[Key] })
			end)

			Local:Connect(Choice.Activated, function()
				Close(Index)
			end)
		end

		Local:Connect(Overlay.Activated, function()
			if (Dismissable) then
				Close(nil)
			end
		end)

		Job.Close = Close
		Job.Dismissable = Dismissable
		DialogCurrent = Job

		Tween(Overlay, Motion.Smooth, { BackgroundTransparency = 0.4 })
		Tween(ModalStroke, Motion.Smooth, { Transparency = 0 })
		Tween(ModalScale, Motion.Spring, { Scale = Fit })
		Tween(Modal, Motion.Smooth, { GroupTransparency = 0 })
	end

	Connect(InputService.InputBegan, function(Input)
		if (Input.KeyCode == Enum.KeyCode.Escape and DialogCurrent and DialogCurrent.Dismissable and DialogCurrent.Close) then
			DialogCurrent.Close(nil)
		end
	end)

	local SetVisible = function(Visible)
		if (Closing or Confirming or not Ready) then
			return
		end

		ClosePopup()

		DragInput = nil
		Main.Visible = Visible

		Tween(Blur, Motion.Fast, { Size = (Visible and BlurEnabled and not Minimized) and BlurSize or 0 })
	end

	local ApplySearch = function()
		SearchQuery = string.lower(string.match(SearchBox.Text, "^%s*(.-)%s*$"))

		local First = nil
		local CurrentFound = false

		for _, Entry in ipairs(Tabs) do
			local Found = Entry.Refresh() and not Entry.Hidden

			Entry.Button.Visible = Found

			if (Found and not First) then
				First = Entry
			end

			if (Found and Current and Current.Button == Entry.Button) then
				CurrentFound = true
			end
		end

		if (SearchQuery ~= "" and not CurrentFound and First) then
			First.Select()
		end
	end

	Connect(SearchBox:GetPropertyChangedSignal("Text"), ApplySearch)

	Connect(SearchBox.Focused, function()
		Tween(SearchStroke, Motion.Fast, { Color = Theme.Accent })
	end)

	Connect(SearchBox.FocusLost, function()
		Tween(SearchStroke, Motion.Fast, { Color = Theme.Border })
	end)

	local Info = AddTab("Info")
	Info.Button.LayoutOrder = 1000000
	InfoCreated = true

	local LatestVersion = Options and Options.LatestVersion

	Info.AddSection("Interface")
	Info.AddText("M-x64 " .. M.Version .. " BETA")

	if (LatestVersion and LatestVersion ~= M.Version) then
		Info.AddText("Update available: " .. tostring(LatestVersion))
	end

	local Performance = Info.AddText("")
	local Elapsed = 0
	local Frames = 0

	Connect(RunService.Heartbeat, function(Delta)
		Elapsed = Elapsed + Delta
		Frames = Frames + 1

		if (Elapsed < 1) then
			return
		end

		if (Current and Current.Button == Info.Button and Main.Visible and Content.Visible) then
			Performance.Set("FPS " .. tostring(math.round(Frames / Elapsed)) .. "   Ping " .. tostring(math.round(Player:GetNetworkPing() * 1000)) .. " ms")
		end

		Elapsed = 0
		Frames = 0
	end)

	Info.AddSection("Tools")

	Track("Toggle", "Info/Blur", Info.AddToggle("Blur", true, function(State)
		BlurEnabled = State

		Tween(Blur, Motion.Fast, { Size = (State and Main.Visible and not Minimized) and BlurSize or 0 })
	end))

	local HideKey

	HideKey = Info.AddKeybind("Show / hide", Enum.KeyCode.RightShift, function()
		SetVisible(not Main.Visible)

		if (not Main.Visible) then
			local Bound = HideKey.Get()

			Notify(Brand.Name .. " hidden", Bound and ("Press " .. Bound.Name .. " to show it again.") or "Use your show / hide key to bring it back.")
		end
	end)

	Track("Keybind", "Info/ShowHide", HideKey)

	Info.AddSection("Theme")

	local EditKey = "Accent"
	local Picker = nil

	Info.AddDropdown("Preset", PresetNames, function(Name)
		local Preset = Presets[Name]

		if (Preset) then
			ApplyTheme(Preset)
			Picker.Set(Theme[EditKey], true)
		end
	end)

	local ColorDropdown = Info.AddDropdown("Color", { "Accent", "Danger", "Background", "Surface", "Raised", "Border", "Text", "Muted" }, function(Key)
		EditKey = Key

		Picker.Set(Theme[Key], true)
	end)

	ColorDropdown.Set("Accent", true)

	Picker = Info.AddColorPicker("Value", Theme.Accent, function(Color)
		ApplyTheme({ [EditKey] = Color })
	end)

	Info.AddButton("Reset theme", function()
		ApplyTheme(InitialTheme)
		Picker.Set(Theme[EditKey], true)
	end)

	local ThemeElement = {}

	ThemeElement.Get = function()
		local Result = {}

		for _, Key in ipairs(ThemeKeys) do
			Result[Key] = Theme[Key]:ToHex()
		end

		return Result
	end

	ThemeElement.Set = function(Value)
		if (type(Value) ~= "table") then
			return
		end

		local Colors = {}

		for Key, Hex in pairs(Value) do
			if (type(Hex) == "string" and Theme[Key] ~= nil) then
				local Success, Color = pcall(Color3.fromHex, Hex)

				if (Success and typeof(Color) == "Color3") then
					Colors[Key] = Color
				end
			end
		end

		ApplyTheme(Colors)
		Picker.Set(Theme[EditKey], true)
	end

	Track("Theme", "Theme", ThemeElement)

	local WindowElement = {}

	WindowElement.Get = function()
		return { WinW, WinH }
	end

	WindowElement.Set = function(Value)
		if (type(Value) == "table" and type(Value[1]) == "number" and type(Value[2]) == "number") then
			WinW = math.clamp(Value[1], MinWidth, 1400)
			WinH = math.clamp(Value[2], MinHeight, 900)

			ApplyLayout(true)
		end
	end

	Track("Window", "Window", WindowElement)

	if (ConfigName) then
		Info.AddSection("Config")

		if (FilesSupported) then
			Info.AddText("Your settings are saved automatically.")
			Info.AddConfirmButton("Reset config", function()
				if (not Ready or Closing) then
					return
				end

				for _, Entry in pairs(Entries) do
					if (Entry.Kind == "Dropdown" and Entry.Default == nil) then
						Entry.Element.Set(nil)
					else
						Restore(Entry, Entry.Default)
					end
				end

				table.clear(Saved)
				SaveConfig()
				Notify("Config reset", "Everything is back to default.", 3, "Success")
			end)

			if (ProfilesSupported) then
				local Picked = nil
				local Typed = ""

				Info.AddSection("Profiles")

				local AutoText = Info.AddText("Auto-load: none")

				local Describe = function()
					AutoText.SetText("Auto-load: " .. (Profiles.GetAuto() or "none"))
				end

				local Menu = Info.AddDropdown("Profile", Profiles.List(), function(Value)
					Picked = Value
				end)

				local NameBox = Info.AddTextbox("New profile", "Name", function(Value)
					Typed = Value
				end)

				local Reload = function(Name)
					Menu.SetOptions(Profiles.List())

					if (Name) then
						Menu.Set(Name, true)

						Picked = Name
					else
						Picked = nil
					end

					Describe()
				end

				Describe()

				Info.AddButton("Save profile", function()
					if (not Ready or Closing) then
						return
					end

					local Name = CleanName(Typed ~= "" and Typed or Picked)

					if (Name == "") then
						Notify("Profile", "Type a name or pick a profile first.", 3, "Warning")

						return
					end

					if (Profiles.Save(Name)) then
						NameBox.Set("", true)

						Typed = ""

						Reload(Name)
						Notify("Profile saved", Name, 3, "Success")
					else
						Notify("Profile", "Couldn't write the profile.", 3, "Error")
					end
				end)

				Info.AddButton("Load profile", function()
					if (not Ready or Closing) then
						return
					end

					if (not Picked) then
						Notify("Profile", "Pick a profile first.", 3, "Warning")

						return
					end

					if (Profiles.Load(Picked)) then
						Notify("Profile loaded", Picked, 3, "Success")
					else
						Notify("Profile", "That profile can't be read.", 3, "Error")
					end
				end)

				Info.AddButton("Use as auto-load", function()
					if (not Picked) then
						Notify("Profile", "Pick a profile first.", 3, "Warning")

						return
					end

					if (Profiles.SetAuto(Picked)) then
						Describe()
						Notify("Auto-load", Picked .. " will load at startup.", 3, "Success")
					end
				end)

				Info.AddButton("Clear auto-load", function()
					Profiles.SetAuto("")
					Describe()
				end)

				if (type(delfile) == "function") then
					Info.AddConfirmButton("Delete profile", function()
						if (not Picked) then
							Notify("Profile", "Pick a profile first.", 3, "Warning")

							return
						end

						local Name = Picked

						if (Profiles.Delete(Name)) then
							Reload(nil)
							Menu.Set(nil, true)
							Notify("Profile deleted", Name, 3, "Success")
						end
					end)
				end
			end
		else
			Info.AddText("Saving isn't supported here.")
		end

		Info.AddSection("Other")
	end

	Info.AddButton("Fix interface", function()
		if (Closing) then
			return
		end

		if (ActiveSlider) then
			ActiveSlider.Page.ScrollingEnabled = true
			ActiveSlider = nil
		end

		DragInput = nil
		Home = UDim2.fromScale(0.5, 0.5)

		if (not Blur.Parent) then
			Blur = Instance.new("BlurEffect", LightingService)
			Blur.Name = BlurName
			Session.Blur = Blur
		end

		SetState(false, false)
	end)

	local FlagElements = {}
	local Listeners = {}
	local Flags = {}

	local FindFlag = function(Id)
		local Element = FlagElements[Id]

		if (not Element) then
			local Entry = Entries[Id]

			Element = Entry and Entry.Element or nil
		end

		return Element
	end

	setmetatable(Flags, {
		__index = function(_, Id)
			local Element = FindFlag(Id)

			if (Element and Element.Get) then
				return Element.Get()
			end

			return nil
		end,
		__newindex = function(_, Id, Value)
			local Element = FindFlag(Id)

			if (Element and Element.Set) then
				Element.Set(Value)
			end
		end,
	})

	local Interface = {
		Screen = Screen,
		Version = M.Version,
		SetVisible = SetVisible,
		Destroy = Close,
		Flags = Flags,
	}

	local TipFrame = nil
	local TipLabel = nil

	local ShowTip = function(Value)
		if (not TipFrame) then
			TipFrame = Rect(Screen, Theme.Raised, UDim2.fromOffset(0, 0))
			Round(TipFrame, 5)
			TipFrame.AutomaticSize = Enum.AutomaticSize.XY
			TipFrame.ZIndex = 40
			TipFrame.Visible = false

			Stroke(TipFrame, Theme.Border)

			local Padding = Instance.new("UIPadding", TipFrame)
			Padding.PaddingLeft = UDim.new(0, 8)
			Padding.PaddingRight = UDim.new(0, 8)
			Padding.PaddingTop = UDim.new(0, 4)
			Padding.PaddingBottom = UDim.new(0, 4)

			TipLabel = Text(TipFrame, "", Fonts.Regular, 12, Theme.Text)
			TipLabel.AutomaticSize = Enum.AutomaticSize.XY
			TipLabel.Size = UDim2.fromOffset(0, 0)
			TipLabel.ZIndex = 41
		end

		TipLabel.Text = Value
		TipFrame.Visible = true
	end

	local HideTip = function()
		if (TipFrame) then
			TipFrame.Visible = false
		end
	end

	local Decorate = function(Props, Element, Frame)
		Element = type(Element) == "table" and Element or {}

		if (not Frame) then
			return Element
		end

		local Cover = Rect(Frame, Theme.Background, UDim2.fromScale(1, 1))
		Round(Cover, 6)
		Cover.BackgroundTransparency = 0.4
		Cover.Active = true
		Cover.ZIndex = 10
		Cover.Visible = Props.Disabled == true

		Element.SetDisabled = function(State)
			Cover.Visible = State == true
		end

		if (Props.Tooltip ~= nil) then
			local Value = tostring(Props.Tooltip)

			Frame.MouseEnter:Connect(function()
				ShowTip(Value)
			end)

			Frame.MouseLeave:Connect(HideTip)

			Frame.MouseMoved:Connect(function(X, Y)
				if (TipFrame) then
					TipFrame.Position = UDim2.fromOffset(X + 14, Y + 18)
				end
			end)
		end

		if (Props.Tooltip ~= nil and Element.Destroy) then
			local Destroy = Element.Destroy

			Element.Destroy = function()
				HideTip()
				Destroy()
			end
		end

		return Element
	end

	local Emit = function(Flag, Element, Value)
		for _, Listener in ipairs(table.clone(Listeners)) do
			local Success, Error = pcall(Listener, Flag, Value, Element)

			if (not Success and not Quiet) then
				warn("[" .. Brand.Name .. "] OnChanged: " .. tostring(Error))
			end
		end
	end

	local Wrap = function(Tab, TabName)
		local Owned = {}

		local Flag = function(Props)
			return Props.Flag or (tostring(TabName) .. "/" .. tostring(Props.Text))
		end

		local Hook = function(Callback)
			local Cell = {}

			Cell.Callback = function(...)
				local Success, Error = true, nil

				if (Callback) then
					Success, Error = pcall(Callback, ...)
				end

				Emit(Cell.Flag, Cell.Element, ...)

				if (not Success) then
					error(Error, 0)
				end
			end

			return Cell
		end

		local Bind = function(Kind, Props, Element, Cell)
			local Id = Flag(Props)
			local Key = Id
			local Count = 1

			while (FlagElements[Key] ~= nil) do
				Count = Count + 1
				Key = tostring(Id) .. "#" .. tostring(Count)
			end

			FlagElements[Key] = Element
			Cell.Flag = Key
			Cell.Element = Element

			local _, TrackId = Track(Kind, Id, Element, Props.Save)
			local Destroy = Element.Destroy

			Element.Destroy = function()
				if (FlagElements[Key] == Element) then
					FlagElements[Key] = nil
				end

				if (TrackId) then
					Untrack(TrackId)
				end

				if (Destroy) then
					Destroy()
				end
			end

			table.insert(Owned, Element)

			return Element
		end

		local Api = {
			Select = Tab.Select,
			SetLoading = Tab.SetLoading,
			IsLoading = Tab.IsLoading,
			SetText = Tab.SetText,
			SetIcon = Tab.SetIcon,
			SetVisible = Tab.SetVisible,
		}

		Api.Destroy = function()
			for _, Element in ipairs(table.clone(Owned)) do
				Element.Destroy()
			end

			table.clear(Owned)

			Tab.Destroy()
		end

		Api.Load = function(Callback, Message)
			Tab.SetLoading(true, Message)

			task.spawn(function()
				local Success, Error = pcall(Callback)

				Tab.SetLoading(false)

				if (not Success and not Quiet) then
					warn("[" .. Brand.Name .. "] " .. tostring(Error))
				end
			end)
		end

		Api.Section = function(Props)
			return Tab.AddSection(Props.Text, Props.Collapsible, Props.Open)
		end

		Api.Divider = function()
			return Tab.AddDivider()
		end

		Api.Label = function(Props)
			return Tab.AddText(Props.Text, Props.Icon, Props.Markdown)
		end

		Api.Paragraph = function(Props)
			return Tab.AddParagraph(Props.Title or Props.Text, Props.Content or Props.Description or "", Props.Icon, Props.Markdown)
		end

		Api.Button = function(Props)
			return Tab.AddButton(Props.Text, Props.Callback, Props.Description)
		end

		Api.ConfirmButton = function(Props)
			return Tab.AddConfirmButton(Props.Text, Props.Callback)
		end

		Api.Toggle = function(Props)
			local Cell = Hook(Props.Callback)

			return Bind("Toggle", Props, Tab.AddToggle(Props.Text, Props.Default, Cell.Callback), Cell)
		end

		Api.Slider = function(Props)
			local Cell = Hook(Props.Callback)

			return Bind("Slider", Props, Tab.AddSlider(Props.Text, Props.Min or 0, Props.Max or 100, Props.Default, Props.Step, Cell.Callback, nil, Props.Suffix), Cell)
		end

		Api.Segmented = function(Props)
			local Cell = Hook(Props.Callback)

			return Bind("Segmented", Props, Tab.AddSegmented(Props.Text, Props.Options or {}, Props.Default, Cell.Callback), Cell)
		end

		Api.RangeSlider = function(Props)
			local Default = type(Props.Default) == "table" and Props.Default or {}

			local Cell = Hook(function(Range)
				if (Props.Callback) then
					Props.Callback(Range[1], Range[2])
				end
			end)

			return Bind("RangeSlider", Props, Tab.AddRangeSlider(Props.Text, Props.Min or 0, Props.Max or 100, Default[1] or Default.Low or Props.Low, Default[2] or Default.High or Props.High, Props.Step, Cell.Callback, Props.Suffix), Cell)
		end

		Api.Dropdown = function(Props)
			local Cell = Hook(Props.Callback)
			local Element = Tab.AddDropdown(Props.Text, Props.Options or {}, Cell.Callback, Props.Multi)

			Element.Set(Props.Default, true)

			return Bind("Dropdown", Props, Element, Cell)
		end

		Api.PlayerDropdown = function(Props)
			local Settings = table.clone(Props)

			if (Settings.Save == nil) then
				Settings.Save = false
			end

			local Cell = Hook(Props.Callback)
			local Element = Tab.AddDropdown(Props.Text, {}, Cell.Callback, Props.Multi)
			local Links = {}

			local Names = function(Leaving)
				local List = {}

				for _, Other in ipairs(PlayersService:GetPlayers()) do
					if (Other ~= Leaving and (Props.IncludeLocal == true or Other ~= Player)) then
						table.insert(List, Other.Name)
					end
				end

				table.sort(List, function(A, B)
					return string.lower(A) < string.lower(B)
				end)

				return List
			end

			local Refresh = function(Leaving)
				local Before = Element.Get()

				Element.SetOptions(Names(Leaving))

				local After = Element.Get()

				if (Props.Multi) then
					if (#After ~= #Before) then
						Element.Set(After)
					end
				elseif (Before ~= After) then
					Element.Set(After)
				end
			end

			Element.SetOptions(Names())

			table.insert(Links, Connect(PlayersService.PlayerAdded, function()
				Refresh()
			end))

			table.insert(Links, Connect(PlayersService.PlayerRemoving, function(Leaving)
				Refresh(Leaving)
			end))

			Element.GetPlayers = function()
				local Result = {}
				local Chosen = Element.Get()

				if (type(Chosen) == "string") then
					Chosen = { Chosen }
				end

				for _, Name in ipairs(Chosen or {}) do
					local Found = PlayersService:FindFirstChild(Name)

					if (Found and Found:IsA("Player")) then
						table.insert(Result, Found)
					end
				end

				return Result
			end

			Element.GetPlayer = function()
				return Element.GetPlayers()[1]
			end

			Element.Refresh = function()
				Refresh()
			end

			local Destroy = Element.Destroy

			Element.Destroy = function()
				for _, Link in ipairs(Links) do
					Link:Disconnect()
				end

				Destroy()
			end

			Element.Set(Props.Default, true)

			return Bind("Dropdown", Settings, Element, Cell)
		end

		Api.Textbox = function(Props)
			local Cell = Hook(Props.Callback)
			local Element = Tab.AddTextbox(Props.Text, Props.Placeholder or "", Cell.Callback, Props.Multiline, Props.Numeric)

			local Default = Props.Default

			if (Default == nil) then
				Default = Props.Numeric and 0 or ""
			end

			Element.Set(Default, true)

			return Bind("Textbox", Props, Element, Cell)
		end

		Api.Keybind = function(Props)
			local Cell = Hook(Props.OnChanged)

			return Bind("Keybind", Props, Tab.AddKeybind(Props.Text, Props.Default, Props.Callback, Props.Mode, Cell.Callback), Cell)
		end

		Api.Progress = function(Props)
			return Tab.AddProgress(Props.Text, Props.Default)
		end

		Api.ColorPicker = function(Props)
			local Cell = Hook(Props.Callback)

			return Bind("ColorPicker", Props, Tab.AddColorPicker(Props.Text, Props.Default, Cell.Callback, Props.Alpha, Props.DefaultAlpha), Cell)
		end

		for _, Kind in ipairs({ "Button", "ConfirmButton", "Toggle", "Slider", "RangeSlider", "Segmented", "Dropdown", "PlayerDropdown", "Textbox", "Keybind", "Progress", "ColorPicker" }) do
			local Original = Api[Kind]

			Api[Kind] = function(Props)
				local Before = CardCount
				local Element = Original(Props)

				return Decorate(Props, Element, CardCount == Before + 1 and LastCard or nil)
			end
		end

		return Api
	end

	Interface.Tab = function(Props)
		local Api = Wrap(AddTab(Props.Name, Props.Icon), Props.Name)

		if (Props.Loading) then
			Api.SetLoading(true, Props.LoadingText)
		end

		return Api
	end

	Interface.Notify = function(Props)
		Notify(Props.Title or Brand.Name, Props.Text or "", Props.Duration, Props.Type, Props.Actions or Props.Buttons, Props.Icon, Props.Markdown)
	end

	Interface.Group = function(Name)
		local Holder = Instance.new("Frame", Sidebar)
		Holder.Name = "Group"
		Holder.LayoutOrder = NextOrder()
		Holder.Size = UDim2.new(1, 0, 0, 30)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0

		local Label = Text(Holder, string.upper(tostring(Name)), Fonts.Bold, 10, Theme.Muted)
		Label.Position = UDim2.fromOffset(2, 11)
		Label.Size = UDim2.fromOffset(0, 16)
		Label.AutomaticSize = Enum.AutomaticSize.X
		Label.TextTransparency = 0.3

		local Rule = Rect(Holder, Theme.Border, UDim2.fromOffset(0, 1), UDim2.fromOffset(0, 19))
		Rule.BackgroundTransparency = 0.45

		local Place = function()
			local Start = Label.TextBounds.X + 10

			Rule.Position = UDim2.fromOffset(Start, 19)
			Rule.Size = UDim2.new(1, -Start - 2, 0, 1)
		end

		Connect(Label:GetPropertyChangedSignal("TextBounds"), Place)

		Place()

		local Element = {}

		Element.SetText = function(Value)
			Label.Text = string.upper(tostring(Value))
		end

		Element.SetVisible = function(State)
			Holder.Visible = State ~= false
		end

		Element.Destroy = function()
			Holder:Destroy()
		end

		return Element
	end

	Interface.ExportTheme = function()
		local Parts = {}

		for _, Key in ipairs(ThemeKeys) do
			local Color = Theme[Key]

			table.insert(Parts, Key .. "=" .. math.floor(Color.R * 255 + 0.5) .. "," .. math.floor(Color.G * 255 + 0.5) .. "," .. math.floor(Color.B * 255 + 0.5))
		end

		return table.concat(Parts, ";")
	end

	Interface.ImportTheme = function(Value)
		local Colors = {}

		for Key, R, G, B in string.gmatch(tostring(Value), "(%a+)=(%d+),(%d+),(%d+)") do
			Colors[Key] = Color3.fromRGB(math.min(255, tonumber(R)), math.min(255, tonumber(G)), math.min(255, tonumber(B)))
		end

		ApplyTheme(Colors)

		return next(Colors) ~= nil
	end

	Interface.OnClose = function(Callback)
		if (Closed) then
			Run(Callback)
		else
			table.insert(CloseCallbacks, Callback)
		end
	end

	Interface.Dialog = function(Props)
		if (Closing) then
			return nil
		end

		local Job = { Props = type(Props) == "table" and Props or { Text = tostring(Props) } }

		table.insert(DialogQueue, Job)
		NextDialog()

		return {
			Close = function(Index)
				if (Job.Close) then
					Job.Close(Index)
				else
					local At = table.find(DialogQueue, Job)

					if (At) then
						table.remove(DialogQueue, At)
					end
				end
			end,
		}
	end

	Interface.OnChanged = function(Callback)
		if (type(Callback) ~= "function") then
			return function() end
		end

		table.insert(Listeners, Callback)

		return function()
			local Index = table.find(Listeners, Callback)

			if (Index) then
				table.remove(Listeners, Index)
			end
		end
	end

	local WatermarkCurrent = nil

	Interface.Watermark = function(Props)
		if (Closing) then
			return nil
		end

		Props = type(Props) == "table" and Props or { Text = tostring(Props or Brand.Name) }

		if (WatermarkCurrent) then
			WatermarkCurrent.Destroy()
		end

		local Corners = {
			TopLeft = { Vector2.new(0, 0), UDim2.fromOffset(12, 12) },
			TopRight = { Vector2.new(1, 0), UDim2.new(1, -12, 0, 12) },
			BottomLeft = { Vector2.new(0, 1), UDim2.new(0, 12, 1, -12) },
			BottomRight = { Vector2.new(1, 1), UDim2.new(1, -12, 1, -12) },
		}

		local Corner = Corners[Props.Position] or Corners.TopLeft
		local ShowFps = Props.Fps ~= false
		local ShowPing = Props.Ping ~= false
		local ShowClock = Props.Clock == true
		local Title = tostring(Props.Text or Brand.Name)

		local Holder = Rect(Screen, Theme.Surface, UDim2.fromOffset(0, 24), Corner[2])
		Round(Holder, 6)
		Holder.Name = "Watermark"
		Holder.AnchorPoint = Corner[1]
		Holder.AutomaticSize = Enum.AutomaticSize.X
		Holder.BackgroundTransparency = 0.2
		Holder.ZIndex = 3
		Holder.Visible = Props.Visible ~= false

		Stroke(Holder, Theme.Border)

		local Line = Rect(Holder, Theme.Accent, UDim2.new(1, 0, 0, 2))
		Line.ZIndex = 4

		local Label = Text(Holder, Title, Fonts.Medium, 12, Theme.Text)
		Label.AutomaticSize = Enum.AutomaticSize.X
		Label.Size = UDim2.new(0, 0, 1, 0)
		Label.ZIndex = 4

		local Padding = Instance.new("UIPadding", Label)
		Padding.PaddingLeft = UDim.new(0, 10)
		Padding.PaddingRight = UDim.new(0, 10)

		local Frames = 0
		local Elapsed = 0
		local Dead = false
		local Beat = nil

		local LastFps = 0

		local Render = function(Fps)
			LastFps = Fps

			local Parts = { Title }

			if (ShowFps) then
				table.insert(Parts, tostring(Fps) .. " FPS")
			end

			if (ShowPing) then
				local Success, Ping = pcall(function()
					return math.floor(GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
				end)

				table.insert(Parts, (Success and tostring(Ping) or "-") .. " ms")
			end

			if (ShowClock) then
				table.insert(Parts, os.date("%H:%M"))
			end

			Label.Text = table.concat(Parts, "  |  ")
		end

		Render(0)

		Beat = Connect(RunService.Heartbeat, function(Delta)
			Frames = Frames + 1
			Elapsed = Elapsed + Delta

			if (Elapsed >= 0.5) then
				Render(math.floor(Frames / Elapsed + 0.5))

				Frames = 0
				Elapsed = 0
			end
		end)

		local Element = {}

		Element.SetText = function(NewText)
			Title = tostring(NewText)

			Render(LastFps)
		end

		Element.SetVisible = function(State)
			Holder.Visible = State ~= false
		end

		Element.Destroy = function()
			if (Dead) then
				return
			end

			Dead = true
			Beat:Disconnect()
			Holder:Destroy()

			if (WatermarkCurrent == Element) then
				WatermarkCurrent = nil
			end
		end

		WatermarkCurrent = Element

		return Element
	end
	local KeybindListCurrent = nil

	Interface.KeybindList = function(Props)
		if (Closing) then
			return nil
		end

		Props = type(Props) == "table" and Props or {}

		if (KeybindListCurrent) then
			KeybindListCurrent.Destroy()
		end

		local Places = {
			Left = { Vector2.new(0, 0.5), UDim2.new(0, 12, 0.5, 0) },
			Right = { Vector2.new(1, 0.5), UDim2.new(1, -12, 0.5, 0) },
			TopLeft = { Vector2.new(0, 0), UDim2.fromOffset(12, 48) },
			TopRight = { Vector2.new(1, 0), UDim2.new(1, -12, 0, 48) },
		}

		local Place = Places[Props.Position] or Places.Left
		local ShowInactive = Props.ShowInactive ~= false
		local Shown = Props.Visible ~= false
		local Dead = false

		local Holder = Rect(Screen, Theme.Surface, UDim2.fromOffset(160, 0), Place[2])
		Round(Holder, 6)
		Holder.Name = "KeybindList"
		Holder.AnchorPoint = Place[1]
		Holder.AutomaticSize = Enum.AutomaticSize.Y
		Holder.BackgroundTransparency = 0.2
		Holder.ZIndex = 3
		Holder.Visible = false

		Stroke(Holder, Theme.Border)

		local Line = Rect(Holder, Theme.Accent, UDim2.new(1, 0, 0, 2))
		Line.ZIndex = 4

		local Head = Text(Holder, tostring(Props.Title or "Keybinds"), Fonts.Bold, 12, Theme.Text)
		Head.Position = UDim2.fromOffset(10, 4)
		Head.Size = UDim2.new(1, -20, 0, 20)
		Head.ZIndex = 4

		local Body = Instance.new("Frame", Holder)
		Body.BackgroundTransparency = 1
		Body.BorderSizePixel = 0
		Body.Position = UDim2.fromOffset(0, 26)
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.ZIndex = 4

		local Layout = Instance.new("UIListLayout", Body)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder

		local Padding = Instance.new("UIPadding", Body)
		Padding.PaddingBottom = UDim.new(0, 6)

		local Rows = {}
		local Last = nil
		local Elapsed = 0

		local Rebuild = function()
			local Lines = {}
			local Signature = {}

			for _, Listing in ipairs(KeybindListing) do
				local Key, Mode, Active = Listing.State()
				local Name = Listing.Name()

				if ((Key or Mode == "Always") and (ShowInactive or Active or Mode == "Always")) then
					local Display = Mode == "Always" and "Always" or (Key and Key.Name or "-")

					table.insert(Lines, { Name, Display, Active or Mode == "Always" })
					table.insert(Signature, Name .. "|" .. Display .. "|" .. tostring(Active or Mode == "Always"))
				end
			end

			local Joined = table.concat(Signature, "\n")

			if (Joined == Last) then
				return
			end

			Last = Joined

			for _, Row in ipairs(Rows) do
				Row:Destroy()
			end

			table.clear(Rows)

			for Index, Entry in ipairs(Lines) do
				local Line = Instance.new("Frame", Body)
				Line.BackgroundTransparency = 1
				Line.BorderSizePixel = 0
				Line.Size = UDim2.new(1, 0, 0, 18)
				Line.LayoutOrder = Index
				Line.ZIndex = 4

				if (Entry[3]) then
					local Mark = Rect(Line, Theme.Accent, UDim2.fromOffset(2, 12), UDim2.new(0, 4, 0.5, 0))
					Mark.AnchorPoint = Vector2.new(0, 0.5)
					Mark.ZIndex = 5
				end

				local Name = Text(Line, Entry[1], Fonts.Medium, 12, Entry[3] and Theme.Text or Theme.Muted)
				Name.Position = UDim2.fromOffset(12, 0)
				Name.Size = UDim2.new(1, -72, 1, 0)
				Name.TextTruncate = Enum.TextTruncate.AtEnd
				Name.ZIndex = 5

				local Key = Text(Line, "[" .. Entry[2] .. "]", Fonts.Regular, 12, Entry[3] and Theme.Accent or Theme.Muted)
				Key.Position = UDim2.new(1, -62, 0, 0)
				Key.Size = UDim2.new(0, 52, 1, 0)
				Key.TextXAlignment = Enum.TextXAlignment.Right
				Key.ZIndex = 5

				table.insert(Rows, Line)
			end

			Holder.Visible = Shown and #Rows > 0
		end

		local Beat = Connect(RunService.Heartbeat, function(Delta)
			Elapsed = Elapsed + Delta

			if (Elapsed >= 0.1) then
				Elapsed = 0

				Rebuild()
			end
		end)

		Rebuild()

		local Element = {}

		Element.SetTitle = function(NewTitle)
			Head.Text = tostring(NewTitle)
		end

		Element.SetVisible = function(State)
			Shown = State ~= false
			Holder.Visible = Shown and #Rows > 0
		end

		Element.Destroy = function()
			if (Dead) then
				return
			end

			Dead = true
			Beat:Disconnect()
			Holder:Destroy()

			if (KeybindListCurrent == Element) then
				KeybindListCurrent = nil
			end
		end

		KeybindListCurrent = Element

		return Element
	end
	Interface.Profiles = {
		List = Profiles.List,
		Save = Profiles.Save,
		Load = Profiles.Load,
		Delete = Profiles.Delete,
		GetAuto = Profiles.GetAuto,
		SetAuto = Profiles.SetAuto,
	}

	Interface.GetElement = function(Flag)
		return FindFlag(Flag)
	end

	local MainTab = nil

	for _, Kind in ipairs({ "Section", "Label", "Paragraph", "Button", "ConfirmButton", "Toggle", "Slider", "RangeSlider", "Segmented", "Dropdown", "PlayerDropdown", "Textbox", "Keybind", "Progress", "ColorPicker", "Divider" }) do
		Interface[Kind] = function(Props)
			if (not MainTab) then
				MainTab = Interface.Tab({ Name = "Main" })
			end

			return MainTab[Kind](Props)
		end
	end

	return Interface
end

return M
