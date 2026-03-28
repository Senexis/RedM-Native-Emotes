-- UI channels
local uiEventChannel = joaat("emotes_channel")

local emoteWheelLoadState = 0
local emoteWheelStreamFlowId = 0

function IncrementIndexForEmoteWheelSlot(slot)
    local key = ""

    if slot == 0 then
        key = "actions"
    elseif slot == 1 then
        key = "antagonize"
    elseif slot == 2 then
        key = "reactions"
    elseif slot == 3 then
        key = "greet"
    end

    local emotes = Config.inventory[key] or {}
    local index = Config.indeces[key] or 0

    if #emotes == 0 then
        index = 0
    else
        index = (index + 1) % #emotes
    end

    Config.indeces[key] = index
    TriggerEvent("native-emotes:browse-emote", key, index)
end

function FavoriteCurrentEmoteInWheelSlot(slot)
    local emote = GetEmoteWheelSlotData(slot)
    if not emote then
        return
    end

    local key = ""

    if slot == 0 then
        key = "actions"
    elseif slot == 1 then
        key = "antagonize"
    elseif slot == 2 then
        key = "reactions"
    elseif slot == 3 then
        key = "greet"
    end

    if Config.favorites[key] == emote.emote.id then
        Config.favorites[key] = nil
    else
        Config.favorites[key] = emote.emote.id
    end

    TriggerEvent("native-emotes:favorite-updated", Config.favorites[key], key)
end

function GetEmoteWheelSlotData(slot)
    local key = ""

    if slot == 0 then
        key = "actions"
    elseif slot == 1 then
        key = "antagonize"
    elseif slot == 2 then
        key = "reactions"
    elseif slot == 3 then
        key = "greet"
    end

    local emotes = Config.inventory[key] or {}
    local index = Config.indeces[key] or 0

    if #emotes == 0 or not emotes[index + 1] then
        return nil
    end

    return {
        key = key,
        emote = emotes[index + 1],
        index = index,
        count = #emotes,
    }
end

function ShouldCloseEmoteWheel()
    local ped = PlayerPedId()

    if IsPauseMenuActive() then
        return true
    elseif GetPedConfigFlag(ped, 464, true) then
        return true
    elseif IsEntityDead(ped) then
        return true
    elseif IsPedInMeleeCombat(ped) then
        return true
    elseif IsPedPerformingMeleeAction(ped, 32768, 0) then
        return true
    elseif IsPedHangingOnToVehicle(ped) then
        return true
    elseif IsPedGettingIntoAVehicle(ped) then
        return true
    elseif GetPedCrouchMovement(ped) == 1 then
        return true
    elseif GetPedIsGrappling(ped) == 1 then
        return true
    elseif GetPedIsBeingGrappled(ped) == 1 then
        return true
    elseif IsPedInCover(ped, false, true) then
        return true
    elseif IsPedSwimming(ped) then
        return true
    elseif IsPedSwimmingUnderWater(ped) then
        return true
    elseif IsPedIncapacitated(ped) == 1 then
        return true
    elseif IsPedSliding(ped) == 1 then
        return true
    elseif IsPedHogtied(ped) == 1 then
        return true
    elseif IsPedHogtying(ped) == 1 then
        return true
    elseif IsPedLassoed(ped) == 1 then
        return true
    elseif IsPedClimbing(ped) then
        return true
    elseif IsPedCarryingSomething(ped) == 1 then
        return true
    elseif IsPedFalling(ped) then
        return true
    end

    return false
end

function OpenEmoteWheel()
    if UIDataBinding.wheelOpen or emoteWheelLoadState ~= 5 then
        return
    end

    UiStateMachineRequestTransition(255164800, 1502841997)

    UIDataBinding.wheelOpen = true
    TriggerEvent("native-emotes:opened")

    CreateThread(function()
        while UIDataBinding.wheelOpen do
            Wait(0)

            if ShouldCloseEmoteWheel() then
                CloseEmoteWheel()
            end

            if IsControlReleased(0, joaat("INPUT_INTERACT_LOCKON")) then
                TriggerUseEmoteEvent(UIDataBinding.focusedSlot)
                CloseEmoteWheel()
            end

            if IsControlPressed(0, joaat("INPUT_EMOTE_DANCE")) then
                TriggerUseEmoteEvent(0, true)
            end

            if IsControlPressed(0, joaat("INPUT_EMOTE_TAUNT")) then
                TriggerUseEmoteEvent(1, true)
            end

            if IsControlPressed(0, joaat("INPUT_EMOTE_COMM")) then
                TriggerUseEmoteEvent(2, true)
            end

            if IsControlPressed(0, joaat("INPUT_EMOTE_GREET")) then
                TriggerUseEmoteEvent(3, true)
            end
        end
    end)
end

function CloseEmoteWheel()
    if not UIDataBinding.wheelOpen then
        return
    end

    UiStateMachineRequestTransition(255164800, 1908544294)

    UIDataBinding.wheelOpen = false
    TriggerEvent("native-emotes:closed")
end

function TriggerUseEmoteEvent(slot, closeWheel)
    local data = GetEmoteWheelSlotData(slot)
    if not data then return end

    TriggerEvent("native-emotes:use-emote", data.emote.id, data.key)

    if closeWheel then
        CloseEmoteWheel()
    end
end

