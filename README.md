# Lantern Echo

A tiny 2D racing puzzle made in **Godot 4.7.2** over eight days in December 2026. It's a loose sequel to [Lantern Drift](https://github.com/Lokie-ree/lantern-drift).

**[Play it in your browser](https://lantern-echo.vercel.app)** on a phone, a computer, or with a controller.

Race a small light through three dark rooms guarded by strange creatures. You can't fight them, but you can **call**, and each kind reacts in its own way. Learn how they think, bait them out of your way, and go again faster. Your fastest run comes back as a ghost to chase.

- **Stage 1:** Seekers come **to** your call.
- **Stage 2:** Shy Ones dart **away** from it.
- **Stage 3:** both at once.

**The challenge:** beat **11.80 seconds**, the class record from the first playtest.

## Controls
| Action | Touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Move | Drag on the left half | WASD or arrow keys | Left stick or D-pad |
| Call / go again | Tap the right half | Enter or Space | A / Cross |
| Restart the run | The icon in the top right corner | R | Start / Options |
| Clear your best time (end screen) | Hold the best time for 3 seconds | Hold Backspace | Hold Y / Triangle |

Your best time and ghost are saved in your own browser. The game doesn't send them anywhere.

## Open it in Godot
1. **Download Godot 4.7.2** (free) from [godotengine.org](https://godotengine.org/download).
2. **Get this project:** click the green **Code** button above, then **Download ZIP**, and unzip it.
3. **Open it:** in Godot's Project Manager, click **Import**, pick the `project.godot` file, then press **F5** to play.

## How it was made
This was built studio-style. Randall was the **director** who made every creative call, and Claude (an AI) did the building in three roles: producer, designer, and builder. High school students playtested it. The whole process is in the repo, so you can read *why* the game is the way it is, not just *how*:

| File | What's in it |
| --- | --- |
| `GAME_BRIEF.md` | The design: the question the game tries to answer, its pillars, the features, and the ideas saved for later |
| `studio/DECISIONS.md` | Every decision, with the date and the reason |
| `studio/PHASE.md` | What was built in each phase, and what happened when students played it |
| `studio/WHAT_I_LEARNED.md` | What went right and wrong, plus the Godot concepts used, compared to Roblox, React, and Python |
| `CLAUDE.md` | The rules the AI builder followed |

## Reading the code
Everything is in `scripts/`. A good order for a beginner:
1. `player.gd`: movement, the call, and getting caught.
2. `creature.gd`: how a creature thinks, as a state machine.
3. `run.gd`: the clock and the save file, in a script that outlives every room.
4. `room.gd`: moving between stages, and the end screen.
5. `stage_path.gd` and `ghost.gd`: recording a run and playing it back.
6. `touch_controls.gd`: turning fingers into the same actions as keys and buttons.
7. `tone.gd`: every sound, generated with math (there are no sound files).

There's no art. Every shape is drawn in code with `_draw()`, and the tuning numbers are `@export`s you can change in Godot's Inspector. Try giving the call a longer reach, or making the Seekers faster, and see what happens.

## License
[MIT](LICENSE). You can read, copy, change, and reuse this code, including in your own games. Just keep the license notice.

Made with [Godot Engine](https://godotengine.org), which has its own [MIT license](https://godotengine.org/license). The `web/` folder contains Godot's web player.
