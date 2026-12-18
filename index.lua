local PlayersService = game:GetService("Players")
local InputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LightingService = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local HttpService = game:GetService("HttpService")

local M = {}
M.Version = "0.17.1"

local DefaultTheme = {
	Background = Color3.fromRGB(10, 9, 11),
	Surface = Color3.fromRGB(24, 20, 23),
	Raised = Color3.fromRGB(46, 39, 43),
	Border = Color3.fromRGB(70, 56, 62),
	Text = Color3.fromRGB(236, 230, 232),
	Muted = Color3.fromRGB(148, 136, 141),
	Accent = Color3.fromRGB(142, 20, 48),
	Danger = Color3.fromRGB(176, 28, 60),
	Success = Color3.fromRGB(70, 140, 95),
	Error = Color3.fromRGB(225, 85, 45),
}

local FontFamily = "rbxasset://fonts/families/BuilderSans.json"

local Fonts = {
	Regular = Font.new(FontFamily, Enum.FontWeight.Regular),
	Medium = Font.new(FontFamily, Enum.FontWeight.Medium),
	Bold = Font.new(FontFamily, Enum.FontWeight.Bold),
}

local Width = 560
local Height = 370
local BarHeight = 32
local BlurSize = 18

local Motion = {
	Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Exit = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
}

local Tween = function(Object, Info, Properties)
	local Animation = TweenService:Create(Object, Info, Properties)

	Animation:Play()

	return Animation
end