function OnEmoteSlotFocused(slot)
    UIDataBinding.focusedSlot = slot

    UIDataBinding.RefreshCenterSlotData()
    UIDataBinding.RefreshBottomInfoData()
    UIDataBinding.RefreshEmoteWheelFavoringButton()
    UIDataBinding.RefreshAllEmoteWheelSlots()
end

function OnEmoteSlotUnfocused()
    UIDataBinding.focusedSlot = -1

    UIDataBinding.RefreshCenterSlotData()
    UIDataBinding.RefreshBottomInfoData()
    UIDataBinding.RefreshEmoteWheelFavoringButton()
    UIDataBinding.RefreshAllEmoteWheelSlots()
end

function OnEmoteSlotFavorited()
    if UIDataBinding.focusedSlot == -1 then
        return
    end

    FavoriteCurrentEmoteInWheelSlot(UIDataBinding.focusedSlot)

    UIDataBinding.RefreshEmoteWheelFavoringButton()
    UIDataBinding.RefreshEmoteWheelSlot(UIDataBinding.focusedSlot)
end

function OnEmoteSlotNextItem()
    if UIDataBinding.focusedSlot == -1 then
        return
    end

    IncrementIndexForEmoteWheelSlot(UIDataBinding.focusedSlot)

    UIDataBinding.RefreshCenterSlotData()
    UIDataBinding.RefreshBottomInfoData()
    UIDataBinding.RefreshEmoteWheelFavoringButton()
    UIDataBinding.RefreshEmoteWheelSlot(UIDataBinding.focusedSlot)
end

function OnEmoteManage()
    CloseEmoteWheel()
    TriggerEvent("native-emotes:manage-emotes")
end

CreateThread(function ()
    while true do
        Wait(1)

        local events = GetNumberOfEvents(0)
        if events > 0 then
            for i = 0, (events - 1) do
                local event = GetEventAtIndex(0, i)

                if event == joaat("EVENT_PLAYER_PROMPT_TRIGGERED") then
                    local eventDataSize = 10

                    local eventDataStruct = DataView.ArrayBuffer(8 * eventDataSize)
					eventDataStruct:SetInt32(8 * 0, 0)

                    local data = Citizen.InvokeNative(0x57EC5FA4D4D6AFCA, 0, i, eventDataStruct:Buffer(), eventDataSize)
                    if data then
                        if eventDataStruct:GetInt32(8 * 0) == 55 then
                            OpenEmoteWheel()
                        end
                    end
                end
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(1)

        if emoteWheelLoadState == 0 then
            emoteWheelStreamFlowId = UiflowblockRequest(-374324888)

            if emoteWheelStreamFlowId ~= 0 then
                emoteWheelLoadState = 1
            end
        elseif emoteWheelLoadState == 1 then
            if UiflowblockIsLoaded(emoteWheelStreamFlowId) then
                emoteWheelLoadState = 2
            end
        elseif emoteWheelLoadState == 2 then
            UIDataBinding.initialize()

            emoteWheelLoadState = 3
        elseif emoteWheelLoadState == 3 then
            UIDataBinding.RefreshCenterSlotData()
            UIDataBinding.RefreshBottomInfoData()
            UIDataBinding.RefreshEmoteWheelFavoringButton()
            UIDataBinding.RefreshAllEmoteWheelSlots()

            emoteWheelLoadState = 4
        elseif emoteWheelLoadState == 4 then
            if UiflowblockEnter(emoteWheelStreamFlowId, 0) then
                UiStateMachineCreate(255164800, emoteWheelStreamFlowId)
                emoteWheelLoadState = 5
            end
        elseif emoteWheelLoadState == 5 then
            -- Loaded
        end
    end
end)

CreateThread(function()
    while true do
        Wait(0)

        if EventsUiIsPending(uiEventChannel) then
            local msg = DataView.ArrayBuffer(8 * 4)
            msg:SetInt32(0, 0)
            msg:SetInt32(8, 0)
            msg:SetInt32(16, 0)
            msg:SetInt32(24, 0)

            if Citizen.InvokeNative(0x90237103F27F7937, uiEventChannel, msg:Buffer()) ~= 0 then -- EVENTS_UI_PEEK_MESSAGE
                local event = msg:GetInt32(0)
                local index = msg:GetInt32(8)
                local parameter = msg:GetInt32(16)
                local datastore = msg:GetInt32(24)

                if event == joaat("ITEM_FOCUSED") then
                    if parameter == joaat("EMOTES_MENU_SLOT") then
                        OnEmoteSlotFocused(index)
                    end
                elseif event == joaat("ITEM_UNFOCUSED") then
                    OnEmoteSlotUnfocused()
                elseif event == joaat("ITEM_SELECTED") then
                    if parameter == joaat("EMOTE_SLOT_FAVORITED") then
                        OnEmoteSlotFavorited()
                    elseif parameter == joaat("EMOTE_SLOT_CYCLE_NEXT_REQUEST") then
                        OnEmoteSlotNextItem()
                    elseif parameter == joaat("EMOTE_MANAGE_REQUEST") then
                        OnEmoteManage()
                    end
                end
            end

            EventsUiPopMessage(uiEventChannel)
        end
    end
end)

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end

    if UIDataBinding.main.container ~= 0 then
        DatabindingRemoveDataEntry(UIDataBinding.main.container)
    end

    UiStateMachineDestroy(255164800)
end)
