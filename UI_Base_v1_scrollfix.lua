-- UI | Base visual funcional
-- LocalScript para Roblox. Interfaz visual; los interruptores son estados locales
-- y no ejecutan acciones sobre otros jugadores ni modifican el juego.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("CustomPremiumUI")
if old then old:Destroy() end

local COLORS = {
    background = Color3.fromRGB(13, 15, 19),
    header = Color3.fromRGB(19, 21, 27),
    sidebar = Color3.fromRGB(16, 18, 23),
    panel = Color3.fromRGB(23, 25, 31),
    card = Color3.fromRGB(25, 27, 34),
    border = Color3.fromRGB(48, 52, 62),
    text = Color3.fromRGB(241, 243, 248),
    muted = Color3.fromRGB(150, 157, 171),
    blue = Color3.fromRGB(55, 115, 245),
    green = Color3.fromRGB(25, 205, 105),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, thickness)
    return create("UIStroke", {
        Color = color or COLORS.border,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function tween(object, properties, duration)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local Screen = create("ScreenGui", {
    Name = "CustomPremiumUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local Main = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(760, 430),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Screen)
corner(Main, 12)
stroke(Main, Color3.fromRGB(61, 66, 78), 1)

local UIScale = create("UIScale", { Scale = 1 }, Main)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local safe = GuiService:GetGuiInset()
    local availableX = math.max(320, viewport.X - 24)
    local availableY = math.max(260, viewport.Y - safe.Y - 24)
    UIScale.Scale = math.min(1, availableX / 760, availableY / 430)
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Barra superior
local Header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundColor3 = COLORS.header,
    BorderSizePixel = 0,
}, Main)

local BrandMark = create("Frame", {
    Position = UDim2.fromOffset(17, 15),
    Size = UDim2.fromOffset(32, 32),
    BackgroundColor3 = COLORS.blue,
    BorderSizePixel = 0,
    Rotation = 12,
}, Header)
corner(BrandMark, 7)
create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "U",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 19,
}, BrandMark)

create("TextLabel", {
    Position = UDim2.fromOffset(60, 8),
    Size = UDim2.fromOffset(130, 25),
    BackgroundTransparency = 1,
    Text = "UI",
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

create("TextLabel", {
    Position = UDim2.fromOffset(60, 31),
    Size = UDim2.fromOffset(150, 20),
    BackgroundTransparency = 1,
    Text = "v1.0  |  Premium",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Header)

local HeaderButtons = create("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 10),
    Size = UDim2.fromOffset(105, 30),
    BackgroundTransparency = 1,
}, Header)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 5),
}, HeaderButtons)

local function headerButton(label, callback)
    local button = create("TextButton", {
        Size = UDim2.fromOffset(30, 28),
        BackgroundColor3 = Color3.fromRGB(35, 38, 46),
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = COLORS.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 15,
        AutoButtonColor = false,
    }, HeaderButtons)
    corner(button, 6)
    button.MouseEnter:Connect(function()
        tween(button, { BackgroundColor3 = Color3.fromRGB(54, 59, 71) }, 0.12)
    end)
    button.MouseLeave:Connect(function()
        tween(button, { BackgroundColor3 = Color3.fromRGB(35, 38, 46) }, 0.12)
    end)
    button.Activated:Connect(callback)
    return button
end

-- Pestañas superiores
local Tabs = create("Frame", {
    Position = UDim2.fromOffset(205, 11),
    Size = UDim2.new(1, -325, 0, 43),
    BackgroundTransparency = 1,
}, Header)

create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Tabs)

-- Zona principal: perfil a la izquierda y contenido a la derecha
local Body = create("Frame", {
    Position = UDim2.fromOffset(0, 64),
    Size = UDim2.new(1, 0, 1, -64),
    BackgroundTransparency = 1,
}, Main)

