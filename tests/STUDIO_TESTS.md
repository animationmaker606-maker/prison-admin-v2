# Manual tests in Roblox Studio (required before use)

The automated tests use a mock. Only these exercise the real engine.
Set `studioEveryoneIsAdmin = true` while testing, then set it back to false.

| # | Area | Steps | Expected |
|---|------|-------|----------|
| 1 | Syntax | View > Script Analysis, then press Play | No errors in the panel scripts or Output |
| 2 | Jump off | Double-press jump | Only a normal jump |
| 3 | Jump on | Toggle ON, jump again in midair | Jumps again |
| 4 | Jump limits | Set the jump strength in use to 0 | No air jump |
| 5 | Mobile | Test > Device emulator, and a real phone | Jump button air-jumps; panel fits |
| 6 | UI | Visit all tabs, drag by touch, minimize, restore | Works; panel stays on screen |
| 7 | Team | Join each configured team | Current team updates |
| 8 | Inventory | Give and remove the keycard, including while equipped | One copy at most; removal works |
| 9 | Doors | Open, close, set auto-close to 5s, reopen, press Refresh | Collision follows state |
| 10 | Permission | Set the Studio flag false, use a non-creator account or a local test server | "Not authorized", no controls |
| 11 | Forged request | As that non-admin, run the snippet below in the client command bar | Reply is `false not_authorized`; nothing changes |
| 12 | Spam | Tap an action rapidly | Some requests report rate_limited |
| 13 | Respawn | Reset 10 times with jump ON | Still works; one panel |
| 14 | Cleanup | Press X | Panel gone; no air jump; no errors |
| 15 | Memory | Record Developer Console memory, reset 30 times, compare | No steady growth |

Snippet for test 11:

    local r = game.ReplicatedStorage.PrisonAdminRemotes
    r.Response.OnClientEvent:Connect(function(id, ok, why) print(id, ok, why) end)
    r.Request:FireServer(999, "giveItem", { item = "TestKeycard" })
