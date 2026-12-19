local _, addon = ...
local ADDON = addon and addon.API
local PANEL_NAME = "Nick Prefix Remover"

if not ADDON then
    return
end

local allControls = {}

local function CreateLabel(parent, text, x, y, font)
    local label = parent:CreateFontString(nil, "ARTWORK", font or "GameFontNormal")
    label:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    label:SetText(text)
    return label
end

local function CreateValue(parent, text, x, y, width, font)
    local value = parent:CreateFontString(nil, "ARTWORK", font or "GameFontHighlight")
    value:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    value:SetWidth(width)
    value:SetJustifyH("LEFT")
    value:SetJustifyV("TOP")
    value:SetText(text or "")
    return value
end

local function CreateButton(parent, text, width, height, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, height)
    button:SetScript("OnClick", onClick)

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(button)
    button.background = background

    local label = button:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("CENTER", button, "CENTER")
    label:SetText(text)
    button.label = label

    local function UpdateAppearance(self, hovered)
        if not self:IsEnabled() then
            background:SetColorTexture(0.10, 0.11, 0.13, 0.75)
            label:SetTextColor(0.5, 0.5, 0.5)
        elseif hovered then
            background:SetColorTexture(0.30, 0.25, 0.12, 1)
            label:SetTextColor(1, 0.9, 0.65)
        else
            background:SetColorTexture(0.16, 0.18, 0.21, 1)
            label:SetTextColor(0.95, 0.95, 0.95)
        end
    end

    button.SetVisualEnabled = function(self, enabled)
        self:SetEnabled(enabled)
        UpdateAppearance(self, false)
    end
    button:SetScript("OnEnter", function(self)
        UpdateAppearance(self, true)
    end)
    button:SetScript("OnLeave", function(self)
        UpdateAppearance(self, false)
    end)
    button:SetScript("OnMouseDown", function(self)
        if self:IsEnabled() then
            background:SetColorTexture(0.38, 0.31, 0.14, 1)
        end
    end)
    button:SetScript("OnMouseUp", function(self)
        UpdateAppearance(self, self:IsMouseOver())
    end)
    UpdateAppearance(button, false)

    return button
end

local function CreateTab(parent, text, width, height, onClick)
    local tab = CreateFrame("Button", nil, parent)
    tab:SetSize(width, height)
    tab:SetScript("OnClick", onClick)

    local background = tab:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(tab)

    local label = tab:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetPoint("CENTER", tab, "CENTER")
    label:SetText(text)

    local indicator = tab:CreateTexture(nil, "ARTWORK")
    indicator:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", 8, 0)
    indicator:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -8, 0)
    indicator:SetHeight(2)

    tab.SetSelected = function(self, selected)
        if selected then
            background:SetColorTexture(0.12, 0.14, 0.17, 1)
            label:SetTextColor(1, 0.82, 0)
            indicator:SetColorTexture(1, 0.72, 0.12, 1)
            indicator:Show()
        else
            background:SetColorTexture(0, 0, 0, 0)
            label:SetTextColor(0.82, 0.85, 0.9)
            indicator:Hide()
        end
        self.selected = selected
    end

    tab:SetScript("OnEnter", function(self)
        if not self.selected then
            label:SetTextColor(1, 1, 1)
        end
    end)
    tab:SetScript("OnLeave", function(self)
        if not self.selected then
            label:SetTextColor(0.82, 0.85, 0.9)
        end
    end)
    tab:SetSelected(false)

    return tab
end

local function MakeMovable(frame)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)

    local dragHandle = CreateFrame("Frame", nil, frame)
    dragHandle:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -2)
    dragHandle:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -36, -2)
    dragHandle:SetHeight(32)
    dragHandle:EnableMouse(true)
    dragHandle:RegisterForDrag("LeftButton")
    dragHandle:SetScript("OnDragStart", function()
        frame:StartMoving()
    end)
    dragHandle:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
    end)

    return dragHandle
end

local function RefreshAll()
    local db = ADDON.GetDB()
    for _, control in ipairs(allControls) do
        control:SetChecked(db[control.settingKey] == true)
    end
