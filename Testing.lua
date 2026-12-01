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
    local style = styleFor(parent)
    local corner = create("UICorner", parent, { CornerRadius = UDim.new(0, math.round(radius * style.cornerRadius / 12)) })
    if style.corners then style.corners[corner] = radius end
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

local iconMasks = {
    info = "000000000001100000000000000000016adeeda6200000000000007efffeefffe810000000001bffa531125affc200000001cfc4000000003bfd2000000cfb100000000000afd100007fc100000bc100000bf90001ef3000000de1000002ef2006fb00000001100000009f800af500000000000000004fc00df20000000bc10000001ee11ee10000000ef20000000df21ee10000000cf20000000df20df20000000df20000001ee10af50000000df20000003fc006fa0000000df20000008f8002ef2000000cd1000001ef30008fb00000011000000afa00001dfa0000000000008fe2000002dfb2000000002afe400000002dfe94100138efe400000000019fffeddefffa200000000000027ceffec830000000000000000012210000000000",
    sidebar = "0000000000000000000000000000011111111111111100000008deeeeeeeeeeeeeee9100008ffeeeffeeeeeeeeeffa0000ef4111df3111111113ef2001ee0000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ee1000df2000000000df2001ef3000df2000000002ef20009fedddffdddddddddefb00001affffffffffffffffb100000022222222222222220000000000000000000000000000",
    sort = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001bc100000000000000000001bffc1000000000000000001bfdcfc10000000000000001bfd21cfc100000000000000bfd2001cfd10000000000000cd200001ce10000000000000110000001100000000000000000000000000000000000000000000000000000000000000000000000000000000000000bc100001bc10000000000000cfc1001bfe100000000000001cfc10bfd20000000000000001cfcbfd2000000000000000001cffd200000000000000000001cd20000000000000000000001100000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    search = "000000000000000000000000000000000000000000000000000000016cccc72000000000000001aefffffffb2000000000003dfe943349efd40000000002efb20000002bff300000000afb0000000000afb00000003fe200000000001ef40000009f90000000000007fa000000bf40000000000003fc000001ef20000000000001fe100001ef20000000000001ee100000bf40000000000003fc0000009f80000000000007fa0000004fe200000000001ef50000000afa00000000009fb000000003ffa10000001aff40000000004efd832237dfffb10000000002bffffffffb4cfc1000000000027dddd83001cfc1000000000000000000001cfc0000000000000000000001cc00000000000000000000000000000000000000000000000000",
    overview = "000000000000000000000000000000000069c700000000000000000009ffffa00000000000000001bfe65dfb100000000000002cfc2002cfc2000000000004efb100001bfd30000000005ff9000000009fe500000008ff700000000008ff6000005fe60000000000006ff70000cf6000000000000005fe0001ee1000000000000001fd0001ee10005bbcdeb10002fd0001ee1000bffffffb0002fd0001ee1000af6212ef1002fd0001ee1000bf3001ee1002fd0001ee1000bf4001ee1003fc0001ee1000bf3001ee1003fc0001ee1000cf3001ee1003fc0001ee1000cf2001ee1002fc0000cf7333df4223ee2116fd00004fffffffffffffeeeff8000008bbbbddccccddddec5000000000000000000100000000000000000000000000000000",
    controls = "0000000000000000000000000000000000000000000000000000bb00000bb00000bb00000001ff10001ff10001ff10000001ee10001ee10001ee10000001ee10001ee10001ee10000001ee10001ee10001ee10000001ee100beffeb001ee10000001ee100bffffb001ee10000001ff100022220001ee10000000bb000000000001ee100000000000000bb00001ff100000000000001ff10000bb000000bddddb001ee1000000000000bffffb001ee100000000000003ee30001ee100bddddb000001ee10001ee100bffffb000001ee10001ee10003ee30000001ee10001ee10001ee10000001ee10001ee10001ee10000001ff10001ff10001ff10000000bb00000bb00000bb0000000000000000000000000000000000000000000000000000",
    settings = "0000000000000000000000000000000000000000000000000000000000000bb0000000000001111111001ef31111100000beeeeeeeb00dfeeeeeeb0000beeeeeeeb00dfeeeeeeb000001111111001ef3111110000000000000000bb0000000000000000000000000000000000000000bb0000000000000000001111ef20011111111100000beeeeff20beeeeeeeeeb0000beeeeff20beeeeeeeeeb000001111ef2001111111110000000000bb000000000000000000000000000000000000000000000000000000bb0000000000111111111001ef311100000beeeeeeeeeb00dfeeeeb0000beeeeeeeeeb00dfeeeeb00000111111111001ef3111000000000000000000bb0000000000000000000000000000000000000000000000000000000",
    notice = "00000000000000000000000000000000137cc7310000000000000003dffffffd400000000000004efc7337bfe4000000000001ef90000008fe100000000005fc00000000bf60000000000cf5000000004fc0000000000ef2000000001ef1000000002fe1000000000df3000000003fc0000000000bf4000000005fa00000000009f6000000007f800000000007f800000001cf500000000004fd10000009fc100000000000bfa000005fe20000000000001ef60000bf7010000000000006fc0000dfddddddddddddddddfd00004cffffffffffffffffd4000000222222222222222200000000000000000000000000000000000008d65d90000000000000000008ffff800000000000000000004cc50000000000000000000000000000000000",
    pin = "0000000000010000000000000000000037adb8630000000000000007ffffffff92000000000002bff953469efe20000000001efd40000001afc100000000bfb1000000001cfa00000004fe20018ac71002ef50000007f9000bffffd2007f8000000af6009fd55cf9004fb000000df301ef3002fd102fe100001ef201ef2002fe101ee100000bf4009fc44bf9003fc0000009f8001cffffe3007fa0000003fe10028bd81001df40000000af800000000007fc000000003fe2000000001ef4000000000afc10000000bfb00000000001cfa0000009fd1000000000002df800007fe200000000000003ef7006ff40000000000000005ff98ff6000000000000000004effe500000000000000000002bc30000000000000000000000000000000000",
    close = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000cc1000000001bc0000000000cfc10000001bfc00000000001cfc100001bfc2000000000001cfc1001bfc200000000000001cfc10bfc20000000000000001cfbbfd2000000000000000001bffc10000000000000000000bffb1000000000000000001bfccfc10000000000000001bfd11cfc100000000000001bfc2001cfc1000000000001bfc200001cfc10000000000cfc20000001cfc0000000000cc2000000001cc00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    minus = "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000beddddddddddddeb00000000bffffffffffffffb0000000002222222222222200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    plus = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000bb0000000000000000000001ef2000000000000000000000df2000000000000000000000df2000000000000000000000df2000000000000000000000df2000000000000000000001df200000000000000bedddddffdddddeb00000000bffffffffffffffb000000000222222df3222220000000000000000df1000000000000000000000df2000000000000000000000df2000000000000000000000df2000000000000000000001ef2000000000000000000000bb00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    chevron = "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000cc1000000001bc0000000000cfc10000001bfc00000000001cfc100001bfc2000000000001cfc1001bfc200000000000001cfc10bfc20000000000000001cfbbfd2000000000000000001cffd200000000000000000001bc20000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    layers = "00000000000000000000000000000000039cc9300000000000000004affffffa40000000000005bffe8338effc5000000016cffd72000017dffd610003dffc610000000015cffe300cfb4000000000000004afc00cfa30000000000000029fc003effb500000000004bffe300017dffc61000015cffe8200000016cffd7227dffd6100000bc00005bffffffb51000cb00cfb400004adda400004afc003dffc610000000015bffe300016cffd82000027dffd7100000004afffa339effb5100000bc000039effffe930000cb00cfb4000017dd7200004afc003dffc610000100015bffe300016cffd82000027dffd7100000004afffa339effb500000000000039effffe93000000000000000016cd72000000000000000000000000000000000",
    resize = "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001bc000000000000000000001bfc00000000000000000001bfc20000000000000000001bfc20000000000000000001bfc20000000000000000001bfc20000000000000000001bfc20000000000000000001bfc2000bc00000000000001bfc2001bfc0000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2000bfc2000000000001bfc2001bfc2001bc0000000cfc2000cfc2000cfc0000000cc20000cc20000cc2000000000000000000000000000000000000000000000000000000000000000000000000000",
}