local Sidebar = create("ScrollingFrame", {
    Name = "ProfileSidebar",
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(0, 190, 1, 0),
    BackgroundColor3 = COLORS.sidebar,
    BorderSizePixel = 0,
    Active = true,
    ScrollingEnabled = true,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.blue,
    ScrollBarImageTransparency = 0.12,
    CanvasSize = UDim2.new(0, 0, 0, 420),
    AutomaticCanvasSize = Enum.AutomaticSize.None,
    VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
}, Body)

local SideDivider = create("Frame", {
    Position = UDim2.new(1, -1, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = COLORS.border,
    BorderSizePixel = 0,
    Active = false,
}, Sidebar)

local AvatarBox = create("Frame", {
    Position = UDim2.fromOffset(17, 16),
    Size = UDim2.new(1, -34, 0, 205),
    BackgroundColor3 = Color3.fromRGB(18, 20, 25),
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Sidebar)
corner(AvatarBox, 10)
stroke(AvatarBox, COLORS.border, 1)

local Avatar = create("ImageLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.53),
    Size = UDim2.fromScale(0.88, 0.88),
    BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Fit,
}, AvatarBox)

task.spawn(function()
    local ok, image = pcall(function()
        return Players:GetUserThumbnailAsync(
            LocalPlayer.UserId,
            Enum.ThumbnailType.AvatarBust,
            Enum.ThumbnailSize.Size420x420
        )
    end)
    if ok then Avatar.Image = image end
end)

local OnlineDot = create("Frame", {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 12),
    Size = UDim2.fromOffset(10, 10),
    BackgroundColor3 = COLORS.green,
    BorderSizePixel = 0,
}, AvatarBox)
corner(OnlineDot, 10)

