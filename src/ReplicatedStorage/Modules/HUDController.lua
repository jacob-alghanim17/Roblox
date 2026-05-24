-- HUDController.lua
-- WHAT: Shared helpers for building and updating HUD elements.
-- LEARNING: Splitting UI logic into a module keeps LocalScripts short and readable.

local HUDController = {}

function HUDController.makeLabel(props: {
	Name: string,
	Parent: Instance,
	Size: UDim2?,
	Position: UDim2?,
	Text: string?,
	TextSize: number?,
	Font: Enum.Font?,
	TextColor3: Color3?,
	TextXAlignment: Enum.TextXAlignment?,
	BackgroundTransparency: number?,
})
	local label = Instance.new("TextLabel")
	label.Name = props.Name
	label.Size = props.Size or UDim2.fromOffset(200, 24)
	label.Position = props.Position or UDim2.fromOffset(0, 0)
	label.BackgroundTransparency = props.BackgroundTransparency or 1
	label.TextColor3 = props.TextColor3 or Color3.fromRGB(255, 255, 255)
	label.Font = props.Font or Enum.Font.GothamBold
	label.TextSize = props.TextSize or 16
	label.Text = props.Text or ""
	label.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	label.Parent = props.Parent
	return label
end

function HUDController.makeBar(props: {
	Name: string,
	Parent: Instance,
	Size: UDim2,
	Position: UDim2,
	BackgroundColor: Color3?,
	FillColor: Color3?,
})
	local background = Instance.new("Frame")
	background.Name = props.Name
	background.Size = props.Size
	background.Position = props.Position
	background.BackgroundColor3 = props.BackgroundColor or Color3.fromRGB(30, 30, 30)
	background.BorderSizePixel = 0
	background.Parent = props.Parent

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = props.FillColor or Color3.fromRGB(80, 220, 120)
	fill.BorderSizePixel = 0
	fill.Parent = background

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = background

	local fillCorner = corner:Clone()
	fillCorner.Parent = fill

	return background, fill
end

function HUDController.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

return HUDController
