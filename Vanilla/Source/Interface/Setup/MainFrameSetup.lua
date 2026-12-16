local _, rm = ...
local F = rm.F

-- Hooked to preserve the element's template scripts (e.g., the dropdown's highlight)
function rm.showTooltipTextOnMouseover(element, tooltipText, anchorPoint)
    element:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, anchorPoint)
        GameTooltip:SetText(tooltipText)
        GameTooltip:Show()
    end)
    element:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

function rm.minimizeMainFrameOnClick(button)
    button:SetScript("OnClick", function(self)
        rm.setPreference("maximizeMainFrame", false)
        rm.restoreButton:Show()
        rm.mainFrame:Hide()
    end)
end

function rm.restoreMainFrameOnClick(restoreButton)
    restoreButton:SetScript("OnClick", function(self)
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
        rm.setPreference("maximizeMainFrame", true)
        self:Hide()
        rm.mainFrame:Show()
    end)
end

local function showResizeCursor()
    SetCursor("UI_RESIZE_CURSOR")
end

local function startResizingMainFrame()
    local mainFrame = rm.mainFrame
    local width = mainFrame:GetWidth()
    local minHeight = F.sizes.mainFrameMinHeight
    local maxHeight = mainFrame:GetTop() - F.sizes.bottomTabHeight -- Down to the bottom of the screen
    mainFrame:SetResizeBounds(width, minHeight, width, math.max(minHeight, maxHeight))
    mainFrame:StartSizing("BOTTOM")
    mainFrame:SetScript("OnUpdate", showResizeCursor) -- Elements under the cursor can change it while resizing
    mainFrame.isDragged = true
end

-- Also called when the frame is hidden, as it would still follow the cursor if its profession were closed while dragging it
local function stopDraggingMainFrame()
    local mainFrame = rm.mainFrame
    if mainFrame.isDragged then
        mainFrame.isDragged = false
        mainFrame:StopMovingOrSizing()
        mainFrame:SetScript("OnUpdate", nil)
        if not rm.resizeHandle:IsMouseOver() then
            ResetCursor()
        end
        rm.saveMainFramePlacement()
        rm.setParentDependentFramesPosition() -- The game changes the anchors of dragged frames
    end
end

function rm.moveOrResizeMainFrameOnDrag(mainFrame)
    mainFrame:SetMovable(true)
    mainFrame:SetResizable(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", function(self)
        if rm.isMainFrameFloating() then
            self:StartMoving()
            self.isDragged = true
        end
    end)
    mainFrame:SetScript("OnDragStop", stopDraggingMainFrame)
    mainFrame:SetScript("OnMouseDown", function(self, button)
        if button == "RightButton" and rm.isMainFrameFloating() then
            showResizeCursor()
            startResizingMainFrame()
        end
    end)
    mainFrame:SetScript("OnMouseUp", stopDraggingMainFrame)
    mainFrame:SetScript("OnHide", stopDraggingMainFrame)
end

-- The handle is only shown while the main frame is floating
function rm.resizeMainFrameOnMouseDown(handle)
    handle:SetScript("OnEnter", showResizeCursor)
    handle:SetScript("OnLeave", ResetCursor)
    handle:SetScript("OnMouseDown", startResizingMainFrame)
    handle:SetScript("OnMouseUp", stopDraggingMainFrame)
end
