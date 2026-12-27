---@meta
-- WoW FrameXML & API type declarations for lua-language-server (luals).
-- Ignored by .wowluarc.json ("types/") and never listed in SuperSwingTimer.toc.

---@alias secret<T> T
---@alias UnitToken string
---@alias UnitTokenPvPRestrictedForAddOns string
---@alias FontFile string
---@alias DurationObject table
---@alias LibStub fun(major: string, silent?: boolean): table?, integer?
---@alias ColorMixin table
---@alias C_Seasons table
---@alias C_Engraving table
---@alias uiAddon table
---@alias CVar string
---@alias Enum.PowerType integer

---@class Region
local Region = {}
function Region:SetPoint(...) end
function Region:ClearAllPoints() end
function Region:SetAllPoints(relativeTo) end
function Region:SetSize(width, height) end
function Region:SetWidth(width) end
function Region:SetHeight(height) end
---@return number
function Region:GetWidth() end
---@return number
function Region:GetHeight() end
---@return number, number
function Region:GetSize() end
---@return number?
function Region:GetLeft() end
---@return number?
function Region:GetRight() end
---@return number?
function Region:GetTop() end
---@return number?
function Region:GetBottom() end
---@return number?, number?
function Region:GetCenter() end
---@return string?, any, string?, number?, number?
function Region:GetPoint(index) end
---@return integer
function Region:GetNumPoints() end
function Region:Show() end
function Region:Hide() end
function Region:SetShown(shown) end
---@return boolean
function Region:IsShown() end
---@return boolean
function Region:IsVisible() end
function Region:SetAlpha(alpha) end
---@return number
function Region:GetAlpha() end
function Region:SetParent(parent) end
---@return any
function Region:GetParent() end
---@return number
function Region:GetEffectiveScale() end
function Region:SetScale(scale) end
---@return number
function Region:GetScale() end
---@return string
function Region:GetObjectType() end
---@return string?
function Region:GetName() end
function Region:SetDrawLayer(layer, sublevel) end
---@return string, integer
function Region:GetDrawLayer() end
function Region:SetVertexColor(r, g, b, a) end
function Region:SetColorTexture(r, g, b, a) end
function Region:SetTexture(texture, wrapModeHorizontal, wrapModeVertical, filterMode) end
function Region:SetTexCoord(...) end
function Region:SetBlendMode(mode) end
function Region:SetDesaturated(desaturated) end
function Region:SetRotation(radians) end

---@class Texture : Region
---@field _lastColorKey string?
---@field _sstWeaveR number?
---@field _sstWeaveG number?
---@field _sstWeaveB number?
---@field _sstWeaveA number?
---@field _sstWeaveW number?
---@field _sstWeaveAlpha number?
---@field _sstWeaveTex (string|number)?
---@field _sstWeaveMode string?
---@field _sstWeaveH number?
---@field _sstPtX number?
---@field _sstPtRel Frame?
---@field _sstZoneW number?
---@field _sstZoneR number?
---@field _sstZoneG number?
---@field _sstZoneB number?
---@field _sstZoneA number?
---@field _sstMarkerLeft number?
---@field _sstMarkerW number?
---@field _sstMarkerAnchor Frame?
---@field _sstMarkerShown boolean?
local Texture = {}
---@return (string|number)?
function Texture:GetTexture() end

---@class FontString : Region
local FontString = {}
function FontString:SetFormattedText(fmt, ...) end
function FontString:SetText(text) end
---@return string?
function FontString:GetText() end
function FontString:SetFont(fontFile, height, flags) end
---@return string?, number?, string?
function FontString:GetFont() end
function FontString:SetTextColor(r, g, b, a) end
function FontString:SetShadowColor(r, g, b, a) end
function FontString:SetShadowOffset(x, y) end
function FontString:SetJustifyH(justifyH) end
function FontString:SetJustifyV(justifyV) end
function FontString:SetWordWrap(wrap) end
function FontString:SetNonSpaceWrap(wrap) end
function FontString:SetMaxLines(maxLines) end
---@return number
function FontString:GetStringWidth() end
---@return number
function FontString:GetStringHeight() end

