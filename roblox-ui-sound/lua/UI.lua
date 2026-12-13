-- UI kit: chunky simulator style (stud-textured headers + buttons, thick outlined text, icon buttons
-- with live 3D models). Every screen builds on these helpers.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Format = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Format"))

local UI = {}
local rgb = Color3.fromRGB

UI.STUDS = "rbxassetid://97998034206557"
UI.SUNBURST = "rbxassetid://88368745825835" -- white rays on transparent (Figma "Mine for Eggs - UI Style")

UI.Colors = {
	Blue = rgb(60, 165, 255),
	Green = rgb(60, 205, 70),
	Red = rgb(235, 70, 70),
	Orange = rgb(255, 150, 40),
	Purple = rgb(165, 95, 245),
	Gray = rgb(120, 125, 138),
	Gold = rgb(255, 205, 50),
	Brown = rgb(200, 115, 70),
	Sand = rgb(235, 175, 70),
	Cash = rgb(95, 235, 70),
	Cyan = rgb(110, 220, 255),
	Body = rgb(38, 44, 84), -- navy panel body (style sheet 2026-11-18)
	BodyTop = rgb(56, 64, 120),
	Ink = rgb(16, 16, 34), -- every outline
	Dark = rgb(22, 24, 40),
	White = rgb(255, 255, 255),
	Text = rgb(255, 255, 255),
	-- kept for older callers
	Wood = rgb(124, 80, 48),
	WoodDark = rgb(82, 50, 28),
}

UI.Font = Enum.Font.FredokaOne
UI.NumberFont = Enum.Font.FredokaOne -- (LuckiestGuy is caps-only: "9.5Qid" read as "9.5QID")

function UI.new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
	end
	if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		o.Font = UI.Font
		o.TextColor3 = UI.Colors.Text
		o.TextScaled = true
		o.BackgroundTransparency = 1
	end
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	if o:IsA("ScrollingFrame") and o.ScrollBarThickness > 0 then -- one chunky gold scrollbar everywhere: kids see there's more below
		o.ScrollBarThickness = math.max(o.ScrollBarThickness, 12)
		o.ScrollBarImageColor3 = UI.Colors.Gold
		o.ScrollBarImageTransparency = 0
	end
	o.Parent = parent
	return o
end

function UI.corner(inst, radius)
	return UI.new("UICorner", { CornerRadius = radius or UDim.new(0, 12) }, inst)
end

function UI.stroke(inst, color, thickness, mode)
	return UI.new("UIStroke", {
		Color = color or rgb(0, 0, 0),
		Thickness = thickness or 3,
		ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, inst)
end

local function darker(c, f)
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(1, s * 1.05), v * (f or 0.72))
end
UI.darker = darker

-- White text with a thick dark outline (the classic simulator look).
function UI.label(parent, text, props)
	local l = UI.new("TextLabel", { Text = text, RichText = true }, parent)
	UI.stroke(l, UI.Colors.Ink, (props and props.StrokeThickness) or 3, Enum.ApplyStrokeMode.Contextual)
	for k, v in pairs(props or {}) do
		if k ~= "StrokeThickness" then
			l[k] = v
		end
	end
	return l
end

