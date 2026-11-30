local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local defaultTheme = {
    background = Color3.fromRGB(19, 20, 23),
    rail = Color3.fromRGB(15, 16, 19),
    card = Color3.fromRGB(26, 28, 32),
    control = Color3.fromRGB(37, 40, 46),
    line = Color3.fromRGB(47, 50, 57),
    text = Color3.fromRGB(244, 245, 247),
    muted = Color3.fromRGB(167, 174, 185),
    accent = Color3.fromRGB(255, 160, 80),
    accentSurface = Color3.fromRGB(45, 36, 31),
    ink = Color3.fromRGB(31, 22, 16),
}

local windowStyles = setmetatable({}, { __mode = "k" })

local function styleFor(parent: Instance)
    local gui = parent:IsA("ScreenGui") and parent or parent:FindFirstAncestorWhichIsA("ScreenGui")
    return gui and windowStyles[gui] or { theme = defaultTheme, textColors = { Primary = defaultTheme.text, Button = defaultTheme.text, Input = defaultTheme.text, Placeholder = defaultTheme.muted }, font = Enum.Font.GothamMedium, textScale = 1, cornerRadius = 12 }
end

local function bounded(value: number?, default: number, minimum: number, maximum: number): number
    if type(value) ~= "number" or value ~= value then return default end
    return math.clamp(value, minimum, maximum)
end

type Properties = { [string]: any }
type Action = () -> ()

local function create(className: string, parent: Instance, properties: Properties): any
    local object = Instance.new(className) :: any
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(parent: Instance, radius: number)
    create("UICorner", parent, { CornerRadius = UDim.new(0, math.round(radius * styleFor(parent).cornerRadius / 12)) })
end

local function outline(parent: Instance)
    create("UIStroke", parent, { Color = styleFor(parent).theme.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function text(parent: Instance, className: string, value: string, size: number, props: Properties?)
    local style = styleFor(parent)
    local properties: Properties = {
        Text = value,
        TextSize = math.round(size * style.textScale),
        Font = style.font,
        TextColor3 = style.textColors.Primary,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }
    for key, setting in pairs(props or {}) do properties[key] = setting end
    return create(className, parent, properties)
end

local function frame(parent: Instance, color: Color3, props: Properties?)
    local properties: Properties = { BackgroundColor3 = color, BorderSizePixel = 0 }
    for key, setting in pairs(props or {}) do properties[key] = setting end
    return create("Frame", parent, properties)
end

local iconPaths = {
    search = {{21, 21, 16.66, 16.66}, {19, 11, 18.52, 13.74, 17.13, 16.14, 15, 17.93, 12.39, 18.88, 9.61, 18.88, 7, 17.93, 4.87, 16.14, 3.48, 13.74, 3, 11, 3.48, 8.26, 4.87, 5.86, 7, 4.07, 9.61, 3.12, 12.39, 3.12, 15, 4.07, 17.13, 5.86, 18.52, 8.26, 19, 11}},
    overview = {{15, 21, 15, 13, 14, 12, 9.29, 12.29, 9, 21}, {3, 10, 3.71, 8.47, 10.71, 2.47, 12.46, 2.05, 13.29, 2.47, 20.81, 9.16, 20.73, 20, 19, 21, 4, 20.73, 3, 19, 3, 10}},
    controls = {{10, 8, 14, 8}, {12, 21, 12, 12}, {12, 8, 12, 3}, {17, 16, 21, 16}, {19, 12, 19, 3}, {19, 21, 19, 16}, {3, 14, 7, 14}, {5, 10, 5, 3}, {5, 21, 5, 14}},
    settings = {{10, 5, 3, 5}, {12, 19, 3, 19}, {14, 3, 14, 7}, {16, 17, 16, 21}, {21, 12, 12, 12}, {21, 19, 16, 19}, {21, 5, 14, 5}, {8, 10, 8, 14}, {8, 12, 3, 12}},
    notice = {{10.27, 21, 12, 22, 13.73, 21}, {3.26, 15.33, 3.09, 16.4, 4, 17, 20, 17, 20.91, 16.4, 20.74, 15.33, 18.66, 12.34, 17.88, 6.83, 16.99, 4.67, 15.33, 3.01, 12, 2, 8.67, 3.01, 7.01, 4.67, 6.12, 6.83, 5.34, 12.34, 3.26, 15.33}},
    pin = {{20, 10, 19.58, 12.5, 17.78, 16.07, 14.54, 19.98, 12, 22, 9.46, 19.98, 6.22, 16.07, 4.42, 12.5, 4, 10, 4.79, 6.53, 6.14, 4.56, 9.08, 2.55, 11.4, 2.02, 14.92, 2.55, 16.99, 3.75, 19.21, 6.53, 20, 10}, {15, 10, 14.3, 11.93, 12.52, 12.95, 10.5, 12.6, 9.18, 11.03, 9, 10, 9.18, 8.97, 10.5, 7.4, 12.52, 7.05, 14.3, 8.07, 15, 10}},
    close = {{18, 6, 6, 18}, {6, 6, 18, 18}},
    minus = {{5, 12, 19, 12}},
    plus = {{5, 12, 19, 12}, {12, 5, 12, 19}},
    chevron = {{6, 9, 12, 15, 18, 9}},
    layers = {{12.83, 2.18, 11.17, 2.18, 2.6, 6.08, 2, 7, 2.6, 7.91, 11.18, 11.82, 12.84, 11.82, 21.42, 7.92, 22.02, 7, 21.42, 6.09, 12.83, 2.18}, {2, 12, 2.58, 12.91, 12, 17, 21.41, 12.92, 22, 12}, {2, 17, 2.58, 17.91, 12, 22, 21.41, 17.92, 22, 17}},
    maximize = {{4, 10, 4, 4, 10, 4}, {14, 4, 20, 4, 20, 10}, {20, 14, 20, 20, 14, 20}, {10, 20, 4, 20, 4, 14}},
    restore = {{4, 8, 10, 8, 10, 4}, {14, 4, 14, 8, 20, 8}, {20, 16, 14, 16, 14, 20}, {10, 20, 10, 16, 4, 16}},
    resize = {{5, 20, 20, 5}, {12, 20, 20, 12}, {19, 20, 20, 19}},
}

local function icon(parent: Instance, name: string, color: Color3, size: number, position: UDim2)
    local paths = iconPaths[name]
    if not paths then return nil end
    local holder = frame(parent, color, {
        Size = UDim2.fromOffset(size, size), Position = position, BackgroundTransparency = 1, Active = false,
    })
    local parts = {}
    local scale = size / 24
    for _, path in ipairs(paths) do
        for index = 1, #path - 3, 2 do
            local x, y, nextX, nextY = path[index], path[index + 1], path[index + 2], path[index + 3]
            local dx, dy = nextX - x, nextY - y
            local segment = frame(holder, color, {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x + nextX) * scale / 2, (y + nextY) * scale / 2),
                Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) * scale + 0.8, 1.5),
                Rotation = math.deg(math.atan2(dy, dx)), Active = false,
            })
            round(segment, 1)
            table.insert(parts, segment)
        end
    end
    return parts, holder