---@class Frame : Region
---@field _dragOverlay Frame?
---@field executeText FontString?
---@field executeIcon Texture?
---@field backgroundTexture Texture?
---@field layoutHeight number?
---@field isHeader boolean?
---@field isSubHeader boolean?
---@field isFullWidth boolean?
---@field text FontString?
---@field subtext FontString?
---@field title FontString?
---@field titleText FontString?
---@field button (Button|Frame)?
---@field refresh fun(...: any)?
---@field tabId string?
---@field matchCount integer?
---@field matchBadge FontString?
---@field activeBorder Texture?
---@field label FontString?
---@field valueText FontString?
---@field slider Slider?
---@field pill (Button|Frame)?
---@field knob Texture?
---@field swatch (Texture|string)?
---@field icon (Texture|string)?
---@field desc FontString?
---@field _searchLabel string?
---@field isAdvanced boolean?
---@field classReq boolean?
---@field selectedCategory string?
---@field stateText FontString?
---@field activeTabId string?
---@field descText FontString?
---@field overlayFrame Frame?
---@field labelText FontString?
---@field statusBarTexture Texture?
---@field borderTextures table<string, Texture>?
---@field _currentVal any
---@field rowPool table?
---@field searchBox EditBox?
---@field catButtons table?
---@field countLabel FontString?
---@field scrollFrame ScrollFrame?
---@field scrollChild Frame?
---@field allowedCategories table?
---@field allowedUsages table?
---@field getValue fun()?
---@field onSelect fun(...: any)?
---@field accentBadge Texture?
---@field fillBar StatusBar?
---@field _resetDot Texture?
---@field _defaultVal any
---@field sliderWidget Slider?
---@field valueBox EditBox?
---@field formatValue (fun(...: any):string)?
---@field GetValue (fun(self: Frame):any)?
---@field SetValue (fun(self: Frame, v: any))?
---@field valTxt FontString?
---@field colorKey string?
---@field name string?
---@field openDashboardBtn (Button|Frame)?
---@field OnRefresh (fun(self?: Frame))?
---@field OnDefault (fun(self?: Frame))?
---@field OnCommit (fun(self?: Frame))?
---@field previewHeaderBtn (Button|Frame)?
---@field moveHeaderBtn Button?
---@field moveHeaderText FontString?
---@field moveHeaderBg Texture?
---@field moveHeaderBorder Texture?
---@field classIcon Texture?
---@field quickTabButtons table?
---@field diagPane Frame?
---@field diagEditBox EditBox?
---@field diagMode string?
---@field textureRows table?
---@field hudGroupLockRows table?
---@field ReflowConfigSections fun()?
---@field SelectTab fun(tabId: string?)?
---@field RefreshAll fun()?
---@field lockBarsRow Frame?
---@field lockBarsQuickRow Frame?
---@field showHunterRangeHelperRow Frame?
---@field showWeaveRow Frame?
---@field weaveFamilyRows table?
---@field showRogueAssistRow Frame?
---@field showRogueEnergyRow Frame?
---@field showRogueSliceAndDiceRow Frame?
---@field showDruidEnergyRow Frame?
---@field barTextureRow Frame?
---@field rangedTextureRow Frame?
---@field barLayerRow Frame?
---@field indicatorBlendModeRow Frame?
---@field backgroundColorRow Frame?
---@field backgroundAlphaSlider Frame?
---@field barBorderColorRow Frame?
---@field sparkTextureRow Frame?
---@field lbl FontString?
---@field choice (FontString|string)?
---@field _flatBg Texture?
---@field _flatBorder Texture?
---@field preview Texture?
---@field sub FontString?
---@field settingsCategory table?
local Frame = {}
---@return Texture
function Frame:CreateTexture(name, drawLayer, templateName, subLevel) end
---@return FontString
function Frame:CreateFontString(name, drawLayer, templateName) end
---@return table
function Frame:CreateAnimationGroup(name, templateName) end
function Frame:SetFrameStrata(strata) end
---@return string
function Frame:GetFrameStrata() end
function Frame:SetFrameLevel(level) end
---@return integer
function Frame:GetFrameLevel() end
function Frame:SetMovable(movable) end
---@return boolean
function Frame:IsMovable() end
function Frame:EnableMouse(enable) end
function Frame:EnableMouseWheel(enable) end
function Frame:EnableKeyboard(enable) end
function Frame:SetClampedToScreen(clamped) end
function Frame:SetHitRectInsets(left, right, top, bottom) end
function Frame:RegisterForDrag(...) end
function Frame:StartMoving() end
function Frame:StopMovingOrSizing() end
function Frame:SetScript(scriptType, handler) end
---@return function?
function Frame:GetScript(scriptType) end
function Frame:HookScript(scriptType, handler) end
function Frame:RegisterEvent(eventName) end
function Frame:RegisterUnitEvent(eventName, ...) end
function Frame:UnregisterEvent(eventName) end
function Frame:UnregisterAllEvents() end
---@return boolean
function Frame:IsEventRegistered(eventName) end
function Frame:SetAttribute(name, value) end
---@return any
function Frame:GetAttribute(name) end
---@return ...
function Frame:GetChildren() end
---@return ...
function Frame:GetRegions() end
function Frame:SetBackdrop(backdropInfo) end
function Frame:SetBackdropColor(r, g, b, a) end
function Frame:SetBackdropBorderColor(r, g, b, a) end
function Frame:SetIgnoreParentAlpha(ignore) end
function Frame:SetToplevel(topLevel) end
function Frame:Raise() end
function Frame:SetPassThroughButtons(...) end
---@return boolean
function Frame:IsMouseEnabled() end
function Frame:AddAuraSlot(...) end
function Frame:Lower() end

