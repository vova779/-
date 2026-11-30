# SOVIET SECTOR 1986

A Soviet-themed first-person survival horror project for Godot 4.

## Current baseline

`SOVIET_SECTOR_1986_CAMPAIGN_ULTRA.zip` is the current workspace baseline (2026-11-30). It contains a Godot project, scripts, scenes, textures, audio, generated assets and campaign systems.

## Gameplay systems in baseline

- Campaign sectors: checkpoint/perimeter, administration, medical sector, biolab, reactor.
- FPS player controller, weapon switching, ammo, reload, sprint, crouch, flashlight, health, stamina.
- PM, TOZ-34 and AKS-74U weapon setups.
- Three monster variants, combat director reinforcement waves, boss Experiment 17.
- Mission objective/keycard, intel collectibles, save/settings, pause/menu/HUD.
- Procedural PBR textures and audio resources.

## GitHub preservation status

This repo currently contains:
- `scripts/player.gd` — baseline player controller source.
- `scripts/monster.gd` — baseline monster controller source.
- `docs/ROADMAP.md` — planned milestones and release acceptance criteria.
- `docs/ARCHIVE_TRANSFER_STATUS.md` — truthful binary archive transfer status.
- `patches/2026-11-30-pause-input-fix.diff` — pause processing fix patch.

**The full project archive and all remaining source/assets are not yet uploaded to GitHub.** The connector can commit text files but cannot transfer the workspace binary ZIP directly. Upload the archive via GitHub web UI or a git client before treating the repository as a full backup.

## Pause input bug identified and patched locally

The game root was not configured to process input while the SceneTree was paused, so Escape could fail to unpause. Local patch sets the game root to `PROCESS_MODE_ALWAYS` in `_ready()`. The diff is committed here; it has not been runtime-tested in Godot yet.

## Validation

Static inspection only; no Godot runtime is available in this workspace. Do not treat this as a verified release.

## Development priorities

See `docs/ROADMAP.md`.
