--!nonstrict

local Lighting = game:GetService("Lighting")

local old = Lighting:FindFirstChild("SNAtmosphere")
if old then
	old:Destroy()
end
local old2 = Lighting:FindFirstChild("SNColor")
if old2 then
	old2:Destroy()
end
local old3 = Lighting:FindFirstChild("SNBloom")
if old3 then
	old3:Destroy()
end

local atmosphere = Instance.new("Atmosphere")
atmosphere.Name = "SNAtmosphere"
atmosphere.Density = 0.32
atmosphere.Offset = 0.25
atmosphere.Color = Color3.fromRGB(70, 82, 110)
atmosphere.Decay = Color3.fromRGB(24, 28, 48)
atmosphere.Glare = 0.08
atmosphere.Haze = 1.2
atmosphere.Parent = Lighting

local color = Instance.new("ColorCorrectionEffect")
color.Name = "SNColor"
color.Brightness = -0.06
color.Contrast = 0.12
color.Saturation = -0.08
color.TintColor = Color3.fromRGB(235, 240, 255)
color.Enabled = true
color.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "SNBloom"
bloom.Intensity = 0.25
bloom.Size = 24
bloom.Threshold = 1.1
bloom.Enabled = true
bloom.Parent = Lighting

return true