local iconDimensions = Vector2.new(24, 24)
local AssetService = game:GetService("AssetService")
local maskRuns = {}

local function iconTexture(style, name: string)
    if style.iconImagesDisabled then return nil end
    local cached = style.iconImages[name]
    if cached ~= nil then return cached or nil end
    local image
    local success = pcall(function()
        image = AssetService:CreateEditableImage({ Size = iconDimensions })
        assert(image, "Editable image budget unavailable")
        local pixels = buffer.create(24 * 24 * 4)
        local mask = iconMasks[name]
        for index = 1, #mask do
            local alpha = (tonumber(mask:sub(index, index), 16) or 0) * 17
            buffer.writeu32(pixels, (index - 1) * 4, 0xFFFFFF + alpha * 0x1000000)
        end
        image:WritePixelsBuffer(Vector2.zero, iconDimensions, pixels)
    end)
    if not success then
        if image then image:Destroy() end
        style.iconImagesDisabled = true
        return nil
    end
    style.iconImages[name] = image
    return image
end

local function iconRuns(name: string)
    local cached = maskRuns[name]
    if cached then return cached end
    local mask = iconMasks[name]
    local runs = {}
    local active = {}
    for row = 0, 23 do
        local nextActive = {}
        local col = 0
        while col < 24 do
            local digit = row * 24 + col + 1
            local alpha = math.round((tonumber(mask:sub(digit, digit), 16) or 0) / 3)
            local first = col
            repeat
                col += 1
                digit += 1
            until col >= 24 or math.round((tonumber(mask:sub(digit, digit), 16) or 0) / 3) ~= alpha
            if alpha > 0 then
                local key = (first * 25 + (col - first)) * 6 + alpha
                local run = active[key]
                if run then
                    run.height += 1
                else
                    run = { x = first, y = row, width = col - first, height = 1, alpha = alpha / 5 }
                    table.insert(runs, run)
                end
                nextActive[key] = run
            end
        end
        active = nextActive
    end
    maskRuns[name] = runs
    return runs
end

local function tintIconPart(part: GuiObject, color: Color3)
    if part:IsA("ImageLabel") then part.ImageColor3 = color else part.BackgroundColor3 = color end
end

local function tintIcon(parts, color: Color3)
    if not parts then return end
    for _, part in ipairs(parts) do tintIconPart(part, color) end
end

local function bindAccent(style, object: GuiObject, apply)
    style.accentBindings[object] = apply
end

local function icon(parent: Instance, name: string, color: Color3, size: number, position: UDim2)
    if not iconMasks[name] then return nil end
    local style = styleFor(parent)
    local image = style.iconImages and iconTexture(style, name)
    if image then
        local label = Instance.new("ImageLabel")
        local success = pcall(function() label.ImageContent = Content.fromObject(image) end)
        if success then
            label.Size = UDim2.fromOffset(size, size)
            label.Position = position
            label.BackgroundTransparency = 1
            label.Active = false
            label.ImageColor3 = color
            label.Parent = parent
            return {label}, label
        end
        label:Destroy()
        style.iconImagesDisabled = true
    end
    local holder = frame(parent, color, {
        Size = UDim2.fromOffset(size, size), Position = position, BackgroundTransparency = 1, Active = false,
    })
    local parts = {}
    for _, run in ipairs(iconRuns(name)) do
        local part = frame(holder, color, {
            Position = UDim2.fromScale(run.x / 24, run.y / 24),
            Size = UDim2.fromScale(run.width / 24, run.height / 24),
            BackgroundTransparency = 1 - run.alpha, Active = false,
        })
        table.insert(parts, part)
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

