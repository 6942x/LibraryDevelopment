local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local defaultTheme = {
    background = Color3.fromRGB(22, 22, 28),
    rail = Color3.fromRGB(29, 27, 34),
    card = Color3.fromRGB(34, 33, 41),
    control = Color3.fromRGB(49, 46, 57),
    line = Color3.fromRGB(68, 61, 73),
    text = Color3.fromRGB(251, 246, 242),
    muted = Color3.fromRGB(192, 179, 185),
    accent = Color3.fromRGB(255, 180, 112),
    accentSurface = Color3.fromRGB(65, 45, 42),
    ink = Color3.fromRGB(37, 24, 20),
}

local windowStyles = setmetatable({}, { __mode = "k" })

local function styleFor(parent: Instance)
    local gui = parent:IsA("ScreenGui") and parent or parent:FindFirstAncestorWhichIsA("ScreenGui")
    return gui and windowStyles[gui] or { theme = defaultTheme, font = Enum.Font.GothamMedium, textScale = 1, cornerRadius = 12 }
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
        TextColor3 = style.theme.text,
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

local function stack(parent: Instance, gap: number)
    return create("UIListLayout", parent, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) })
end

local function button(parent: Instance, title: string, size: UDim2, action: Action)
    local element = text(parent, "TextButton", title, 13, {
        Size = size, BackgroundColor3 = styleFor(parent).theme.control, BackgroundTransparency = 0,
    })
    round(element, 8)
    element.Activated:Connect(action)
    return element
end