end

local function ShowTooltip(self)
    local tooltip = _G.GameTooltip
    if not tooltip then
        return
    end

    tooltip:SetOwner(self, "ANCHOR_RIGHT")
    tooltip:SetText(self.tooltipTitle, 1, 0.82, 0)
    tooltip:AddLine(self.tooltipDescription, 1, 1, 1, true)
    tooltip:Show()
end

local function MakeCheck(parent, key, label, description, x, y, labelWidth)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(26, 26)
    check.settingKey = key
    check.tooltipTitle = label
    check.tooltipDescription = description
    check:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    check.Text:SetText(label)
    check.Text:SetFontObject(GameFontHighlight)
    check.Text:SetWidth(labelWidth)
    check:SetHitRectInsets(0, -labelWidth, 0, 0)

    check:SetScript("OnEnter", ShowTooltip)
    check:SetScript("OnLeave", function()
        if _G.GameTooltip then
            _G.GameTooltip:Hide()
        end
    end)

    check:SetScript("OnClick", function(self)
        ADDON.GetDB()[key] = self:GetChecked() == true
        ADDON.ApplyFilters()
        RefreshAll()
    end)

    allControls[#allControls + 1] = check
end

local function CreateGuideSection(parent, title, text, y, width)
    local heading = CreateLabel(parent, title, 0, y, "GameFontNormalLarge")
    heading:SetTextColor(1, 0.82, 0)

    local headingHeight = heading:GetStringHeight()
    local body = CreateValue(parent, text, 0, y - headingHeight - 6, width)
    body:SetHeight(math.max(18, body:GetStringHeight()))

    return y - headingHeight - 6 - body:GetStringHeight() - 16
end

local function BuildTabbedContent(parent, tabY, pageY, contentWidth)
    contentWidth = contentWidth or 560

    local pages = {}
    local tabs = {}
    local readmeScroll

    local function CreatePage()
        local page = CreateFrame("Frame", nil, parent)
        page:SetPoint("TOPLEFT", 0, pageY)
        page:SetPoint("BOTTOMRIGHT", 0, 0)

        local background = page:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints(page)
        background:SetColorTexture(0.035, 0.045, 0.06, 0.42)

        return page
    end

    pages.options = CreatePage()
    pages.readme = CreatePage()

    local function ShowPage(name)
        for pageName, page in pairs(pages) do
            page:SetShown(pageName == name)
        end

        for tabName, tab in pairs(tabs) do
            tab:SetSelected(tabName == name)
        end

        if name == "readme" and readmeScroll then
            readmeScroll:SetVerticalScroll(0)
        end
    end

    local optionsTab = CreateTab(parent, "Options", 126, 30, function()
        ShowPage("options")
    end)
    optionsTab:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, tabY)
    tabs.options = optionsTab

    local readmeTab = CreateTab(parent, "Guide", 126, 30, function()
        ShowPage("readme")
    end)
    readmeTab:SetPoint("LEFT", optionsTab, "RIGHT", 6, 0)
    tabs.readme = readmeTab

    local optionWidth = contentWidth - 32
    CreateLabel(pages.options, "Message handling", 16, -8, "GameFontNormalLarge")
    local generalDescription = CreateValue(
        pages.options,
        "Choose how incoming messages are checked. Changes take effect immediately.",
        16,
        -30,
        optionWidth,
        "GameFontHighlightSmall"
    )
    generalDescription:SetTextColor(0.75, 0.75, 0.75)

    MakeCheck(
        pages.options,
        "enabled",
        "Enable nickname-prefix removal",
        "Master switch. When disabled, messages are shown unchanged in every chat channel, regardless of the channel selections below.",
        16,
        -56,
        optionWidth - 26
    )
    MakeCheck(
        pages.options,
        "fastPrefixPrecheck",
        "Use optimized prefix detection",
        "Skips full prefix matching unless a message begins with (, [, {, or <. This is a performance optimization and does not change which prefixes are recognised.",
        16,
        -84,
        optionWidth - 26
    )
    MakeCheck(
        pages.options,
        "allowColonlessPrefixes",
        "Recognise prefixes without a colon",
        "Also removes forms such as [Name] Hello! when a space and message text follow the closing bracket. Disable this if ordinary bracketed messages are being mistaken for nicknames.",
        16,
        -112,
        optionWidth - 26
    )

    CreateLabel(pages.options, "Chat channels", 16, -151, "GameFontNormalLarge")
    local channelDescription = CreateValue(
        pages.options,
        "Select where the filter is active. Party, raid, and instance selections include leader messages.",
        16,
        -173,
        optionWidth,
        "GameFontHighlightSmall"
    )
    channelDescription:SetTextColor(0.75, 0.75, 0.75)

    local columnWidth = math.floor((contentWidth - 50) / 2)
    local labelWidth = columnWidth - 26
    local leftX = 16
    local rightX = leftX + columnWidth + 18
    local firstChannelY = -204
    local rowSpacing = 27
    local channels = {
        { "guild", "Guild", "Guild chat messages." },
        { "officer", "Officer", "Guild officer chat messages." },
        { "party", "Party", "Party chat, including messages from the party leader." },
        { "raid", "Raid", "Raid chat, including messages from the raid leader." },
        { "instance", "Instance / Battleground", "Instance chat and battleground chat, including messages from the instance leader." },
        { "channel", "Custom channels", "Messages in numbered custom chat channels (CHAT_MSG_CHANNEL)." },
        { "say", "Say", "Nearby /say messages." },
        { "yell", "Yell", "Nearby /yell messages." },
        { "whisper", "Whisper", "Incoming character-to-character whispers." },
        { "bnwhisper", "Battle.net Whisper", "Incoming Battle.net whispers." },
        { "communities", "Community", "Community channel messages." },
    }

    for index, setting in ipairs(channels) do
        local column = index <= 6 and 1 or 2
        local row = column == 1 and index - 1 or index - 7
        local x = column == 1 and leftX or rightX
        MakeCheck(
            pages.options,
            setting[1],
            setting[2],
            setting[3],
            x,
            firstChannelY - row * rowSpacing,
            labelWidth
        )
    end

    local optionsHint = CreateValue(
        pages.options,
        "Hover over any checkbox for details. Settings are saved automatically.",
        16,
        -376,
        optionWidth,
        "GameFontHighlightSmall"
    )
    optionsHint:SetTextColor(0.75, 0.75, 0.75)

    CreateLabel(pages.readme, "Addon guide", 16, -8, "GameFontNormalLarge")
    local guideSubtitle = CreateValue(
        pages.readme,
        "Recognised formats, settings, and limitations.",
        16,
        -30,
        contentWidth - 32,
        "GameFontHighlightSmall"
    )
    guideSubtitle:SetTextColor(0.75, 0.75, 0.75)

    readmeScroll = CreateFrame("ScrollFrame", nil, pages.readme, "UIPanelScrollFrameTemplate")
    readmeScroll:SetPoint("TOPLEFT", pages.readme, "TOPLEFT", 16, -52)
    readmeScroll:SetPoint("BOTTOMRIGHT", pages.readme, "BOTTOMRIGHT", -30, 8)
    readmeScroll:EnableMouseWheel(true)
    readmeScroll:SetScript("OnMouseWheel", function(self, delta)
        local scrollRange = self:GetVerticalScrollRange()
        local scrollPosition = self:GetVerticalScroll() - delta * 40
        self:SetVerticalScroll(math.max(0, math.min(scrollRange, scrollPosition)))
    end)

    local guide = CreateFrame("Frame", nil, readmeScroll)
    local guideWidth = contentWidth - 58
    guide:SetWidth(guideWidth)
    readmeScroll:SetScrollChild(guide)

    local guideY = -4
    guideY = CreateGuideSection(
        guide,
        "What it does",
        "Removes recognised nickname labels at the start of incoming messages in the chat channels you enable. The message body and the rest of the chat event are preserved.",
        guideY,
        guideWidth
    )
    guideY = CreateGuideSection(
        guide,
        "Recognised formats",
        "(Name): Hello!\n( Name ) : Hello!\n[Name]: Hello!\n{Name}: Hello!\n<Name>: Hello!\n[Name] Hello!\n\nColon-separated forms require a space after the colon. Colonless forms require whitespace after the closing bracket and are controlled by the matching option.",
        guideY,
        guideWidth
    )
    guideY = CreateGuideSection(
        guide,
        "False-positive protection",
        "A label with no message after it, such as (sorry was afk), is left unchanged. Raid markers, numbered prefixes, common trade tags, links, and labels longer than 50 bytes are also excluded. Colonless text can still resemble a nickname; disable that option or the affected channel if needed.",
        guideY,
        guideWidth
    )
    guideY = CreateGuideSection(
        guide,
        "Channels and performance",
        "Party, raid, and instance settings include leader messages. Optimized prefix detection is enabled by default; it skips pattern matching for messages that cannot start with a supported bracket and does not change the result.",
        guideY,
        guideWidth
    )
    guideY = CreateGuideSection(
        guide,
        "WoW Forever secret messages",
        "In restricted contexts, Forever may mark chat payloads as secret. Lua cannot inspect those values, so the addon leaves those messages unchanged.",
        guideY,
        guideWidth
    )
    guide:SetHeight(math.abs(guideY) + 32)

    ShowPage("options")