-- Tiled stud texture on top of a frame's background (behind its content).
function UI.studs(frame, transparency, tile, radius)
	local img = UI.new("ImageLabel", {
		Name = "Studs",
		BackgroundTransparency = 1,
		Image = UI.STUDS,
		ImageTransparency = transparency or 0.75,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(tile or 30, tile or 30),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, frame)
	if radius then
		UI.corner(img, radius)
	end
	return img
end

-- Sunburst rays behind a header / icon button (like the gamepass icon art). Cropped to the frame, rounded.
function UI.sunburst(frame, transparency, radius)
	local img = UI.new("ImageLabel", {
		Name = "Sunburst",
		BackgroundTransparency = 1,
		Image = UI.SUNBURST,
		ImageTransparency = transparency or 0.82,
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		ZIndex = frame.ZIndex,
	}, frame)
	if radius then
		UI.corner(img, radius)
	end
	return img
end

-- Glossy highlight strip across the top of a button face.
function UI.gloss(face, radius)
	local g = UI.new("Frame", {
		Name = "Gloss",
		BackgroundColor3 = rgb(255, 255, 255),
		BackgroundTransparency = 0.8,
		Size = UDim2.new(1, -12, 0.36, 0),
		Position = UDim2.fromOffset(6, 4),
		ZIndex = face.ZIndex,
	}, face)
	UI.corner(g, radius or UDim.new(0, 10))
	return g
end

-- Diagonal light stripes (the shine on headers / big buttons).
function UI.shine(frame)
	local a, b = rgb(228, 228, 228), rgb(255, 255, 255)
	return UI.new("UIGradient", {
		Rotation = -62,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, a),
			ColorSequenceKeypoint.new(0.16, a),
			ColorSequenceKeypoint.new(0.165, b),
			ColorSequenceKeypoint.new(0.23, b),
			ColorSequenceKeypoint.new(0.235, a),
			ColorSequenceKeypoint.new(0.27, a),
			ColorSequenceKeypoint.new(0.275, b),
			ColorSequenceKeypoint.new(0.3, b),
			ColorSequenceKeypoint.new(0.305, a),
			ColorSequenceKeypoint.new(1, a),
		}),
	}, frame)
end

local function pressable(btn)
	local scale = UI.new("UIScale", { Name = "PressScale" }, btn)
	-- hover: typewriter tick + grow 8% with a little bounce
	btn.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 }):Play()
		require(script.Parent.Sounds).play("Hover")
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.06), { Scale = 0.93 }):Play()
		require(script.Parent.Sounds).play("Click")
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1.08 }):Play()
	end)
end