end

local function stack(parent: Instance, gap: number)
    return create("UIListLayout", parent, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) })
end

local function button(parent: Instance, title: string, size: UDim2, action: Action)
    local element = text(parent, "TextButton", title, 13, {
        Size = size, BackgroundColor3 = styleFor(parent).theme.control, BackgroundTransparency = 0,
        TextColor3 = styleFor(parent).textColors.Button,
    })
    round(element, 8)
    element.Activated:Connect(action)
    return element
end

local function field(parent: Instance, placeholder: string, size: UDim2)
    local element = text(parent, "TextBox", "", 14, {
        Size = size, BackgroundColor3 = styleFor(parent).theme.control, BackgroundTransparency = 0,
        PlaceholderText = placeholder, PlaceholderColor3 = styleFor(parent).textColors.Placeholder, ClearTextOnFocus = false,
        TextColor3 = styleFor(parent).textColors.Input,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    round(element, 8)
    create("UIPadding", element, { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
    return element
end

local function animate(target: Instance, duration: number, properties: Properties)
    local style = styleFor(target)
    if style.animations == false then
        for key, value in pairs(properties) do (target :: any)[key] = value end
        return
    end
    local tween = TweenService:Create(target, TweenInfo.new(duration / (style.animationSpeed or 1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
    tween.Completed:Once(function() tween:Destroy() end)
    tween:Play()
end

export type NotificationPosition = "TopLeft" | "TopCenter" | "TopRight" | "BottomLeft" | "BottomCenter" | "BottomRight"

export type NotificationSettings = {
    Position: NotificationPosition?,
    Offset: Vector2?,
    Width: number?,
    Gap: number?,
    MaxVisible: number?,
    Duration: number?,
    Icon: string?,
    Dismissible: boolean?,
}

export type WindowOptions = {
    Parent: PlayerGui?,
    Title: string?,
    Subtitle: string?,
    Mark: string?,
    Id: string?,
    OpenOnLoad: boolean?,
    ToggleKeys: {Enum.KeyCode}?,
    Theme: {[string]: Color3}?,
    TextColors: {
        Primary: Color3?, Muted: Color3?, Heading: Color3?, Section: Color3?,
        Navigation: Color3?, NavigationActive: Color3?, Button: Color3?,
        Input: Color3?, Placeholder: Color3?, NotificationTitle: Color3?, NotificationBody: Color3?,
    }?,
    Font: Enum.Font?,
    TextScale: number?,
    CornerRadius: number?,
    InitialSize: Vector2?,
    MinSize: Vector2?,
    MaxSize: Vector2?,
    Resizable: boolean?,
    WindowPosition: UDim2?,
    DisplayOrder: number?,
    LauncherText: string?,
    Animations: boolean?,
    AnimationSpeed: number?,
    Notifications: NotificationSettings?,
}

export type NotificationOptions = {
    Title: string?,
    Text: string,
    Duration: number?,
    Icon: string?,
    Accent: Color3?,
    BackgroundColor: Color3?,
    TextColor: Color3?,
    Dismissible: boolean?,
}

export type LabelOptions = { Color: Color3?, RichText: boolean? }
export type TabOptions = { Columns: number?, Dock: boolean? }
export type SectionOptions = { Collapsible: boolean?, Collapsed: boolean? }
export type ListEntry = { title: string, action: Action }

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function Window.new(parent: PlayerGui, title: string?, options: WindowOptions?)
    local settings = options or {}
    local guiName = settings.Id or "CustomScriptUI"
    local palette = table.clone(defaultTheme)
    for key, value in pairs(settings.Theme or {}) do
        if palette[key] and typeof(value) == "Color3" then palette[key] = value end
    end
    local textColors = {
        Primary = palette.text, Muted = palette.muted, Heading = palette.text, Section = palette.muted,
        Navigation = palette.muted, NavigationActive = palette.accent, Button = palette.text,
        Input = palette.text, Placeholder = palette.muted, NotificationTitle = palette.accent, NotificationBody = palette.text,
    }
    for key, value in pairs(settings.TextColors or {}) do
        if textColors[key] and typeof(value) == "Color3" then textColors[key] = value end
    end
    local notificationSettings = settings.Notifications or {}
    local margin = notificationSettings.Offset or Vector2.new(14, 14)
    local style = {
        theme = palette, textColors = textColors, font = settings.Font or Enum.Font.GothamMedium,
        textScale = bounded(settings.TextScale, 1, 0.9, 1.2),
        cornerRadius = bounded(settings.CornerRadius, 12, 0, 24),
        animations = settings.Animations ~= false,
        animationSpeed = bounded(settings.AnimationSpeed, 1, 0.25, 4),
    }
    local toggleKeys = settings.ToggleKeys or {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl}
    local pressedKeys = {}
    local self = setmetatable({
        tabs = {}, records = {}, connections = {}, notices = {}, active = nil, destroyed = false,
        style = style, notificationSettings = notificationSettings, noticeMargin = margin, noticeSerial = 0, resultRows = {}, visibleResults = 0,
        windowPosition = settings.WindowPosition or UDim2.fromScale(0.5, 0.5),
        initialSize = settings.InitialSize or settings.MaxSize or Vector2.new(850, 530),
        minSize = settings.MinSize or Vector2.new(390, 300),
        maxSize = settings.MaxSize or Vector2.new(1280, 900),
        resizable = settings.Resizable ~= false,
        maximized = false,
    }, Window)
    local existing = parent:FindFirstChild(guiName)
    if existing then existing:Destroy() end
    self.gui = create("ScreenGui", parent, {
        Name = guiName, ResetOnSpawn = false, Enabled = true, DisplayOrder = math.round(bounded(settings.DisplayOrder, 100, 0, 10000)), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    windowStyles[self.gui] = style
    self.preferredSize = self.initialSize
    self.viewport = frame(self.gui, palette.background, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    })
    self.shell = frame(self.viewport, palette.background, {
        Size = UDim2.new(1, -24, 1, -24), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.windowPosition, ClipsDescendants = true,
    })
    round(self.shell, 16)
    outline(self.shell)
    self.openScale = create("UIScale", self.shell, { Scale = 1 })

    local top = frame(self.shell, palette.rail, {
        Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, ZIndex = 3,
    })
    local sidebar = frame(self.shell, palette.rail, { Size = UDim2.new(0, 180, 1, 0) })
    local mobileHeader = frame(self.shell, palette.rail, { Size = UDim2.new(1, 0, 0, 56), Visible = false })
    local brandInset = settings.Mark and 51 or 14
    if settings.Mark then
        local mark = frame(top, palette.accentSurface, {
            Position = UDim2.fromOffset(13, 12), Size = UDim2.fromOffset(28, 28),
        })
        round(mark, 8)
        icon(mark, iconPaths[settings.Mark] and settings.Mark or "layers", palette.accent, 18, UDim2.fromOffset(5, 5))
    end
    local brandTitle = text(top, "TextLabel", title or "", 15, {
        Position = UDim2.fromOffset(brandInset, settings.Subtitle and 7 or 0),
        Size = UDim2.fromOffset(168 - brandInset, settings.Subtitle and 24 or 56),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Heading,
    })
    local subtitle
    if settings.Subtitle then
        subtitle = text(top, "TextLabel", settings.Subtitle, 12, {
            Position = UDim2.fromOffset(brandInset, 29), Size = UDim2.fromOffset(168 - brandInset, 17),
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Muted,
        })
    end
    local findButton = button(top, "", UDim2.fromOffset(92, 36), function() self:Search() end)
    findButton.Position = UDim2.new(1, -216, 0, 10)
    icon(findButton, "search", textColors.Navigation, 16, UDim2.fromOffset(9, 10))
    local findCaption = text(findButton, "TextLabel", "Search", 13, {
        Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -35, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Button,
    })
    local hideButton = button(top, "", UDim2.fromOffset(36, 36), function() self:SetOpen(false) end)
    hideButton.BackgroundTransparency = 1
    hideButton.TextColor3 = textColors.Muted
    icon(hideButton, "minus", textColors.Muted, 18, UDim2.fromOffset(9, 9))
    hideButton.Position = UDim2.new(1, -110, 0, 10)
    local maximizeButton = button(top, "", UDim2.fromOffset(34, 36), function() self:SetMaximized(not self.maximized) end)
    maximizeButton.Name = "MaximizeOrRestore"
    maximizeButton.Position = UDim2.new(1, -76, 0, 10)
    maximizeButton.BackgroundTransparency = 1
    local _, maximizeIcon = icon(maximizeButton, "maximize", textColors.Muted, 16, UDim2.fromOffset(9, 10))
    local _, restoreIcon = icon(maximizeButton, "restore", textColors.Muted, 16, UDim2.fromOffset(9, 10))
    self.maximizeIcon, self.restoreIcon = maximizeIcon, restoreIcon
    restoreIcon.Visible = false
    local closeButton = button(top, "", UDim2.fromOffset(34, 36), function() self:RequestClose() end)
    closeButton.Name = "CloseWindow"
    closeButton.Position = UDim2.new(1, -42, 0, 10)
    closeButton.BackgroundTransparency = 1
    icon(closeButton, "close", textColors.Muted, 16, UDim2.fromOffset(9, 10))

    self.grip = button(self.shell, "", UDim2.fromOffset(34, 34), function() end)
    self.grip.Name = "ResizeGrip"
    self.grip.AnchorPoint = Vector2.new(1, 1)
    self.grip.Position = UDim2.new(1, -3, 1, -3)
    self.grip.ZIndex = 4
    self.grip.Selectable = false
    self.grip.Visible = self.resizable
    icon(self.grip, "resize", textColors.Muted, 18, UDim2.fromOffset(8, 8))
    self.grip.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if not self.resizable or self.maximized or self.pointerDrag or self.modal.Visible then return end
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        local start = input.Position
        local size = self.shell.AbsoluteSize
        self.manualOrigin = self.shell.AbsolutePosition - self.viewport.AbsolutePosition
        self.pointerDrag = { input = input, update = function(x: number, y: number)
            self.preferredSize = Vector2.new(
                bounded(size.X + x - start.X, size.X, math.min(self.minSize.X, self.maxSize.X), self.maxSize.X),
                bounded(size.Y + y - start.Y, size.Y, math.min(self.minSize.Y, self.maxSize.Y), self.maxSize.Y)
            )
            self:FitWindow()
        end }
    end)
    self.launcher = button(self.gui, settings.LauncherText or "Open UI", UDim2.fromOffset(112, 42), function() self:SetOpen(true) end)
    self.launcher.AnchorPoint = Vector2.new(0, 1)
    self.launcher.Position = UDim2.new(0, 14, 1, -14)
    self.launcher.Visible = false
    self.notifications = frame(self.gui, palette.background, {
        Size = UDim2.new(1, -math.max(0, margin.X) * 2, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, ZIndex = 20,
    })
    create("UISizeConstraint", self.notifications, {
        MaxSize = Vector2.new(bounded(notificationSettings.Width, 330, 210, 600), 1000),
    })
    self.noticeLayout = stack(self.notifications, bounded(notificationSettings.Gap, 8, 0, 24))
    self:SetNotificationPosition(notificationSettings.Position or "TopRight")

    self.sideSearch = frame(self.shell, palette.rail, {
        Position = UDim2.fromOffset(0, 56), Size = UDim2.fromOffset(180, 51),
    })
    local searchButton = button(self.sideSearch, "", UDim2.fromOffset(158, 32), function() self:Search() end)
    searchButton.Position = UDim2.fromOffset(10, 9)
    icon(searchButton, "search", textColors.Navigation, 16, UDim2.fromOffset(8, 8))
    text(searchButton, "TextLabel", "Search", 13, {
        Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -78, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Navigation, Active = false,
    })
    local shortcut = text(searchButton, "TextLabel", "Ctrl K", 11, {
        Position = UDim2.new(1, -45, 0, 6), Size = UDim2.fromOffset(38, 20),
        TextColor3 = textColors.Muted, BackgroundColor3 = palette.rail, BackgroundTransparency = 0, Active = false,
    })
    round(shortcut, 4)
    self.nav = create("ScrollingFrame", self.shell, {
        BackgroundColor3 = palette.rail, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 2, Position = UDim2.fromOffset(0, 56),
    })
    create("UIPadding", self.nav, {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    })
    self.navLayout = stack(self.nav, 3)
    self.dock = frame(self.shell, palette.rail, {
        Size = UDim2.fromOffset(160, 38), Position = UDim2.new(0, 10, 1, -48), Visible = false,
    })
    self.navDivider = frame(self.shell, palette.line, {
        Size = UDim2.new(0, 1, 1, -56), Position = UDim2.fromOffset(179, 56),
    })
    self.body = frame(self.shell, palette.background, { BackgroundTransparency = 1 })
    self.title = text(self.body, "TextLabel", "", 18, {
        Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -72, 0, 38),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = textColors.Heading,
    })
    self.pages = frame(self.body, palette.background, {
        BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 1, -60),
    })

    self.modal = frame(self.shell, Color3.new(0, 0, 0), {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.27, Visible = false, Active = true, ZIndex = 5,
    })
    local backdrop = create("TextButton", self.modal, { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Selectable = false })
    backdrop.Activated:Connect(function() self:CloseModal() end)
    self.panel = frame(self.modal, palette.rail, {
        Size = UDim2.new(1, -28, 0.86, 0), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Active = true, ZIndex = 2,
    })
    round(self.panel, 14)
    outline(self.panel)
    create("UISizeConstraint", self.panel, { MaxSize = Vector2.new(530, 440) })
    self.modalTitle = text(self.panel, "TextLabel", "", 18, {
        Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -60, 0, 38), TextXAlignment = Enum.TextXAlignment.Left,
    })
    local close = button(self.panel, "", UDim2.fromOffset(36, 36), function() self:CloseModal() end)
    icon(close, "close", textColors.Muted, 18, UDim2.fromOffset(9, 9))
    close.Position = UDim2.new(1, -46, 0, 9)
    self.query = field(self.panel, "Type to search", UDim2.new(1, -28, 0, 38))
    self.query.Position = UDim2.fromOffset(14, 52)
    self.results = create("ScrollingFrame", self.panel, {
        BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -28, 1, -113),
        Position = UDim2.fromOffset(14, 102), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
    })
    stack(self.results, 5)
    self.noResults = text(self.results, "TextLabel", "No results", 14, {
        Size = UDim2.new(1, -5, 0, 44), TextColor3 = textColors.Muted, Visible = false,
    })
    self.query:GetPropertyChangedSignal("Text"):Connect(function()
        if self.modal.Visible and self.entries then self:RenderResults() end
    end)
    self.query.FocusLost:Connect(function(enter)
        if enter and self.modal.Visible and self.firstResult then self.firstResult() end
    end)

    function self:Resize(force: boolean?)
        local width = self.shell.AbsoluteSize.X
        local compact = width < 650
        local narrow = width < 430
        local stacked = width < 770
        if self.compact == compact and self.narrow == narrow and self.stacked == stacked and not force then return end
        self.compact, self.narrow, self.stacked = compact, narrow, stacked
        findButton.Visible = compact
        findCaption.Visible = not narrow
        findButton.Size = UDim2.fromOffset(narrow and 36 or 92, 36)
        findButton.Position = UDim2.new(1, narrow and -150 or -206, 0, 10)
        sidebar.Visible = not compact
        mobileHeader.Visible = compact
        brandTitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 154 or 210), 0, settings.Subtitle and 24 or 56)
            or UDim2.fromOffset(168 - brandInset, settings.Subtitle and 24 or 56)
        if subtitle then
            subtitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 154 or 210), 0, 17) or UDim2.fromOffset(168 - brandInset, 17)
        end
        self.dock.Visible = not compact and self.dockedTab ~= nil
        self.sideSearch.Visible = not compact
        self.nav.Position = UDim2.fromOffset(0, compact and 56 or 107)
        self.nav.Size = compact and UDim2.new(1, 0, 0, 56)
            or UDim2.new(0, 180, 1, self.dockedTab and -157 or -107)
        self.navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self.nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self.nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self.navDivider.Visible = not compact
        self.body.Position = compact and UDim2.fromOffset(0, 112) or UDim2.fromOffset(180, 0)
        self.body.Size = compact and UDim2.new(1, 0, 1, -112) or UDim2.new(1, -180, 1, 0)
        for _, tab in ipairs(self.tabs) do
            local parent = not compact and tab == self.dockedTab and self.dock or self.nav
            if tab.button.Parent ~= parent then tab.button.Parent = parent end
            tab.button.Size = compact and UDim2.fromOffset(118, 40) or UDim2.new(1, 0, 0, 36)
            local singleColumn = stacked or tab.preferredColumns == 1
            if tab.compact ~= singleColumn then
                tab.compact = singleColumn
                tab.columns.Visible = not singleColumn
                for index, section in ipairs(tab.sections) do
                    section.container.Parent = singleColumn and tab.grid or tab.columnFrames[(index - 1) % 2 + 1]
                end
            end
        end
    end

    self.shell:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:Resize() end)
    self.viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:FitWindow() end)
    table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, processed)
        local key = input.KeyCode
        if key == Enum.KeyCode.Escape and self.modal.Visible then
            self:CloseModal()
            return
        end
        if processed or UserInputService:GetFocusedTextBox() then return end
        if key == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            table.clear(pressedKeys)
            if not self.shell.Visible then self:SetOpen(true) end
            self:Search()
        elseif table.find(toggleKeys, key) then
            pressedKeys[key] = true
        end
    end))
    table.insert(self.connections, UserInputService.InputChanged:Connect(function(input)
        local drag = self.pointerDrag
        if not drag then return end
        if input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
            drag.update(input.Position.X, input.Position.Y)
        end
    end))
    table.insert(self.connections, UserInputService.InputEnded:Connect(function(input)
        local drag = self.pointerDrag
        if drag and input == drag.input then self.pointerDrag = nil end
        local key = input.KeyCode
        if not pressedKeys[key] then return end
        table.clear(pressedKeys)
        if not UserInputService:GetFocusedTextBox() then self:SetOpen(not self.shell.Visible) end
    end))
    self.gui.Destroying:Connect(function()
        if self.destroyed then return end
        self.destroyed = true
        for _, connection in ipairs(self.connections) do connection:Disconnect() end
        table.clear(self.connections)
        for _, notice in ipairs(self.notices) do
            if notice.timer then task.cancel(notice.timer) end
        end
        table.clear(self.notices)
    end)
    self:FitWindow()
    self:Resize()
    self:SetOpen(settings.OpenOnLoad ~= false)
    return self
