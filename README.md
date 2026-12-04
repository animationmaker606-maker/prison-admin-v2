# Prison Admin V2

A mobile-friendly admin panel for a Roblox experience **you own**. It works only
where its server scripts are installed. It does not use executors or injection,
and it does nothing in other people's games.

## Architecture

    LocalScript (UI, Movement)  --Request-->  AdminService (Script)
                                <--Response-- AdminLogic: rate limit, validate,
                                              check admin, log, act

| File | Type | Role |
|---|---|---|
| src/AdminPanel.client.lua | LocalScript | wiring, requests, pages |
| src/Movement.lua | ModuleScript | Infinite Jump |
| src/UI.lua | ModuleScript | window, tabs, dragging, tweens |
| src/TeamManagement.lua | ModuleScript | team page |
| src/SecurityScanner.lua | ModuleScript | read-only environment checks |
| server/AdminService.server.lua | Script | remotes and world changes |
| server/AdminLogic.lua | ModuleScript | permissions and validation |
| server/AdminConfig.lua | ModuleScript | admins and allowlists |

Admin status comes from the `Player` object on the server. Clients never send it.

## Install in Roblox Studio

By hand:

1. In **ServerScriptService** add a Folder `PrisonAdminServer`. Inside it create
   a **Script** `AdminService` and **ModuleScripts** `AdminLogic`, `AdminConfig`.
2. In **StarterPlayer > StarterPlayerScripts** add a Folder `PrisonAdmin`. Inside
   it create a **LocalScript** `AdminPanel` and **ModuleScripts** `Movement`,
   `UI`, `TeamManagement`, `SecurityScanner`.
3. Paste each file's contents into the matching object. Names omit `.lua`,
   `.client.lua` and `.server.lua`.

With Rojo (optional): `rojo serve default.project.json`, then connect from the
Studio plugin.

## Configure

1. `AdminConfig.adminUserIds`: add trusted UserIds, e.g. `{ 123456 }`.
   For a group-owned experience this is required; there is no automatic owner.
2. For Studio testing you may set `studioEveryoneIsAdmin = true`.
3. In **Teams**, create `Guards`, `Inmates`, `Testers` (or edit the list). Give
   them different TeamColors. Team changes do not respawn the character.
4. For doors, add anchored Parts with unique names and the tag `PA_TestDoor`
   (Properties > Tags). Changing the tag means editing both AdminConfig and
   AdminPanel.

## Behavior and limits

- Closing (X) shuts the panel down until you rejoin.
- Items are empty test Tools. Respawning clears the Backpack.
- Auto-close and logs last only for the server's lifetime. Press Refresh to see
  changes made by timers or other admins.
- Infinite Jump permission is granted by the server, but jumping runs on the
  client. An exploiter can alter local movement without this panel. A public
  game needs separate server-side movement checks.
- No air-jump limit beyond a 0.25 s interval; holding jump may keep jumping.
- The scanner checks only replicated remotes, modules and door anchoring.

## Tests

    lua tests/run.lua        # Lua 5.3 or 5.4; texlua also works

The source avoids Luau-only syntax so standard Lua can parse it. This is not a
Luau compiler or type check. Use Studio's Script Analysis for that, and follow
`tests/STUDIO_TESTS.md`.

## Upload to GitHub

Create an empty repository on github.com (private if you prefer), then:

    git init
    git add .
    git commit -m "Prison Admin V2"
    git branch -M main
    git remote add origin https://github.com/YOUR_NAME/YOUR_REPO.git
    git push -u origin main

Sign in when asked; never put passwords or tokens in files. In a public
repository, any UserIds you commit are visible.

## Update

    git pull
    git switch -c my-change
    lua tests/run.lua
    git add -A
    git commit -m "Describe the change"
    git push -u origin my-change

Open a pull request, review and merge it. Then copy changed files into Studio
(or sync with Rojo), repeat the Studio tests and publish. GitHub does not update
your Roblox experience by itself.

On a phone, you can instead use github.com: **Add file > Upload files** (or the
pencil icon to edit). Keep the folder structure.