-- Chunky 3D button: colored stud face on a darker lip, dark outline, outlined label.
-- Returns the TextButton (click it) and the face frame (Face.Label is the text).
function UI.button(parent, text, color, props)
	local btn = UI.new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = darker(color, 0.62),
		BackgroundTransparency = 0,
	}, parent)
	UI.corner(btn, UDim.new(0, 14))
	UI.stroke(btn, UI.Colors.Ink, 3)
	local face = UI.new("Frame", {
		Name = "Face",
		BackgroundColor3 = color,
		Size = UDim2.new(1, 0, 1, -7),
	}, btn)
	UI.corner(face, UDim.new(0, 14))
	UI.studs(face, 0.9, 22, UDim.new(0, 14))
	UI.gloss(face)
	UI.new("UIGradient", {
		Color = ColorSequence.new(rgb(255, 255, 255), rgb(222, 222, 222)),
		Rotation = 90,
	}, face)
	if text then
		UI.label(face, text, {
			Name = "Label",
			Size = UDim2.new(1, -18, 0.7, 0),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
	end
	for k, v in pairs(props or {}) do
		btn[k] = v
	end
	pressable(btn)
	return btn, face
end

function UI.setButtonColor(btn, color)
	btn.BackgroundColor3 = darker(color, 0.62)
	btn.Face.BackgroundColor3 = color
	local st = btn:FindFirstChildOfClass("UIStroke")
	if st then
		st.Color = UI.Colors.Ink
	end
end

-- 3D previews ---------------------------------------------------------------------

local spinning = {} -- [ViewportFrame] = { model, center, speed, angle, tilt }

-- Shows `model` in a ViewportFrame, framed to fit. opts: yaw, pitch, fit (1 = tight), spin (rad/s)
function UI.viewport(parent, model, opts)
	opts = opts or {}
	local vp = UI.new("ViewportFrame", {
		Name = "Preview",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = rgb(175, 175, 175),
		LightColor = rgb(255, 250, 240),
		LightDirection = Vector3.new(-0.6, -1, -0.8),
	}, parent)
	local cam = UI.new("Camera", { FieldOfView = opts.fov or 30 }, vp)
	vp.CurrentCamera = cam
	local piv = model:GetPivot()
	model:PivotTo(piv - piv.Position) -- keep the model's own tilt, move it to the origin
	local base = model:GetPivot()
	model.Parent = vp
	local cf, size = model:GetBoundingBox()
	local center = cf.Position
	local radius = size.Magnitude / 2
	local dist = radius / math.tan(math.rad(cam.FieldOfView / 2)) * (opts.fit or 1.05)
	local yaw, pitch = math.rad(opts.yaw or 205), math.rad(opts.pitch or 12)
	local dir = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
	cam.CFrame = CFrame.lookAt(center + dir * dist, center)
	if opts.spin then
		spinning[vp] = { model = model, center = center, speed = opts.spin, angle = 0, base = base }
		vp.Destroying:Connect(function()
			spinning[vp] = nil
		end)
	end
	return vp, cam
end

RunService.RenderStepped:Connect(function(dt)
	local screenW = Workspace.CurrentCamera.ViewportSize.X
	for vp, s in pairs(spinning) do
		local x = vp.AbsolutePosition.X
		-- skip previews scrolled out of view (the tool shop has 45 of them)
		if vp.Parent and vp.Visible and x < screenW and x + vp.AbsoluteSize.X > 0 then
			local gui = vp:FindFirstAncestorWhichIsA("LayerCollector")
			if gui and gui.Enabled then
				s.angle += dt * s.speed
				s.model:PivotTo(CFrame.new(s.center) * CFrame.Angles(0, s.angle, 0) * CFrame.new(-s.center) * s.base)
			end
		end
	end
end)

-- A flat 2D picture filling `parent` (Shared.UIIcons art instead of a 3D viewport).
function UI.picture(parent, image, scale)
	local s = scale or 0.9
	return UI.new("ImageLabel", {
		Name = "Picture",
		BackgroundTransparency = 1,
		Image = image or "",
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(s, s),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, parent)
end

-- Square icon button with a 3D model and a label along the bottom (Pets / Eggs / Index style).
function UI.iconButton(parent, text, color, model, props)
	local btn = UI.new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = darker(color, 0.55),
		BackgroundTransparency = 0, -- TextButtons default to see-through (UI.new text defaults)
		Size = UDim2.fromOffset(104, 104),
	}, parent)
	UI.corner(btn, UDim.new(0, 16))
	UI.stroke(btn, UI.Colors.Ink, 3.5)
	local face = UI.new("Frame", { Name = "Face", BackgroundColor3 = color, Size = UDim2.new(1, 0, 1, -6) }, btn)
	UI.corner(face, UDim.new(0, 16))
	UI.sunburst(face, 0.78, UDim.new(0, 16))
	UI.gloss(face, UDim.new(0, 12))
	UI.new("UIGradient", { Color = ColorSequence.new(rgb(255, 255, 255), rgb(200, 200, 200)), Rotation = 90 }, face)
	if props and props.Image then
		-- flat 2D sprite icon
		UI.new("ImageLabel", {
			Name = "Sprite",
			BackgroundTransparency = 1,
			Image = props.Image,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.new(0.8, 0, 0.72, 0),
			Position = UDim2.new(0.5, 0, 0, 2),
			AnchorPoint = Vector2.new(0.5, 0),
		}, face)
	elseif model then
		local holder = UI.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 8, 1, 0),
			Position = UDim2.new(0.5, 0, 0, -6),
			AnchorPoint = Vector2.new(0.5, 0),
		}, face)
		UI.viewport(holder, model, { yaw = 210, pitch = 14, fit = 0.78 })
	else
		UI.label(face, props and props.Icon or "", { Size = UDim2.new(0.7, 0, 0.62, 0), Position = UDim2.fromScale(0.15, 0.04) })
	end
	UI.label(face, text, {
		Name = "Label",
		Size = UDim2.new(1, 4, 0, 30),
		Position = UDim2.new(0.5, 0, 1, -4),
		AnchorPoint = Vector2.new(0.5, 1),
		StrokeThickness = 3.5,
	})
	for k, v in pairs(props or {}) do
		if k ~= "Icon" and k ~= "Image" then
			btn[k] = v
		end
	end
	pressable(btn)
	return btn