end

local function fitAxis(viewport: number, preferred: number, minimum: number, maximum: number, maximized: boolean): number
    local available = math.max(1, viewport - 24)
    if maximized then return available end
    local upper = math.min(available, math.max(1, maximum))
    local lower = math.min(upper, math.max(1, minimum))
    return math.round(math.clamp(preferred, lower, upper))
end

function Window:FitWindow()
    if self.destroyed then return end
    local viewport = self.viewport.AbsoluteSize
    if viewport.X <= 0 or viewport.Y <= 0 then return end
    local width = fitAxis(viewport.X, self.preferredSize.X, self.minSize.X, self.maxSize.X, self.maximized)
    local height = fitAxis(viewport.Y, self.preferredSize.Y, self.minSize.Y, self.maxSize.Y, self.maximized)
    local position = self.windowPosition
    local left = viewport.X * position.X.Scale + position.X.Offset - width / 2
    local top = viewport.Y * position.Y.Scale + position.Y.Offset - height / 2
    if self.manualOrigin and not self.maximized then
        left, top = self.manualOrigin.X, self.manualOrigin.Y
    end
    left = math.clamp(left, 12, math.max(12, viewport.X - width - 12))
    top = math.clamp(top, 12, math.max(12, viewport.Y - height - 12))
    self.shell.Size = UDim2.fromOffset(width, height)
    self.shell.Position = UDim2.fromOffset(left + width / 2, top + height / 2)
