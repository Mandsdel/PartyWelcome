local scripts = {}
local inRaid, groupSize = false, 1
local identities, messages, channels = {}, {}, {}
local playerClass = "WARRIOR"
local randomIndex = 1
local expectedChoices = 30
local currentTime = 0

CreateFrame = function()
    return {
        RegisterEvent = function() end,
        SetScript = function(_, name, handler) scripts[name] = handler end,
    }
end
GetNumGroupMembers = function() return groupSize end
IsInRaid = function() return inRaid end
GetTime = function() return currentTime end
UnitClass = function() return playerClass, playerClass end
UnitGUID = function(unit)
    return unit == "player" and "player" or identities[unit]
end
UnitIsUnit = function() return false end
SendChatMessage = function(message, channel)
    assert(type(message) == "string" and (channel == "PARTY" or channel == "RAID"))
    messages[#messages + 1] = message
    channels[#channels + 1] = channel
end
math.random = function(count)
    assert(count == expectedChoices, "Unexpected number of greeting choices: " .. count)
    return randomIndex
end

assert(loadfile("ExtraGreetings.lua"))()
assert(loadfile("Hallos.lua"))()

local function event(name)
    scripts.OnEvent(nil, name)
end

local function tick(elapsed)
    currentTime = currentTime + elapsed
    if scripts.OnUpdate then scripts.OnUpdate(nil, elapsed) end
end

assert(loadfile("Core.lua"))()
event("PLAYER_LOGIN")
event("PLAYER_ENTERING_WORLD")
groupSize, identities.party1 = 2, "one"
event("GROUP_ROSTER_UPDATE")
event("GROUP_ROSTER_UPDATE")
tick(1.5)
assert(#messages == 0)
tick(0.5)
assert(#messages == 1 and not scripts.OnUpdate)
assert(messages[1] == PartyWelcomeHallos.WARRIOR[1])

-- A departure cancels the queued greeting, even if the same member rejoins.
expectedChoices = 60
groupSize, identities.party2 = 3, "two"
event("GROUP_ROSTER_UPDATE")
tick(1)
groupSize, identities.party2 = 2, nil
event("GROUP_ROSTER_UPDATE")
groupSize, identities.party2 = 3, "two"
event("GROUP_ROSTER_UPDATE")
currentTime = currentTime + 7
tick(1)
assert(#messages == 1)
tick(1)
assert(#messages == 2)

groupSize, identities.party3 = 4, "three"
event("GROUP_ROSTER_UPDATE")
inRaid, groupSize = true, 20
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(#messages == 2 and not scripts.OnUpdate)
inRaid, groupSize = false, 4
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(#messages == 2)

-- Welcomes and hi messages are selected using the player's class.
local classes = {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
    "SHAMAN", "MAGE", "WARLOCK", "DRUID",
}
local allGreetings = {}
local allHallos = {}
for _, class in ipairs(classes) do
    assert(#PartyWelcomeHallos[class] == 30, class .. " should have 30 hi messages")
    for _, message in ipairs(PartyWelcomeHallos[class]) do
        assert(not message:lower():find("hallo", 1, true), "Non-English greeting: " .. message)
        assert(not message:lower():find("zusammen", 1, true), "Non-English greeting: " .. message)
        assert(not allHallos[message], "Duplicate hi message: " .. message)
        allHallos[message] = true
    end

    playerClass = class
    for index = 1, 60 do
        currentTime = currentTime + 10
        randomIndex = index
        groupSize, identities.party4 = 5, class .. index
        event("GROUP_ROSTER_UPDATE")
        tick(2)
        local message = messages[#messages]
        assert(not message:lower():find("hallo", 1, true), "Non-English greeting: " .. message)
        assert(not message:lower():find("zusammen", 1, true), "Non-English greeting: " .. message)
        assert(not allGreetings[message], "Duplicate greeting: " .. message)
        allGreetings[message] = true
        groupSize, identities.party4 = 4, nil
        event("GROUP_ROSTER_UPDATE")
    end
end
assert(#messages == 542)

-- Simultaneous joins keep independent timers, but the cooldown allows one message.
currentTime = currentTime + 10
randomIndex = 1
groupSize, identities.party3 = 3, nil
event("GROUP_ROSTER_UPDATE")
groupSize, identities.party3 = 4, "new-three"
event("GROUP_ROSTER_UPDATE")
tick(1)
groupSize, identities.party4 = 5, "new-four"
event("GROUP_ROSTER_UPDATE")
tick(1)
assert(#messages == 543)
tick(1)
assert(#messages == 543)
tick(1)
assert(#messages == 543)

-- Joining a party selects every hi message for the player's class.
expectedChoices = 30
for _, class in ipairs(classes) do
    playerClass = class
    for index = 1, 30 do
        groupSize, identities = 1, {}
        event("GROUP_ROSTER_UPDATE")
        currentTime = currentTime + 10
        randomIndex = index
        groupSize, identities.party1 = 2, class .. index
        event("GROUP_ROSTER_UPDATE")
        tick(2)
        assert(messages[#messages] == PartyWelcomeHallos[class][index], "Wrong hi message for " .. class)
    end
end
assert(#messages == 813)

-- A custom message overrides both greeting kinds without changing their lists.
PartyWelcomeDB = { basicGreeting = "Hello, everyone!" }
groupSize, identities = 1, {}
event("GROUP_ROSTER_UPDATE")
currentTime = currentTime + 10
groupSize, identities.party1 = 2, "custom-hi"
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(messages[#messages] == "Hello, everyone!")
currentTime = currentTime + 10
groupSize, identities.party2 = 3, "custom-welcome"
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(messages[#messages] == "Hello, everyone!")
assert(#PartyWelcomeHallos.WARRIOR == 30)
PartyWelcomeDB.basicGreeting = nil
currentTime = currentTime + 10
groupSize, identities.party3 = 4, "random-again"
event("GROUP_ROSTER_UPDATE")
expectedChoices, randomIndex = 60, 1
tick(2)
assert(messages[#messages] ~= "Hello, everyone!")

-- Joining a raid sends one hi to raid chat, not welcomes for later arrivals.
groupSize, identities = 1, {}
event("GROUP_ROSTER_UPDATE")
currentTime = currentTime + 10
expectedChoices, randomIndex = 30, 1
inRaid, groupSize = true, 3
identities.raid1, identities.raid2, identities.raid3 = "player", "raid-member-1", "raid-member-2"
event("GROUP_ROSTER_UPDATE")
event("GROUP_ROSTER_UPDATE")
tick(2)
local count = #messages
assert(messages[count] == PartyWelcomeHallos[playerClass][1] and channels[count] == "RAID")
groupSize, identities.raid4 = 4, "raid-member-3"
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(#messages == count)

-- A custom greeting also uses raid chat, and leaving cancels a queued hi.
inRaid, groupSize, identities = false, 1, {}
event("GROUP_ROSTER_UPDATE")
currentTime = currentTime + 10
PartyWelcomeDB.basicGreeting = "Hello, raid!"
inRaid, groupSize, identities.raid1 = true, 2, "raid-member"
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(messages[#messages] == "Hello, raid!" and channels[#channels] == "RAID")
count = #messages
inRaid, groupSize, identities = false, 1, {}
event("GROUP_ROSTER_UPDATE")
currentTime = currentTime + 10
inRaid, groupSize, identities.raid1 = true, 2, "raid-member"
event("GROUP_ROSTER_UPDATE")
inRaid, groupSize, identities = false, 1, {}
event("GROUP_ROSTER_UPDATE")
tick(2)
assert(#messages == count)

print("PartyWelcome core checks passed")
