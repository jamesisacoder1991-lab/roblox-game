\# Rojo File Structure



This repository is organized for direct Rojo sync and high-quality client/server split.



\## Top-level

\- `default.project.json` - Rojo mapping.

\- `src/` - Roblox instance tree source.

\- `assets/models/` - place `.rbxm/.fbx` source models.

\- `assets/sounds/` - place source audio files and licenses.



\## Roblox tree mappings

\- `src/ServerScriptService/RoboArenaMasterBuilderDeluxe.server.lua`

\- `src/StarterPlayer/StarterPlayerScripts/RoboArenaClientController.client.lua`

\- `src/ReplicatedStorage/Config/AssetRegistry.lua`

\- `src/ReplicatedStorage/Shared/PremiumTheme.lua`

\- `src/SoundService/RoboArenaSoundscape.server.lua`

\- `src/Workspace/Maps/` for arena zone models

\- `src/Workspace/FX/` for reusable particle emitters/effects



\## Asset workflow

1\. Upload models/sounds/animations to Roblox.

2\. Replace placeholder `rbxassetid://0` entries in `AssetRegistry.lua`.

3\. Sync with Rojo and test in Studio play mode.



\## Tutorial + premium polish checks

\- On first join, server emits `TutorialPrompt` to guide players.

\- `GetTutorialState` and `AdvanceTutorial` remotes support custom onboarding UI.

\- Client controller applies premium HUD styling, cinematic transitions, and battle feedback audio.



\## Preflight and hardening pass

\- Server startup validates assets, product IDs, admin IDs, and hazard ranges.

\- Remote payload checks reject malformed values for battle entry points.

\- Receipt processing has fallback handling to prevent monetization flow breakage.