---@class StatusBar : Frame
local StatusBar = {}
function StatusBar:SetStatusBarTexture(texture) end
---@return Texture?
function StatusBar:GetStatusBarTexture() end
function StatusBar:SetStatusBarColor(r, g, b, a) end
---@return number, number, number, number
function StatusBar:GetStatusBarColor() end
function StatusBar:SetMinMaxValues(minValue, maxValue) end
---@return number, number
function StatusBar:GetMinMaxValues() end
function StatusBar:SetValue(value, interpolation) end
---@return number
function StatusBar:GetValue() end
function StatusBar:SetOrientation(orientation) end
function StatusBar:SetReverseFill(reverse) end
function StatusBar:SetFillStyle(style) end

---@class Button : Frame
local Button = {}
function Button:SetNormalTexture(asset) end
function Button:SetHighlightTexture(asset) end
function Button:SetPushedTexture(asset) end
function Button:SetDisabledTexture(asset) end
function Button:SetText(text) end
---@return string?
function Button:GetText() end
---@return FontString?
function Button:GetFontString() end
function Button:Enable() end
function Button:Disable() end
---@return boolean
function Button:IsEnabled() end
function Button:RegisterForClicks(...) end
function Button:Click(button, down) end
function Button:LockHighlight() end
function Button:UnlockHighlight() end

---@class EditBox : Frame
local EditBox = {}
function EditBox:SetText(text) end
---@return string
function EditBox:GetText() end
function EditBox:SetAutoFocus(autoFocus) end
function EditBox:ClearFocus() end
function EditBox:SetFocus() end
---@return boolean
function EditBox:HasFocus() end
function EditBox:SetMultiLine(multiLine) end
function EditBox:SetMaxLetters(maxLetters) end
function EditBox:SetNumeric(numeric) end
function EditBox:SetFont(fontFile, height, flags) end
---@return string?, number?, string?
function EditBox:GetFont() end
function EditBox:SetTextColor(r, g, b, a) end
function EditBox:HighlightText(startPos, endPos) end
function EditBox:SetCursorPosition(pos) end
function EditBox:SetJustifyH(justifyH) end

---@class ScrollFrame : Frame
local ScrollFrame = {}
function ScrollFrame:SetScrollChild(scrollChild) end
---@return Frame?
function ScrollFrame:GetScrollChild() end
function ScrollFrame:SetVerticalScroll(offset) end
---@return number
function ScrollFrame:GetVerticalScroll() end
---@return number
function ScrollFrame:GetVerticalScrollRange() end
function ScrollFrame:UpdateScrollChildRect() end

---@class Cooldown : Frame
local Cooldown = {}
function Cooldown:SetCooldown(start, duration, modRate) end
function Cooldown:SetCooldownFromDurationObject(durationObject, clearIfZero) end
function Cooldown:Clear() end
function Cooldown:SetReverse(reverse) end
---@return boolean
function Cooldown:GetReverse() end
function Cooldown:SetDrawEdge(drawEdge) end
function Cooldown:SetDrawBling(drawBling) end
function Cooldown:SetDrawSwipe(drawSwipe) end
function Cooldown:SetSwipeColor(r, g, b, a) end
function Cooldown:SetHideCountdownNumbers(hide) end
function Cooldown:SetCountdownFont(fontName) end
function Cooldown:SetCountdownMillisecondsThreshold(ms) end
function Cooldown:SetUseCircularEdge(useCircularEdge) end

---@class Slider : Frame
local Slider = {}
function Slider:SetMinMaxValues(minValue, maxValue) end
---@return number, number
function Slider:GetMinMaxValues() end
function Slider:SetValue(value) end
---@return number
function Slider:GetValue() end
function Slider:SetValueStep(step) end
function Slider:SetObeyStepOnDrag(obey) end
function Slider:SetOrientation(orientation) end
function Slider:SetThumbTexture(asset) end
function Slider:Enable() end
function Slider:Disable() end

