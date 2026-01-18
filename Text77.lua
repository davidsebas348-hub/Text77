--// ESP HIGHLIGHT Toggle - Jugadores sin Tool
--// RAW / LOCAL

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Toggle global
if _G.ESPActivo == nil then
    _G.ESPActivo = false
end

-- Cambiar estado
_G.ESPActivo = not _G.ESPActivo

-- Función para crear o eliminar Highlight
local function actualizarHighlight(character, tieneTool)
    if not character then return end

    local highlight = character:FindFirstChild("ESP_HIGHLIGHT")
    
    if tieneTool or not _G.ESPActivo then
        -- Si tiene Tool o ESP desactivado, eliminar highlight
        if highlight then
            highlight:Destroy()
        end
    else
        -- Crear highlight si no existe y ESP activo
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "ESP_HIGHLIGHT"
            highlight.Adornee = character
            highlight.FillColor = Color3.fromRGB(0, 255, 0) -- VERDE
            highlight.OutlineColor = Color3.fromRGB(0, 255, 0)
            highlight.FillTransparency = 0.5
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = character
        end
    end
end

-- Función para revisar si un jugador tiene Tool
local function tieneTool(player)
    for _, item in pairs(player:WaitForChild("Backpack"):GetChildren()) do
        if item:IsA("Tool") then
            return true
        end
    end
    if player.Character then
        for _, item in pairs(player.Character:GetChildren()) do
            if item:IsA("Tool") then
                return true
            end
        end
    end
    return false
end

-- Función para aplicar ESP dinámico
local Seguimientos = {} -- Guardar tareas para desconectar si se desactiva

local function aplicarESP(player)
    if player == LocalPlayer then return end

    local actualizar
    actualizar = function()
        local tiene = tieneTool(player)
        if player.Character then
            actualizarHighlight(player.Character, tiene)
        end
    end

    -- Task loop
    local tarea = task.spawn(function()
        while player.Parent and _G.ESPActivo do
            actualizar()
            task.wait(0.5)
        end
    end)
    table.insert(Seguimientos, tarea)

    -- Actualizar cuando reaparece el Character
    player.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        actualizar()
    end)
end

-- Activar o desactivar ESP para todos los jugadores
if _G.ESPActivo then
    for _, player in pairs(Players:GetPlayers()) do
        aplicarESP(player)
    end
    Players.PlayerAdded:Connect(function(player)
        aplicarESP(player)
    end)
    print("ESP ACTIVADO ✅")
else
    -- Desactivar: eliminar todos los highlights
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character then
            local highlight = player.Character:FindFirstChild("ESP_HIGHLIGHT")
            if highlight then
                highlight:Destroy()
            end
        end
    end
    print("ESP DESACTIVADO ❌")
end