local function styleButton(element: TextButton, quiet: boolean?)
    local theme = styleFor(element).theme
    element.AutoButtonColor = false
    local hover, focused, pressed = false, false, false
    local function refresh()
        element.BackgroundColor3 = theme.control:Lerp(pressed and theme.accent or theme.text, pressed and 0.19 or (hover or focused) and 0.09 or 0)
        element.BackgroundTransparency = quiet and not (hover or focused or pressed) and 1 or 0
    end
    element.MouseEnter:Connect(function() hover = true refresh() end)
    element.MouseLeave:Connect(function() hover, pressed = false, false refresh() end)
    element.SelectionGained:Connect(function() focused = true refresh() end)
    element.SelectionLost:Connect(function() focused, pressed = false, false refresh() end)
    element.MouseButton1Down:Connect(function() pressed = true refresh() end)
    element.MouseButton1Up:Connect(function() pressed = false refresh() end)
    refresh()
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
export type ControlOptions = { Description: string? }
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
    if settings.Theme and typeof(settings.Theme.accent) == "Color3" and typeof(settings.Theme.accentSurface) ~= "Color3" then
        palette.accentSurface = palette.rail:Lerp(palette.accent, 0.14)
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
        animations = settings.Animations ~= false, iconImages = {},
        corners = {}, accentBindings = {},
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
        maximized = false, navigationHidden = false, descriptionsVisible = false,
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
    round(sidebar, 16)
    frame(sidebar, palette.rail, { Size = UDim2.new(0, 32, 1, 0), Position = UDim2.new(1, -32, 0, 0) })
    local mobileHeader = frame(self.shell, palette.rail, { Size = UDim2.new(1, 0, 0, 56), Visible = false })
    round(mobileHeader, 16)
    frame(mobileHeader, palette.rail, { Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 28) })
    local brandInset = settings.Mark and 51 or 14
    if settings.Mark then
        local mark = frame(top, palette.accentSurface, {
            Position = UDim2.fromOffset(13, 12), Size = UDim2.fromOffset(28, 28),
        })
        round(mark, 8)
        local parts = icon(mark, iconMasks[settings.Mark] and settings.Mark or "layers", palette.accent, 18, UDim2.fromOffset(5, 5))
        for _, part in ipairs(parts or {}) do bindAccent(style, part, tintIconPart) end
        bindAccent(style, mark, function(object, _, surface) object.BackgroundColor3 = surface end)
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
    local headerActions = {
        { name = "ToggleDescriptions", glyph = "info", hint = "Show or hide control descriptions", action = function() self:SetDescriptionsVisible(not self.descriptionsVisible) end },
        { name = "ToggleTabBar", glyph = "sidebar", hint = "Show or hide the tab bar", action = function() self:SetTabBarVisible(self.navigationHidden) end },
        { name = "Minimize", glyph = "minus", hint = "Minimize the window", action = function() self:SetOpen(false) end },
    }
    local headerHint = text(top, "TextLabel", "", 12, {
        Position = UDim2.new(1, -221, 0, 47), Size = UDim2.fromOffset(207, 27),
        BackgroundColor3 = palette.control, BackgroundTransparency = 0, Visible = false, ZIndex = 4,
    })
    round(headerHint, 7)
    outline(headerHint)
    for index, entry in ipairs(headerActions) do
        local control = button(top, "", UDim2.fromOffset(32, 34), entry.action)
        control.Name = entry.name
        control.Position = UDim2.new(1, -112 + (index - 1) * 34, 0, 11)
        styleButton(control, true)
        control.MouseEnter:Connect(function()
            headerHint.Text = entry.hint
            headerHint.Visible = true
        end)
        control.MouseLeave:Connect(function() headerHint.Visible = false end)
        control.Activated:Connect(function() headerHint.Visible = false end)
        local parts = icon(control, entry.glyph, textColors.Muted, 16, UDim2.fromOffset(8, 9))
        if index == 1 then self.descriptionIcon = parts end
        if index == 2 then self.navigationIcon = parts end
    end

    self.grip = create("TextButton", self.shell, {
        Name = "ResizeGrip", Text = "", BackgroundTransparency = 1, AutoButtonColor = false,
        BorderSizePixel = 0, Size = UDim2.fromOffset(38, 38), AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2), ZIndex = 4, Selectable = false, Visible = self.resizable,
    })
    local gripParts = icon(self.grip, "resize", textColors.Muted, 17, UDim2.fromOffset(12, 12))
    local hovering = false
    local held = false
    local function updateGrip()
        local color = held and palette.accent or hovering and textColors.Primary or textColors.Muted
        tintIcon(gripParts, color)
    end
    self.grip.MouseEnter:Connect(function()
        hovering = true
        updateGrip()
    end)
    self.grip.MouseLeave:Connect(function()
        hovering = false
        updateGrip()
    end)
    self.grip.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if not self.resizable or self.maximized or self.pointerDrag or self.modal.Visible or self.closeDropdown then return end
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        local start = input.Position
        local size = self.shell.AbsoluteSize
        self.manualOrigin = self.shell.AbsolutePosition - self.viewport.AbsolutePosition
        held = true
        updateGrip()
        self.pointerDrag = { input = input, finish = function()
            held = false
            updateGrip()
        end, update = function(x: number, y: number)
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
        Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromOffset(179, 0),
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
    round(self.modal, 16)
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
        headerHint.Visible = false
        local compact = width < 650
        local narrow = width < 430
        local navigationHidden = self.navigationHidden
        local stacked = width - ((compact or navigationHidden) and 0 or 180) < 590
        if self.compact == compact and self.narrow == narrow and self.stacked == stacked and not force then return end
        self.compact, self.narrow, self.stacked = compact, narrow, stacked
        self:CloseDropdown()
        findButton.Visible = compact or navigationHidden
        findCaption.Visible = not narrow
        findButton.Size = UDim2.fromOffset(narrow and 36 or 92, 36)
        findButton.Position = UDim2.new(1, narrow and -150 or -206, 0, 10)
        sidebar.Visible = not compact and not navigationHidden
        mobileHeader.Visible = compact or navigationHidden
        brandTitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 154 or 210), 0, settings.Subtitle and 24 or 56)
            or UDim2.fromOffset(168 - brandInset, settings.Subtitle and 24 or 56)
        if subtitle then
            subtitle.Size = compact and UDim2.new(1, -brandInset - (narrow and 154 or 210), 0, 17) or UDim2.fromOffset(168 - brandInset, 17)
        end
        self.dock.Visible = not compact and not navigationHidden and self.dockedTab ~= nil
        self.sideSearch.Visible = not compact and not navigationHidden
        self.nav.Visible = not navigationHidden
        self.nav.Position = UDim2.fromOffset(0, compact and 56 or 107)
        self.nav.Size = compact and UDim2.new(1, 0, 0, 56)
            or UDim2.new(0, 180, 1, self.dockedTab and -157 or -107)
        self.navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self.nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self.nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self.navDivider.Visible = not navigationHidden
        self.navDivider.Size = compact and UDim2.new(1, 0, 0, 1) or UDim2.new(0, 1, 1, 0)
        self.navDivider.Position = compact and UDim2.fromOffset(0, 111) or UDim2.fromOffset(179, 0)
        local left = (compact or navigationHidden) and 0 or 180
        local topInset = navigationHidden and 56 or compact and 112 or 0
        self.body.Position = UDim2.fromOffset(left, topInset)
        self.body.Size = UDim2.new(1, -left, 1, -topInset)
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

    self.shell:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        self:CloseDropdown()
        self:Resize()
    end)
    self.viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:FitWindow() end)
    table.insert(self.connections, UserInputService.InputBegan:Connect(function(input, processed)
        local key = input.KeyCode
        if key == Enum.KeyCode.Escape and (self.modal.Visible or self.closeDropdown) then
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
        if drag and (input == drag.input or (input.UserInputType == Enum.UserInputType.MouseButton1
            and drag.input.UserInputType == Enum.UserInputType.MouseButton1)) then
            self:ReleasePointer()
        end
        local key = input.KeyCode
        if not pressedKeys[key] then return end
        table.clear(pressedKeys)
        if not UserInputService:GetFocusedTextBox() then self:SetOpen(not self.shell.Visible) end
    end))
    table.insert(self.connections, UserInputService.WindowFocusReleased:Connect(function()
        table.clear(pressedKeys)
        self:ReleasePointer()
    end))
    self.gui.Destroying:Connect(function()
        if self.destroyed then return end
        self.pointerDrag = nil
        self.destroyed = true
        for _, connection in ipairs(self.connections) do connection:Disconnect() end
        table.clear(self.connections)
        for _, notice in ipairs(self.notices) do
            if notice.timer then task.cancel(notice.timer) end
        end
        table.clear(self.notices)
        for _, image in pairs(style.iconImages) do
            if image then image:Destroy() end
        end
        table.clear(style.iconImages)
        if style.wheelImage then style.wheelImage:Destroy() end
        table.clear(style.corners)
        table.clear(style.accentBindings)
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

function Window:ReleasePointer()
    local drag = self.pointerDrag
    self.pointerDrag = nil
    if drag and drag.finish then drag.finish() end
end

function Window:SetTabBarVisible(visible: boolean)
    if self.destroyed or self.navigationHidden ~= visible then return end
    self.navigationHidden = not visible
    tintIcon(self.navigationIcon, self.navigationHidden and self.style.theme.accent or self.style.textColors.Muted)
    self:Resize(true)
end

function Window:SetDescriptionsVisible(visible: boolean)
    if self.destroyed or self.descriptionsVisible == visible then return end
    self:CloseDropdown()
    self.descriptionsVisible = visible
    tintIcon(self.descriptionIcon, visible and self.style.theme.accent or self.style.textColors.Muted)
    for _, record in ipairs(self.records) do
        if record.setDescription then record.setDescription(visible) end
    end
end

function Window:SetMaximized(maximized: boolean)
    if self.destroyed then return end
    self:ReleasePointer()
    self.maximized = maximized
    self.grip.Visible = self.resizable and not maximized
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
        self:ReleasePointer()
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

function Window:SetCornerRadius(radius: number)
    if self.destroyed then return end
    local style = self.style
    style.cornerRadius = bounded(radius, style.cornerRadius, 0, 24)
    for corner, baseRadius in pairs(style.corners) do
        if corner.Parent then
            corner.CornerRadius = UDim.new(0, math.round(baseRadius * style.cornerRadius / 12))
        end
    end
end

function Window:SetAccentColor(color: Color3, surface: Color3?)
    if self.destroyed or typeof(color) ~= "Color3" then return end
    local style = self.style
    local theme = style.theme
    if style.textColors.NavigationActive == theme.accent then style.textColors.NavigationActive = color end
    if style.textColors.NotificationTitle == theme.accent then style.textColors.NotificationTitle = color end
    theme.accent = color
    if self.descriptionsVisible then tintIcon(self.descriptionIcon, color) end
    if self.navigationHidden then tintIcon(self.navigationIcon, color) end
    theme.accentSurface = surface or theme.rail:Lerp(color, 0.14)
    for object, apply in pairs(style.accentBindings) do
        if object.Parent then apply(object, color, theme.accentSurface) end
    end
    if self.active then
        local tab = self.active
        tab.button.BackgroundColor3 = theme.accentSurface
        local tint = style.textColors.NavigationActive
        tab.button.TextColor3 = tint
        if tab.caption then tab.caption.TextColor3 = tint end
        tintIcon(tab.iconParts, tint)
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
    if not options.Accent then bindAccent(self.style, stripe, function(object, color) object.BackgroundColor3 = color end) end
    local hasIcon = iconMasks[iconName] ~= nil
    if hasIcon then
        local parts = icon(card, iconName, accent, 18, UDim2.fromOffset(16, 12))
        if not options.Accent then
            for _, part in ipairs(parts or {}) do bindAccent(self.style, part, tintIconPart) end
        end
    end
    local inset = hasIcon and 46 or 16
    local caption = text(card, "TextLabel", options.Title or "Notification", 14, {
        Size = UDim2.new(1, -inset - (dismissible and 42 or 12), 0, 28),
        Position = UDim2.fromOffset(inset, 8), TextColor3 = options.Accent or self.style.textColors.NotificationTitle, TextXAlignment = Enum.TextXAlignment.Left,
    })
    if not options.Accent then
        bindAccent(self.style, caption, function(object) object.TextColor3 = self.style.textColors.NotificationTitle end)
    end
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
        for _, object in ipairs(slot:GetDescendants()) do
            self.style.corners[object] = nil
            self.style.accentBindings[object] = nil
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
    self:CloseDropdown()
    self.modal.Visible = false
    if self.closeColorPicker then
        self:ReleasePointer()
        self.closeColorPicker()
    end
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
    self:CloseModal()
    self.panel.Visible = true
    self.entries = table.create(#entries)
    for index, entry in ipairs(entries) do
        self.entries[index] = { title = entry.title, searchText = string.lower(entry.title), action = entry.action }
    end
    self:ReleasePointer()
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
    self:CloseDropdown()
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
        tintIcon(candidate.iconParts, tint)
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
    local namedIcon = iconName and iconMasks[iconName] ~= nil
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
    bindAccent(self.style, tab.marker, function(object, color) object.BackgroundColor3 = color end)
    tab.page = create("ScrollingFrame", self.pages, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ScrollBarThickness = 3, Visible = false,
    })
    local grid = frame(tab.page, palette.background, {
        Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    create("UIPadding", tab.page, { PaddingBottom = UDim.new(0, 40) })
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

local cardInset = 12

function Tab:AddSection(title: string, options: SectionOptions?)
    local settings = options or {}
    local palette = self.owner.style.theme
    local section = setmetatable({ tab = self, size = 0 }, Section)
    local order = #self.sections + 1
    local parent = self.compact and self.grid or self.columnFrames[(order - 1) % 2 + 1]
    section.container = frame(parent, palette.background, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = order, BackgroundTransparency = 1,
    })
    stack(section.container, 3)
    local collapsible = settings.Collapsible ~= false
    local heading = text(section.container, collapsible and "TextButton" or "TextLabel", "", 13, {
        Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1,
    })
    text(heading, "TextLabel", title, 13, {
        Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, collapsible and -26 or -4, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = self.owner.style.textColors.Section,
    })
    if collapsible then
        heading.AutoButtonColor = false
        local _, indicator = icon(heading, "chevron", self.owner.style.textColors.Muted, 16, UDim2.new(1, -19, 0, 5))
        section.indicator = indicator
        heading.Activated:Connect(function() section:SetCollapsed(not section.collapsed) end)
    end
    section.card = frame(section.container, palette.card, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
    })
    round(section.card, 10)
    create("UIPadding", section.card, { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) })
    section.content = frame(section.card, palette.card, {
        Position = UDim2.fromOffset(cardInset, 0), Size = UDim2.new(1, -2 * cardInset, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    })
    stack(section.content, 0)
    section:SetCollapsed(collapsible and settings.Collapsed == true)
    table.insert(self.sections, section)
    return section
end

function Section:SetCollapsed(collapsed: boolean)
    self.collapsed = collapsed
    self.card.Visible = not collapsed
    if self.indicator then self.indicator.Rotation = collapsed and 0 or 180 end
end

local function addControlDescription(owner, row: GuiObject, label: TextLabel, width: number, title: string, copy: string, slider: boolean)
    local shown = false
    local description = text(row, "TextLabel", copy, 12, {
        Size = UDim2.new(1, slider and 0 or -width - 8, 0, 0),
        Position = UDim2.fromOffset(0, slider and 70 or 28),
        AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = owner.style.textColors.Muted, Visible = false,
    })
    create("UIPadding", description, { PaddingBottom = UDim.new(0, 7) })
    local setVisible
    local help = button(row, "", UDim2.fromOffset(26, 28), function() setVisible(not shown) end)
    help.Name = title .. " Description"
    styleButton(help, true)
    local parts = icon(help, "info", owner.style.textColors.Muted, 15, UDim2.fromOffset(6, 6))
    for _, part in ipairs(parts or {}) do
        bindAccent(owner.style, part, function(object, color)
            if shown then tintIconPart(object, color) end
        end)
    end
    local function place()
        local measured = math.min(label.TextBounds.X, label.AbsoluteSize.X)
        local fraction = measured / math.max(1, row.AbsoluteSize.X)
        local titleHeight = slider and 32 or shown and 29 or 44
        help.Position = UDim2.new(fraction, 2, 0, math.floor((titleHeight - 28) / 2))
    end
    local function update(visible: boolean)
        shown = visible
        description.Visible = visible
        row.AutomaticSize = visible and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
        label.Size = UDim2.new(1, -width - 36, 0, slider and 32 or visible and 29 or 44)
        tintIcon(parts, visible and owner.style.theme.accent or owner.style.textColors.Muted)
        place()
    end
    setVisible = update
    label:GetPropertyChangedSignal("TextBounds"):Connect(place)
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
    update(owner.descriptionsVisible)
    return update
end

function Section:Row(title: string, width: number, options: ControlOptions?, slider: boolean?)
    local owner = self.tab.owner
    local palette = owner.style.theme
    self.size += 1
    local row = frame(self.content, palette.card, {
        Size = UDim2.new(1, 0, 0, slider and 70 or 44),
        LayoutOrder = self.size, BackgroundTransparency = 1,
    })
    if width > 0 and self.size > 1 then
        frame(row, palette.line, {
            Position = UDim2.fromOffset(-cardInset, 0),
            Size = UDim2.new(1, 2 * cardInset, 0, 1),
            BackgroundTransparency = 0.45,
        })
    end
    local label = text(row, "TextLabel", title, 13, {
        Size = UDim2.new(1, -width - 8, slider and 0 or 1, slider and 32 or 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    if width == 0 then
        label.Size = UDim2.new(1, 0, 0, 0)
        label.TextWrapped = true
        label.TextTruncate = Enum.TextTruncate.None
        label.AutomaticSize = Enum.AutomaticSize.Y
        row.Size = UDim2.new(1, 0, 0, 4)
        row.AutomaticSize = Enum.AutomaticSize.Y
    end
    local setDescription
    if options and options.Description and options.Description ~= "" then
        setDescription = addControlDescription(owner, row, label, width, title, options.Description, slider == true)
    end
    table.insert(owner.records, { tab = self.tab, section = self, title = title, row = row, setDescription = setDescription })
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

function Section:Toggle(title: string, initial: boolean, onChanged: (boolean) -> (), options: ControlOptions?)
    local palette = self.tab.owner.style.theme
    local row = self:Row(title, 56, options)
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
    bindAccent(self.tab.owner.style, track, function(object, color)
        if value then object.BackgroundColor3 = color end
    end)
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

function Section:Button(title: string, caption: string, action: Action, options: ControlOptions?)
    local row = self:Row(title, 108, options)
    local element = button(row, caption, UDim2.fromOffset(106, 32), action)
    element.Position = UDim2.new(1, -106, 0, 6)
    styleButton(element)
end

function Section:Input(title: string, initial: string, onChanged: (string) -> (), options: ControlOptions?)
    local row = self:Row(title, 132, options)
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

local dropdownRowHeight = 30
local dropdownLimit = 8

local function dropdownBounds(size: Vector2, position: Vector2, anchor: Vector2, count: number): (number, number, number, number)
    local edge, gap = 8, 5
    local above = position.Y - gap - edge
    local below = size.Y - position.Y - anchor.Y - gap - edge
    local desired = 43 + math.clamp(count, 1, dropdownLimit) * dropdownRowHeight
    local opensBelow = below >= desired or below >= above
    local height = math.min(desired, math.max(43 + dropdownRowHeight, opensBelow and below or above), math.max(1, size.Y - 2 * edge))
    local width = math.min(math.max(anchor.X, 186), math.max(1, size.X - 2 * edge))
    local left = math.clamp(position.X + anchor.X - width, edge, math.max(edge, size.X - width - edge))
    local top = opensBelow and position.Y + anchor.Y + gap or position.Y - height - gap
    return left, math.clamp(top, edge, math.max(edge, size.Y - height - edge)), width, height
end

function Window:CloseDropdown()
    if self.closeDropdown then self.closeDropdown() end
end

local function makeDropdown(owner)
    local theme = owner.style.theme
    local layer = frame(owner.shell, theme.background, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Visible = false,
    })
    local backdrop = create("TextButton", layer, {
        Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Selectable = false,
    })
    backdrop.Activated:Connect(function() owner:CloseDropdown() end)
    local panel = frame(layer, theme.card, { Active = true, ZIndex = 2 })
    round(panel, 10)
    outline(panel)
    local query = field(panel, "Search options", UDim2.new(1, -12, 0, 30))
    query.Position = UDim2.fromOffset(6, 6)
    local list = create("ScrollingFrame", panel, {
        Position = UDim2.fromOffset(6, 38), Size = UDim2.new(1, -12, 1, -43), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.fromOffset(0, 0), ClipsDescendants = true,
    })
    local empty = text(list, "TextLabel", "No matches", 12, {
        Size = UDim2.new(1, 0, 0, dropdownRowHeight), TextColor3 = owner.style.textColors.Muted,
    })
    local pool = table.create(dropdownLimit + 2)
    local choices = {}
    local matches = {}
    local selected: string?
    local choose: ((string) -> ())?
    local function selectValue(value: string)
        local callback = choose
        owner:CloseDropdown()
        if callback then callback(value) end
    end
    local function draw()
        if not choose then return end
        local first = math.floor(list.CanvasPosition.Y / dropdownRowHeight)
        for index, item in ipairs(pool) do
            local entry = matches[first + index]
            item.value = entry and entry.value or nil
            item.button.Visible = entry ~= nil
            if entry then
                local active = entry.value == selected
                item.button.Position = UDim2.fromOffset(0, (first + index - 1) * dropdownRowHeight)
                item.label.Text = entry.value
                item.label.TextColor3 = active and theme.accent or owner.style.textColors.Button
                item.highlight.BackgroundTransparency = active and 0 or 1
                item.highlight.BackgroundColor3 = theme.accentSurface
            end
        end
        empty.Visible = #matches == 0
    end
    for index = 1, dropdownLimit + 2 do
        local item = {}
        local control = button(list, "", UDim2.new(1, -4, 0, dropdownRowHeight - 2), function()
            if item.value then selectValue(item.value) end
        end)
        styleButton(control, true)
        item.button = control
        item.highlight = frame(control, theme.accentSurface, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
        round(item.highlight, 7)
        item.label = text(control, "TextLabel", "", 13, {
            Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
        })
        pool[index] = item
    end
    local function filter()
        if not choose then return end
        table.clear(matches)
        local term = string.lower(query.Text)
        for _, entry in ipairs(choices) do
            if string.find(entry.key, term, 1, true) then table.insert(matches, entry) end
        end
        list.CanvasSize = UDim2.fromOffset(0, math.max(1, #matches) * dropdownRowHeight)
        list.CanvasPosition = Vector2.zero
        draw()
    end
    query:GetPropertyChangedSignal("Text"):Connect(filter)
    query.FocusLost:Connect(function(enter)
        if enter and choose and matches[1] then selectValue(matches[1].value) end
    end)
    list:GetPropertyChangedSignal("CanvasPosition"):Connect(draw)
    return function(anchor: GuiObject, values: {string}, current: string, callback: (string) -> ())
        table.clear(choices)
        for _, value in ipairs(values) do table.insert(choices, { key = string.lower(value), value = value }) end
        local x, y, width, height = dropdownBounds(owner.shell.AbsoluteSize, anchor.AbsolutePosition - owner.shell.AbsolutePosition, anchor.AbsoluteSize, #choices)
        panel.Size = UDim2.fromOffset(width, height)
        panel.Position = UDim2.fromOffset(x, y)
        selected = current
        query.Text = ""
        choose = callback
        owner.closeDropdown = function()
            owner.closeDropdown = nil
            choose = nil
            query:ReleaseFocus()
            layer.Visible = false
            table.clear(choices)
            table.clear(matches)
        end
        layer.Visible = true
        filter()
        panel.Position = UDim2.fromOffset(x, y + 3)
        animate(panel, 0.13, { Position = UDim2.fromOffset(x, y) })
    end
end

function Section:Dropdown(title: string, values: { string }, initial: string, onChanged: (string) -> (), options: ControlOptions?)
    local row = self:Row(title, 132, options)
    local owner = self.tab.owner
    local selection = initial
    local caption
    local control
    control = button(row, "", UDim2.fromOffset(130, 32), function()
        owner:CloseModal()
        if not owner.showDropdown then owner.showDropdown = makeDropdown(owner) end
        owner.showDropdown(control, values, selection, function(value)
            if value == selection then return end
            selection = value
            caption.Text = selection
            onChanged(selection)
        end)
    end)
    control.Position = UDim2.new(1, -130, 0, 6)
    styleButton(control)
    caption = text(control, "TextLabel", selection, 13, {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = owner.style.textColors.Button,
    })
    icon(control, "sort", owner.style.textColors.Muted, 14, UDim2.new(1, -22, 0.5, -7))
end

local function sliderValue(value: number, minimum: number, maximum: number, step: number): number
    if value <= minimum then return minimum end
    if value >= maximum then return maximum end
    return math.clamp(minimum + math.round((value - minimum) / step) * step, minimum, maximum)
end

function Section:Slider(title: string, minimum: number, maximum: number, step: number, initial: number, onChanged: (number) -> (), options: ControlOptions?)
    assert(minimum < maximum and minimum > -math.huge and maximum < math.huge, "Slider requires a finite increasing range")
    assert(step > 0 and step < math.huge, "Slider step must be positive and finite")
    local owner = self.tab.owner
    local palette = owner.style.theme
    local row = self:Row(title, 100, options, true)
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
    bindAccent(owner.style, fill, function(object, color) object.BackgroundColor3 = color end)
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


local wheelRadius = 0.46

local function wheelCoordinates(x: number, y: number): (number, number)
    return (math.atan2(y, x) / (2 * math.pi)) % 1, math.min(1, math.sqrt(x * x + y * y))
end

local function circle(parent: Instance)
    create("UICorner", parent, { CornerRadius = UDim.new(0.5, 0) })
end

local function drawColorWheel(target: GuiObject, style)
    local resolution = 192
    local dimensions = Vector2.new(resolution, resolution)
    local image
    local ok = pcall(function()
        image = AssetService:CreateEditableImage({ Size = dimensions })
        assert(image, "Color wheel image budget unavailable")
        local pixels = buffer.create(resolution * resolution * 4)
        for y = 0, resolution - 1 do
            for x = 0, resolution - 1 do
                local dx = ((x + 0.5) / resolution - 0.5) / wheelRadius
                local dy = ((y + 0.5) / resolution - 0.5) / wheelRadius
                local distance = math.sqrt(dx * dx + dy * dy)
                local opacity = math.clamp((1 - distance) * resolution * wheelRadius + 0.5, 0, 1)
                if opacity > 0 then
                    local hue, saturation = wheelCoordinates(dx, dy)
                    local color = Color3.fromHSV(hue, saturation, 1)
                    local pixel = math.round(color.R * 255) + math.round(color.G * 255) * 256
                        + math.round(color.B * 255) * 65536 + math.round(opacity * 255) * 16777216
                    buffer.writeu32(pixels, (y * resolution + x) * 4, pixel)
                end
            end
        end
        image:WritePixelsBuffer(Vector2.zero, dimensions, pixels)
        create("ImageLabel", target, {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageContent = Content.fromObject(image),
        })
    end)
    if ok then
        style.wheelImage = image
        return
    end
    if image then image:Destroy() end
    local strips = 72
    for index = 0, strips - 1 do
        local y = 2 * ((index + 0.5) / strips) - 1
        local halfWidth = math.sqrt(1 - y * y)
        local strip = frame(target, Color3.new(1, 1, 1), {
            Position = UDim2.fromScale(0.5 - halfWidth * wheelRadius, 0.5 - wheelRadius + 2 * wheelRadius * index / strips),
            Size = UDim2.new(2 * halfWidth * wheelRadius, 0, 2 * wheelRadius / strips, 1),
        })
        local keys = table.create(17)
        for sample = 0, 16 do
            local t = sample / 16
            local hue, saturation = wheelCoordinates((2 * t - 1) * halfWidth, y)
            keys[sample + 1] = ColorSequenceKeypoint.new(t, Color3.fromHSV(hue, saturation, 1))
        end
        create("UIGradient", strip, { Color = ColorSequence.new(keys) })
    end
end

local function watchColorDrag(owner, target: GuiObject, move: (number, number) -> ())
    target.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if owner.pointerDrag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
        owner.pointerDrag = { input = input, update = move }
        move(input.Position.X, input.Position.Y)
    end)
end

local function rgbChannel(value: string, previous: number): number
    local number = tonumber(value)
    if not number or number ~= number then return previous end
    return math.round(math.clamp(number, 0, 255))
end

local function makeColorPicker(owner)
    local style = owner.style
    local palette = style.theme
    local center = Vector2.new(0.5, 0.5)
    local panel = frame(owner.modal, palette.rail, {
        Size = UDim2.new(1, -24, 1, -16), Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = center, ZIndex = 2, Active = true, Visible = false,
    })
    round(panel, 14)
    outline(panel)
    create("UISizeConstraint", panel, { MaxSize = Vector2.new(300, 358) })
    local heading = text(panel, "TextLabel", "", 17, {
        Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -88, 0, 40),
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = style.textColors.Heading,
    })
    local close = button(panel, "", UDim2.fromOffset(34, 32), function() owner:CloseModal() end)
    close.Position = UDim2.new(1, -44, 0, 8)
    icon(close, "close", style.textColors.Muted, 16, UDim2.fromOffset(9, 8))
    local preview = frame(panel, palette.text, {
        Position = UDim2.new(1, -68, 0, 15), Size = UDim2.fromOffset(18, 18),
    })
    circle(preview)
    outline(preview)

    local wheel = create("TextButton", panel, {
        Text = "", Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.new(1, -32, 1, -159),
        AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Selectable = false,
    })
    create("UIAspectRatioConstraint", wheel, { AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize })
    drawColorWheel(wheel, style)
    local shade = frame(wheel, Color3.new(), {
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = center, ZIndex = 2,
        Size = UDim2.fromScale(wheelRadius * 2, wheelRadius * 2),
    })
    circle(shade)

    text(panel, "TextLabel", "Brightness", 12, {
        Position = UDim2.new(0, 16, 1, -113), Size = UDim2.fromOffset(66, 27),
        TextColor3 = style.textColors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
    })
    local brightnessTarget = create("TextButton", panel, {
        Text = "", Position = UDim2.new(0, 86, 1, -113), Size = UDim2.new(1, -103, 0, 27),
        BackgroundTransparency = 1, Selectable = false,
    })
    local track = frame(brightnessTarget, Color3.new(1, 1, 1), {
        Position = UDim2.fromOffset(6, 9), Size = UDim2.new(1, -12, 0, 9),
    })
    circle(track)
    local gradient = create("UIGradient", track, {})
    local function marker(parent: GuiObject, size: number)
        local point = frame(parent, palette.text, {
            Size = UDim2.fromOffset(size, size), AnchorPoint = center, ZIndex = 3,
        })
        circle(point)
        create("UIStroke", point, { Color = Color3.new(1, 1, 1), Thickness = 2 })
        return point
    end
    local wheelMarker = marker(wheel, 12)
    outline(wheelMarker)
    local brightnessMarker = marker(track, 12)

    local fields = {}
    local channels = { "R", "G", "B" }
    local hue, saturation, brightness = 0, 0, 1
    local color = Color3.new(1, 1, 1)
    local onChanged: ((Color3) -> ())?
    local function update(nextColor: Color3)
        local changed = color ~= nextColor
        color = nextColor
        local angle = hue * 2 * math.pi
        local radius = saturation * wheelRadius
        wheelMarker.Position = UDim2.fromScale(0.5 + math.cos(angle) * radius, 0.5 + math.sin(angle) * radius)
        preview.BackgroundColor3 = color
        brightnessMarker.Position = UDim2.fromScale(brightness, 0.5)
        brightnessMarker.BackgroundColor3 = color
        shade.BackgroundTransparency = brightness
        gradient.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(hue, saturation, 1))
        local values = { color.R, color.G, color.B }
        for index, box in ipairs(fields) do
            box.Text = tostring(math.round(values[index] * 255))
        end
        if changed and onChanged then onChanged(color) end
    end
    local function commit()
        local red = math.round(color.R * 255)
        local green = math.round(color.G * 255)
        local blue = math.round(color.B * 255)
        local nextRed = rgbChannel(fields[1].Text, red)
        local nextGreen = rgbChannel(fields[2].Text, green)
        local nextBlue = rgbChannel(fields[3].Text, blue)
        if nextRed == red and nextGreen == green and nextBlue == blue then
            update(color)
            return
        end
        local nextColor = Color3.fromRGB(nextRed, nextGreen, nextBlue)
        local nextHue, nextSaturation, nextBrightness = nextColor:ToHSV()
        if nextSaturation > 0 then hue = nextHue end
        if nextBrightness > 0 then saturation = nextSaturation end
        brightness = nextBrightness
        update(nextColor)
    end
    for index, channel in ipairs(channels) do
        local slot = frame(panel, palette.rail, {
            Position = UDim2.new((index - 1) / 3, 16 - (index - 1) * 32 / 3, 1, -81),
            Size = UDim2.new(1 / 3, -16, 0, 32), BackgroundTransparency = 1,
        })
        local box = field(slot, "0", UDim2.fromScale(1, 1))
        box.TextXAlignment = Enum.TextXAlignment.Right
        fields[index] = box
        text(slot, "TextLabel", channel, 12, {
            Position = UDim2.fromOffset(9, 0), Size = UDim2.new(0, 16, 1, 0),
            TextColor3 = style.textColors.Muted, TextXAlignment = Enum.TextXAlignment.Left,
        })
        box.FocusLost:Connect(function()
            if onChanged and panel.Visible then commit() end
        end)
    end
    local done = button(panel, "Done", UDim2.new(1, -32, 0, 31), function() owner:CloseModal() end)
    done.Position = UDim2.new(0, 16, 1, -41)
    watchColorDrag(owner, wheel, function(x, y)
        local size = wheel.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then return end
        local position = wheel.AbsolutePosition
        local nextHue, nextSaturation = wheelCoordinates(
            ((x - position.X) / size.X - 0.5) / wheelRadius,
            ((y - position.Y) / size.Y - 0.5) / wheelRadius
        )
        if nextSaturation > 0.001 then hue = nextHue end
        saturation = nextSaturation
        if brightness == 0 then brightness = 1 end
        update(Color3.fromHSV(hue, saturation, brightness))
    end)
    watchColorDrag(owner, brightnessTarget, function(x)
        if track.AbsoluteSize.X <= 0 then return end
        brightness = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        update(Color3.fromHSV(hue, saturation, brightness))
    end)
    return function(title: string, initial: Color3, callback: (Color3) -> ())
        color = initial
        hue, saturation, brightness = initial:ToHSV()
        update(initial)
        onChanged = callback
        heading.Text = title
        owner.closeColorPicker = function()
            for _, box in ipairs(fields) do box:ReleaseFocus() end
            commit()
            panel.Visible = false
            onChanged = nil
            owner.closeColorPicker = nil
        end
        panel.Visible = true
        panel.Position = UDim2.new(0.5, 0, 0.5, 5)
        animate(panel, 0.16, { Position = UDim2.fromScale(0.5, 0.5) })
    end
end

function Section:ColorPicker(title: string, initial: Color3, onChanged: (Color3) -> (), options: ControlOptions?)
    local owner = self.tab.owner
    local row = self:Row(title, 46, options)
    local color = initial
    local swatch
    local target = button(row, "", UDim2.fromOffset(44, 44), function()
        owner:CloseModal()
        owner.panel.Visible = false
        if not owner.showColorPicker then owner.showColorPicker = makeColorPicker(owner) end
        owner.modal.Visible = true
        owner.showColorPicker(title, color, function(nextColor)
            color = nextColor
            swatch.BackgroundColor3 = color
            onChanged(color)
        end)
    end)
    target.BackgroundTransparency = 1
    target.Position = UDim2.new(1, -44, 0, 0)
    swatch = frame(target, color, {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(10, 10),
    })
    circle(swatch)
    outline(swatch)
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
