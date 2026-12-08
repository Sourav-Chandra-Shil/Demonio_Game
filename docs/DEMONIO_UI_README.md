# Demonio — UI integration for demonio (2).zip

## Installation
- Full project: extract the new ZIP into a new folder. Import `demonio/project.godot` in Godot 4.7, allow imports, and press F5.
- For manual patching instead: back up your existing project, close Godot, extract the UI-only patch and copy its `scripts`, `assets`, and `docs` into the original project root (merge folders). Accept replacement of the five named existing scripts. No changes to Project Settings or scenes are required. Do not copy one code fragment alone.

## Actual original architecture
The main scene is `res://scenes/game.tscn`. `scripts/game.gd` loads `Levels.all()` from `scripts/levels.gd` and builds the current level with `LevelBuilder.build()`. Several original trap controllers access `current_scene/HUD/HintLabel`. Therefore, the UI is an added CanvasLayer in that same scene; it does not switch to separate level scenes or rebuild the architecture.

Original level order: Warm Up; Trust the Floor?; Reverse Blocks; Floating Blocks; Ball Trap; Explosive Chase; Don't Trust the Spikes; Broken Stairway; Falling Block Panic; Trampoline Panic; Rising Tension; Final Devil.

## Button code locations
Every button callback is separately labeled in `scripts/ui/demonio_ui.gd`. `_button()` connects each callback with `pressed.connect(action)`, and Settings connects `toggled`/`value_changed` signals in `show_settings()`. Do not connect these twice in the editor. UI controls are created in code with a common theme; there are no manually created UI scene files. Original Panda base art is reused in the menu.

| Page | Button | Callback |
|---|---|---|
| Home | Start | `_on_start_pressed` |
| Home | Settings | `_on_settings_pressed` |
| Home | Leaderboard | `_on_leaderboard_pressed` |
| Home | Exit | `_on_exit_pressed` |
| Levels | Level 1–12 | `_on_level_pressed` (bound index 0–11) |
| Levels | Back | `_on_level_select_back_pressed` |
| Gameplay | Back | `_on_game_back_pressed` |
| Gameplay | Pause | `_on_pause_pressed` |
| Gameplay | Restart | `_on_restart_pressed` |
| Pause | Resume | `_on_resume_pressed` |
| Pause | Play Again | `_on_play_again_pressed` |
| Pause | Back | `_on_pause_back_pressed` |
| Settings | Sound | `_on_sound_toggled` |
| Settings | Music | `_on_music_toggled` |
| Settings | Volume | `_on_music_volume_changed` |
| Settings | Back | `_on_settings_back_pressed` |
| Leaderboard | Back | `_on_leaderboard_back_pressed` |

The three gameplay request signals are connected in `scripts/game.gd`: `_start_selected_level`, `_restart_from_ui`, `_return_to_level_select`. `_on_door_reached` records the original real-door completion, unlocks the next level, and preserves the original automatic advance.

## Progress and settings
A player enters a local name on Home, then Start. Same exact name selects the same profile. New names begin with Level 1 unlocked. Progress and settings persist in `user://demonio_ui_profiles_v1.cfg`. Leaderboard is local only (same device, not an online account system). Score per completed level = max(100, 1000 - 50*(deaths + manual restarts) - 2*floor(active seconds)); death animations and pauses do not add time. Total score sums the best score per level, not repeat clears. Leaving the level abandons that attempt; selecting again begins a new attempt. Audio controls affect newly included original synthesized background music and click/death/clear effects; the input ZIP had no audio files.

## Scope / modified original files
- `scripts/game.gd`: startup menu instead of automatic Level 1, UI signal integration, progress recording, restart/back lifecycle and HUD cleanup. Original `_load_level` uses the same level data, builder, background color, player and door.
- `scripts/traps/ceiling_surprise_controller.gd`, `falling_from_above_controller.gd`, `reverse_blocks_controller.gd`, `trampoline_controller.gd`: only added `false` to existing `create_timer` calls so those timers freeze while paused. Existing durations, positions and mechanics are unchanged.
- New files: `scripts/ui/demonio_ui.gd`, four WAV files in `assets/ui`, this guide, and `docs/UI_BUTTON_CODE.gd.txt` (documentation copy of button callbacks).
- All other original non-cache files, including project.godot, all scenes, levels.gd, level_builder.gd, character scripts, art, addons and editor settings, are byte-for-byte preserved. `.godot/` generated cache is omitted from the full ZIP; Godot regenerates it.

## Testing status
Source and ZIP integrity checked only; no Godot runtime is installed in the packaging environment. Existing project bugs and all level gameplay still require actual playtesting. No guarantee of compilation or runtime correctness is made.

Suggested order: F5 -> Home -> enter new name -> Start (only first level enabled) -> play Level 1 -> pause and verify the world freezes -> Resume -> Restart -> clear Level 1 -> Back -> confirm Level 2 unlock -> Settings toggle both buses and slider -> Leaderboard -> close and reopen -> verify persistence. Try a second player name. Test pause during timed traps in Levels 3, 9 and 10 and verify unchanged level layouts. Complete all 12 only after the initial tests pass.
