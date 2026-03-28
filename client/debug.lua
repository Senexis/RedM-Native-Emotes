AddEventHandler("native-emotes:favorite-updated", function(id, type)
    print("Favorite updated:", id, type)
end)

AddEventHandler("native-emotes:opened", function()
    print("Emote wheel opened")
end)

AddEventHandler("native-emotes:closed", function()
    print("Emote wheel closed")
end)

AddEventHandler("native-emotes:browse-emote", function(key, index)
    print("Emote browse:", key, index)
end)

AddEventHandler("native-emotes:use-emote", function(id, type)
    print("Emote used:", id, type)
end)

AddEventHandler("native-emotes:manage-emotes", function()
    print("Emote manage opened")
end)
