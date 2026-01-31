-- ===============================
-- ESP FLECHA DETRÁS CON DISTANCIA + TOGGLE
-- ===============================

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local ArrowTable = {}

-- Toggle global
_G.ArrowESP = not _G.ArrowESP

-- Crear flecha para un jugador
local function crearFlecha(plr)
    local screenGui = Instance.new("ScreenGui")
    screenGui.ResetOnSpawn = false
    screenGui.Parent = CoreGui

    local arrow = Instance.new("Frame")
    arrow.Size = UDim2.new(0, 30, 0, 30)
    arrow.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    arrow.BorderSizePixel = 0
    arrow.AnchorPoint = Vector2.new(0.5, 0.5)
    arrow.Visible = _G.ArrowESP
    arrow.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = arrow

    local distText = Instance.new("TextLabel")
    distText.Size = UDim2.new(1, 0, 0.5, 0)
    distText.Position = UDim2.new(0, 0, 0, -15)
    distText.BackgroundTransparency = 1
    distText.TextColor3 = Color3.fromRGB(255, 255, 255)
    distText.TextScaled = true
    distText.TextStrokeTransparency = 0
    distText.Font = Enum.Font.SourceSansBold
    distText.Text = ""
    distText.Parent = arrow

    ArrowTable[plr] = {Gui = screenGui, Arrow = arrow, Text = distText}
end

-- Función para actualizar flecha
local function actualizarFlecha(plr)
    local data = ArrowTable[plr]
    if not data then return end
    data.Arrow.Visible = _G.ArrowESP

    if not _G.ArrowESP then return end

    local char = plr.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        data.Arrow.Visible = false
        return
    end

    local hrp = char.HumanoidRootPart
    local camCF = Camera.CFrame
    local toPlayer = hrp.Position - camCF.Position
    local forward = camCF.LookVector
    local dot = forward:Dot(toPlayer.Unit)

    if dot < 0 then -- jugador detrás
        data.Arrow.Visible = true

        local camRight = camCF.RightVector
        local angle = math.atan2(toPlayer:Dot(camRight), toPlayer:Dot(forward))
        data.Arrow.Rotation = math.deg(angle)

        data.Arrow.Position = UDim2.new(0.5, math.sin(angle) * 200, 0.5, -math.cos(angle) * 200)

        local distancia = math.floor(toPlayer.Magnitude)
        data.Text.Text = tostring(distancia)
    else
        data.Arrow.Visible = false
    end
end

-- Aplicar a todos los jugadores existentes
for _, plr in pairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        crearFlecha(plr)
    end
end

-- Detectar jugadores nuevos
Players.PlayerAdded:Connect(function(plr)
    if plr ~= LocalPlayer then
        crearFlecha(plr)
    end
end)

-- Actualizar cada frame
RunService.RenderStepped:Connect(function()
    for plr, _ in pairs(ArrowTable) do
        actualizarFlecha(plr)
    end
end)

-- Función para activar/desactivar Arrow ESP
function ToggleArrowESP()
    _G.ArrowESP = not _G.ArrowESP
    for _, data in pairs(ArrowTable) do
        data.Arrow.Visible = _G.ArrowESP
    end
end

-- EJEMPLO: ejecutar ToggleArrowESP() para cambiar estado
-- ToggleArrowESP()
