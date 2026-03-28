local UIDataBinding = {
    focusedSlot = -1,
    wheelOpen = false,

    main = {
        container = nil,
        favoriteText = nil,
        canFavorite = nil,
        favoriteVisible = nil,
        manageable = nil,
        bottomText = nil,
    },
    slots = {
        [0] = {},
        [1] = {},
        [2] = {},
        [3] = {},
    },
    center = {
        container = nil,
        mainDict = nil,
        mainImage = nil,
        itemName = nil,
        itemVisible = nil,
        description = nil,
        slotName = nil,
        countText = nil,
        countVisible = nil,
    },
}

function UIDataBinding.initialize()
    local refMainData = DatabindingGetDataContainerFromPath("gesturewheel")

    if refMainData == 0 then
        refMainData = DatabindingAddDataContainerFromPath("", "gesturewheel")
    end

    UIDataBinding.main.container = refMainData
    UIDataBinding.main.favoriteText = DatabindingAddDataHash(refMainData, "selectBehaviorFavorite_Text", joaat("IB_EMOTE_FAVOR"));
    UIDataBinding.main.canFavorite = DatabindingAddDataBool(refMainData, "canFavorite", false);
    UIDataBinding.main.favoriteVisible = DatabindingAddDataBool(refMainData, "selectBehaviorFavorite_Visible", false);
    UIDataBinding.main.manageable = DatabindingAddDataBool(refMainData, "canOpenManageEmotes", true);
    UIDataBinding.main.bottomText = DatabindingAddDataString(refMainData, "bottom_info_text", GetStringFromHashKey("QUICK_INFO_FOCUS_AN_EMOTE"));

    for i = 0, 3 do
        local slotId = string.format("slot%d", i)
        local slotData = DatabindingAddDataContainer(refMainData, slotId)

        UIDataBinding.slots[i].container = slotData
        UIDataBinding.slots[i].favored = DatabindingAddDataBool(slotData, "favoredIcon_Visible", false);
        UIDataBinding.slots[i].cyclable = DatabindingAddDataBool(slotData, "slotCyclerVisible", false);
        UIDataBinding.slots[i].usable = DatabindingAddDataBool(slotData, "sampleButtonVisible", false);
        UIDataBinding.slots[i].mainDict = DatabindingAddDataString(slotData, "main_dictionary", "multiwheel_emotes");
        UIDataBinding.slots[i].mainImage = DatabindingAddDataHash(slotData, "main_image", "");
    end

	local centerData = DatabindingAddDataContainer(refMainData, "center_display_slot")

    UIDataBinding.center.container = centerData
	UIDataBinding.center.slotName = DatabindingAddDataString(centerData, "focusedSlotName", "IB_EMOTE_FAVOR");
	UIDataBinding.center.itemName = DatabindingAddDataHash(centerData, "focusedPrimaryItemName", -1970317535);
	UIDataBinding.center.itemVisible = DatabindingAddDataBool(centerData, "focusedPrimaryItemVisible", false);
	UIDataBinding.center.description = DatabindingAddDataHash(centerData, "focusedDescription", 335057113);
	UIDataBinding.center.mainDict = DatabindingAddDataString(centerData, "main_dictionary", "multiwheel_emotes");
	UIDataBinding.center.mainImage = DatabindingAddDataHash(centerData, "main_image", "");
	UIDataBinding.center.countText = DatabindingAddDataString(centerData, "focusedEntryCount", GetStringFromHashKey("ENTRY_COUNTER"));
	UIDataBinding.center.countVisible = DatabindingAddDataBool(centerData, "focusedEntryCountVisible", false);
end

function UIDataBinding.RefreshCenterSlotData()
    local countText = GetStringFromHashKey("ENTRY_COUNTER")

    if UIDataBinding.focusedSlot == -1 then
        DatabindingWriteDataString(UIDataBinding.center.slotName, "")
        DatabindingWriteDataHashString(UIDataBinding.center.itemName, 0)
        DatabindingWriteDataBool(UIDataBinding.center.itemVisible, false)
        DatabindingWriteDataHashString(UIDataBinding.center.description, 0)
        DatabindingWriteDataString(UIDataBinding.center.countText, countText)
        DatabindingWriteDataBool(UIDataBinding.center.countVisible, false)
        return
    end

    local categories = {
        [0] = "EMOTE_CATEGORY_NAME_ACTIONS",
        [1] = "EMOTE_CATEGORY_NAME_ANTAGONIZE",
        [2] = "EMOTE_CATEGORY_NAME_REACTIONS",
        [3] = "EMOTE_CATEGORY_NAME_GREET",
    }

    local categoryKey = categories[UIDataBinding.focusedSlot] or "EMOTE_CATEGORY_INVALID"
    DatabindingWriteDataString(UIDataBinding.center.slotName, categoryKey)

    local data = GetEmoteWheelSlotData(UIDataBinding.focusedSlot)
    if not data then
        DatabindingWriteDataHashString(UIDataBinding.center.itemName, -1970317535)
        DatabindingWriteDataBool(UIDataBinding.center.itemVisible, true)
        DatabindingWriteDataHashString(UIDataBinding.center.description, 335057113)
        DatabindingWriteDataString(UIDataBinding.center.countText, countText)
        DatabindingWriteDataBool(UIDataBinding.center.countVisible, false)
        return
    end

    local slotBinding = UIDataBinding.slots[UIDataBinding.focusedSlot]
    if not slotBinding then
        return
    end

    local mainDict = Citizen.InvokeNative(0x3D290B5FFA7C5151, slotBinding.mainDict, Citizen.ResultAsString())
    DatabindingWriteDataString(UIDataBinding.center.mainDict, mainDict)

    local mainImage = Citizen.InvokeNative(0x81D7183E7A8ECA72, slotBinding.mainImage, Citizen.ResultAsInteger())
    DatabindingWriteDataHashString(UIDataBinding.center.mainImage, mainImage)

    DatabindingWriteDataHashString(UIDataBinding.center.itemName, data.emote.name)
    DatabindingWriteDataBool(UIDataBinding.center.itemVisible, true)
    DatabindingWriteDataHashString(UIDataBinding.center.description, data.emote.description)
    DatabindingWriteDataString(UIDataBinding.center.countText, countText:gsub("~1~", data.index + 1):gsub("~2~", data.count))
    DatabindingWriteDataBool(UIDataBinding.center.countVisible, true)
