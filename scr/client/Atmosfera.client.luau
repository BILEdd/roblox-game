-- LocalScript: iluminação fria e pós-processamento do laboratório
local Lighting = game:GetService("Lighting")
Lighting.ClockTime, Lighting.Brightness = 0, 1
Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(92, 106, 112), Color3.fromRGB(30, 38, 45)
Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0.3, 0.6

local function efeito(classe, props)
	local e = Instance.new(classe)
	for k, v in props do e[k] = v end
	e.Parent = Lighting
end
efeito("BloomEffect", { Intensity = 0.5, Size = 20, Threshold = 1.4 })
efeito("ColorCorrectionEffect", { Contrast = 0.12, Saturation = -0.12, TintColor = Color3.fromRGB(232, 248, 250) })