end

-- screens & scaling -------------------------------------------------------------------

-- Screen-size scale factor (designed at 1600x900, never above 1).
function UI.screenScale()
	local vp = Workspace.CurrentCamera.ViewportSize
	return math.clamp(math.min(vp.X / 1600, vp.Y / 900), 0.45, 1)
end

-- screenScale, shrunk further when obj (offset-sized, directly in a ScreenGui) wouldn't fit on the screen
-- (phones: 1600x900-designed panels/frames were taller than the screen at the 0.45 minimum).
function UI.fitScale(obj, margin)
	local s = UI.screenScale()
	local gui = obj.Parent
	if gui and gui:IsA("LayerCollector") then
		local area = gui.AbsoluteSize
		local w, h = obj.Size.X.Offset, obj.Size.Y.Offset
		margin = margin or 10
		if area.X > 0 and area.Y > 0 then
			if w > 0 and obj.Size.X.Scale == 0 then
				s = math.min(s, (area.X - margin * 2) / w)
			end
			if h > 0 and obj.Size.Y.Scale == 0 then
				s = math.min(s, (area.Y - margin * 2) / h)
			end
		end
	end
	return math.max(s, 0.2)
end

-- Small screens (phones in landscape): the HUD switches to its compact layout.
function UI.isCompact(gui)
	local y = gui and gui.AbsoluteSize.Y or 0
	if y <= 0 then
		y = Workspace.CurrentCamera.ViewportSize.Y
	end
	return y < 560
end

-- Touch screen without a keyboard (Roblox draws its thumbstick + jump button over the bottom corners).
function UI.isTouch()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- Scales one element (around its AnchorPoint) with the screen size.
function UI.autoScale(obj)
	local s = obj:FindFirstChild("AutoScale")
	if s and s:GetAttribute("Hooked") then
		return s -- (already following the screen size; openPanel calls this on every open)
	end
	s = s or UI.new("UIScale", { Name = "AutoScale" }, obj)
	s:SetAttribute("Hooked", true)
	local function update()
		s.Scale = UI.fitScale(obj)
	end
	update()
	task.defer(update) -- (the ScreenGui's AbsoluteSize is 0 until it's parented + laid out)
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		task.defer(update)
	end)
	return s
end

-- gamepad mode ------------------------------------------------------------------------
-- true while the last input came from a controller (button hints show, menus get auto-selected)
local PAD_INPUTS = {
	[Enum.UserInputType.Gamepad1] = true, [Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true, [Enum.UserInputType.Gamepad4] = true,
}
UI.GamepadChanged = Instance.new("BindableEvent")
local padMode = PAD_INPUTS[UserInputService:GetLastInputType()] == true
function UI.gamepadMode()
	return padMode
end
UserInputService.LastInputTypeChanged:Connect(function(t)
	local on
	if PAD_INPUTS[t] then
		on = true
	elseif t == Enum.UserInputType.Keyboard or t == Enum.UserInputType.Touch
		or t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseWheel then
		on = false
	else
		return -- (MouseMovement jitter etc. doesn't switch modes)
	end
	if on ~= padMode then
		padMode = on
		UI.GamepadChanged:Fire(on)
	end
end)

-- Controller button icon (Xbox / PlayStation art from Roblox) that only shows in gamepad mode.
function UI.padBadge(parent, keyCode, props)
	local img = UI.new("ImageLabel", {
		Name = "PadBadge",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(30, 30),
		ZIndex = 8,
		Visible = padMode,
	}, parent)
	local function art()
		local ok, id = pcall(UserInputService.GetImageForKeyCode, UserInputService, keyCode)
		img.Image = ok and id or ""
	end
	art()
	for k, v in pairs(props or {}) do
		img[k] = v
	end
	UI.GamepadChanged.Event:Connect(function(on)
		img.Visible = on
		art()
	end)
	return img
end

-- A ScreenGui that survives respawns. (Scale individual elements with UI.autoScale.)
function UI.screen(name, order)
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	return UI.new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = order or 0,
		IgnoreGuiInset = false,
	}, pg)