end

function UIDataBinding.RefreshBottomInfoData()
    local bottomText = ""

    if UIDataBinding.focusedSlot ~= -1 then
        local data = GetEmoteWheelSlotData(UIDataBinding.focusedSlot)
        if data then
            bottomText = GetStringFromHashKey(data.emote.description)
        else
            bottomText = GetStringFromHashKey("QUICK_INFO_NO_EMOTE_IN_SLOT")
        end
    else
        local totalEmoteCount = #Config.inventory.actions + #Config.inventory.antagonize + #Config.inventory.reactions + #Config.inventory.greet
        if totalEmoteCount == 0 then
            bottomText = GetStringFromHashKey("QUICK_INFO_NO_EMOTES_IN_ANY")
        else
            bottomText = GetStringFromHashKey("QUICK_INFO_FOCUS_AN_EMOTE")
        end
    end

    DatabindingWriteDataString(UIDataBinding.main.bottomText, bottomText)
end

function UIDataBinding.RefreshEmoteWheelFavoringButton()
    local favoriteText = joaat("IB_EMOTE_FAVOR")

    if UIDataBinding.focusedSlot == -1 then
        DatabindingWriteDataHashString(UIDataBinding.main.favoriteText, favoriteText)
        DatabindingWriteDataBool(UIDataBinding.main.canFavorite, false)
        DatabindingWriteDataBool(UIDataBinding.main.favoriteVisible, false)
        return
    end

    local data = GetEmoteWheelSlotData(UIDataBinding.focusedSlot)
    if not data then
        DatabindingWriteDataHashString(UIDataBinding.main.favoriteText, favoriteText)
        DatabindingWriteDataBool(UIDataBinding.main.canFavorite, false)
        DatabindingWriteDataBool(UIDataBinding.main.favoriteVisible, false)
        return
    end

    if Config.favorites[data.key] == data.emote.id then
        favoriteText = joaat("IB_EMOTE_UNFAVOR")
    else
        favoriteText = joaat("IB_EMOTE_FAVOR")
    end

    DatabindingWriteDataHashString(UIDataBinding.main.favoriteText, favoriteText)
    DatabindingWriteDataBool(UIDataBinding.main.canFavorite, true)
    DatabindingWriteDataBool(UIDataBinding.main.favoriteVisible, true)
end

function UIDataBinding.RefreshAllEmoteWheelSlots()
    for i = 0, 3 do
        UIDataBinding.RefreshEmoteWheelSlot(i)
    end
end

function UIDataBinding.RefreshEmoteWheelSlot(slot)
    local slotBinding = UIDataBinding.slots[slot]
    if not slotBinding then
        return
    end

    local data = GetEmoteWheelSlotData(slot)
    if data then
        DatabindingWriteDataBool(slotBinding.favored, Config.favorites[data.key] == data.emote.id)

        if UIDataBinding.focusedSlot == slot then
            DatabindingWriteDataBool(slotBinding.cyclable, data.count > 1)
        else
            DatabindingWriteDataBool(slotBinding.cyclable, false)
        end

        DatabindingWriteDataBool(slotBinding.usable, true)
        DatabindingWriteDataString(slotBinding.mainDict, data.emote.dict)
        DatabindingWriteDataHashString(slotBinding.mainImage, data.emote.image)
    else
        DatabindingWriteDataBool(slotBinding.favored, false)
        DatabindingWriteDataBool(slotBinding.cyclable, false)
        DatabindingWriteDataBool(slotBinding.usable, false)
        DatabindingWriteDataString(slotBinding.mainDict, "multiwheel_emotes")
        DatabindingWriteDataHashString(slotBinding.mainImage, "")
    end
end

-- Make UIDataBinding globally available
_G.UIDataBinding = UIDataBinding