end

function Window:SetMaximized(maximized: boolean)
    if self.destroyed then return end
    self.pointerDrag = nil
    self.maximized = maximized
    self.grip.Visible = self.resizable and not maximized
    self.maximizeIcon.Visible = not maximized
    self.restoreIcon.Visible = maximized
    self:FitWindow()
end

function Window:SetSize(size: Vector2)
    if self.destroyed then return end
    local maxSize, minSize = self.maxSize, self.minSize
    self.preferredSize = Vector2.new(
        bounded(size.X, self.initialSize.X, math.min(minSize.X, maxSize.X), maxSize.X),
        bounded(size.Y, self.initialSize.Y, math.min(minSize.Y, maxSize.Y), maxSize.Y)
    )
    self:SetMaximized(false)
end

function Window:ResetSize()
    self.manualOrigin = nil
    self:SetSize(self.initialSize)
end

function Window:RequestClose()
    self:OpenList("Close this window?", {
        {title = "Keep open", action = function() self:CloseModal() end},
        {title = "Close window", action = function() self:Destroy() end},
    })
end

function Window:Destroy()
    if not self.destroyed then self.gui:Destroy() end
end

function Window:SetOpen(visible: boolean)
    if not visible then
        self.pointerDrag = nil
        self:CloseModal()
    end
    self.launcher.Visible = not visible
    if visible then
        self.shell.Visible = true
        self:FitWindow()
        self.openScale.Scale = self.style.animations and 0.985 or 1
        animate(self.openScale, 0.16, { Scale = 1 })
    else
        self.shell.Visible = false
    end
