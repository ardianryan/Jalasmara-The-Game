extends SceneTree

const ORDER := [
	"prologue", "first_dive", "first_kedai", "first_service",
	"garden_crisis", "saras_visit", "cave_warning", "earthquake",
	"boss_intro", "boss_phase_two", "victory", "epilogue",
]
const SIZES := [Vector2i(667, 375), Vector2i(844, 390)]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var environment: Node = root.get_node("EnvironmentState")
	var audio: Node = root.get_node("AudioManager")
	var state: Node = root.get_node("GameState")
	var previous_motion: bool = environment.reduced_motion
	var previous_mute: bool = audio.muted
	environment.reduced_motion = false
	audio.muted = true
	state.set("player", {"appearance": "female_nusantara"})
	var story = load("res://scripts/PhaseOneCutscenes.gd")
	var frame: Control = load("res://scripts/CutsceneFrame.gd").new()
	var dialogue: Control = load("res://scripts/DialoguePresenter.gd").new()
	root.add_child(frame)
	root.add_child(dialogue)
	var presented := 0
	var beat_total := 0
	for size in SIZES:
		root.size = size
		await process_frame
		await process_frame
		for id in ORDER:
			var sequence: Dictionary = story.sequence(id)
			var lines: Array = sequence.get("lines", [])
			if size == SIZES[0]:
				beat_total += lines.size()
			for i in range(lines.size()):
				var beat: Dictionary = lines[i]
				var index := i + 1
				frame.present(str(sequence.title), beat, index, lines.size(), id)
				dialogue.present(str(beat.name), str(beat.text), str(beat.get("emotion", "neutral")))
				for tick in range(3):
					frame._process(0.18)
					dialogue._process(0.18)
					await process_frame
				dialogue.text_view.visible_characters = -1
				assert(frame.visible and frame.backdrop != null, "Backdrop missing at %s:%d" % [id, index])
				assert(frame.action_layer.motif_id == id and frame.action_layer.motif_beat == index, "Action layer mismatch at %s:%d" % [id, index])
				assert(not frame.title_label.get_global_rect().intersects(frame.skip_button.get_global_rect()), "Title collided with skip button at %s:%d" % [id, index])
				assert(frame.title_label.get_global_rect().end.y <= dialogue.get_global_rect().position.y + 1.0, "Title dropped into dialogue at %s:%d" % [id, index])
				if id in ["boss_intro", "boss_phase_two"]:
					assert(frame.boss_art.visible, "Boss art must remain visible in %s:%d" % [id, index])
				presented += 1
		frame.fade_out()
		frame._process(0.35)
		await process_frame
	assert(beat_total == 50, "Expected 50 Phase 1 beats, got %d" % beat_total)
	environment.reduced_motion = true
	var reduced_seq: Dictionary = story.sequence("boss_phase_two")
	frame.present(str(reduced_seq.title), reduced_seq.lines[0], 1, reduced_seq.lines.size(), "boss_phase_two")
	dialogue.present(str(reduced_seq.lines[0].name), str(reduced_seq.lines[0].text), "shock")
	frame._process(0.25)
	assert(frame.visible and frame.backdrop != null and not frame.outgoing_plate.visible)
	environment.reduced_motion = previous_motion
	audio.muted = previous_mute
	dialogue.free()
	frame.free()
	print("PHASE ONE FULL PLAYBACK PASS: 12 sequences, %d beats total, %d continuous frames at two viewports + reduced motion" % [beat_total, presented])
	quit()