end

-- panels -----------------------------------------------------------------------------

-- Modal panels: only one open at a time.
local openPanel = nil
UI.PanelOpened = Instance.new("BindableEvent")

function UI.openPanel(panel)
	if openPanel and openPanel ~= panel then
		openPanel.Visible = false
	end
	openPanel = panel
	panel.Visible = true
	local s = UI.autoScale(panel)
	local target = UI.fitScale(panel)
	s.Scale = target * 0.8
	TweenService:Create(s, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = target }):Play()
	UI.PanelOpened:Fire(panel)
end
function UI.closePanel(panel)
	panel.Visible = false
	if openPanel == panel then
		openPanel = nil
	end
end
function UI.togglePanel(panel)
	if panel.Visible then
		UI.closePanel(panel)
	else
		UI.openPanel(panel)
	end
end
function UI.anyPanelOpen()
	return openPanel ~= nil and openPanel.Visible
end
function UI.currentPanel()
	return (openPanel and openPanel.Visible) and openPanel or nil
end

-- Centered modal: colored stud header with shine + big outlined title + red X, dark stud body.
-- Returns panel, body (body is a transparent frame inside the content area).
function UI.panel(gui, name, title, size, color)
	color = color or UI.Colors.Blue
	local panel = UI.new("Frame", {
		Name = name,
		Size = size,
		Position = UDim2.fromScale(0.5, 0.49), -- (0.52 let tall menus touch the hotbar)
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(255, 255, 255),
		BackgroundTransparency = 0.02,
		Visible = false,
	}, gui)
	UI.autoScale(panel)
	UI.corner(panel, UDim.new(0, 20))
	UI.stroke(panel, UI.Colors.Ink, 5)
	UI.new("UIGradient", { Color = ColorSequence.new(UI.Colors.BodyTop, UI.Colors.Body), Rotation = 90 }, panel)
	UI.studs(panel, 0.95, 30, UDim.new(0, 20))

	local header = UI.new("Frame", {
		Name = "Header",
		BackgroundColor3 = color,
		Size = UDim2.new(1, 0, 0, 84),
		ZIndex = 2,
	}, panel)
	UI.corner(header, UDim.new(0, 20))
	UI.new("Frame", { -- squares off the header's bottom corners
		BackgroundColor3 = color,
		Size = UDim2.new(1, 0, 0, 24),
		Position = UDim2.new(0, 0, 1, -24),
		ZIndex = 0,
	}, header)
	UI.sunburst(header, 0.8, UDim.new(0, 20))
	UI.new("UIGradient", { Color = ColorSequence.new(rgb(255, 255, 255), rgb(205, 205, 205)), Rotation = 90 }, header)
	UI.new("Frame", { -- dark rim under the header
		Name = "Rim",
		BackgroundColor3 = darker(color, 0.45),
		Size = UDim2.new(1, 0, 0, 5),
		Position = UDim2.new(0, 0, 1, 0),
		ZIndex = 2,
	}, header)
	UI.label(header, title, {
		Name = "Title",
		Size = UDim2.new(1, -140, 0, 60),
		Position = UDim2.new(0, 28, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		TextXAlignment = Enum.TextXAlignment.Left,
		StrokeThickness = 4.5,
		ZIndex = 3,
	})
	local close = UI.button(header, "X", UI.Colors.Red, {
		Name = "Close",
		Size = UDim2.fromOffset(68, 68),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		ZIndex = 3,
	})
	close.Face.Label.Size = UDim2.fromScale(0.62, 0.62)
	UI.padBadge(close, Enum.KeyCode.ButtonB, { Position = UDim2.new(0, -10, 1, -18), Size = UDim2.fromOffset(32, 32) })
	close.MouseButton1Click:Connect(function()
		UI.closePanel(panel)
	end)
	local body = UI.new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -40, 1, -112),
		Position = UDim2.fromOffset(20, 100),
	}, panel)
	return panel, body
