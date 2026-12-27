# DEADONION — Nightly GitHub Actions

## Schedule
Both scheduled workflows use GitHub Actions cron `0 21 * * *` (21:00 UTC daily; 22:00 in the Netherlands during winter time and 23:00 during summer time). GitHub schedules are UTC-based and may start a little later during high platform load.

## Nightly checks
- `DEADONION · Godot validation`: imports project resources, parses GDScript, checks the interactive atlas and graphics/PC controls, verifies settings persistence, tests all 22 room transitions, and starts a headless smoke run.
- `DEADONION · Windows 11 x64`: repeats the project checks, exports the self-contained Windows x64 executable, validates its PE architecture/header, and uploads `DEADONION-Windows11-x64` as a 30-day artifact.

## Safety boundaries
- No Android/APK workflow is scheduled or invoked. The Android APK workflow remains manual-only.
- Nightly automation is verification and packaging, not an unrestricted code-writing agent. It does not rewrite gameplay scripts, assets, saves, inventory, rooms, bosses, or player systems.
- A failed check remains visible as a failed Actions run; it is not silently marked successful.
- Windows artifacts are build outputs only; the workflow does not publish a release or overwrite user save data.

## Manual runs
Both workflows also support `workflow_dispatch` from the GitHub Actions tab.