end

local settingsPanel = CreateFrame("Frame", "NickPrefixRemoverOptionsPanel")
settingsPanel.name = PANEL_NAME

local settingsTitle = settingsPanel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
settingsTitle:SetPoint("TOPLEFT", 16, -16)
settingsTitle:SetText(PANEL_NAME)

local settingsSubtitle = settingsPanel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
settingsSubtitle:SetPoint("TOPLEFT", settingsTitle, "BOTTOMLEFT", 0, -8)
settingsSubtitle:SetText("Remove nickname prefixes from incoming chat messages.")

BuildTabbedContent(settingsPanel, -76, -116, 560)
settingsPanel:SetScript("OnShow", RefreshAll)
settingsPanel.OnRefresh = RefreshAll

local settingsCategory
if Settings and Settings.RegisterCanvasLayoutCategory then
    settingsCategory = Settings.RegisterCanvasLayoutCategory(settingsPanel, PANEL_NAME)
    Settings.RegisterAddOnCategory(settingsCategory)
end

local disclaimerOverlay = CreateFrame("Frame", nil, UIParent)
disclaimerOverlay:SetAllPoints(UIParent)
disclaimerOverlay:SetFrameStrata("DIALOG")
disclaimerOverlay:SetFrameLevel(UIParent:GetFrameLevel() + 10)
disclaimerOverlay:EnableMouse(true)