local Stroke = function(Parent, Color)
	local UIStroke = Instance.new("UIStroke", Parent)
	UIStroke.Color = Color
	UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

	return UIStroke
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
	if (RunService:IsStudio()) then
		return CreateStub()
	end

	Options = Options or {}

	local Theme = table.clone(DefaultTheme)

	for Name, Color in pairs(Options.Theme or {}) do
		if (Theme[Name] and typeof(Color) == "Color3") then
			Theme[Name] = Color
		end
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

	for _, Parent in ipairs({ PlayerGui, Container }) do
		local OldScreen = Parent:FindFirstChild("M-x64")

		if (OldScreen) then
			OldScreen:Destroy()
		end
	end

	local Cleaner = Janitor.New()
	local Closed = false
	local CloseCallbacks = {}

	local Connect = function(Signal, Callback)
		return Cleaner:Connect(Signal, Callback)
	end

	local OnHover = function(Source, Target, Enter, Leave)
		Connect(Source.MouseEnter, function()
			Tween(Target, Motion.Fast, Enter)
		end)

		Connect(Source.MouseLeave, function()
			Tween(Target, Motion.Fast, Leave)
		end)
	end

	local Hover = function(Button, Color)
		OnHover(Button, Button, { BackgroundColor3 = Color:Lerp(Color3.new(1, 1, 1), 0.1) }, { BackgroundColor3 = Color })
	end

	local Screen = Instance.new("ScreenGui", Container)
	Screen.Name = "M-x64"
	Screen.ResetOnSpawn = false
	Screen.IgnoreGuiInset = true
	Screen.DisplayOrder = 10
	Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local Main = Rect(Screen, Theme.Background, UDim2.fromOffset(Width, Height), UDim2.fromScale(0.5, 0.5))
	Main.Name = "Main"
	Main.AnchorPoint = Vector2.new(0.5, 0.5)
	Main.BackgroundTransparency = 0.24
	Main.ClipsDescendants = true
	Main.Active = true

	Stroke(Main, Theme.Border)

	local Scale = Instance.new("UIScale", Main)

	local OldBlur = LightingService:FindFirstChild("M-x64Blur")

	if (OldBlur) then
		OldBlur:Destroy()
	end

	local BlurEnabled = true
	local Blur = Instance.new("BlurEffect", LightingService)
	Blur.Name = "M-x64Blur"
	Blur.Size = 0


	local TitleBar = Instance.new("Frame", Main)
	TitleBar.Name = "TitleBar"
	TitleBar.Size = UDim2.new(1, 0, 0, BarHeight)
	TitleBar.BackgroundTransparency = 1
	TitleBar.BorderSizePixel = 0
	TitleBar.ZIndex = 2


	local Divider = Rect(Main, Theme.Danger, UDim2.new(1, 0, 0, 1), UDim2.fromOffset(0, BarHeight - 1))
	Divider.ZIndex = 3

	local DragArea = Instance.new("TextButton", TitleBar)
	DragArea.Name = "DragArea"
	DragArea.Size = UDim2.fromScale(1, 1)
	DragArea.BackgroundTransparency = 1
	DragArea.Text = ""
	DragArea.ZIndex = 3

	local Title = Instance.new("TextLabel", TitleBar)
	Title.Name = "Title"
	Title.Position = UDim2.fromOffset(12, 0)
	Title.Size = UDim2.new(1, -90, 1, 0)
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.BackgroundTransparency = 1
	Title.RichText = true
	Title.ZIndex = 4

	Style(Title, `M-x64  <font color="#{Theme.Muted:ToHex()}" size="11">v{M.Version}</font>  <font color="#{Theme.Danger:ToHex()}" size="11">BETA</font>`, Fonts.Bold, 14, Theme.Text)

	local CreateControl = function(Name, Offset, Color)
		local Button = Instance.new("TextButton", TitleBar)
		Button.Name = Name
		Button.Position = UDim2.new(1, -Offset, 0, 6)
		Button.Size = UDim2.fromOffset(20, 20)
		Button.BackgroundTransparency = 1
		Button.Text = ""
		Button.ZIndex = 5

		local Dot = Rect(Button, Color, UDim2.fromOffset(8, 8), UDim2.fromScale(0.5, 0.5))
		Dot.AnchorPoint = Vector2.new(0.5, 0.5)
		Dot.ZIndex = 5


		OnHover(Button, Dot, { Size = UDim2.fromOffset(12, 12) }, { Size = UDim2.fromOffset(8, 8) })

		return Button
	end

	local CloseButton = CreateControl("Close", 26, Theme.Danger)
	local MinimizeButton = CreateControl("Minimize", 66, Theme.Border)
	local MaximizeButton = CreateControl("Maximize", 46, Theme.Muted)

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
	Sidebar.Size = UDim2.new(0, 120, 1, 0)
	Sidebar.BackgroundTransparency = 1
	Sidebar.BorderSizePixel = 0
	Sidebar.CanvasSize = UDim2.new()
	Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Sidebar.ScrollBarThickness = 0

	local Pages = Instance.new("Frame", Content)
	Pages.Position = UDim2.fromOffset(120, 0)
	Pages.Size = UDim2.new(1, -120, 1, 0)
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

	List(Sidebar, 2, 6)

	local Line = Rect(Content, Theme.Border, UDim2.new(0, 1, 1, 0), UDim2.fromOffset(120, 0))
	Line.BackgroundTransparency = 0.4

	local ConfigName = Options.Config == true and tostring(game.PlaceId) or (type(Options.Config) == "string" and Options.Config or nil)
	local FilesSupported = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" and type(makefolder) == "function" and type(isfolder) == "function"
	local SafeName = string.gsub(ConfigName or tostring(game.PlaceId), "[^%w%-_]", "_")
	local ConfigPath = `M-x64/{SafeName}.json`
	local KeyPath = `M-x64/{SafeName}.key`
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

	if (ConfigEnabled) then
		local Body = ReadFile(ConfigPath)
		local Success, Data = pcall(function()
			return HttpService:JSONDecode(Body)
		end)

		if (Success and type(Data) == "table") then
			Saved = Data
		end
	end

	local Serialize = function(Entry)
		local Value = Entry.Element.Get()

		if (Entry.Kind == "Keybind") then
			return Value and Value.Name or ""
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
		elseif (Kind == "Textbox" and type(Value) == "string") then
			Set(Value)
		elseif (Kind == "Dropdown" and Value ~= nil) then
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
			Count += 1
			Id = `{Flag}#{Count}`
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

		return Element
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

	local Keybinds = {}
	local Order = 0

	local NextOrder = function()
		Order += 1

		return Order
	end

	local Run = function(Callback, ...)
		if (Callback) then
			task.spawn(Callback, ...)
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

		return Object
	end

	local Card = function(Page, CardHeight)
		local Frame = Rect(Page, Theme.Surface, UDim2.new(1, 0, 0, CardHeight))
		Frame.LayoutOrder = NextOrder()
		Frame.BackgroundTransparency = 0.45

		local Border = Stroke(Frame, Theme.Border)
		Border.Transparency = 0.6

		OnHover(Frame, Border, { Transparency = 0, Color = Theme.Muted }, { Transparency = 0.6, Color = Theme.Border })

		return Frame
	end

	local Row = function(Page, Name)
		local Frame = Card(Page, 34)

		local Label = Text(Frame, Name, Fonts.Medium, 13, Theme.Text)
		Label.Position = UDim2.fromOffset(10, 0)
		Label.Size = UDim2.new(1, -150, 0, 34)
		Label.TextTruncate = Enum.TextTruncate.AtEnd

		return Frame
	end

	local ActiveSlider = nil
	local InfoCreated = false
	local HasUserTab = false
	local Current = nil

	local AddTab = function(Name, Icon)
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

		List(Page, 6, 10)

		local TabButton = Button(Sidebar, "", Theme.Raised)
		TabButton.LayoutOrder = NextOrder()
		TabButton.Size = UDim2.new(1, 0, 0, 26)
		TabButton.BackgroundTransparency = 1
		TabButton.BackgroundColor3 = Theme.Accent

		local Indicator = Rect(TabButton, Theme.Danger, UDim2.fromOffset(2, 0), UDim2.fromScale(0, 0.5))
		Indicator.AnchorPoint = Vector2.new(0, 0.5)
		local Caption = Text(TabButton, Name, Fonts.Medium, 12, Theme.Muted)
		Caption.Position = UDim2.fromOffset(Icon and 30 or 10, 0)
		Caption.Size = UDim2.new(1, Icon and -34 or -14, 1, 0)
		Caption.TextTruncate = Enum.TextTruncate.AtEnd

		local Image = Instance.new("ImageLabel", TabButton)
		Image.Position = UDim2.new(0, 9, 0.5, -7)
		Image.Size = UDim2.fromOffset(14, 14)
		Image.BackgroundTransparency = 1
		Image.Image = Icon or ""
		Image.ImageColor3 = Theme.Muted
		Image.Visible = Icon ~= nil

		local Tab = {}

		Tab.Select = function()
			if (Current and Current.Page == Page) then
				return
			end

			if (Current) then
				Current.Page.Visible = false

				Tween(Current.Button, Motion.Fast, { BackgroundTransparency = 1 })
				Tween(Current.Caption, Motion.Fast, { TextColor3 = Theme.Muted })
				Tween(Current.Image, Motion.Fast, { ImageColor3 = Theme.Muted })
				Tween(Current.Indicator, Motion.Fast, { Size = UDim2.fromOffset(2, 0) })
			end

			Current = { Page = Page, Button = TabButton, Indicator = Indicator, Caption = Caption, Image = Image }
			Page.Visible = true
			Page.Position = UDim2.fromOffset(0, 12)

			Tween(Page, Motion.Smooth, { Position = UDim2.new() })
			Tween(TabButton, Motion.Fast, { BackgroundTransparency = 0.75 })
			Tween(Caption, Motion.Fast, { TextColor3 = Theme.Text })
			Tween(Image, Motion.Fast, { ImageColor3 = Theme.Text })
			Tween(Indicator, Motion.Smooth, { Size = UDim2.new(0, 2, 1, 0) })
		end

		Tab.AddSection = function(Value)
			local Label = Text(Page, Value, Fonts.Bold, 13, Theme.Text)
			Label.LayoutOrder = NextOrder()
			Label.Size = UDim2.new(1, 0, 0, 20)

			return Property(Label, "Text")
		end

		Tab.AddText = function(Value)
			local Label = Text(Page, Value, Fonts.Regular, 12, Theme.Muted)
			Label.LayoutOrder = NextOrder()
			Label.Size = UDim2.new(1, 0, 0, 0)
			Label.AutomaticSize = Enum.AutomaticSize.Y
			Label.TextWrapped = true

			return Property(Label, "Text")
		end

		Tab.AddButton = function(Value, Callback)
			local Object = Button(Page, Value, Theme.Accent)
			Object.LayoutOrder = NextOrder()
			Object.Size = UDim2.new(1, 0, 0, 30)

			Hover(Object, Theme.Accent)

			Connect(Object.Activated, function()
				Run(Callback)
			end)

			return Property(Object, "Text")
		end

		Tab.AddToggle = function(Value, Default, Callback)
			local Frame = Row(Page, Value)
			local State = Default == true

			local Track = Button(Frame, "", Theme.Raised)
			Track.Position = UDim2.new(1, -44, 0, 9)
			Track.Size = UDim2.fromOffset(34, 16)


			Stroke(Track, Theme.Border)

			local Knob = Rect(Track, Theme.Text, UDim2.fromOffset(12, 12))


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

			return { Set = Set, Get = Get }
		end

		Tab.AddSlider = function(Value, Min, Max, Default, Step, Callback)
			local Frame = Card(Page, 46)
			local Range = Max > Min and Max - Min or 1
			Step = (type(Step) == "number" and Step > 0) and Step or 1

			local Label = Text(Frame, Value, Fonts.Medium, 13, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 5)
			Label.Size = UDim2.new(1, -90, 0, 20)

			local Number = Instance.new("TextBox", Frame)
			Number.BackgroundTransparency = 1
			Number.ClearTextOnFocus = false

			Style(Number, "", Fonts.Regular, 12, Theme.Muted)
			Number.Position = UDim2.new(1, -70, 0, 5)
			Number.Size = UDim2.fromOffset(60, 20)
			Number.TextXAlignment = Enum.TextXAlignment.Right

			local Hitbox = Button(Frame, "", Theme.Raised)
			Hitbox.Position = UDim2.fromOffset(10, 27)
			Hitbox.Size = UDim2.new(1, -20, 0, 14)
			Hitbox.BackgroundTransparency = 1

			local Track = Rect(Hitbox, Theme.Raised, UDim2.new(1, 0, 0, 3), UDim2.fromOffset(0, 5))


			Stroke(Track, Theme.Border)

			local Fill = Instance.new("Frame", Track)
			Fill.BackgroundColor3 = Theme.Accent
			Fill.BorderSizePixel = 0


			local Amount = nil

			local Set = function(NewAmount, Silent)
				NewAmount = Min + math.round((NewAmount - Min) / Step) * Step
				NewAmount = tonumber(string.format("%.10g", math.clamp(NewAmount, Min, Max)))

				if (NewAmount == Amount) then
					return
				end

				Amount = NewAmount
				Number.Text = tostring(Amount)
				Fill.Size = UDim2.fromScale((Amount - Min) / Range, 1)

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
				local Typed = tonumber(Number.Text)

				if (Typed and Typed == Typed) then
					Set(Typed)
				end

				Number.Text = tostring(Amount)
			end)

			Set(Default or Min, true)

			local Get = function()
				return Amount
			end

			return { Set = Set, Get = Get }
		end

		Tab.AddDropdown = function(Value, Options, Callback)
			local Frame = Row(Page, Value)
			local Open = false
			local Selected = nil
			local Items = {}
			local ItemCleaner = Janitor.New()
			local ListHeight = 0
			local SearchHeight = 0
			Options = table.clone(Options)
			Frame.ClipsDescendants = true

			local Header = Button(Frame, "Select", Theme.Raised)
			Header.Position = UDim2.new(1, -136, 0, 6)
			Header.Size = UDim2.fromOffset(130, 22)
			Header.TextTruncate = Enum.TextTruncate.AtEnd

			local Pixels = {}

			for Index = 1, 5 do
				local Pixel = Rect(Header, Theme.Muted, UDim2.fromOffset(2, 2), UDim2.new(1, -20 + Index * 2, 0.5, Index <= 3 and Index * 2 - 5 or 7 - Index * 2))

				Pixels[Index] = Pixel
			end

			local Search = Instance.new("TextBox", Frame)
			Search.Position = UDim2.fromOffset(6, 34)
			Search.Size = UDim2.new(1, -12, 0, 22)
			Search.BackgroundColor3 = Theme.Raised
			Search.PlaceholderText = "Search"
			Search.PlaceholderColor3 = Theme.Muted
			Search.ClearTextOnFocus = false
			Search.ClipsDescendants = true
			Search.Visible = false

			Style(Search, "", Fonts.Regular, 12, Theme.Text)
			Stroke(Search, Theme.Border)

			local Holder = Instance.new("ScrollingFrame", Frame)
			Holder.BackgroundTransparency = 1
			Holder.BorderSizePixel = 0
			Holder.ScrollBarThickness = 3
			Holder.Visible = false

			local Layout = function()
				local Query = string.lower(Search.Text)
				local Count = 0

				for _, Item in ipairs(Items) do
					Item.Visible = Query == "" or string.find(string.lower(Item.Text), Query, 1, true) ~= nil

					if (Item.Visible) then
						Item.Position = UDim2.fromOffset(0, Count * 24)
						Count += 1
					end
				end

				SearchHeight = #Options > 6 and 28 or 0
				ListHeight = math.min(Count * 24, 96)
				Search.Visible = Open and SearchHeight > 0
				Holder.Position = UDim2.fromOffset(6, 34 + SearchHeight)
				Holder.Size = UDim2.new(1, -12, 0, ListHeight)
				Holder.CanvasSize = UDim2.fromOffset(0, Count * 24)
			end

			local SetOpen = function(NewOpen)
				Open = NewOpen

				if (not Open) then
					Search.Text = ""
				end

				Layout()

				for Index, Pixel in ipairs(Pixels) do
					local Depth = 2 - math.abs(Index - 3)
					local Offset = (Open and -Depth or Depth) * 2 - (Open and -1 or 1) * 2

					Tween(Pixel, Motion.Smooth, { Position = UDim2.new(1, -20 + Index * 2, 0.5, Offset - 1) })
				end

				if (Open) then
					Holder.Visible = true
				end

				local Animation = Tween(Frame, Motion.Smooth, { Size = UDim2.new(1, 0, 0, Open and 40 + SearchHeight + ListHeight or 34) })

				Animation.Completed:Once(function()
					Holder.Visible = Open
				end)
			end

			local Set = function(Option, Silent)
				if (Option ~= nil and not table.find(Options, Option)) then
					return
				end

				Selected = Option
				Header.Text = Option == nil and "Select" or tostring(Option)

				if (not Silent) then
					Run(Callback, Selected)
				end
			end

			local Get = function()
				return Selected
			end

			local Build = function()
				ItemCleaner:Clean()

				for _, Item in ipairs(Items) do
					Item:Destroy()
				end

				table.clear(Items)

				for _, Option in ipairs(Options) do
					local Item = Button(Holder, tostring(Option), Theme.Raised)
					Item.Size = UDim2.new(1, -6, 0, 22)

					ItemCleaner:Connect(Item.MouseEnter, function()
						Tween(Item, Motion.Fast, { BackgroundColor3 = Theme.Raised:Lerp(Color3.new(1, 1, 1), 0.1) })
					end)

					ItemCleaner:Connect(Item.MouseLeave, function()
						Tween(Item, Motion.Fast, { BackgroundColor3 = Theme.Raised })
					end)

					ItemCleaner:Connect(Item.Activated, function()
						SetOpen(false)
						Set(Option)
					end)

					table.insert(Items, Item)
				end
			end

			local SetOptions = function(NewOptions)
				Options = table.clone(NewOptions)

				if (Selected ~= nil and not table.find(Options, Selected)) then
					Set(nil, true)
				end

				Build()
				Layout()

				if (Open) then
					SetOpen(true)
				end
			end

			Build()
			Layout()

			Connect(Search:GetPropertyChangedSignal("Text"), function()
				if (Open) then
					SetOpen(true)
				end
			end)

			Connect(Header.Activated, function()
				SetOpen(not Open)
			end)

			Connect(Screen.Destroying, function()
				ItemCleaner:Clean()
			end)

			return { Set = Set, Get = Get, SetOptions = SetOptions }
		end

		Tab.AddTextbox = function(Value, Placeholder, Callback)
			local Frame = Row(Page, Value)

			local Box = Instance.new("TextBox", Frame)
			Box.Position = UDim2.new(1, -136, 0, 6)
			Box.Size = UDim2.fromOffset(130, 22)
			Box.BackgroundColor3 = Theme.Raised
			Box.PlaceholderText = Placeholder
			Box.PlaceholderColor3 = Theme.Muted
			Box.ClearTextOnFocus = false
			Box.ClipsDescendants = true

			Style(Box, "", Fonts.Regular, 12, Theme.Text)

			local BoxStroke = Stroke(Box, Theme.Border)

			Connect(Box.Focused, function()
				Tween(BoxStroke, Motion.Fast, { Color = Theme.Accent })
			end)

			Connect(Box.FocusLost, function(EnterPressed)
				Tween(BoxStroke, Motion.Fast, { Color = Theme.Border })
				Run(Callback, Box.Text, EnterPressed)
			end)

			local Set = function(NewText, Silent)
				Box.Text = tostring(NewText)

				if (not Silent) then
					Run(Callback, Box.Text, false)
				end
			end

			local Get = function()
				return Box.Text
			end

			return { Set = Set, Get = Get }
		end

		Tab.AddKeybind = function(Value, Default, Callback)
			local Frame = Row(Page, Value)
			local Key = Default
			local Listening = false

			local KeyButton = Button(Frame, Key and Key.Name or "None", Theme.Raised)
			KeyButton.Position = UDim2.new(1, -96, 0, 6)
			KeyButton.Size = UDim2.fromOffset(90, 22)

			Connect(KeyButton.Activated, function()
				Listening = true
				KeyButton.Text = "..."
			end)

			table.insert(Keybinds, function(Input, Processed)
				if (Listening) then
					if (Processed or InputService:GetFocusedTextBox()) then
						return
					end

					Listening = false

					if (Input.KeyCode ~= Enum.KeyCode.Escape) then
						Key = Input.KeyCode
					end

					KeyButton.Text = Key and Key.Name or "None"
				elseif (not Processed and Input.KeyCode == Key) then
					Run(Callback, Key)
				end
			end)

			local Set = function(NewKey)
				Listening = false
				Key = NewKey
				KeyButton.Text = Key and Key.Name or "None"
			end

			local Get = function()
				return Key
			end

			return { Set = Set, Get = Get }
		end

		Tab.AddProgress = function(Value, Default)
			local Frame = Card(Page, 40)
			local Amount = 0

			local Label = Text(Frame, Value, Fonts.Medium, 13, Theme.Text)
			Label.Position = UDim2.fromOffset(10, 5)
			Label.Size = UDim2.new(1, -70, 0, 20)

			local Percent = Text(Frame, "", Fonts.Regular, 12, Theme.Muted)
			Percent.Position = UDim2.new(1, -60, 0, 5)
			Percent.Size = UDim2.fromOffset(50, 20)
			Percent.TextXAlignment = Enum.TextXAlignment.Right

			local Track = Rect(Frame, Theme.Raised, UDim2.new(1, -20, 0, 3), UDim2.fromOffset(10, 30))
			local Fill = Rect(Track, Theme.Danger, UDim2.fromScale(0, 1))

			local Set = function(NewAmount)
				Amount = math.clamp(NewAmount, 0, 100)
				Percent.Text = `{math.round(Amount)}%`

				Tween(Fill, Motion.Smooth, { Size = UDim2.fromScale(Amount / 100, 1) })
			end

			local Get = function()
				return Amount
			end

			Set(Default or 0)

			return { Set = Set, Get = Get }
		end

		Tab.AddConfirmButton = function(Value, Callback)
			local Object = Button(Page, Value, Theme.Raised)
			Object.LayoutOrder = NextOrder()
			Object.Size = UDim2.new(1, 0, 0, 30)

			local Armed = false
			local Token = 0

			Hover(Object, Theme.Raised)

			local Reset = function()
				Armed = false
				Object.Text = Value
				Object.TextColor3 = Theme.Text
			end

			Connect(Object.Activated, function()
				Token += 1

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

			return Property(Object, "Text")
		end

		Tab.Button = TabButton

		if (not HasUserTab) then
			Tab.Select()

			HasUserTab = InfoCreated
		end

		Connect(TabButton.Activated, Tab.Select)

		return Tab
	end

	Connect(InputService.InputBegan, function(Input, Processed)
		if (Input.UserInputType ~= Enum.UserInputType.Keyboard or Confirming or Closing or not Ready) then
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


	local ModalStroke = Stroke(Modal, Theme.Border)
	ModalStroke.Transparency = 1

	local ModalScale = Instance.new("UIScale", Modal)
	ModalScale.Scale = 0.92

	local Question = Instance.new("TextLabel", Modal)
	Question.Position = UDim2.fromOffset(12, 12)
	Question.Size = UDim2.new(1, -24, 0, 30)
	Question.BackgroundTransparency = 1
	Question.TextWrapped = true

	Style(Question, "Close M-x64?", Fonts.Bold, 14, Theme.Text)

	local CreateModalButton = function(Text, Offset, Color)
		local Button = Instance.new("TextButton", Modal)
		Button.Position = UDim2.fromOffset(Offset, 60)
		Button.Size = UDim2.fromOffset(102, 28)
		Button.BackgroundColor3 = Color
		Button.AutoButtonColor = false

		Style(Button, Text, Fonts.Medium, 14, Theme.Text)
		Hover(Button, Color)

		return Button
	end

	local CancelButton = CreateModalButton("Cancel", 12, Theme.Raised)
	local ConfirmButton = CreateModalButton("Close", 126, Theme.Danger)

	local Home = Main.Position
	local Minimized = false
	local Maximized = false
	local FitScale = 1

	local MinimizeOffset = function()
		return UDim2.fromOffset(0, (Height - BarHeight) / 2 * FitScale)
	end

	local ApplyLayout = function(Instant)
		local Viewport = Screen.AbsoluteSize

		if (Viewport.X <= 0 or Viewport.Y <= 0) then
			return
		end

		FitScale = math.min(1, (Viewport.X - 24) / Width, (Viewport.Y - 24) / Height)

		local Size = UDim2.fromOffset(Width, Height)
		local Position = Home

		if (Maximized) then
			Size = UDim2.fromOffset((Viewport.X - 48) / FitScale, (Viewport.Y - 48) / FitScale)
			Position = UDim2.fromScale(0.5, 0.5)
		elseif (Minimized) then
			Size = UDim2.fromOffset(Width, BarHeight)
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
		Minimized = NewMinimized
		Maximized = NewMaximized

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
		ModalToken += 1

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
		local Half = Height / 2 * FitScale
		local X = math.clamp(BaseX + Delta.X, 40, math.max(40, Viewport.X - 40))
		local Y = math.clamp(BaseY + Delta.Y, Half, math.max(Half, Viewport.Y + Half - BarHeight * FitScale))

		Home = UDim2.new(0.5, X - Viewport.X / 2, 0.5, Y - Viewport.Y / 2)
		Main.Position = Minimized and Home - MinimizeOffset() or Home
	end)

	Connect(InputService.InputEnded, function(Input)
		if (not DragInput) then
			return
		end

		if (Input == DragInput or Input.UserInputType == Enum.UserInputType.MouseButton1) then
			DragInput = nil
		end
	end)

	Connect(Screen:GetPropertyChangedSignal("AbsoluteSize"), function()
		if (not Closing) then
			ApplyLayout(true)
		end
	end)

	Connect(Screen.Destroying, function()
		SaveConfig()
		Closed = true
		Cleaner:Clean()
		Blur:Destroy()

		for _, Callback in ipairs(CloseCallbacks) do
			task.spawn(Callback)
		end

		table.clear(CloseCallbacks)
	end)

	ApplyLayout(true)

	Main.Visible = false

	local Splash = Instance.new("CanvasGroup", Screen)
	Splash.Name = "Splash"
	Splash.Size = UDim2.fromOffset(300, 96)
	Splash.Position = UDim2.new(0.5, 0, 0.5, 10)
	Splash.AnchorPoint = Vector2.new(0.5, 0.5)
	Splash.BackgroundColor3 = Theme.Background
	Splash.BackgroundTransparency = 0.18
	Splash.BorderSizePixel = 0
	Splash.GroupTransparency = 1

	Rect(Splash, Theme.Danger, UDim2.new(0, 2, 1, 0))

	local SplashText = function(Value, FontFace, Size, Color, Position)
		local Label = Instance.new("TextLabel", Splash)
		Label.Position = Position
		Label.Size = UDim2.new(1, -32, 0, 22)
		Label.BackgroundTransparency = 1
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.RichText = true

		Style(Label, Value, FontFace, Size, Color)

		return Label
	end

	SplashText(`M-x64  <font color="#{Theme.Danger:ToHex()}" size="11">BETA</font>`, Fonts.Bold, 20, Theme.Text, UDim2.fromOffset(18, 16))

	local Status = SplashText("", Fonts.Regular, 12, Theme.Muted, UDim2.fromOffset(18, 46))

	local Segments = {}

	for Index = 1, 3 do
		local Track = Rect(Splash, Theme.Raised, UDim2.fromOffset(84, 3), UDim2.fromOffset(18 + (Index - 1) * 90, 76))

		Segments[Index] = Rect(Track, Theme.Danger, UDim2.fromScale(0, 1))
	end

	local WaitUntil = function(Check, Timeout)
		local Deadline = os.clock() + Timeout

		while (not Check() and os.clock() < Deadline and Screen.Parent) do
			task.wait(0.1)
		end
	end

	local Steps = {
		{ "Waiting for the game", function()
			if (not game:IsLoaded()) then
				game.Loaded:Wait()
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
		local PanelHeight = HasLink and 220 or 184

		Tween(Splash, Motion.Smooth, { Size = UDim2.fromOffset(320, PanelHeight) })

		local Panel = Rect(Splash, Theme.Background, UDim2.fromScale(1, 1))
		Panel.BackgroundTransparency = 1

		local Border = Stroke(Splash, Theme.Border)
		Splash.BackgroundTransparency = 0.24

		local SplashScale = Instance.new("UIScale", Splash)
		local Viewport = Screen.AbsoluteSize
		SplashScale.Scale = math.min(1, (Viewport.X - 24) / 320, (Viewport.Y - 24) / PanelHeight)

		Rect(Panel, Theme.Danger, UDim2.new(1, 0, 0, 1), UDim2.fromOffset(0, BarHeight - 1))

		local Heading = Text(Panel, "", Fonts.Bold, 14, Theme.Text)
		Heading.Position = UDim2.fromOffset(12, 0)
		Heading.Size = UDim2.new(1, -110, 0, BarHeight)
		Heading.RichText = true
		Heading.Text = `M-x64  <font color="#{Theme.Muted:ToHex()}" size="11">v{M.Version}</font>  <font color="#{Theme.Danger:ToHex()}" size="11">BETA</font>`

		local Badge = Text(Panel, "LOCKED", Fonts.Medium, 11, Theme.Muted)
		Badge.Position = UDim2.new(1, -96, 0, 0)
		Badge.Size = UDim2.fromOffset(60, BarHeight)
		Badge.TextXAlignment = Enum.TextXAlignment.Right

		local Subtitle = Text(Panel, System.Note or "Enter your access key to continue", Fonts.Regular, 12, Theme.Muted)
		Subtitle.Position = UDim2.fromOffset(10, 41)
		Subtitle.Size = UDim2.new(1, -20, 0, 32)
		Subtitle.TextWrapped = true
		Subtitle.TextYAlignment = Enum.TextYAlignment.Top

		local Field = Rect(Panel, Theme.Surface, UDim2.new(1, -20, 0, 34), UDim2.fromOffset(10, 80))
		Field.BackgroundTransparency = 0.45
		local FieldStroke = Stroke(Field, Theme.Border)

		local Box = Instance.new("TextBox", Field)
		Box.Position = UDim2.fromOffset(10, 0)
		Box.Size = UDim2.new(1, -50, 1, 0)
		Box.BackgroundTransparency = 1
		Box.PlaceholderText = "Paste your key"
		Box.PlaceholderColor3 = Theme.Muted
		Box.ClearTextOnFocus = false
		Box.ClipsDescendants = true
		Box.TextXAlignment = Enum.TextXAlignment.Left

		Style(Box, "", Fonts.Regular, 12, Theme.Text)

		local Clear = Button(Field, "×", Theme.Raised)
		Clear.Position = UDim2.new(1, -33, 0, 1)
		Clear.Size = UDim2.fromOffset(32, 32)
		Clear.BackgroundTransparency = 1
		Clear.TextSize = 16
		Clear.TextColor3 = Theme.Muted
		Clear.Visible = false

		local Feedback = Text(Panel, "", Fonts.Regular, 11, Theme.Muted)
		Feedback.Position = UDim2.fromOffset(10, 118)
		Feedback.Size = UDim2.new(1, -20, 0, 18)
		Feedback.TextTruncate = Enum.TextTruncate.AtEnd

		local Action = function(Value, Y, Color)
			local Object = Button(Panel, Value, Color)
			Object.Position = UDim2.fromOffset(10, Y)
			Object.Size = UDim2.new(1, -20, 0, 30)
			Hover(Object, Color)

			return Object
		end

		local Submit = Action("Unlock", 142, Theme.Accent)
		local Link = HasLink and Action("Get a key", 178, Theme.Raised) or nil

		local Cancel = Button(Panel, "", Theme.Raised)
		Cancel.Position = UDim2.new(1, -30, 0, 2)
		Cancel.Size = UDim2.fromOffset(28, 28)
		Cancel.BackgroundTransparency = 1

		local Dot = Rect(Cancel, Theme.Danger, UDim2.fromOffset(8, 8), UDim2.fromScale(0.5, 0.5))
		Dot.AnchorPoint = Vector2.new(0.5, 0.5)

		OnHover(Cancel, Dot, { Size = UDim2.fromOffset(12, 12) }, { Size = UDim2.fromOffset(8, 8) })

		local Accepted = false
		local Busy = false
		local Attempt = 0

		local Show = function(Message, Color, StrokeColor)
			Feedback.Text = Message
			Feedback.TextColor3 = Color
			Tween(FieldStroke, Motion.Fast, { Color = StrokeColor })
		end

		local Shake = function()
			task.spawn(function()
				for _, X in ipairs({ 17, 4, 14, 7, 10 }) do
					if (not Field.Parent) then
						return
					end

					Tween(Field, TweenInfo.new(0.05), { Position = UDim2.fromOffset(X, 80) }).Completed:Wait()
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
			Attempt += 1
			Box.TextEditable = false
			Clear.Visible = false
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

			Attempt += 1

			if (Valid) then
				if (System.Remember) then
					WriteFile(KeyPath, Key)
				end

				Submit.Text = "Unlocked"
				Badge.Text = "OPEN"
				Show("Key accepted", Theme.Text, Theme.Text)
				task.wait(0.7)
				Accepted = true

				return
			end

			if (Reached and System.Remember and ReadFile(KeyPath) == Key) then
				WriteFile(KeyPath, "")
			end

			Submit.Text = "Unlock"
			Box.TextEditable = true
			Clear.Visible = Box.Text ~= ""
			Show(Reached and "Invalid key, try again" or "Couldn't verify the key, try again later", Theme.Danger, Theme.Danger)
			Shake()
			Busy = false
		end

		Connect(Submit.Activated, Try)

		Connect(Box.FocusLost, function(EnterPressed)
			if (EnterPressed) then
				Try()
			elseif (not Busy) then
				Tween(FieldStroke, Motion.Fast, { Color = Theme.Border })
			end
		end)

		Connect(Box.Focused, function()
			if (not Busy) then
				Show("", Theme.Muted, Theme.Accent)
			end
		end)

		Connect(Box:GetPropertyChangedSignal("Text"), function()
			Clear.Visible = Box.Text ~= "" and not Busy
		end)

		Connect(Clear.Activated, function()
			if (not Busy) then
				Box.Text = ""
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

		Tween(Splash, Motion.Smooth, { Size = UDim2.fromOffset(300, 96) })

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

			Tween(Segments[Index], Motion.Smooth, { Size = UDim2.fromScale(1, 1) }).Completed:Wait()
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

		Tween(Scale, Motion.Smooth, { Scale = FitScale })
	end)

	local Toasts = Instance.new("Frame", Screen)
	Toasts.Position = UDim2.new(1, -252, 0, 12)
	Toasts.Size = UDim2.new(0, 240, 1, -24)
	Toasts.BackgroundTransparency = 1

	local ToastLayout = Instance.new("UIListLayout", Toasts)
	ToastLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	ToastLayout.Padding = UDim.new(0, 6)

	local Notify = function(Title, Message, Duration, Type)
		if (Closing) then
			return
		end

		local Colors = { Success = Theme.Success, Error = Theme.Error }

		local Slot = Instance.new("Frame", Toasts)
		Slot.LayoutOrder = NextOrder()
		Slot.Size = UDim2.new(1, 0, 0, 54)
		Slot.BackgroundTransparency = 1

		local Toast = Instance.new("CanvasGroup", Slot)
		Toast.Size = UDim2.fromScale(1, 1)
		Toast.Position = UDim2.fromScale(1.1, 0)
		Toast.BackgroundColor3 = Theme.Background
		Toast.BackgroundTransparency = 0.15
		Toast.BorderSizePixel = 0

		Rect(Toast, Colors[Type] or Theme.Danger, UDim2.new(0, 2, 1, 0))

		local Heading = Text(Toast, Title, Fonts.Bold, 13, Theme.Text)
		Heading.Position = UDim2.fromOffset(12, 8)
		Heading.Size = UDim2.new(1, -20, 0, 18)
		Heading.TextTruncate = Enum.TextTruncate.AtEnd

		local Body = Text(Toast, Message, Fonts.Regular, 12, Theme.Muted)
		Body.Position = UDim2.fromOffset(12, 28)
		Body.Size = UDim2.new(1, -20, 0, 300)
		Body.TextWrapped = true
		Body.TextYAlignment = Enum.TextYAlignment.Top

		local Resize = function()
			Slot.Size = UDim2.new(1, 0, 0, math.max(54, 38 + Body.TextBounds.Y))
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

		local Hit = Button(Toast, "", Theme.Background)
		Hit.Size = UDim2.fromScale(1, 1)
		Hit.BackgroundTransparency = 1
		Hit.ZIndex = 5
		Hit.Activated:Connect(Dismiss)

		Tween(Toast, Motion.Smooth, { Position = UDim2.new() })

		task.delay(Duration or 3, Dismiss)
	end

	local SetVisible = function(Visible)
		if (Closing or Confirming or not Ready) then
			return
		end

		DragInput = nil
		Main.Visible = Visible

		Tween(Blur, Motion.Fast, { Size = (Visible and BlurEnabled and not Minimized) and BlurSize or 0 })
	end

	local Info = AddTab("Info")
	Info.Button.LayoutOrder = 1000000
	InfoCreated = true

	local LatestVersion = Options and Options.LatestVersion

	Info.AddSection("Interface")
	Info.AddText(`Version {M.Version} BETA`)

	if (LatestVersion and LatestVersion ~= M.Version) then
		Info.AddText(`Update available: {LatestVersion}`)
	end

	local Performance = Info.AddText("")
	local Elapsed = 0
	local Frames = 0

	Connect(RunService.Heartbeat, function(Delta)
		Elapsed += Delta
		Frames += 1

		if (Elapsed < 1) then
			return
		end

		if (Current.Button == Info.Button and Main.Visible and Content.Visible) then
			Performance.Set(`FPS {math.round(Frames / Elapsed)}   Ping {math.round(Player:GetNetworkPing() * 1000)} ms`)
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
			Notify("M-x64 hidden", `Press {HideKey.Get().Name} to show it again.`)
		end
	end)

	Track("Keybind", "Info/ShowHide", HideKey)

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
			Blur.Name = "M-x64Blur"
		end

		SetState(false, false)
	end)

	local Interface = {
		Screen = Screen,
		Version = M.Version,
		SetVisible = SetVisible,
		Destroy = Close,
	}

	local Wrap = function(Tab, TabName)
		local Flag = function(Props)
			return Props.Flag or `{TabName}/{Props.Text}`
		end

		local Api = {
			Select = Tab.Select,
		}

		Api.Section = function(Props)
			return Tab.AddSection(Props.Text)
		end

		Api.Label = function(Props)
			return Tab.AddText(Props.Text)
		end

		Api.Button = function(Props)
			return Tab.AddButton(Props.Text, Props.Callback)
		end

		Api.ConfirmButton = function(Props)
			return Tab.AddConfirmButton(Props.Text, Props.Callback)
		end

		Api.Toggle = function(Props)
			return Track("Toggle", Flag(Props), Tab.AddToggle(Props.Text, Props.Default, Props.Callback), Props.Save)
		end

		Api.Slider = function(Props)
			return Track("Slider", Flag(Props), Tab.AddSlider(Props.Text, Props.Min or 0, Props.Max or 100, Props.Default, Props.Step, Props.Callback), Props.Save)
		end

		Api.Dropdown = function(Props)
			local Element = Tab.AddDropdown(Props.Text, Props.Options or {}, Props.Callback)

			Element.Set(Props.Default, true)

			return Track("Dropdown", Flag(Props), Element, Props.Save)
		end

		Api.Textbox = function(Props)
			local Element = Tab.AddTextbox(Props.Text, Props.Placeholder or "", Props.Callback)

			Element.Set(Props.Default or "", true)

			return Track("Textbox", Flag(Props), Element, Props.Save)
		end

		Api.Keybind = function(Props)
			return Track("Keybind", Flag(Props), Tab.AddKeybind(Props.Text, Props.Default, Props.Callback), Props.Save)
		end

		Api.Progress = function(Props)
			return Tab.AddProgress(Props.Text, Props.Default)
		end

		return Api
	end

	Interface.Tab = function(Props)
		return Wrap(AddTab(Props.Name, Props.Icon), Props.Name)
	end

	Interface.Notify = function(Props)
		Notify(Props.Title or "M-x64", Props.Text or "", Props.Duration, Props.Type)
	end

	Interface.OnClose = function(Callback)
		if (Closed) then
			task.spawn(Callback)
		else
			table.insert(CloseCallbacks, Callback)
		end
	end

	local MainTab = nil

	for _, Kind in ipairs({ "Section", "Label", "Button", "ConfirmButton", "Toggle", "Slider", "Dropdown", "Textbox", "Keybind", "Progress" }) do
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
