--!strict

local UIStyle = {}

UIStyle.RarityColors = {
	Common = Color3.fromRGB(210, 220, 232),
	Uncommon = Color3.fromRGB(98, 224, 145),
	Rare = Color3.fromRGB(88, 212, 255),
	Sovereign = Color3.fromRGB(212, 130, 255),
}

function UIStyle.StylePanel(frame: GuiObject, radiusPx: number, strokeColor: Color3?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.4
	stroke.Transparency = 0.35
	stroke.Color = strokeColor or Color3.fromRGB(82, 182, 228)
	stroke.Parent = frame

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new(Color3.fromRGB(28, 36, 52), Color3.fromRGB(14, 18, 28))
	grad.Parent = frame
end

function UIStyle.AddCorner(parent: GuiObject, radiusPx: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = parent
end

function UIStyle.ClearChildren(container: ScrollingFrame)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function UIStyle.AddRow(
	parent: ScrollingFrame,
	order: number,
	title: string,
	subtitle: string,
	btnText: string?,
	onClick: (() -> ())?,
	secondBtnText: string?,
	onSecondClick: (() -> ())?,
	titleColor: Color3?
)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 58)
	row.LayoutOrder = order
	row.BackgroundColor3 = Color3.fromRGB(22, 28, 40)
	row.Parent = parent
	UIStyle.AddCorner(row, 8)

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Transparency = 0.6
	stroke.Color = Color3.fromRGB(70, 120, 160)
	stroke.Parent = row

	local rightPad = if secondBtnText then -194 elseif btnText then -104 else -16
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, rightPad, 1, -8)
	text.Position = UDim2.fromOffset(10, 4)
	text.BackgroundTransparency = 1
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Font = Enum.Font.GothamMedium
	text.TextSize = 12
	text.TextWrapped = true
	text.TextColor3 = titleColor or Color3.fromRGB(228, 238, 248)
	text.Text = title .. "\n" .. subtitle
	text.Parent = row

	local function makeBtn(label: string, offsetRight: number, color: Color3, cb: () -> ())
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(82, 34)
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.Position = UDim2.new(1, offsetRight, 0.5, 0)
		btn.BackgroundColor3 = color
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.TextColor3 = Color3.fromRGB(240, 250, 255)
		btn.Text = label
		btn.Parent = row
		UIStyle.AddCorner(btn, 6)
		btn.Activated:Connect(cb)
	end

	if btnText and onClick then
		makeBtn(btnText, -8, Color3.fromRGB(36, 102, 142), onClick)
	end
	if secondBtnText and onSecondClick then
		makeBtn(secondBtnText, -96, Color3.fromRGB(108, 78, 42), onSecondClick)
	end
end

return UIStyle
