import { execFileSync, spawnSync } from "node:child_process";
import { existsSync, mkdirSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";

const runtime = resolve(".runtime");
const output = resolve(process.env.WORLD_REPORT_DIR ?? ".runtime/world-check");
mkdirSync(runtime, { recursive: true });
mkdirSync(output, { recursive: true });
const world = execFileSync(
  process.execPath,
  [
    "--experimental-strip-types",
    "--input-type=module",
    "-e",
    'import {WORLD} from "./packages/shared/src/world.ts";process.stdout.write(JSON.stringify(WORLD))',
  ],
  { encoding: "utf8" },
);
writeFileSync(`${runtime}/world-map.json`, world);
const godot =
  process.env.GODOT_BIN ??
  process.env.GODOT ??
  [
    ".runtime/godot/Godot.app/Contents/MacOS/Godot",
    ".cache/godot-4.7.2/godot",
  ].find(existsSync) ??
  "godot";
const scripts = [
  "scripts/godot-map-geometry.gd",
  "scripts/godot-creature-animation.gd",
  "scripts/tests/fishgen-animation.gd",
  "scripts/godot-wildlife-check.gd",
  "scripts/tests/living-water.gd",
  "scripts/tests/pollution-bubbles.gd",
  "scripts/tests/ocean-current.gd",
  "scripts/tests/coral-current-motion.gd",
  "scripts/tests/coral-rock-integration.gd",
  "scripts/tests/ocean-rock-mount.gd",
  "scripts/tests/ocean-pipe-grounding.gd",
  "scripts/tests/world-foley.gd",
  "scripts/tests/audio-context.gd",
  "scripts/tests/validated-contact-foley.gd",
  "scripts/tests/terrain-layers.gd",
  "scripts/tests/ocean-geology.gd",
  "scripts/tests/ocean-platform06.gd",
  "scripts/tests/character-outfits.gd",
  "scripts/tests/character-swim-reaction.gd",
  "scripts/tests/equipment-node-diagnostics.gd",
  "scripts/tests/hud-oxygen.gd",
  "scripts/tests/hud-footprint.gd",
  "scripts/tests/hud-short-landscape.gd",
  "scripts/tests/hud-dialogue-night-audit.gd",
  "scripts/tests/hud-region-overflow.gd",
  "scripts/tests/analog-dialogue.gd",
  "scripts/tests/dialogue-compact.gd",
  "scripts/tests/village-portraits.gd",
  "scripts/tests/field-book.gd",
  "scripts/tests/phase-one-story.gd",
  "scripts/tests/phase-one-cutscenes.gd",
  "scripts/tests/phase-one-dialogue-fidelity.gd",
  "scripts/tests/phase-one-cutscene-replay.gd",
  "scripts/tests/dialogue-cutin.gd",
  "scripts/tests/day-one-ranto-capture.gd",
  "scripts/tests/phase-one-shot-motion.gd",
  "scripts/tests/phase-one-screenplay-polish-capture.gd",
  "scripts/tests/phase-one-backdrop-transition.gd",
  "scripts/tests/phase-one-light-continuity.gd",
  "scripts/tests/phase-one-frame-transitions.gd",
  "scripts/tests/phase-one-final-action-choreography.gd",
  "scripts/tests/phase-one-victory-dock.gd",
  "scripts/tests/phase-one-portrait-fallback.gd",
  "scripts/tests/phase-one-hero-staging.gd",
  "scripts/tests/cutscene-wide-actor-audit.gd",
  "scripts/tests/phase-one-support-stage-parity.gd",
  "scripts/tests/phase-one-director-capture.gd",
  "scripts/tests/phase-one-full-playback.gd",
  "scripts/tests/cutscene-acting-followup.gd",
  "scripts/tests/cutscene-articulated-poses.gd",
  "scripts/tests/cutscene-market-reaction.gd",
  "scripts/tests/world-atlas-layout.gd",
  "scripts/tests/render-performance.gd",
  "scripts/tests/ocean-resolution.gd",
  "scripts/tests/actor-lighting-frame.gd",
  "scripts/tests/performance-capture.gd",
  "scripts/tests/player-locomotion.gd",
  "scripts/tests/nala-world-cadence.gd",
  "scripts/tests/nala-quality-gate.gd",
  "scripts/tests/locomotion-collision-foley.gd",
  "scripts/tests/quiz-layout.gd",
  "scripts/tests/legacy-forest-ui.gd",
  "scripts/tests/ocean-backdrop.gd",
  "scripts/tests/component-land.gd",
  "scripts/tests/land-water-3d.gd",
  "scripts/tests/land-lighting-palette.gd",
  "scripts/tests/moodboard-daylight-continuity.gd",
  "scripts/tests/moodboard-clock-jump-visual.gd",
  "scripts/tests/land-renderer.gd",
  "scripts/tests/ground-query-canonical.gd",
  "scripts/tests/ground-query-consumers.gd",
  "scripts/tests/land-camera-pose.gd",
  "scripts/tests/land-view-projection.gd",
  "scripts/tests/land-left-gameplay.gd",
  "scripts/tests/forest-readability.gd",
  "scripts/tests/shelter-architecture06.gd",
  "scripts/tests/house-facade-detail.gd",
  "scripts/tests/hub-house-alignment.gd",
  "scripts/tests/gateway-architecture06.gd",
  "scripts/tests/natural-terrain-edges.gd",
  "scripts/tests/land-cliff-strata.gd",
  "scripts/tests/terrain-facets.gd",
  "scripts/tests/coastline-foliage.gd",
  "scripts/tests/land-wind-coverage.gd",
  "scripts/tests/map-grounding.gd",
  "scripts/tests/surface-traversal.gd",
  "scripts/tests/stair-foot-grounding.gd",
  "scripts/tests/land-path.gd",
  "scripts/tests/world-clock.gd",
  "scripts/tests/authoritative-calendar.gd",
  "scripts/tests/extraction-state-handover.gd",
  "scripts/tests/homestead-world.gd",
  "scripts/tests/village-expansion-world.gd",
  "scripts/tests/homestead-ui.gd",
  "scripts/tests/homestead-options.gd",
  "scripts/tests/balai-resident-interaction.gd",
  "scripts/tests/kedai-focus.gd",
  "scripts/tests/kedai-resume.gd",
  "scripts/tests/night-service-ui.gd",
  "scripts/tests/kedai-result-layout.gd",
  "scripts/tests/village-activities.gd",
  "scripts/tests/village-tool-contact.gd",
  "scripts/tests/village-routine06.gd",
  "scripts/tests/legacy-resident-contact.gd",
  "scripts/tests/village-boss-motion.gd",
  "scripts/tests/resident-art-rig.gd",
  "scripts/tests/resident-art-integration.gd",
  "scripts/tests/playable-resident-pixel-audit.gd",
  "scripts/tests/resident-commute-contact.gd",
  "scripts/tests/npc-body-animation.gd",
  "scripts/tests/ujang-foot-contact.gd",
];
const results = [];
try {
  for (const script of scripts) {
    const started = Date.now();
    let log = "";
    try {
      const timeout =
        script === "scripts/tests/village-routine06.gd" ||
        script === "scripts/tests/phase-one-hero-staging.gd"
          ? 120000
          : 60000;
      const run = spawnSync(
        godot,
        ["--headless", "--path", "client-godot", "--script", resolve(script)],
        {
          encoding: "utf8",
          timeout,
          maxBuffer: 8 * 1024 * 1024,
          stdio: ["ignore", "pipe", "pipe"],
        },
      );
      log = String(run.stdout ?? "") + String(run.stderr ?? "");
      if (run.error) throw run.error;
      if (run.status !== 0 || /SCRIPT ERROR|(?:^|\n)ERROR:/.test(log))
        throw new Error(`Godot check failed: ${script}\n${log}`);
      if (!log.includes("PASS")) throw new Error("No completed PASS result");
      results.push({
        script,
        status: "passed",
        elapsedMs: Date.now() - started,
      });
      process.stdout.write(log);
    } catch (error) {
      log += String(error.stdout ?? "") + String(error.stderr ?? error.message);
      results.push({
        script,
        status: "failed",
        elapsedMs: Date.now() - started,
      });
      throw error;
    } finally {
      writeFileSync(`${output}/${script.replaceAll("/", "-")}.log`, log);
    }
  }
  execFileSync(process.execPath, ["tools/procedural-creatures/verify.mjs"], {
    stdio: "inherit",
  });
} finally {
  writeFileSync(
    `${output}/world-checks.json`,
    JSON.stringify(results, null, 2),
  );
}