end

function Window:SetNotificationPosition(position: NotificationPosition)
    local positions = {
        TopLeft = Vector2.new(0, 0), TopCenter = Vector2.new(0.5, 0), TopRight = Vector2.new(1, 0),
        BottomLeft = Vector2.new(0, 1), BottomCenter = Vector2.new(0.5, 1), BottomRight = Vector2.new(1, 1),
    }
    local anchor = positions[position]
    if not anchor then return false end
    local margin = self.noticeMargin
    self.notifications.AnchorPoint = anchor
    self.notifications.Position = UDim2.new(
        anchor.X, math.max(0, margin.X) * (1 - 2 * anchor.X),
        anchor.Y, math.max(0, margin.Y) * (1 - 2 * anchor.Y)
    )
    for _, notice in ipairs(self.notices) do
        notice.slot.LayoutOrder = anchor.Y == 1 and notice.order or -notice.order
    end
    return true
end

function Window:Notify(options: NotificationOptions)
    if self.destroyed then return end
    local settings = self.notificationSettings
    local palette = self.style.theme
    if #self.notices >= math.floor(bounded(settings.MaxVisible, 3, 1, 6)) then self.notices[1].dismiss() end
    self.noticeSerial += 1
    local anchor = self.notifications.AnchorPoint
    local order = self.noticeSerial
    local iconName = options.Icon or settings.Icon or ""
    local accent = options.Accent or palette.accent
    local dismissible = options.Dismissible
    if dismissible == nil then dismissible = settings.Dismissible ~= false end
    local slot = frame(self.notifications, palette.background, {
        Size = UDim2.new(1, 0, 0, 94), BackgroundTransparency = 1, ClipsDescendants = true,
        LayoutOrder = anchor.Y == 1 and order or -order,
    })
    local notice = {timer = nil, slot = slot, order = order}
    local card = frame(slot, options.BackgroundColor or palette.card, {
        Size = UDim2.new(1, -2, 1, -2),
        Position = UDim2.fromOffset(1 + (anchor.X < 0.5 and -18 or anchor.X > 0.5 and 18 or 0), 1),
    })
    round(card, 10)
    outline(card)
    local stripe = frame(card, accent, { Size = UDim2.new(0, 3, 1, -20), Position = UDim2.fromOffset(6, 10) })
    round(stripe, 2)
    local hasIcon = iconPaths[iconName] ~= nil
    if hasIcon then icon(card, iconName, accent, 18, UDim2.fromOffset(16, 12)) end
    local inset = hasIcon and 46 or 16
    text(card, "TextLabel", options.Title or "Notification", 14, {
        Size = UDim2.new(1, -inset - (dismissible and 42 or 12), 0, 28),
        Position = UDim2.fromOffset(inset, 8), TextColor3 = options.Accent or self.style.textColors.NotificationTitle, TextXAlignment = Enum.TextXAlignment.Left,
    })
    text(card, "TextLabel", options.Text, 13, {
        Size = UDim2.new(1, -inset - 12, 0, 46), Position = UDim2.fromOffset(inset, 37),
        TextColor3 = options.TextColor or self.style.textColors.NotificationBody, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
    })
    notice.dismiss = function()
        local index = table.find(self.notices, notice)
        if not index then return end
        table.remove(self.notices, index)
        if notice.timer then
            task.cancel(notice.timer)
            notice.timer = nil
        end
        slot:Destroy()
    end
    if dismissible then
        local close = button(card, "", UDim2.fromOffset(30, 30), notice.dismiss)
        icon(close, "close", self.style.textColors.Muted, 16, UDim2.fromOffset(7, 7))
        close.Position = UDim2.new(1, -38, 0, 6)
    end
    table.insert(self.notices, notice)
    animate(card, 0.18, { Position = UDim2.fromOffset(1, 1) })
    local duration = bounded(options.Duration or settings.Duration, 4, 0, 120)
    if duration > 0 then
        notice.timer = task.delay(duration, function()
            notice.timer = nil
            notice.dismiss()
        end)
    end
    return notice.dismiss
