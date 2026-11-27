# PartyWelcome

PartyWelcome is a World of Warcraft Forever add-on that automatically welcomes new party members in party chat and says hi when you join a raid in raid chat. It picks a random greeting themed around **your character's class**, and sends one message two seconds after the join. There are 60 English "welcomes" per class (used when someone joins your party, in `Core.lua` and `ExtraGreetings.lua`) and 30 English "hi" messages per class (used when you join someone else's party or a raid, in `Hallos.lua` and `ExtraGreetings.lua`). Only one message is sent per join, with a 10 second cooldown between messages. If the member leaves or the group changes type before then, the greeting is cancelled.

Under **Options > AddOns > PartyWelcome**, enter and save a basic hello message to use it for both hi and welcome messages. Clear the field and save to return to the original random greetings; those messages are never overwritten. The message is saved per character and must fit within 255 bytes. Disable the add-on to stop greetings. The add-on does not greet members already present when you log in or reload.

Joining a raid from solo triggers a hi; other players joining the raid and
converting an existing party to a raid do not trigger greetings. Returning
from a raid establishes a new party baseline without greeting existing members;
subsequent party joins are greeted.

When a Warlock begins channeling Ritual of Summoning in a party or raid, PartyWelcome sends
a randomly selected portal announcement from 50 choices, naming the passenger and the
Warlock's current zone. The announcement does not mean the ritual completed or
the passenger accepted. It uses party chat in a party and raid chat in a raid,
and is not sent without a group. If the
passenger or zone cannot be identified, no announcement is sent.
Warlocks can enable **Basic Summon Message** in the same options page to use
`<target> is being summoned to <zone>. Please click the portal to assist`
instead. Turning it off restores the original random announcements. This
option is visible only to Warlocks and is saved per character.
The passenger is captured when the ritual is sent, using the selected target if
the event does not provide a name. If the send event is missing, the target at
cast/channel start is used instead. Cast and channel events do not need matching
cast IDs, and a ritual that reports both starts still sends only one message.

## Installation

With the game closed, run:

```powershell
.\Install-PartyWelcome.ps1
```

The default destination is `D:\World of Warcraft\_forever_\Interface\AddOns`. To use another AddOns directory:

```powershell
.\Install-PartyWelcome.ps1 -AddOnsPath 'E:\World of Warcraft\_forever_\Interface\AddOns'
```

Enable **PartyWelcome** at character select. The add-on targets interface `16001`. In-game behavior has not been tested on this development machine.

Run the local checks from this directory:

```powershell
npx --yes --package=fengari-node-cli fengari .\tests\Test-Core.lua
npx --yes --package=fengari-node-cli fengari .\tests\Test-SummonAnnouncements.lua
npx --yes --package=fengari-node-cli fengari .\tests\Test-Options.lua
.\tests\Test-Install.ps1
```

The installer check uses a temporary directory, not the game installation.