local disclaimerBackdrop = disclaimerOverlay:CreateTexture(nil, "BACKGROUND")
disclaimerBackdrop:SetAllPoints(disclaimerOverlay)
disclaimerBackdrop:SetColorTexture(0, 0, 0, 0.65)

local disclaimerDialog = CreateFrame("Frame", nil, disclaimerOverlay, "BasicFrameTemplateWithInset")
disclaimerDialog:SetSize(600, 340)
disclaimerDialog:SetPoint("CENTER")
disclaimerDialog:SetFrameStrata("DIALOG")
disclaimerDialog:SetFrameLevel(disclaimerOverlay:GetFrameLevel() + 1)
disclaimerDialog:EnableMouse(true)

if disclaimerDialog.TitleText then
    disclaimerDialog.TitleText:SetText("Nick Prefix Remover - Important Notice")
end
if disclaimerDialog.CloseButton then
    disclaimerDialog.CloseButton:Hide()
end

local disclaimerText = disclaimerDialog:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
disclaimerText:SetPoint("TOPLEFT", disclaimerDialog, "TOPLEFT", 24, -66)
disclaimerText:SetWidth(552)
disclaimerText:SetHeight(190)
disclaimerText:SetJustifyH("LEFT")
disclaimerText:SetJustifyV("TOP")
disclaimerText:SetText([[Nick Prefix Remover scans incoming chat messages for nickname prefixes added by other addons and removes prefixes it recognises.

Detection uses text patterns and can make mistakes. It may treat part of an ordinary message as a nickname prefix and hide text that was not added by another addon. You could therefore miss part or all of a message.

The addon author accepts no responsibility for messages missed, changed, or hidden by this addon. Choosing "Not now" closes this notice for now, but prefix filtering continues according to your settings. This notice will appear again every time you launch the game until you accept this limitation.]])

