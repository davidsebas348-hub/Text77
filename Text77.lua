--// ESP CRIMINALS (modelo real con AudioEmitter)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Toggle
if _G.ESPActivo == nil then
    _G.ESPActivo = false
end

_G.ESPActivo = not _G.ESPActivo

--------------------------------------------------
-- BUSCAR MODELO REAL
--------------------------------------------------

local function getRealModel(player)

    for _,model in pairs(workspace:GetChildren()) do
        if model:IsA("Model") and model.Name == player.Name then

            if model:FindFirstChildWhichIsA("AudioEmitter", true) then
                return model
            end

        end
    end

end

--------------------------------------------------
-- CREAR / ELIMINAR ESP
--------------------------------------------------

local function actualizarHighlight(player)

    local model = getRealModel(player)
    if not model then return end

    local highlight = model:FindFirstChild("ESP_CRIMINALS")

    if player.Team and player.Team.Name == "Criminals" and _G.ESPActivo then

        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "ESP_CRIMINALS"
            highlight.Adornee = model
            highlight.FillColor = Color3.fromRGB(0,255,0)
            highlight.OutlineColor = Color3.fromRGB(0,255,0)
            highlight.FillTransparency = 0.5
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = model
        end

    else

        if highlight then
            highlight:Destroy()
        end

    end

end

--------------------------------------------------
-- APLICAR ESP
--------------------------------------------------

local function aplicarESP(player)

    if player == LocalPlayer then return end

    local function actualizar()
        actualizarHighlight(player)
    end

    task.spawn(function()
        while player.Parent and _G.ESPActivo do
            actualizar()
            task.wait(1)
        end
    end)

    player.CharacterAdded:Connect(function()
        task.wait(1)
        actualizar()
    end)

    player:GetPropertyChangedSignal("Team"):Connect(function()
        actualizar()
    end)

end

--------------------------------------------------
-- ACTIVAR / DESACTIVAR
--------------------------------------------------

if _G.ESPActivo then

    for _,player in pairs(Players:GetPlayers()) do
        aplicarESP(player)
    end

    Players.PlayerAdded:Connect(aplicarESP)

    print("ESP CRIMINALS ACTIVADO ✅")

else

    for _,obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Highlight") and obj.Name == "ESP_CRIMINALS" then
            obj:Destroy()
        end
    end

    print("ESP DESACTIVADO ❌")

end