create("TextLabel", {
    Position = UDim2.fromOffset(20, 232),
    Size = UDim2.new(1, -40, 0, 24),
    BackgroundTransparency = 1,
    Text = LocalPlayer.DisplayName,
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamSemibold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, Sidebar)

create("TextLabel", {
    Position = UDim2.fromOffset(20, 255),
    Size = UDim2.new(1, -40, 0, 20),
    BackgroundTransparency = 1,
    Text = "●  En línea",
    TextColor3 = COLORS.green,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Sidebar)

create("Frame", {
    Position = UDim2.fromOffset(17, 286),
    Size = UDim2.new(1, -34, 0, 1),
    BackgroundColor3 = COLORS.border,
    BorderSizePixel = 0,
}, Sidebar)

local Info = create("Frame", {
    Position = UDim2.fromOffset(17, 299),
    Size = UDim2.new(1, -34, 0, 49),
    BackgroundColor3 = COLORS.card,
    BorderSizePixel = 0,
}, Sidebar)
corner(Info, 7)
stroke(Info, COLORS.border, 1)

create("TextLabel", {
    Position = UDim2.fromOffset(10, 5),
    Size = UDim2.new(0.55, 0, 0, 18),
    BackgroundTransparency = 1,
    Text = "Versión",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Info)
create("TextLabel", {
    Position = UDim2.new(0.55, 0, 0, 5),
    Size = UDim2.new(0.4, -8, 0, 18),
    BackgroundTransparency = 1,
    Text = "v1.0",
    TextColor3 = COLORS.text,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right,
}, Info)
create("TextLabel", {
    Position = UDim2.fromOffset(10, 25),
    Size = UDim2.new(0.55, 0, 0, 18),
    BackgroundTransparency = 1,
    Text = "Estado",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Info)
create("TextLabel", {
    Position = UDim2.new(0.55, 0, 0, 25),
    Size = UDim2.new(0.4, -8, 0, 18),
    BackgroundTransparency = 1,
    Text = "Lista",
    TextColor3 = COLORS.green,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right,
}, Info)

local DiscordButton = create("TextButton", {
    Position = UDim2.fromOffset(17, 360),
    Size = UDim2.new(1, -34, 0, 42),
    BackgroundColor3 = COLORS.card,
    BorderSizePixel = 0,
    Text = "Discord",
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamSemibold,
    TextSize = 13,
    AutoButtonColor = false,
}, Sidebar)
corner(DiscordButton, 7)
stroke(DiscordButton, COLORS.border, 1)
DiscordButton.MouseEnter:Connect(function()
    tween(DiscordButton, { BackgroundColor3 = Color3.fromRGB(38, 43, 55) }, 0.12)
end)
DiscordButton.MouseLeave:Connect(function()
    tween(DiscordButton, { BackgroundColor3 = COLORS.card }, 0.12)
end)
DiscordButton.Activated:Connect(function()
    -- Roblox no ofrece copiar al portapapeles en LocalScript estándar.
    -- El enlace queda disponible en el atributo para integrarlo con un botón
    -- de copia compatible con el entorno autorizado.
    DiscordButton:SetAttribute("Invite", "https://discord.gg/frTCyyucE")
    DiscordButton.Text = "discord.gg/frTCyyucE"
end)

-- Panel de páginas
local Content = create("Frame", {
    Position = UDim2.fromOffset(190, 0),
    Size = UDim2.new(1, -190, 1, 0),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
}, Body)

local PageTitle = create("TextLabel", {
    Position = UDim2.fromOffset(28, 22),
    Size = UDim2.new(1, -56, 0, 30),
    BackgroundTransparency = 1,
    Text = "Inicio",
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Content)

local PageSubtitle = create("TextLabel", {
    Position = UDim2.fromOffset(28, 52),
    Size = UDim2.new(1, -56, 0, 22),
    BackgroundTransparency = 1,
    Text = "Bienvenido. Selecciona una pestaña para comenzar.",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Content)

local Cards = create("ScrollingFrame", {
    Position = UDim2.fromOffset(20, 88),
    Size = UDim2.new(1, -40, 1, -105),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.blue,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Content)

create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Cards)

create("UIPadding", {
    PaddingBottom = UDim.new(0, 8),
}, Cards)

local toggleStates = {}

local function addToggle(name, description, defaultValue)
    local card = create("Frame", {
        Size = UDim2.new(1, -4, 0, 68),
        BackgroundColor3 = COLORS.card,
        BorderSizePixel = 0,
    }, Cards)
    corner(card, 9)
    stroke(card, Color3.fromRGB(39, 43, 52), 1)

    create("TextLabel", {
        Position = UDim2.fromOffset(17, 10),
        Size = UDim2.new(1, -100, 0, 22),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = COLORS.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)

    create("TextLabel", {
        Position = UDim2.fromOffset(17, 33),
        Size = UDim2.new(1, -105, 0, 20),
        BackgroundTransparency = 1,
        Text = description or "Activar o desactivar esta opción",
        TextColor3 = COLORS.muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    local state = defaultValue == true
    local switch = create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -17, 0.5, 0),
        Size = UDim2.fromOffset(48, 25),
        BackgroundColor3 = state and COLORS.blue or Color3.fromRGB(54, 58, 68),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, card)
    corner(switch, 20)

    local knob = create("Frame", {
        Position = state and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(19, 19),
        BackgroundColor3 = Color3.fromRGB(245, 247, 251),
        BorderSizePixel = 0,
    }, switch)
    corner(knob, 20)

    toggleStates[name] = state
    switch.Activated:Connect(function()
        state = not state
        toggleStates[name] = state
        tween(switch, {
            BackgroundColor3 = state and COLORS.blue or Color3.fromRGB(54, 58, 68)
        }, 0.16)
        tween(knob, {
            Position = state and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
        }, 0.16)
    end)
end

local pageDefinitions = {
    Inicio = {
        subtitle = "Bienvenido. Esta es tu interfaz principal.",
        options = {
            { "Rendimiento", "Preferencias visuales de rendimiento", false },
            { "Seguridad", "Estado informativo de la interfaz", true },
            { "Interfaz", "Personaliza la apariencia del menú", false },
        },
    },
    Jugador = {
        subtitle = "Opciones de interfaz para el perfil local.",
        options = {
            { "Mostrar avatar", "Mostrar la vista del avatar en el panel", true },
            { "Indicador en línea", "Mostrar el estado del usuario", true },
        },
    },
    Visual = {
        subtitle = "Controles visuales de demostración.",
        options = {
            { "Player ESP", "Interruptor de muestra; sin efecto en el juego", false },
            { "FOV Circle", "Interruptor de muestra; sin efecto en el juego", false },
            { "Mostrar nombres", "Interruptor de muestra; sin efecto en el juego", false },
        },
    },
    Combate = {
        subtitle = "Panel visual; no modifica el combate del juego.",
        options = {
            { "Indicador visual", "Activar el indicador de la interfaz", false },
            { "Marcador de objetivo", "Solo estado visual de demostración", false },
        },
    },
    Car = {
        subtitle = "Opciones de la pestaña de vehículos.",
        options = {
            { "Panel de vehículo", "Mostrar u ocultar el panel local", false },
        },
    },
    Configs = {
        subtitle = "Preferencias de esta interfaz.",
        options = {
            { "Animaciones", "Usar transiciones suaves en los controles", true },
            { "Recordar pestaña", "Preferencia visual de demostración", false },
        },
    },
}

local currentPage = "Inicio"
local function clearCards()
    for _, child in ipairs(Cards:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end

local tabButtons = {}
local function openPage(page)
    currentPage = page
    local definition = pageDefinitions[page]
    if not definition then return end

    PageTitle.Text = page
    PageSubtitle.Text = definition.subtitle
    clearCards()

    for _, option in ipairs(definition.options) do
        addToggle(option[1], option[2], toggleStates[option[1]] ~= nil and toggleStates[option[1]] or option[3])
    end

    for name, button in pairs(tabButtons) do
        local active = name == page
        tween(button, {
            BackgroundColor3 = active and Color3.fromRGB(31, 48, 79) or Color3.fromRGB(25, 27, 34),
        }, 0.15)
        local outline = button:FindFirstChildOfClass("UIStroke")
        if outline then
            outline.Color = active and COLORS.blue or Color3.fromRGB(39, 43, 52)
        end
        button.TextColor3 = active and Color3.new(1, 1, 1) or COLORS.muted
    end
end

local tabNames = { "Inicio", "Jugador", "Visual", "Combate", "Car", "Configs" }
for index, name in ipairs(tabNames) do
    local button = create("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(({ Inicio = 62, Jugador = 68, Visual = 60, Combate = 76, Car = 42, Configs = 62 })[name], 42),
        BackgroundColor3 = COLORS.card,
        BorderSizePixel = 0,
        Text = name,
        TextColor3 = COLORS.muted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        AutoButtonColor = false,
        LayoutOrder = index,
    }, Tabs)
    corner(button, 8)
    stroke(button, Color3.fromRGB(39, 43, 52), 1)
    button.Activated:Connect(function() openPage(name) end)
    tabButtons[name] = button
end

-- Arrastrar desde la barra superior
local dragging = false
local dragInput, dragStart, startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local minimized = false
local normalSize = Main.Size
headerButton("—", function()
    minimized = not minimized
    Body.Visible = not minimized
    tween(Main, { Size = minimized and UDim2.fromOffset(760, 64) or normalSize }, 0.2)
end)
headerButton("□", function()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local maxWidth = math.max(320, viewport.X - 24)
    local maxHeight = math.max(260, viewport.Y - 40)
    local width = math.min(900, maxWidth)
    local height = math.min(520, maxHeight)
    normalSize = UDim2.fromOffset(width, height)
    tween(Main, { Size = normalSize }, 0.2)
    updateScale()
end)
headerButton("×", function()
    Screen:Destroy()
end)

openPage("Inicio")