local disclaimerCheck = CreateFrame("CheckButton", nil, disclaimerDialog, "UICheckButtonTemplate")
disclaimerCheck:SetSize(26, 26)
disclaimerCheck:SetPoint("BOTTOMLEFT", disclaimerDialog, "BOTTOMLEFT", 20, 54)
disclaimerCheck.Text:SetText("I understand and accept this limitation.")
disclaimerCheck.Text:SetFontObject(GameFontHighlight)

local continueButton = CreateButton(disclaimerDialog, "Continue", 124, 30, function()
    if not disclaimerCheck:GetChecked() then
        return
    end

    ADDON.GetDB().disclaimerAccepted = true
    disclaimerOverlay:Hide()
end)
continueButton:SetPoint("BOTTOMRIGHT", disclaimerDialog, "BOTTOMRIGHT", -20, 16)
continueButton:SetVisualEnabled(false)

disclaimerCheck:SetScript("OnClick", function(self)
    continueButton:SetVisualEnabled(self:GetChecked() == true)
end)

local notNowButton = CreateButton(disclaimerDialog, "Not now", 124, 30, function()
    disclaimerOverlay:Hide()
end)
notNowButton:SetPoint("RIGHT", continueButton, "LEFT", -8, 0)

MakeMovable(disclaimerDialog)

disclaimerOverlay:Hide()

function ADDON.ShowDisclaimer()
    if not ADDON.GetDB().disclaimerAccepted then
        disclaimerOverlay:Show()
        disclaimerOverlay:Raise()
    end
end

local dialog = CreateFrame("Frame", "NickPrefixRemoverDialog", UIParent, "BasicFrameTemplateWithInset")
dialog:SetSize(620, 610)
dialog:SetPoint("CENTER")
dialog:SetFrameStrata("DIALOG")
dialog:SetToplevel(true)
dialog:EnableMouse(true)
dialog:SetScript("OnShow", RefreshAll)
MakeMovable(dialog)

if dialog.TitleText then
    dialog.TitleText:SetText(PANEL_NAME .. "  |  Drag to move")
end

local dialogContent = dialog.Inset or dialog
BuildTabbedContent(dialogContent, -38, -68, 550)

local footer = CreateFrame("Frame", nil, dialog)
footer:SetPoint("BOTTOMLEFT", dialog, "BOTTOMLEFT", 10, 8)
footer:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", -10, 8)
footer:SetHeight(30)

local footerLine = footer:CreateTexture(nil, "ARTWORK")
footerLine:SetPoint("TOPLEFT", 0, 0)
footerLine:SetPoint("TOPRIGHT", 0, 0)
footerLine:SetHeight(1)
footerLine:SetColorTexture(0.55, 0.45, 0.20, 0.75)

local closeButton = CreateButton(footer, CLOSE, 124, 28, function()
    dialog:Hide()
end)
closeButton:SetPoint("BOTTOMRIGHT", -4, 0)

dialog:Hide()

-- Close the standalone window with Escape.
tinsert(UISpecialFrames, dialog:GetName())

function ADDON.OpenOptions()
    dialog:Show()
    dialog:Raise()
end

function ADDON.OpenSettings()
    if settingsCategory and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(settingsCategory:GetID())
    else
        ADDON.OpenOptions()
    end
end

ADDON.RefreshOptions = RefreshAll

-- WoW Forever addon compartment (minimap addon menu), declared in the TOC as
-- AddonCompartmentFunc. Other clients ignore the TOC entry.
_G.NickPrefixRemover_OnAddonCompartmentClick = function()
    if dialog:IsShown() then
        dialog:Hide()
    else
        ADDON.OpenOptions()
    end
end