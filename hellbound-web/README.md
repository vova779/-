# HELLBOUND — browser FPS foundation

Status: foundation branch. No playable build has been imported or validated yet.

## Goal

Build an original, single-player-first, Doom-inspired action FPS for mobile Safari, with desktop support. Target device for the first performance gate: iPhone 11 / Safari. The project must remain playable without accounts, paid APIs, AI credits, or a dedicated game server.

## Selected upstream foundation

- Repository: https://github.com/scaleto/Thalvorn-FPS-Shooter
- License: MIT (retain the upstream copyright and license notice).
- Engine: Babylon.js 6.49, WebGL 2.
- Existing systems identified in the upstream tree: FPS/TPS player controller, touch controls, camera, weapons, HUD, procedural forest and city maps, pickups, vehicles, procedural audio, and optional WebSocket multiplayer.
- Existing model asset: models/soldier.glb (~2.1 MB); environment reflection asset: models/environmentSpecular.env.
- The upstream project has no build step and loads Babylon.js from a pinned CDN.

This is a candidate base, not a claim that the upstream project already meets the HELLBOUND quality or iPhone performance target. Its README advertises mobile controls and WebGL 2, but the upstream repository has no gameplay screenshots and no iPhone 11 benchmark. Those must be verified before accepting it as the foundation.

## First engineering gates

1. Run the unmodified upstream project and inspect its browser console and gameplay.
2. Remove the multiplayer connection requirement from the single-player boot path; keep networking out of the critical path.
3. Replace the lobby/connection-first flow with a campaign menu and local start.
4. Profile on iPhone 11 Safari: startup time, memory, frame time, thermal stability, touch latency, and context-loss recovery.
5. Tune touch controls: left movement stick, right look region, fire, reload, jump, sprint, interact, weapon switch. Add adjustable sensitivity and left/right-handed layout.
6. Verify controller axes and camera-relative movement, collision, grounded state, jump, and sprint.
7. Replace placeholder/low-detail environment sections with a coherent original campaign art direction and licensed assets.
8. Add single-player enemy AI, encounter scripting, checkpoints, weapons, ammo, pickups, secrets, and boss encounters.
9. Add quality tiers (Low / Balanced / High) with iPhone 11 defaulting to Balanced.
10. Add attribution and asset-license inventory before any release.

## Product scope

- Original IP and original level design; do not copy Doom maps, names, characters, sounds, textures, or other protected assets.
- Single-player campaign first. Multiplayer is deferred.
- Mobile Safari is a first-class target, not a desktop port with tiny buttons.
- No paid hosted backend is required for the single-player game. A static host is sufficient for distribution.
- Use MIT/BSD/Apache or CC0 assets where possible; preserve all required attribution and notices.

## Performance acceptance criteria

These are targets to measure, not current claims:
- Stable 30 FPS minimum on iPhone 11 during representative combat; aim for 60 FPS in lighter scenes.
- No unbounded allocations in the render/update loop.
- No mandatory login, websocket server, or external account.
- Touch controls remain responsive while the browser is under load.
- Recover cleanly from tab backgrounding and WebGL context loss.

## Upstream source map inspected

- `index.html`: lobby, Babylon.js CDN, canvas, HUD and mobile controls.
- `js/main.js`: game initialization and subsystem orchestration.
- `js/player.js`: capsule controller, movement, state and character model setup.
- `js/touch-controls.js`: floating movement joystick, drag-to-look and action buttons.
- `js/city.js` / `js/forest.js`: procedural maps and collision.
- `js/weapons.js`: hitscan and melee weapon systems.
- `js/audio.js`: synthesized sound.
- `server/server.js`: optional multiplayer server.
- `models/soldier.glb`: existing character asset.

## Next implementation unit

Import the upstream client and its assets into this branch with its MIT notice intact, then make the first single-player/mobile boot path. Do not mark the game playable until the browser preview has been launched and tested.