---@type table
C_Spell = {}
---@type table
C_SpellBook = {}
---@type table
C_UnitAuras = {}
---@type table
C_Secrets = {}
---@type table
C_SwingTimer = {}
---@type table
C_AuraContainerUtil = {}
---@type table
C_CurveUtil = {}
---@type table
C_Item = {}
---@type table
C_SpellActivationOverlay = {}
---@type table
C_Container = {}
---@type table
C_AddOns = {}
---@type table
Enum = {}
---@type table
SOUNDKIT = {}
---@type table
UISpecialFrames = {}
---@type Frame
DEFAULT_CHAT_FRAME = {}
---@type Frame
WorldFrame = {}

---@param str string
---@return string
function strtrim(str) end
---@param soundKitID number|string
---@param channel string?
---@return boolean, number?
function PlaySound(soundKitID, channel) end
---@param tbl table
---@return table
function wipe(tbl) end
---@param list table
---@param i integer?
---@param j integer?
---@return ...
function unpack(list, i, j) end
function debugprofilestart() end
---@return number
function debugprofilestop() end
---@param button string?
---@return boolean
function IsMouseButtonDown(button) end
---@param val any
---@return boolean
function issecretvalue(val) end
---@param val any
---@return boolean
function canaccessvalue(val) end
---@param ... any
---@return boolean
function canaccessallvalues(...) end
---@param tbl any
---@return boolean
function canaccesstable(tbl) end
---@param spellID number|string
---@return number?
function GetSpellBaseCooldown(spellID) end
---@param spellID number|string
---@return number?, number?, number?, number?, number?
function GetSpellCharges(spellID) end
---@param spellID number|string
---@return number?
function GetSpellCount(spellID) end
---@param itemInfo number|string
---@param includeBank boolean?
---@param includeUses boolean?
---@param includeReagentBank boolean?
---@return integer
function GetItemCount(itemInfo, includeBank, includeUses, includeReagentBank) end
---@param itemID number
---@return number, number, number
function GetItemCooldown(itemID) end
---@param itemInfo number|string
---@return string?, number?
function GetItemSpell(itemInfo) end
---@param unit string
---@param invSlot integer
---@return number, number, number
function GetInventoryItemCooldown(unit, invSlot) end
---@param unit string
---@param invSlot integer
---@return string|number?
function GetInventoryItemTexture(unit, invSlot) end
---@param spellID number|string
---@return boolean, boolean
function IsUsableSpell(spellID) end
---@type fun(major: string, silent: boolean?):table?, integer?
---@param major string
---@param silent boolean?
---@return table?, integer?
function LibStub(major, silent) end
---@return ...
function CombatLogGetCurrentEventInfo() end
---@param unit UnitToken
---@param powerType integer?
---@param unmodified boolean?
---@return integer
function UnitPower(unit, powerType, unmodified) end
---@param unit UnitToken
---@param powerType integer?
---@param unmodified boolean?
---@return integer
function UnitPowerMax(unit, powerType, unmodified) end
---@param unit UnitToken
---@return string, integer
function UnitClassBase(unit) end
---@param unit UnitToken
---@return boolean
function UnitAffectingCombat(unit) end
---@return integer
function GetShapeshiftForm() end
---@return integer?
function GetShapeshiftFormID() end
---@param slot integer
---@return boolean, string, number, number, number
function GetTotemInfo(slot) end
---@return boolean, number?, number?, number?, boolean, number?, number?, number?
function GetWeaponEnchantInfo() end
---@param unit UnitToken
---@param target UnitToken?
---@return integer
function GetComboPoints(unit, target) end
---@param bagID integer
---@return integer
function GetContainerNumSlots(bagID) end
---@param bagID integer
---@param slot integer
---@return number?
function GetContainerItemID(bagID, slot) end
---@param bagID integer
---@param slot integer
---@return number, number, number
function GetContainerItemCooldown(bagID, slot) end
---@param addon string|integer
---@param field string
---@return string?
function GetAddOnMetadata(addon, field) end
---@param addon string|integer
---@return boolean, boolean?
function IsAddOnLoaded(addon) end
---@param unit1 UnitToken
---@param unit2 UnitToken
---@return boolean
function UnitIsEnemy(unit1, unit2) end
---@param unit1 UnitToken
---@param unit2 UnitToken
---@return boolean
function UnitIsFriend(unit1, unit2) end
---@param unit1 UnitToken
---@param unit2 UnitToken
---@return boolean
function UnitIsUnit(unit1, unit2) end
---@param unit UnitToken
---@return integer
function UnitLevel(unit) end

---@class UIParent : Frame
UIParent = {}

WOW_PROJECT_ID = 1
WOW_PROJECT_MAINLINE = 1
WOW_PROJECT_CLASSIC = 2
WOW_PROJECT_BURNING_CRUSADE_CLASSIC = 5
WOW_PROJECT_WRATH_CLASSIC = 11
WOW_PROJECT_CATACLYSM_CLASSIC = 14
