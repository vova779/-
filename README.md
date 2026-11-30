# SOVIET SECTOR 1986

A Soviet-themed first-person survival horror project for Godot 4.

## Current local baseline

`SOVIET_SECTOR_1986_CAMPAIGN_ULTRA.zip` is the current campaign baseline produced in the ChatGPT workspace on 2026-11-30. It includes a Godot project, scripts, scenes, textures, audio, generated assets, and campaign systems.

## Project status

- Campaign sectors: checkpoint/perimeter, administration, medical sector, biolab, reactor.
- FPS player, weapon selection, ammunition, reload, sprint, crouch, flashlight, health, stamina.
- Monsters and combat director wave system.
- Campaign objective, keycard, intel collectible, saves/settings.
- Pause/menu/HUD.

## Important honesty note

The project has been statically audited but not runtime-tested in Godot in the workspace. This repository currently stores the project record and engineering notes. The complete binary asset archive is retained as a workspace ZIP and must be uploaded through GitHub's web upload or git client; this connector cannot directly transfer a 5.5 MB binary ZIP from the workspace.

## Next priorities

1. Fix and test pause/menu/input transitions in Godot.
2. Replace corridor-reused sector layouts with distinct mission maps.
3. Add enemy archetypes, telegraphed attacks, pathfinding, boss phases.
4. Improve weapon animation, impact feedback, ammo pickups, and sound.
5. Runtime test on Godot 4 and establish a reproducible release build.

## Backup

Current workspace archive: `SOVIET_SECTOR_1986_CAMPAIGN_ULTRA.zip` (5.5 MB).