end

function Window:CloseModal()
    self.modal.Visible = false
    self.firstResult = nil
    self.entries = nil
    for index = 1, self.visibleResults do self.resultRows[index].action = nil end
    self.query:ReleaseFocus()
end

function Window:RenderResults()
    if not self.entries then return end
    local query = string.lower(self.query.Text)
    self.firstResult = nil
    local count = 0
    for _, entry in ipairs(self.entries) do
        if string.find(entry.searchText, query, 1, true) then
            count += 1
            self.firstResult = self.firstResult or entry.action
            local row = self.resultRows[count]
            if not row then
                local itemIndex = count
                local item = button(self.results, "", UDim2.new(1, -5, 0, 38), function()
                    local action = self.resultRows[itemIndex].action
                    if self.modal.Visible and action then action() end
                end)
                item.LayoutOrder = count
                row = { button = item }
                self.resultRows[count] = row
            end
            row.action = entry.action
            row.button.Text = entry.title
            row.button.Visible = true
        end
        if count >= 40 then break end
    end
    for index = count + 1, self.visibleResults do
        local row = self.resultRows[index]
        row.action = nil
        row.button.Visible = false
    end
    self.visibleResults = count
    self.noResults.Visible = count == 0
    self.results.CanvasPosition = Vector2.zero
end

