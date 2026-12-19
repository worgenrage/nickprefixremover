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
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, height)
    button:SetText(text)
    button:SetScript("OnClick", onClick)
    return button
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
        return page
    end

    pages.options = CreatePage()
    pages.readme = CreatePage()

    local function ShowPage(name)
        for pageName, page in pairs(pages) do
            page:SetShown(pageName == name)
        end

        for tabName, tab in pairs(tabs) do
            local selected = tabName == name
            tab:SetEnabled(not selected)

            local text = tab:GetFontString()
            if text then
                if selected then
                    text:SetTextColor(1.0, 0.82, 0.0)
                else
                    text:SetTextColor(1.0, 1.0, 1.0)
                end
            end
        end

        if name == "readme" and readmeScroll then
            readmeScroll:SetVerticalScroll(0)
        end
    end

    local optionsTab = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    optionsTab:SetText("Options")
    optionsTab:SetSize(112, 22)
    optionsTab:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, tabY)
    optionsTab:SetScript("OnClick", function()
        ShowPage("options")
    end)
    tabs.options = optionsTab

    local readmeTab = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    readmeTab:SetText("README")
    readmeTab:SetSize(112, 22)
    readmeTab:SetPoint("LEFT", optionsTab, "RIGHT", 6, 0)
    readmeTab:SetScript("OnClick", function()
        ShowPage("readme")
    end)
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

BuildTabbedContent(settingsPanel, -76, -106, 560)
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

The addon author accepts no responsibility for messages missed, changed, or hidden by this addon. If you do not accept this limitation, choose "Not now"; prefix filtering will remain inactive.]])

local disclaimerCheck = CreateFrame("CheckButton", nil, disclaimerDialog, "UICheckButtonTemplate")
disclaimerCheck:SetSize(26, 26)
disclaimerCheck:SetPoint("BOTTOMLEFT", disclaimerDialog, "BOTTOMLEFT", 20, 54)
disclaimerCheck.Text:SetText("I understand and accept this limitation.")
disclaimerCheck.Text:SetFontObject(GameFontHighlight)

local continueButton = CreateFrame("Button", nil, disclaimerDialog, "UIPanelButtonTemplate")
continueButton:SetSize(110, 24)
continueButton:SetPoint("BOTTOMRIGHT", disclaimerDialog, "BOTTOMRIGHT", -20, 16)
continueButton:SetText("Continue")
continueButton:Disable()
continueButton:SetScript("OnClick", function()
    if not disclaimerCheck:GetChecked() then
        return
    end

    ADDON.GetDB().disclaimerAccepted = true
    disclaimerOverlay:Hide()
end)

disclaimerCheck:SetScript("OnClick", function(self)
    continueButton:SetEnabled(self:GetChecked() == true)
end)

local notNowButton = CreateFrame("Button", nil, disclaimerDialog, "UIPanelButtonTemplate")
notNowButton:SetSize(110, 24)
notNowButton:SetPoint("RIGHT", continueButton, "LEFT", -8, 0)
notNowButton:SetText("Not now")
notNowButton:SetScript("OnClick", function()
    disclaimerOverlay:Hide()
end)

disclaimerOverlay:Hide()

function ADDON.ShowDisclaimer()
    if not ADDON.GetDB().disclaimerAccepted then
        disclaimerOverlay:Show()
        disclaimerOverlay:Raise()
    end
end

local dialog = CreateFrame("Frame", "NickPrefixRemoverDialog", UIParent, "BasicFrameTemplateWithInset")
dialog:SetSize(480, 565)
dialog:SetPoint("CENTER")
dialog:SetFrameStrata("DIALOG")
dialog:SetToplevel(true)
dialog:SetMovable(true)
dialog:SetClampedToScreen(true)
dialog:EnableMouse(true)
dialog:RegisterForDrag("LeftButton")
dialog:SetScript("OnDragStart", dialog.StartMoving)
dialog:SetScript("OnDragStop", dialog.StopMovingOrSizing)
dialog:SetScript("OnShow", RefreshAll)

if dialog.TitleText then
    dialog.TitleText:SetText(PANEL_NAME)
end

local dialogContent = dialog.Inset or dialog
BuildTabbedContent(dialogContent, -38, -68, 410)

local footer = CreateFrame("Frame", nil, dialog)
footer:SetPoint("BOTTOMLEFT", dialog, "BOTTOMLEFT", 10, 8)
footer:SetPoint("BOTTOMRIGHT", dialog, "BOTTOMRIGHT", -10, 8)
footer:SetHeight(30)

local footerLine = footer:CreateTexture(nil, "ARTWORK")
footerLine:SetPoint("TOPLEFT", 0, 0)
footerLine:SetPoint("TOPRIGHT", 0, 0)
footerLine:SetHeight(1)
footerLine:SetColorTexture(0.55, 0.45, 0.20, 0.75)

local closeButton = CreateButton(footer, CLOSE, 110, 22, function()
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