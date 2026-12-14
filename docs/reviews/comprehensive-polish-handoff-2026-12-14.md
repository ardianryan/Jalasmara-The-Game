# Comprehensive cutscene, player movement & remaining handoff closure — 14 December 2026

## Scope and changes made

1. **Main player land, forest & swim locomotion (`client-godot/scripts/Player.gd`, `Forest.gd`, `CharacterVisual.gd`, `Main.gd`)**:
   - Added frame-rate-independent exponential smoothing helper `Player.smooth_land_velocity()` (crisp acceleration `16.0`, sharp-reversal agility `22.0`, clean deceleration `19.0`) shared across both the surface hub (`Player.gd`) and forest scene (`Forest.gd`), eliminating linear ramp stiffness.
   - Added shared camera follow/look-ahead helper `Player.update_camera_follow()` in both `Main.gd` and `Forest.gd` (subtle velocity look-ahead on land and underwater, `7.2` swim smoothing / `6.0` land smoothing, disabled automatically under `EnvironmentState.reduced_motion`, modals, or active cutscenes).
   - Upgraded underwater swimming in `Player.gd` (`8.8` directional reversal rate, `7.2` stroke acceleration, brisk trailing fin wake bubbles) and `CharacterVisual.gd` (stronger `0.21` rad dive pitch response, figure-8 swimming bob, gentle hover sway while strictly keeping idle frame `4` unchanged).
   - Extended the reviewed knee-lowering settle animation (`_settle_frames`) in `CharacterVisual.gd` from `male_nusantara` alone to all four directional-pilot appearances (`male_default`, `male_nusantara`, `female_default`, `female_nusantara`) across `"daily"`, `"explorer"`, and `"diving"`, while keeping the `east` low-pose resume clamp restricted to reviewed `male_nusantara` and keeping `PHYSICAL_GAIT_RELEASE_ENABLED = false` pending physical Windows/Samsung S23 validation.

