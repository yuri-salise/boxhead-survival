extends SceneTree

const SUITES: Array[String] = [
	"res://tests/test_projectile.gd",
	"res://tests/test_player.gd",
	"res://tests/test_zombie.gd",
	"res://tests/test_touch_controls.gd",
	"res://tests/test_audio_manager.gd",
	"res://tests/test_vfx_lifecycle.gd",
	"res://tests/test_wave_director.gd",
	"res://tests/test_level_controller.gd",
	"res://tests/test_ui_results.gd",
	"res://tests/test_game_state.gd",
	"res://tests/test_level_select.gd",
	"res://tests/test_campaign_levels.gd",
	"res://tests/test_arena_combat.gd",
	"res://tests/test_network_manager.gd",
	"res://tests/test_lobby_ui.gd",
	"res://tests/test_multiplayer_gameplay.gd",
	"res://tests/test_sector_biomes.gd",
	"res://tests/test_graphics_settings.gd",
	"res://tests/test_obstacle_physics_and_shadows.gd",
	"res://tests/test_survival_and_generator.gd",
	"res://tests/test_priority_features.gd",
	"res://tests/test_sector_sweep_and_hostiles.gd",
	"res://tests/test_lighting_and_vignette.gd",
	"res://tests/test_security_and_authority.gd",
	"res://tests/test_coop_revive_and_5_generators.gd",
	"res://tests/test_interaction_distance_and_spawn_scope.gd",
	"res://tests/test_e2e_game_lifecycle.gd",
	"res://tests/test_branding_and_splash.gd",
	"res://tests/test_all_scenes_load.gd"
]

# Each suite quits its own SceneTree, so every one runs in its own process.
func _init() -> void:
	var failed: Array[String] = []
	for path in SUITES:
		var out: Array = []
		var args := ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--quit-after", "3600", "-s", path]
		var code := OS.execute(OS.get_executable_path(), args, out, true)
		var log_text := "".join(out)
		# A failed assert stops the suite without an exit code, so look for the error as well
		var ok := code == 0 and not log_text.contains("SCRIPT ERROR")
		print(("PASS  " if ok else "FAIL  ") + path.get_file())
		if not ok:
			failed.append(path)
			print(log_text)
	print("%d of %d suites passed" % [SUITES.size() - failed.size(), SUITES.size()])
	quit(0 if failed.is_empty() else 1)
