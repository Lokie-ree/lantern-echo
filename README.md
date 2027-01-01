# Lantern Echo

A tiny 2D racing puzzle made in **Godot 4.7.2** over eight days in December 2026. Race a small light through three dark rooms guarded by strange creatures. You can't fight them, but you can **call**.

**[Play it in your browser](https://lantern-echo.vercel.app)** on a computer, phone or tablet. There's nothing to install. On a phone, it's best from your home screen, where it opens without the browser's bars: open the browser's menu, choose Add to Home Screen, and start it from the orange creature's icon. On an iPhone that copy keeps its own best time and ghost, so add it before you chase times.

On an iPhone, open the link in Safari, tap the menu beside the address (three lines, or three dots on older versions), then Share, then Add to Home Screen. You may need to tap View More or scroll to see it. If there's a Share button on the screen already, start there.

**New here?** Pick what brought you:
- **I want to play.** Use the link above, then see [Controls](#controls) and [Your best and your ghost](#your-best-and-your-ghost).
- **I'm learning Godot.** [Run it yourself](#run-it-yourself) and make a small first change, then [learn from the code](#learn-from-the-code).
- **I want to build on it.** Start with [Run it yourself](#run-it-yourself), then read [CLAUDE.md](CLAUDE.md) for the code conventions, the checks, and how to rebuild the web version in `web/`.
- **I want to see how a game gets made.** Go to [How it's made](#how-its-made).

| Something is asleep in the doorway | So you call |
| --- | --- |
| ![A small light in a dark room, with two orange creatures asleep in the doorways](docs/asleep.png) | ![A ring spreads from the light, and the nearest creature wakes up and leans toward it](docs/called.png) |

One run is three rooms in a row. Each kind of creature reacts to your call in its own way. Learn how they think, bait them out of your way, and go again faster. Getting caught costs you time, but it never ends your run.

The game has no tutorial, so this page won't give away the creatures you haven't met or the fast way through. If you want spoilers, they're all in the [Game Brief](GAME_BRIEF.md).

## Controls
| | Touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Move | Drag on the left half | WASD or arrow keys | Left stick or D-pad |
| Call / go again | Tap the right half | Enter or Space | A / Cross |
| Restart the run | Top right corner | R | Start / Options |
| Clear your best time (end screen) | Hold the best time for 3 seconds | Hold Backspace | Hold Y / Triangle |

The clock waits for you: nothing moves until your first move or call. If you leave the page mid-run, it waits again.

## Your best and your ghost
- **The challenge:** beat **11.80 seconds**, the class record from the first playtest.
- **Your fastest run comes back as a ghost,** the violet light in the picture above. Beat it to the last exit and you've beaten that run.
- **Your best time and ghost are saved on your device.** The game doesn't send them anywhere.

## Where it stands
Finished. The three rooms are v1.0, from December 17, 2026. The home screen icon came after, and didn't change the rooms or the times.

## Run it yourself
1. Get [Godot 4.7.2](https://github.com/godotengine/godot/releases/tag/4.7.2-stable), the standard version. It's free, and the game doesn't use C#.
2. Download this repo (the green **Code** button, then **Download ZIP**) and unzip it, or clone it.
3. In Godot's Project Manager, choose **Import** and pick `project.godot`.
4. Press **F5** to play from the title. To start from a later room, open it from `scenes/` and press **F6**.

### Your first change
You can't break anything that matters: this is your own copy.
1. In Godot, open `scenes/pulse.tscn` (your call) and click the top node, **Pulse**.
2. In the Inspector on the right, change **Reach** from 320 to 640. Rest your mouse on any setting to see what it does.
3. Save, then press **F5**. Call without moving. The ring is twice as wide, and the first creature hears you from the start line.
4. Put it back to 320 when you're done.

There's math in that ring. You start at (140, 360) and the first creature sleeps at (730, 545). The distance formula puts it 618 pixels away, so a reach of 320 misses it and 640 doesn't.

## Learn from the code
**What happens when you press play:**
1. [scripts/title.gd](scripts/title.gd) waits for you to begin, then opens the first room.
2. [scripts/room.gd](scripts/room.gd) runs one room, and sends you to the next one when you reach the exit.
3. [scripts/player.gd](scripts/player.gd) moves you, and drops a copy of [scripts/pulse.gd](scripts/pulse.gd) when you call.
4. The pulse tells every creature in reach, and [scripts/creature.gd](scripts/creature.gd) decides what each one does about it.
5. [scripts/run.gd](scripts/run.gd) keeps the clock through all three rooms, and saves your best.
6. After the third room, `room.gd` shows the end screen.

There are no image or sound files from anywhere else: scripts draw every shape and make every sound. The comments explain Godot ideas as they come up, often by comparing them to React, Roblox or Python. If you want to see how one thing works:

| If you're curious about | Open |
| --- | --- |
| A creature that's always in one state: guarding, noticing, reacting or returning | [scripts/creature.gd](scripts/creature.gd) |
| One scene stamped out many times (instancing) | [scripts/pulse.gd](scripts/pulse.gd), then `_drop_call` in [scripts/player.gd](scripts/player.gd) |
| A script that outlives every room (an autoload) | [scripts/run.gd](scripts/run.gd) |
| Saving to a file and reading it back safely | `_save` and `_load` in [scripts/run.gd](scripts/run.gd) |
| Recording a run and playing it back | [scripts/stage_path.gd](scripts/stage_path.gd), then [scripts/ghost.gd](scripts/ghost.gd) |
| Turning fingers into the same actions as keys and buttons | [scripts/touch_controls.gd](scripts/touch_controls.gd) |
| A short scene made of timed steps (the new best moment) | `_play_new_best` in [scripts/room.gd](scripts/room.gd) |
| Making sounds out of numbers | [scripts/tone.gd](scripts/tone.gd) |
| Drawing a picture by asking every pixel how far it is from a circle | [tools/make_app_icon.gd](tools/make_app_icon.gd) |

## How it's made
Randall directs the game and makes every creative call. Claude, an AI, writes the code. High school students playtested it. The whole process is in this repo. Everything here but CLAUDE.md is full of spoilers, so play first:

| File | Open it to find out | Length |
| --- | --- | --- |
| [studio/WHAT_I_LEARNED.md](studio/WHAT_I_LEARNED.md) | What went right and wrong, and the Godot concepts used, compared to Roblox, React and Python | Medium |
| [GAME_BRIEF.md](GAME_BRIEF.md) | The question the game tries to answer, and the design behind it | Long |
| [studio/PHASE.md](studio/PHASE.md) | What was built in each phase, and what happened when students played | Long |
| [studio/DECISIONS.md](studio/DECISIONS.md) | Why something is the way it is: every decision, with its reason | Long, newest first |
| [studio/BRAINSTORM.md](studio/BRAINSTORM.md) | The ideas that came before the design | Short |
| [CLAUDE.md](CLAUDE.md) | The rules Claude follows, and the checks to run after a change | Medium |

Lantern Echo is the second of a trilogy, after [Lantern Drift](https://github.com/Lokie-ree/lantern-drift) and before [Lantern Leap](https://github.com/Lokie-ree/lantern-leap).

## License
[MIT](LICENSE). You can read, copy, change, and reuse this code, including in your own games. Just keep the license notice.

Made with [Godot Engine](https://godotengine.org), which has its own [MIT license](https://godotengine.org/license). The `web/` folder contains Godot's web player.