2. **Phase 1 cutscenes & full 50-beat playback (`client-godot/scripts/CinematicActionLayer.gd`, `scripts/tests/phase-one-full-playback.gd`, `scripts/verify-living-world.mjs`)**:
   - Staged Nala as an active physical diver (`_draw_swimmer`) on the ocean/cave plates during `boss_intro` (beats 1–3, with UV flashlight cone emitting directly from Nala's gear onto Gajah Mina and raised intro card clearance) and `boss_phase_two` (beats 1–2, bracing against fractured pipe and crystal resonance rays).
   - Added subtle coastal ripples (`prologue:2`), steaming cup wisps (`first_kedai` Wira tea offer), lantern counter sheen (`first_service:2`), and Kinasih lamp resonance pulse (`earthquake:3`).
   - Added and registered `scripts/tests/phase-one-full-playback.gd` in `scripts/verify-living-world.mjs`, playing all 12 Phase 1 sequences and all 50 beats continuously across `667×375`, `844×390`, and `reduced_motion = true` without layout collisions or errors.

3. **Reef 12 shelf & dirt route blending (`client-godot/scripts/hybrid/TerrainGeometry.gd`, `client-godot/scripts/land/LandMaterials.gd`, `LandWorld3D.gd`)**:
   - Subdivided wide underwater shelves (`ReefRelief12`) into horizontal geological bays inside the authoritative `terrainContours[12]` boundary (`_build_reef`), with modulated `FRONT_DEPTH` relief and warm limestone top-crest rim shading vs recessed cool slate shadows, breaking the flat dark rectangular appearance with zero collider/server change and zero extra draw calls.
   - Enriched packed-earth `kind == 16` shading (`LandMaterials.gd`) with warm mineral flecks and wider `-9.0` soft-edge skirt fallback (`LandWorld3D._build_soft_ground_edge`) so decorative dirt borders blend organically into grass.

4. **Remaining resident rear poses (`tools/npc-rig/author_remaining_rear_poses.py`, `client-godot/resources/art/resident-rigs-v1/{direktur,kinasih,danu,cempaka}-rear-{upper,foot-left,foot-right}.png`, `ResidentArtRig3D.gd`)**:
   - Authored rear-facing upper bodies and heel textures from `assets/source-2d/village-expansion-v1/cutouts/residents.png` + `rigs.json` bounds for `npc_direktur_cakrawala`, `npc_kid_kinasih`, `npc_kid_danu`, and `npc_kid_cempaka` (closing all one-view residents).
   - Wired all four into `ResidentArtRig3D.gd` (`authoredViews = 2` for `direktur`/`kinasih`/`danu`/`cempaka`/`gito`, `4` for `bagas`) and updated `scripts/tests/resident-art-rig.gd` and `scripts/tests/resident-art-integration.gd`.

## Local verification & native visual proof

- `npm run typecheck`: passed.
- `npm run check:world` (Godot 4.7.2 headless): **111/111** registered Godot scripts (`.runtime/world-check/world-checks.json`) + `tools/procedural-creatures/verify.mjs` + `tools/player-swim/test_swim_atlas.py` passed with zero `SCRIPT ERROR` / `ERROR:`.
- `npm run build` (Godot 4.7.2 Web export + Vite + API TypeScript): passed cleanly.
- Native Apple M2 Metal captures (`667×375` and `844×390`):
  - `phase-one-hero-staging.gd` (`CINEMATIC_CAPTURE=1`): 188 focal checks, 308 captures passed.
  - `coral-rock-render.gd`: shallow & deep Reef 12 renders passed.
  - Archived visual proof:
    - [boss-intro-nala-667x375.png](../visual/comprehensive-polish-2026-12-14/boss-intro-nala-667x375.png) (`d07de79930ac0543939eb02b85588aed1acb0aed81b5b65ec04c0ee674a40f79`)
    - [reef12-deep-667x375.png](../visual/comprehensive-polish-2026-12-14/reef12-deep-667x375.png) (`02ff7661d95801b2c75b9d7e64dd5b738ad10f2152bd9ae0e979912f12be0de9`)
- Open hardware-only gate: physical Windows desktop and Samsung S23 browser FPS/touch/audio walkthrough (`TODO.md`), which keeps `PHYSICAL_GAIT_RELEASE_ENABLED = false` until verified on device.

## CI, staging release & storage cleanup

- GitHub Actions run `49242172151` for exact source `7e8973bd3f1f058facac5f4eb580b3704e580094` passed both `verify-build-delivery` and `build-full-source-image`.
- `python3 scripts/ci_oci_delivery.py verify-bundle` verified image `sha256:ba02443cb99ac511254aba6c4b5bde78b3d8155b481d37d57f18f938dd4abc77` (`linux/amd64`), `image.tar.gz` (`197,168,638` bytes, SHA-256 `9a46c13354afb1a1c10dff4db2955a6693d4aa88fdf2776910192e8aedc0386f`), and CI PCK (`81,899,616` bytes, SHA-256 `ebc30523192e06fde56dd99bec5e66dcba82bb9aef30c282691eacaf7f731e25`).
- On `dev-jalasmara`: MongoDB backup `/var/backups/jalasmara/jalasmara-20261214T083831Z.archive.gz` (SHA-256 `3b923646aafc5cea9929371b9d1d73e68e02b28b1bfda274ec75a7b0cdf2dd2c`) passed isolated 5-document restore across 6 collections (0 failures). Prior `2ac80f1d` (`0d4e6238abe5`) remains tagged `jalasmara:rollback-20261214-2ac80f1`.
- Recreated only `app` (`6fc703ba901a61233694312a3c43a61c8b18584e0850d35cda5ad00449e99f29`, `healthy`), preserving `.env` (`62755533...`), MongoDB, Redis, and `10.1.0.8:3000`.
- Internal `http://127.0.0.1:3000/api/health` and public `https://staging-jalasmara.ardianryan.com/api/health` returned `{"status":"ok"}`; `prewarm-public-pck.mjs` verified 79/79 1-MiB parts (`81,899,616` bytes, 0 retries, `9,105 ms`).
- Storage cleanup:
  - VPS `dev-jalasmara`: removed `/opt/jalasmara/releases/ci-49242172151`, `jalasmara:rollback-20261214-9a9d986`, and `jalasmara:ci-9a9d986...` (`d48de7241b0b`); free space on `/` rose from `43,745,583,104` to `44,260,106,240` bytes (+`514,523,136` bytes).
  - Local PC: purged `.runtime/oci-release-*`, `.runtime/world-check`, `apps/web/dist`, `apps/api/dist`, `apps/web/public/game/*` (kept `.gitkeep`), `client-godot/.godot/shader_cache`, `artifacts/godot/phase-one-character-closeup`, and `artifacts/godot/coral-rock-integration`; `/` available rose `21Gi → 22Gi` (`.runtime` `3.6G → 3.4G`, `artifacts` `919M → 787M`).