function Window:OpenList(title: string, entries: {ListEntry})
    self.entries = table.create(#entries)
    for index, entry in ipairs(entries) do
        self.entries[index] = { title = entry.title, searchText = string.lower(entry.title), action = entry.action }
    end
    self.pointerDrag = nil
    self.modalTitle.Text = title
    self.modal.Visible = false
    self.query.Text = ""
    self.panel.Position = UDim2.new(0.5, 0, 0.5, 12)
    self.modal.BackgroundTransparency = 1
    self.modal.Visible = true
    animate(self.panel, 0.18, { Position = UDim2.fromScale(0.5, 0.5) })
    animate(self.modal, 0.18, { BackgroundTransparency = 0.27 })
    self:RenderResults()
    if UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled then self.query:CaptureFocus() end
end

function Window:Search()
    local entries = {}
    for _, tab in ipairs(self.tabs) do
        table.insert(entries, { title = tab.name, action = function() self:CloseModal(); self:Select(tab) end })
    end
    for _, record in ipairs(self.records) do
        table.insert(entries, {
            title = record.tab.name .. "  /  " .. record.title,
            action = function()
                self:CloseModal()
                self:Select(record.tab)
                record.section:SetCollapsed(false)
                task.defer(function()
                    if self.destroyed or self.active ~= record.tab then return end
                    local page = record.tab.page
                    local topOffset = record.row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 12
                    page.CanvasPosition = Vector2.new(0, math.max(0, topOffset))
                    record.row.BackgroundColor3 = self.style.theme.accentSurface
                    record.row.BackgroundTransparency = 0
                    animate(record.row, 0.25, { BackgroundTransparency = 1 })
                end)
            end,
        })
    end
    self:OpenList("Search controls", entries)
end

function Window:Select(tab)
    local palette = self.style.theme
    local changed = self.active ~= tab
    self.active = tab
    self.title.Text = tab.name
    for _, candidate in ipairs(self.tabs) do
        local selected = candidate == tab
        candidate.page.Visible = selected
        candidate.button.BackgroundColor3 = selected and palette.accentSurface or palette.rail
        local tint = selected and self.style.textColors.NavigationActive or self.style.textColors.Navigation
        candidate.button.TextColor3 = tint
        if candidate.caption then candidate.caption.TextColor3 = tint end
        if candidate.iconParts then
            for _, segment in ipairs(candidate.iconParts) do segment.BackgroundColor3 = tint end
        end
        candidate.marker.Visible = selected
    end
    if changed then
        tab.page.Position = UDim2.fromOffset(8, 0)
        animate(tab.page, 0.16, { Position = UDim2.fromOffset(0, 0) })
    end
end

function Window:AddTab(name: string, iconName: string?, options: TabOptions?)
    local palette = self.style.theme
    local tab = setmetatable({ owner = self, name = name, sections = {}, preferredColumns = options and options.Columns }, Tab)
    local namedIcon = iconName and iconPaths[iconName] ~= nil
    tab.button = button(self.nav, namedIcon and "" or name, UDim2.fromOffset(118, 40), function()
        self:CloseModal()
        self:Select(tab)
    end)
    tab.button.LayoutOrder = #self.tabs + 1
    tab.button.TextXAlignment = Enum.TextXAlignment.Left
    if namedIcon and iconName then
        tab.iconParts = icon(tab.button, iconName, self.style.textColors.Navigation, 16, UDim2.new(0, 12, 0.5, -8))
        tab.caption = text(tab.button, "TextLabel", name, 13, {
            Position = UDim2.fromOffset(35, 0), Size = UDim2.new(1, -41, 1, 0),
            TextXAlignment = Enum.TextXAlignment.Left, Active = false,
        })
    else
        create("UIPadding", tab.button, { PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 6) })
    end
    if options and options.Dock then self.dockedTab = tab end
    tab.marker = frame(tab.button, palette.accent, { Size = UDim2.fromOffset(3, 20), Position = UDim2.new(0, 3, 0.5, -10) })
    round(tab.marker, 2)
    tab.page = create("ScrollingFrame", self.pages, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 3, Visible = false,
    })
    create("UIPadding", tab.page, { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 40) })
    local grid = frame(tab.page, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    tab.grid = grid
    stack(grid, 12)
    tab.columns = frame(grid, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    stack(tab.columns, 12).FillDirection = Enum.FillDirection.Horizontal
    tab.columnFrames = {}
    for index = 1, 2 do
        local column = frame(tab.columns, palette.background, {
            Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = index,
        })
        stack(column, 12)
        tab.columnFrames[index] = column
    end
    table.insert(self.tabs, tab)
    self:Select(self.active or tab)
    self:Resize(true)
    return tab
end

function Tab:AddSection(title: string, options: SectionOptions?)
    local settings = options or {}
    local palette = self.owner.style.theme
    local section = setmetatable({ tab = self, size = 0 }, Section)
    local order = #self.sections + 1
    local parent = self.compact and self.grid or self.columnFrames[(order - 1) % 2 + 1]
    section.container = frame(parent, palette.background, {
        Size = UDim2.new(1, -1, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = order, BackgroundTransparency = 1,
    })
    stack(section.container, 3)
    local collapsible = settings.Collapsible ~= false
    local heading = text(section.container, collapsible and "TextButton" or "TextLabel", title, 13, {
        Size = UDim2.new(1, 0, 0, 26), TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = self.owner.style.textColors.Section, LayoutOrder = 1,
    })
    create("UIPadding", heading, { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 22) })
    if collapsible then
        heading.AutoButtonColor = false
        local _, indicator = icon(heading, "chevron", self.owner.style.textColors.Muted, 16, UDim2.new(1, 0, 0, 5))
        section.indicator = indicator
        heading.Activated:Connect(function() section:SetCollapsed(not section.collapsed) end)
    end
    section.card = frame(section.container, palette.card, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
    })
    round(section.card, 10)
    create("UIPadding", section.card, {
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
    })
    stack(section.card, 0)
    section:SetCollapsed(collapsible and settings.Collapsed == true)
    table.insert(self.sections, section)
    return section
end

function Section:SetCollapsed(collapsed: boolean)
    self.collapsed = collapsed
    self.card.Visible = not collapsed
    if self.indicator then self.indicator.Rotation = collapsed and 0 or 180 end
end

function Section:Row(title: string, width: number)
    local palette = self.tab.owner.style.theme
    self.size += 1
    local row = frame(self.card, palette.card, { Size = UDim2.new(1, 0, 0, 44), LayoutOrder = self.size })
    row.BackgroundTransparency = 1
    if width > 0 and self.size > 1 then
        frame(row, palette.line, { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.45 })
    end
    local label = text(row, "TextLabel", title, 13, {
        Size = UDim2.new(1, -width - 8, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
    })
    if width == 0 then
        label.Size = UDim2.new(1, 0, 0, 0)
        label.TextWrapped = true
        label.TextTruncate = Enum.TextTruncate.None
        label.AutomaticSize = Enum.AutomaticSize.Y
        row.Size = UDim2.new(1, 0, 0, 4)
        row.AutomaticSize = Enum.AutomaticSize.Y
    end
    table.insert(self.tab.owner.records, { tab = self.tab, section = self, title = title, row = row })
    return row, label
end

function Section:Label(value: string, options: LabelOptions?)
    local settings = options or {}
    local row, label = self:Row(value, 0)
    label.TextColor3 = settings.Color or self.tab.owner.style.textColors.Muted
    label.RichText = settings.RichText == true
    label.Size = UDim2.new(1, 0, 0, 0)
    label.Position = UDim2.fromOffset(0, 6)
    row.Size = UDim2.new(1, 0, 0, 12)
    return label
end

function Section:Toggle(title: string, initial: boolean, onChanged: (boolean) -> ())
    local palette = self.tab.owner.style.theme
    local row = self:Row(title, 56)
    local value = initial
    local update
    local control = button(row, "", UDim2.fromOffset(52, 42), function()
        value = not value
        update(true)
        onChanged(value)
    end)
    control.Position = UDim2.new(1, -52, 0, 3)
    control.BackgroundTransparency = 1
    local track = frame(control, palette.control, {
        Size = UDim2.fromOffset(38, 22), Position = UDim2.fromOffset(11, 10),
    })
    round(track, 12)
    local thumb = frame(track, palette.text, { Size = UDim2.fromOffset(16, 16) })
    round(thumb, 9)
    update = function(animated: boolean)
        local trackColor = value and palette.accent or palette.control
        local thumbColor = palette.text
        local thumbPosition = UDim2.fromOffset(value and 19 or 3, 3)
        if animated then
            animate(track, 0.14, { BackgroundColor3 = trackColor })
            animate(thumb, 0.14, { BackgroundColor3 = thumbColor, Position = thumbPosition })
        else
            track.BackgroundColor3 = trackColor
            thumb.BackgroundColor3 = thumbColor
            thumb.Position = thumbPosition
        end
    end
    update(false)
end

function Section:Button(title: string, caption: string, action: Action)
    local row = self:Row(title, 108)
    local element = button(row, caption, UDim2.fromOffset(106, 32), action)
    element.Position = UDim2.new(1, -106, 0, 6)
end

function Section:Input(title: string, initial: string, onChanged: (string) -> ())
    local row = self:Row(title, 132)
    local control = field(row, title, UDim2.fromOffset(130, 32))
    control.Position = UDim2.new(1, -130, 0, 6)
    control.Text = initial
    local value = initial
    control.FocusLost:Connect(function()
        if control.Text ~= value then
            value = control.Text
            onChanged(value)
        end
    end)
end

function Section:Dropdown(title: string, values: { string }, initial: string, onChanged: (string) -> ())
    local row = self:Row(title, 132)
    local owner = self.tab.owner
    local selection = initial
    local caption
    local control = button(row, "", UDim2.fromOffset(130, 32), function()
        local entries = {}
        for _, value in ipairs(values) do
            table.insert(entries, {
                title = value,
                action = function()
                    owner:CloseModal()
                    if value == selection then return end
                    selection = value
                    caption.Text = selection
                    onChanged(selection)
                end,
            })
        end
        owner:OpenList(title, entries)
    end)
    control.Position = UDim2.new(1, -130, 0, 6)
    caption = text(control, "TextLabel", selection, 13, {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = owner.style.textColors.Button,
    })
    icon(control, "chevron", owner.style.textColors.Muted, 14, UDim2.new(1, -21, 0.5, -7))
end

local function sliderValue(value: number, minimum: number, maximum: number, step: number): number
    if value <= minimum then return minimum end
    if value >= maximum then return maximum end
    return math.clamp(minimum + math.round((value - minimum) / step) * step, minimum, maximum)
end

function Section:Slider(title: string, minimum: number, maximum: number, step: number, initial: number, onChanged: (number) -> ())
    assert(minimum < maximum and minimum > -math.huge and maximum < math.huge, "Slider requires a finite increasing range")
    assert(step > 0 and step < math.huge, "Slider step must be positive and finite")
    local owner = self.tab.owner
    local palette = owner.style.theme
    local row, titleLabel = self:Row(title, 100)
    row.Size = UDim2.new(1, 0, 0, 70)
    titleLabel.Size = UDim2.new(1, -106, 0, 32)
    local value = sliderValue(initial == initial and initial or minimum, minimum, maximum, step)
    local readout = text(row, "TextLabel", "", 13, {
        Size = UDim2.fromOffset(40, 30), Position = UDim2.new(1, -68, 0, 1),
        TextColor3 = owner.style.textColors.Muted,
    })
    local target = create("TextButton", row, {
        Text = "", Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 33),
        BackgroundTransparency = 1, Selectable = false,
    })
    local track = frame(target, palette.control, { Size = UDim2.new(1, -12, 0, 4), Position = UDim2.fromOffset(6, 15) })
    round(track, 2)
    local fill = frame(track, palette.accent)
    round(fill, 2)
    local thumb = frame(track, palette.text, { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5) })
    round(thumb, 6)
    local function redraw()
        local fraction = (value - minimum) / (maximum - minimum)
        fill.Size = UDim2.fromScale(fraction, 1)
        thumb.Position = UDim2.fromScale(fraction, 0.5)
        readout.Text = string.format("%.6g", value)
    end
    local function set(nextValue: number)
        nextValue = sliderValue(nextValue, minimum, maximum, step)
        if value == nextValue then return end
        value = nextValue
        redraw()
        onChanged(value)
    end
    local function move(screenX: number)
        if track.AbsoluteSize.X <= 0 then return end
        local fraction = math.clamp((screenX - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        set(minimum + fraction * (maximum - minimum))
    end
    target.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if owner.pointerDrag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
        owner.pointerDrag = { input = input, update = move }
        move(input.Position.X)
    end)
    local decrease = button(row, "", UDim2.fromOffset(24, 28), function() set(value - step) end)
    icon(decrease, "minus", owner.style.textColors.Button, 14, UDim2.fromOffset(5, 7))
    decrease.Position = UDim2.new(1, -94, 0, 2)
    local increase = button(row, "", UDim2.fromOffset(24, 28), function() set(value + step) end)
    icon(increase, "plus", owner.style.textColors.Button, 14, UDim2.fromOffset(5, 7))
    increase.Position = UDim2.new(1, -26, 0, 2)
    redraw()
end

local Library = {
    IconLicense = "https://lucide.dev/license",
    Symbols = table.freeze({ Search = "search", Overview = "overview", Controls = "controls", Settings = "settings", Notice = "notice", Pin = "pin", Close = "close", Layers = "layers", Chevron = "chevron", Plus = "plus", Minus = "minus" }),
}

function Library:ColorText(value: string, color: Color3): string
    local escaped = value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    return string.format('<font color="#%02X%02X%02X">%s</font>', math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255), escaped)
end

function Library:CreateWindow(options: WindowOptions?)
    local settings = options or {}
    local parent = settings.Parent
    if not parent then
        local player = Players.LocalPlayer
        local deadline = os.clock() + 10
        while not player and os.clock() < deadline do
            task.wait(0.1)
            player = Players.LocalPlayer
        end
        assert(player, "UI library requires a Roblox client with a LocalPlayer.")
        local instance = player:WaitForChild("PlayerGui", math.max(0.1, deadline - os.clock()))
        assert(instance and instance:IsA("PlayerGui"), "PlayerGui is not available.")
        parent = instance
    end
    return Window.new(parent, settings.Title, settings)
end

return Library
