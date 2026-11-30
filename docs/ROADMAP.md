# SOVIET SECTOR 1986 — Development Roadmap

## Current baseline (workspace)
- Godot 4 project archive: `SOVIET_SECTOR_1986_CAMPAIGN_ULTRA.zip` (5.5 MB)
- Five campaign sectors listed in project data.
- FPS player systems: movement, sprint, crouch, flashlight, health, stamina.
- Weapons/ammo/reload, monster combat, wave director, pickups, key objective, intel collectibles.
- Procedural textures and audio resources included in baseline archive.
- Static checks only; runtime launch in Godot has not been verified.

## Next milestones (ordered)
1. **Archive the actual project files in this repository.** The binary ZIP is currently not uploaded; this repository currently stores documentation/records only. Upload ZIP through GitHub web UI or git client.
2. **Runtime validation:** open in Godot 4, fix parser/runtime errors, test Escape pause, resume, menu buttons, save/load, combat, sector transitions, and death/restart.
3. **Input/UI pass:** fix pause overlay behavior and responsive HUD, keyboard mapping and mouse capture.
4. **Campaign map design:** five distinct layouts, not repeated corridor geometry. Mission-specific routes, landmarks, locked paths, encounter pacing, secret areas.
5. **Combat:** enemy navigation/pathfinding, archetypes, stagger, attack telegraphs, reliable hit/damage/death, boss phases, spawn director.
6. **Weapon feel:** recoil, weapon sway, reload states, muzzle flash, impact decals/feedback, ammo economy and weapon-specific balancing.
7. **World/asset quality:** PBR material consistency, unique prop sets, lighting/fog, audio zones, readable Soviet signage, performance optimization.
8. **Mission narrative:** objective logic, documents/recordings, optional intel, checkpoints, ending sequence.
9. **Release:** automated/static checks, runtime test checklist, export presets and clean packaged build.

## Acceptance criteria for a release
- No known parser errors.
- Game launches from a clean project.
- Menu, pause/resume, mouse capture and keyboard controls work.
- Combat/damage/death/restart and each weapon work.
- Save/load is verified.
- All five missions can be completed.
- Performance is measured on target hardware.
- ZIP contents are inspected and checksum recorded.
