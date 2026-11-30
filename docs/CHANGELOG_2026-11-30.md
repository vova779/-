# Development log — 2026-11-30

## Pause/unpause bug fix
- Root game script now sets `process_mode=Node.PROCESS_MODE_ALWAYS` at startup so the game's unhandled input handler can continue to receive Escape while the SceneTree is paused.
- This targets the reported stuck pause overlay issue.
- Patch: `patches/2026-11-30-pause-input-fix.diff`
- New workspace ZIP: `SOVIET_SECTOR_1986_PAUSE_FIXED.zip`
- SHA-256: `185679fc5a77ef97fa3ed812c067aadac08dcbb22b9faee55067bd8437e89890`
- ZIP integrity test passed.
- Runtime test is not possible here because Godot is not installed.

## GitHub persistence status
The README, roadmap, archive-transfer status, player controller source, monster controller source and pause fix patch have been committed. The full binary archive/project is still not uploaded. Repository is therefore a partial source backup, not yet a full game backup.