end

function UI.setTitle(panel, text)
	panel.Header.Title.Text = text
end

-- Hover tooltip (tap on phones): one shared label that follows the mouse. textFn() is re-read every 0.5 s
-- while it shows (timers keep counting).
local tipLabel, tipOwner
function UI.tip(obj, textFn)
	local function ensure()
		if tipLabel and tipLabel.Parent then
			return
		end
		local g = UI.screen("TooltipUI", 60)
		g.IgnoreGuiInset = true -- (positions = raw mouse coordinates)
		tipLabel = UI.new("TextLabel", {
			Name = "Tip",
			BackgroundColor3 = UI.Colors.Ink,
			BackgroundTransparency = 0.08,
			TextScaled = false,
			TextSize = 24,
			RichText = true,
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromOffset(0, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			Visible = false,
			ZIndex = 20,
		}, g)
		UI.corner(tipLabel, UDim.new(0, 10))
		UI.stroke(tipLabel, rgb(255, 255, 255), 2).Transparency = 0.6
		UI.new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, tipLabel)
	end
	local function place()
		local p = UserInputService:GetMouseLocation()
		tipLabel.Position = UDim2.fromOffset(p.X + 18, p.Y - 10)
	end
	local function hide()
		if tipOwner == obj and tipLabel then
			tipLabel.Visible = false
			tipOwner = nil
		end
	end
	local function show(at)
		ensure()
		tipOwner = obj
		tipLabel.Text = textFn()
		if at then
			tipLabel.Position = UDim2.fromOffset(at.X + 18, at.Y + 30)
		else
			place()
		end
		tipLabel.Visible = true
		task.spawn(function()
			while tipOwner == obj and obj.Parent and obj.Visible do
				task.wait(0.5)
				if tipOwner == obj then
					tipLabel.Text = textFn()
				end
			end
			hide()
		end)
	end
	obj.MouseEnter:Connect(function()
		show()
	end)
	obj.MouseMoved:Connect(function()
		if tipOwner == obj then
			place()
		end
	end)
	obj.MouseLeave:Connect(hide)
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			show(input.Position)
			task.delay(2.5, hide)
		end
	end)
end

-- misc --------------------------------------------------------------------------------

UI.comma = Format.comma
UI.short = Format.short

-- Floating text above a world position (damage numbers, +coins).
function UI.floatText(worldPos, text, color, size, rise, duration)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.CFrame = CFrame.new(worldPos)
	anchor.Parent = Workspace.CurrentCamera
	local bb = UI.new("BillboardGui", {
		Size = UDim2.fromOffset(size or 120, (size or 120) * 0.4),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 120,
	}, anchor)
	local l = UI.label(bb, text, { Size = UDim2.fromScale(1, 1), TextColor3 = color or UI.Colors.White })
	local d = duration or 0.8
	TweenService:Create(anchor, TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(worldPos + Vector3.new(0, rise or 3, 0)) }):Play()
	TweenService:Create(l, TweenInfo.new(d * 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, d * 0.5), { TextTransparency = 1 }):Play()
	local st = l:FindFirstChildOfClass("UIStroke")
	if st then
		TweenService:Create(st, TweenInfo.new(d * 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, d * 0.5), { Transparency = 1 }):Play()
	end
	game:GetService("Debris"):AddItem(anchor, d + 0.1)
end

-- Rainbow gradient for text/frames (Rainbow variant labels).
function UI.rainbow(inst)
	for _, g in ipairs(inst:GetChildren()) do
		if g:IsA("UIGradient") then
			g:Destroy() -- only one gradient can apply
		end
	end
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 * 0.85, 0.8, 1)))
	end
	return UI.new("UIGradient", { Color = ColorSequence.new(keys) }, inst)
end

return UI
