# Smooth movement, cutscene acting & ocean polish — 14 December 2026

## Scope and changes made

1. **Coastal sea & underwater shaders (`LandWater3D.gdshader`, `HybridOcean.gd`, `OceanBackdrop.gd`, `water.gdshader`)**:
   - Replaced the 7-call fragment `noise()` chain in `LandWater3D.gdshader` with a leaner 2-noise + analytical multi-wave formulation while upgrading vertex swell normals, tropical shallow-turquoise → pelagic-teal gradients, subtle shallow seabed caustic dappling, two-band animated shoreline foam lace, and specular wave crests (`ROUGHNESS = 0.44`, `SPECULAR = 0.36`).
   - Upgraded `HybridOcean.gd` (`CoastalSky` multi-band horizon clouds + `TidalSurface` 56px layered Snell's-window underside shimmer), `OceanBackdrop.gd` (dual-layer diagonal god rays and shallow surface caustic veil within the existing 48 atmospheric cards), and `water.gdshader` (dual-frequency underwater caustic shimmer).
   - Preserved all uniform names, `32*24*6` water mesh vertex count, 48-card backdrop budget, and `reduced_motion` stillness.

2. **Underwater CPU optimization (`LivingWater.gd`, `OceanActors.gd`)**:
   - Added precomputed `_polygon_bounds` (`Rect2`) AABB fast-rejection in `LivingWater.gd` (`_build_contours`, `clip_ray`, `_solid`), plus layered shaft core alpha and expanding wake ripple rings while staying within `motes<=48`, `wakes<=18`, `shafts<=3`, `threeDParticles==0`.
   - Switched `OceanActors.gd` range culling to `distance_squared_to`, skipped redundant `texture`/`scale`/`modulate` assignments, and added smooth velocity-aligned pitch/bob for underwater target fish and wildlife (`reduced_motion` disables rotation).

3. **Smooth cutscene acting & camera (`CutsceneFrame.gd`, `cinematic_living_plate.gdshader`, `CinematicActionLayer.gd`)**:
   - Added cubic/quintic easing (`_ease_out_cubic`, `_ease_in_out_cubic`), foot-anchored torso breathing (`_breathe`, `_draw_waist_sway`), and speaking/listening lean (`_speak_lean`) across prologue, harbor lesson, boat arrival/disembark, tea & Jala handoff, Kedai service, customer tasting, garden crisis, Balai council, feast, and victory beats.
   - Added gentle wave-rock and figure-8 rowing to `_draw_arrival_boat`, smoother cubic-eased dive trajectory and multi-ring splash in `_draw_first_dive`, subtle torso roll/undulation in `_draw_swimmer`, cubic-eased camera pan and breathing zoom in `CutsceneFrame.gd`, boss float bobbing, and dual-wave caustic water shimmer in `cinematic_living_plate.gdshader`.
   - Preserved all `reduced_motion` static locks, foot contact anchors, and existing atlas identities.

4. **Smooth gameplay swimming & boss patrol (`Player.gd`, `CharacterVisual.gd`, `BossMotion.gd`)**:
   - Switched underwater player movement in `Player.gd` to frame-rate-independent exponential velocity damping (`lerp` with `1 - exp(-dt * rate)`), preserving land collision/walkability unchanged.
   - Upgraded `CharacterVisual.gd` underwater banking/glide bob with frame-rate-independent damping while preserving the 8-frame distance-cadenced kick, idle `frame==4`, shot recoil, hit reaction, and `reduced_motion` zero-bob contracts.
   - Enhanced `BossMotion.gd` patrol with a subtle secondary vertical undulation inside the existing `<300` arena envelope and smoother pitch banking.

## Verification

- `npm audit --omit=dev` & `npm audit`: 0 vulnerabilities after updating `mongodb` (`^7.10.0` in `apps/api/package.json`) and refreshing `package-lock.json` (`cross-spawn`, `glob`, `minimatch`) to resolve 4 newly published advisories that blocked GitHub Actions run `49196246574`. `scripts/ci-audit-policy.test.mjs` and `scripts/ci-audit-policy.mjs` passed.
- `npm run typecheck`: passed (`tsc --noEmit` on API & Web).
- `npm run check:world` (Godot 4.7.2 headless, `GODOT_BIN=.runtime/godot/Godot.app/Contents/MacOS/Godot`): **110/110** Godot world/unit/animation/water/cutscene scripts passed, plus `tools/procedural-creatures/verify.mjs` and `tools/player-swim/test_swim_atlas.py` (10 species / 722 frames). Zero `SCRIPT ERROR` or `ERROR:` in `/tmp/jalasmara-check-world-20261214.log`.
- `npm run build`: passed (Godot Web export, Vite build, API TypeScript build) with zero Godot errors (`/tmp/jalasmara-build-20261214.log`).
- Native Apple M2 Compatibility (`Metal`) captures:
  - `cutscene-acting-followup.gd` (`CINEMATIC_CAPTURE=1`): **16/16** captures passed at 667×375 and 844×390.
  - `phase-one-shot-motion.gd -- --capture`: **18 shots × 2 viewports + reduced_motion** passed (`artifacts/godot/phase-one-shot-motion/`).
- No Marketplace skill/plugin for Godot/shader/pixel-animation exists (`search_marketplace` returned only Unity, Robotics, Meshy, CAD); no external dependency or third-party asset was added.
- Staging target note: `staginglocaldocker` (`10.1.0.9`, `ct-apps`) hosts unrelated applications and no Jalasmara containers; staging deployment targets `dev-jalasmara` (`10.1.0.8`, `/opt/jalasmara`, `https://staging-jalasmara.ardianryan.com`) via the exact-SHA GitHub Actions `full-source-image` runbook.

## CI, staging release & storage cleanup

- GitHub Actions run `49196741055` for exact source `9a9d98633b00b3e3024506c2085339acc84be7ea` passed both `verify-build-delivery` and `build-full-source-image`.
- `python3 scripts/ci_oci_delivery.py verify-bundle` verified image `sha256:d48de7241b0b7729cc06d838e6f25f30c889aafc3fb497d4e106c96fc596f1d6` (`linux/amd64`), compressed archive `image.tar.gz` (197,141,667 bytes, SHA-256 `e6bf1d7858e0915d608c68687fb4b68f2c328262d858e18f6f7116dcbb92ea5e`), and CI PCK (81,872,648 bytes, SHA-256 `66d290725d122229f741138994c3bea6323d79cdcd4988740b861809f95e6650`).
- On `dev-jalasmara`: MongoDB backup `/var/backups/jalasmara/jalasmara-20261214T023006Z.archive.gz` (SHA-256 `04100c09052800907295dc65b226df351a4808632910c3fabaa381a698b90a94`) passed checksum and 5-document isolated restore (0 failures). Prior image `sha256:222992b181ce58a1dbf5f540629b90d51f22a00b93e2d1d74d9b75675f16f062` tagged as `jalasmara:rollback-20261214-7bf3f30`.
- Only `app` was recreated (`efdab39326faac605ffd4d768bb9b85a2bb642d0c3e60b4f29c83dc0ae2c4532`, `healthy`), preserving `.env` (`62755533...`), MongoDB, Redis, and `10.1.0.8:3000`. Internal and public `https://staging-jalasmara.ardianryan.com/api/health` returned `{"status":"ok"}`. `prewarm-public-pck.mjs` verified 79/79 1-MiB parts (`81,872,648` bytes, 0 retries, 9,221 ms).
- Storage cleanup:
  - VPS `dev-jalasmara`: removed `/opt/jalasmara/releases/ci-49196741055` and superseded `7e1e43d` rollback image; free space on `/` increased from 43,543,764,992 to 44,058,959,872 bytes (+515,194,880 bytes).
  - Local PC: removed `.runtime/oci-release-*`, `.runtime/verified-delivery-*`, `.runtime/ci-reports-*`, `.runtime/village-release`, `.runtime/village7-release`, `.runtime/test-services-20261118`, `.runtime/world-check`, `apps/web/public/game/*` (kept `.gitkeep`), `apps/web/dist`, `apps/api/dist`, `artifacts/godot/{cutscene-acting-followup,phase-one-shot-motion}`, and `/tmp/jalasmara-*`. `.runtime` shrank from 5.1G to 3.4G; `/` available rose from 16Gi to 18Gi.