local function field(parent: Instance, placeholder: string, size: UDim2)
    local element = text(parent, "TextBox", "", 14, {
        Size = size, BackgroundColor3 = styleFor(parent).theme.control, BackgroundTransparency = 0,
        PlaceholderText = placeholder, PlaceholderColor3 = styleFor(parent).theme.muted, ClearTextOnFocus = false,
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
    Id: string?,
    OpenOnLoad: boolean?,
    ToggleKeys: {Enum.KeyCode}?,
    Theme: {[string]: Color3}?,
    Font: Enum.Font?,
    TextScale: number?,
    CornerRadius: number?,
    MaxSize: Vector2?,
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
    local notificationSettings = settings.Notifications or {}
    local margin = notificationSettings.Offset or Vector2.new(14, 14)
    local style = {
        theme = palette, font = settings.Font or Enum.Font.GothamMedium,
        textScale = bounded(settings.TextScale, 1, 0.9, 1.2),
        cornerRadius = bounded(settings.CornerRadius, 12, 0, 24),
        animations = settings.Animations ~= false,
        animationSpeed = bounded(settings.AnimationSpeed, 1, 0.25, 4),
    }
    local toggleKeys = settings.ToggleKeys or {Enum.KeyCode.RightShift, Enum.KeyCode.RightControl}
    local pressedKeys = {}
    local self = setmetatable({
        tabs = {}, records = {}, connections = {}, notices = {}, active = nil, destroyed = false,
        style = style, notificationSettings = notificationSettings, noticeMargin = margin, noticeSerial = 0,
        windowPosition = settings.WindowPosition or UDim2.fromScale(0.5, 0.5),
    }, Window)
    local existing = parent:FindFirstChild(guiName)
    if existing then existing:Destroy() end
    self.gui = create("ScreenGui", parent, {
        Name = guiName, ResetOnSpawn = false, Enabled = true, DisplayOrder = math.round(bounded(settings.DisplayOrder, 100, 0, 10000)), ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    windowStyles[self.gui] = style
    self.shell = frame(self.gui, palette.background, {
        Size = UDim2.new(1, -24, 1, -24), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = self.windowPosition, ClipsDescendants = true,
    })
    round(self.shell, 16)
    outline(self.shell)
    create("UISizeConstraint", self.shell, { MaxSize = settings.MaxSize or Vector2.new(1000, 650) })

    local top = frame(self.shell, palette.rail, { Size = UDim2.new(1, 0, 0, 56) })
    text(top, "TextLabel", title or "", 17, {
        Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -174, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
    })
    local findButton = button(top, "Search", UDim2.fromOffset(92, 36), function() self:Search() end)
    findButton.Position = UDim2.new(1, -146, 0, 10)
    local hideButton = button(top, "—", UDim2.fromOffset(36, 36), function() self:SetOpen(false) end)
    hideButton.Position = UDim2.new(1, -46, 0, 10)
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

    self.nav = create("ScrollingFrame", self.shell, {
        BackgroundColor3 = palette.rail, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        ScrollBarThickness = 2, Position = UDim2.fromOffset(0, 56),
    })
    create("UIPadding", self.nav, {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    })
    self.navLayout = stack(self.nav, 6)
    self.body = frame(self.shell, palette.background, { BackgroundTransparency = 1 })
    self.title = text(self.body, "TextLabel", "", 23, {
        Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 38),
        TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold,
    })
    self.pages = frame(self.body, palette.background, {
        BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54),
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
    local close = button(self.panel, "×", UDim2.fromOffset(36, 36), function() self:CloseModal() end)
    close.Position = UDim2.new(1, -46, 0, 9)
    self.query = field(self.panel, "Type to search", UDim2.new(1, -28, 0, 38))
    self.query.Position = UDim2.fromOffset(14, 52)
    self.results = create("ScrollingFrame", self.panel, {
        BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -28, 1, -113),
        Position = UDim2.fromOffset(14, 102), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
    })
    stack(self.results, 6)
    self.query:GetPropertyChangedSignal("Text"):Connect(function() self:RenderResults() end)
    self.query.FocusLost:Connect(function(enter)
        if enter and self.modal.Visible and self.firstResult then self.firstResult() end
    end)

    function self:Resize()
        local compact = self.shell.AbsoluteSize.X < 630
        self.nav.Size = compact and UDim2.new(1, 0, 0, 56) or UDim2.new(0, 180, 1, -56)
        self.navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self.nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self.nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self.body.Position = compact and UDim2.fromOffset(0, 112) or UDim2.fromOffset(180, 56)
        self.body.Size = compact and UDim2.new(1, 0, 1, -112) or UDim2.new(1, -180, 1, -56)
        for _, tab in ipairs(self.tabs) do
            tab.button.Size = compact and UDim2.fromOffset(118, 40) or UDim2.new(1, 0, 0, 44)
            tab.layout.FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
            for _, section in ipairs(tab.sections) do
                section.card.Size = compact and UDim2.new(1, -2, 0, 0) or UDim2.new(0.5, -8, 0, 0)
            end
        end
    end

    self.shell:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:Resize() end)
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
    table.insert(self.connections, UserInputService.InputEnded:Connect(function(input)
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
    self:Resize()
    self:SetOpen(settings.OpenOnLoad ~= false)
    return self
end

function Window:Destroy()
    if not self.destroyed then self.gui:Destroy() end
end

function Window:SetOpen(visible: boolean)
    if not visible then self:CloseModal() end
    self.launcher.Visible = not visible
    if visible then
        self.shell.Visible = true
        self.shell.Position = self.windowPosition + UDim2.fromOffset(0, 10)
        animate(self.shell, 0.2, { Position = self.windowPosition })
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
    local icon = options.Icon or settings.Icon or ""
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
    if icon ~= "" then
        text(card, "TextLabel", icon, 18, {
            Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(24, 26), TextColor3 = accent,
        })
    end
    local inset = icon == "" and 16 or 46
    text(card, "TextLabel", options.Title or "Notification", 14, {
        Size = UDim2.new(1, -inset - (dismissible and 42 or 12), 0, 28),
        Position = UDim2.fromOffset(inset, 8), TextColor3 = accent, TextXAlignment = Enum.TextXAlignment.Left,
    })
    text(card, "TextLabel", options.Text, 13, {
        Size = UDim2.new(1, -inset - 12, 0, 46), Position = UDim2.fromOffset(inset, 37),
        TextColor3 = options.TextColor or palette.text, TextXAlignment = Enum.TextXAlignment.Left,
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
        local close = button(card, "×", UDim2.fromOffset(30, 30), notice.dismiss)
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
    self.query:ReleaseFocus()
end

function Window:RenderResults()
    local palette = self.style.theme
    if not self.entries then return end
    for _, child in ipairs(self.results:GetChildren()) do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    self.firstResult = nil
    local query = string.lower(self.query.Text)
    local count = 0
    for _, entry in ipairs(self.entries) do
        if string.find(string.lower(entry.title), query, 1, true) then
            count += 1
            self.firstResult = self.firstResult or entry.action
            local item = button(self.results, entry.title, UDim2.new(1, -5, 0, 40), entry.action)
            item.LayoutOrder = count
        end
        if count >= 40 then break end
    end
    if count == 0 then
        text(self.results, "TextLabel", "No results", 14, {
            Size = UDim2.new(1, -5, 0, 48), TextColor3 = palette.muted,
        })
    end
end

function Window:OpenList(title: string, entries)
    self.entries = entries
    self.modalTitle.Text = title
    self.query.Text = ""
    self.results.CanvasPosition = Vector2.zero
    self.modal.Visible = true
    self.panel.Position = UDim2.new(0.5, 0, 0.5, 12)
    self.modal.BackgroundTransparency = 1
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
                task.defer(function()
                    if self.destroyed or self.active ~= record.tab then return end
                    local page = record.tab.page
                    local topOffset = record.row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 12
                    page.CanvasPosition = Vector2.new(0, math.max(0, topOffset))
                    record.row.BackgroundColor3 = self.style.theme.accentSurface
                    animate(record.row, 0.35, { BackgroundColor3 = self.style.theme.card })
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
        candidate.button.TextColor3 = selected and palette.accent or palette.muted
        candidate.marker.Visible = selected
    end
    if changed then
        tab.page.Position = UDim2.fromOffset(8, 0)
        animate(tab.page, 0.16, { Position = UDim2.fromOffset(0, 0) })
    end
end

function Window:AddTab(name: string, icon: string?)
    local palette = self.style.theme
    local tab = setmetatable({ owner = self, name = name, sections = {} }, Tab)
    tab.button = button(self.nav, icon and icon .. "  " .. name or name, UDim2.fromOffset(118, 40), function()
        self:CloseModal()
        self:Select(tab)
    end)
    tab.button.LayoutOrder = #self.tabs + 1
    tab.marker = frame(tab.button, palette.accent, { Size = UDim2.fromOffset(3, 20), Position = UDim2.new(0, 3, 0.5, -10) })
    round(tab.marker, 2)
    tab.page = create("ScrollingFrame", self.pages, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 3, Visible = false,
    })
    create("UIPadding", tab.page, { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 14) })
    local grid = frame(tab.page, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    tab.grid = grid
    tab.layout = stack(grid, 12)
    table.insert(self.tabs, tab)
    self:Select(self.active or tab)
    self:Resize()
    return tab
end

function Tab:AddSection(title: string)
    local palette = self.owner.style.theme
    local section = setmetatable({ tab = self, size = 0 }, Section)
    section.card = frame(self.grid, palette.card, {
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = #self.sections + 1,
    })
    round(section.card, 12)
    outline(section.card)
    create("UIPadding", section.card, {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    })
    stack(section.card, 4)
    text(section.card, "TextLabel", title, 15, {
        Size = UDim2.new(1, 0, 0, 34), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = palette.accent,
    })
    table.insert(self.sections, section)
    self.owner:Resize()
    return section
end

function Section:Row(title: string, width: number)
    local palette = self.tab.owner.style.theme
    self.size += 1
    local row = frame(self.card, palette.card, { Size = UDim2.new(1, 0, 0, 48), LayoutOrder = self.size })
    round(row, 6)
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
    table.insert(self.tab.owner.records, { tab = self.tab, title = title, row = row })
    return row, label
end

function Section:Label(value: string)
    local palette = self.tab.owner.style.theme
    local _, label = self:Row(value, 0)
    label.TextColor3 = palette.muted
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
        Size = UDim2.fromOffset(44, 24), Position = UDim2.fromOffset(4, 9),
    })
    round(track, 12)
    local thumb = frame(track, palette.text, { Size = UDim2.fromOffset(18, 18) })
    round(thumb, 9)
    update = function(animated: boolean)
        local trackColor = value and palette.accent or palette.control
        local thumbColor = value and palette.ink or palette.text
        local thumbPosition = UDim2.fromOffset(value and 23 or 3, 3)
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
    local element = button(row, caption, UDim2.fromOffset(106, 38), action)
    element.Position = UDim2.new(1, -106, 0, 5)
end

function Section:Input(title: string, initial: string, onChanged: (string) -> ())
    local row = self:Row(title, 132)
    local control = field(row, title, UDim2.fromOffset(130, 38))
    control.Position = UDim2.new(1, -130, 0, 5)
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
    local control
    control = button(row, selection .. "  ⌄", UDim2.fromOffset(130, 38), function()
        local entries = {}
        for _, value in ipairs(values) do
            table.insert(entries, {
                title = value,
                action = function()
                    owner:CloseModal()
                    if value == selection then return end
                    selection = value
                    control.Text = selection .. "  ⌄"
                    onChanged(selection)
                end,
            })
        end
        owner:OpenList(title, entries)
    end)
    control.Position = UDim2.new(1, -130, 0, 5)
end

local Library = {}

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
