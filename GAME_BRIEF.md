# Prototype 2 (placeholder name): Game Brief

**Phase 1 draft 2, 2026-12-10. Ready for Randall's approval. Nothing is locked until he gives it.**

## Question this prototype answers
Can learning how creatures think make a short run worth racing again and again?

## Learning goal (Godot)
The Foundation four *(Randall, 2026-12-09)*, and the job each one has here:
1. **Scene instancing** (build a thing once, stamp out copies): creatures, and the calls you drop.
2. **Autoloads** (one script that survives scene changes): the run clock and restart.
3. **State machines** (exactly one named state at a time): how a creature thinks.
4. **Save and load** (write to disk, read it back): your best time and its ghost.

Custom Resources and menus built with Containers and Themes wait for prototype 3.

## One-line pitch
Race through three dark rooms guarded by strange creatures. You can't fight them, but once you learn how they think, you can bait them out of your way.

## Core loop
1. **Watch** a creature to see what it's doing.
2. **Call:** drop a call where you're standing. Creatures react to it.
3. **Slip past** while they're busy.
4. **Finish, see your time, and go again faster.**

## Win and lose
- **Win:** reach the end of stage 3. Everyone who keeps going gets there.
- **Lose the race:** miss your best time, or a classmate's. There's no fail state and no time limit, so a first run can be slow and curious without being punished. (This replaces the studio rule that a core slice needs a way to lose.)
- **A creature catches you:** it shoves you back and stuns you briefly. It costs time, adds to your catch count, and the run goes on.
- **Restart:** one button restarts the whole run, never a single stage.

## Who plays, and on what
From Randall, 2026-12-09: school Chromebooks are likely locked down, and he can't ask for a game to be whitelisted. A handful of students have Windows laptops. Students may end up playing at home on mobile devices and bringing him feedback the next day. Most have iPhones, and Randall tests on Android.

- **Phone first,** in the browser, **landscape only.** iPhone browsers won't let a web page force the rotation, so a phone held upright shows a "turn your phone" picture.
- **Keyboard and controller** for Randall's PC and the Windows laptops.
- **An Android pass doesn't prove it works on an iPhone,** so every build students get is checked on a borrowed iPhone first.
- **Two kinds of feedback:** a few students watched in person, plus phone players texting their finish screen and where they got stuck.

### Controls
| Action | Touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Move | Drag anywhere on the left half (the stick appears under your thumb) | WASD, arrow keys | Left stick, D-pad |
| Call / go again | Tap the right half | Enter, Space | A / Cross |
| Restart the run | Small target in a top corner, away from both thumbs | To assign | To assign |
| Wipe the save (finish screen only) | Hold the best time for 3 seconds | Hold it with the mouse | To assign |

The run clock sits at the top center.

## Design pillars
1. **The mystery is in behavior, not the map.** Knowing the rooms should never be enough.
2. **Every creature state is readable on a phone with the sound off.** Shape, color, posture, or a light ring carries it. Sound only backs it up.
3. **Creatures play fair.** The same situation always gets the same reaction, so a fast run is skill and never luck.
4. **Learn it from one safe encounter, with no text.**
5. **One new wrinkle per stage, and each stage is harder than the last.**

## Stages
| Stage | Creature | What it teaches |
| --- | --- | --- |
| 1 | **The Seeker:** a warm amber circle that leans in and moves **toward** your call | Lure it out of the way |
| 2 | **The Shy One:** a cool cyan diamond that darts **away** from your call | Herd it, by choosing where you stand |
| 3 | **Both in one room** | One call can pull the Seeker and push the Shy One, splitting a lane open |

Both are **one creature scene** with one state machine. An `@export` trait picks toward or away, and sets the shape and color.

## Features (7 or fewer, locked when the brief is approved)
1. Movement and a call you drop, on touch, keyboard, and controller
2. One creature scene with a state machine, clear visual states, and a Seeker / Shy One trait
3. Three stages that flow into each other, with one wrinkle each
4. Run clock that starts on your first input, with a whole-run restart on every input type
5. The catch rule: shove, stun, and a catch count
6. Best time saved, and a finish screen made to be screenshotted: big final time, `NEW BEST` tag, catch count, go again, and the save wipe
7. **The twist (Phase 4):** a ghost of your best run. It's visual only, records position about 10 times a second, and never touches anything

That's all seven. Anything new goes to the parking lot.

## Build order
1. **Web test first,** before any game code. A throwaway page with a moving square, a sound, and one saved number, using the single-threaded export.
   - **Put the same build in two places:** itch.io and a plain static page. A borrowed iPhone is hard to come by, so one 10-minute session should answer both. Saves inside itch.io's embedded page may not last on an iPhone. If they don't, the static page becomes the home for the game.
   - **Try it on** an iPhone, Randall's Android, and his PC.
   - **Pass means** it runs smoothly for 10 minutes with sound, touch and controller work after the first tap or click, landscape fits the screen, and the saved number survives closing the browser.
2. One creature (the Seeker) in one room. If baiting it isn't fun, stop and rethink.
3. The Shy One, stage 3, then the clock, best time, and finish screen.
4. The ghost, only after the Phase 3 gate.

## Still open, to settle by building
- **Why a creature is dangerous when you haven't called.** Simplest version: it guards a doorway, and touching it counts as a catch. Try that in step 2.
- **Whether the stage 3 split works.** Calls drop where you stand, so you have to get between the two creatures first. Try it with plain shapes before drawing the room.

## Keep
What Randall loves as built, never changed without asking. Add the values behind each line.

## Avoid
- Guessing: a creature whose reaction looks random
- A secret that's spoiled once one student shares it
- Fixed on-screen D-pads: a thumbstick that appears where you touch is more forgiving on glass

## Out of scope
- Custom Resources, and menus built with Containers and Themes (prototype 3)
- Title screen, level select, and hub room
- Online leaderboard
- Portrait mode
- Imported art, music, pickups, and custom transitions between stages
- The liar (see the parking lot)

## Parking lot
New ideas during a locked phase go here with a date. Reviewed only at the next Brief phase.
- 2026-12-09: **The liar**, a creature that looks like the others but reacts differently. If it's always the same one, one student spoils it. If it's random, some runs are luckier than others, which breaks a fair race.
- 2026-12-09: **The fake in the crowd**, with a second player as the fake. Notes are in `studio/BRAINSTORM.md`.
- 2026-12-09: **Hidden shortcuts** that curious players find. Easily spoiled.

Carried over from Lantern Drift:
- **Curiosity, competition, and difficulty order** are in this brief.
- **Web build** is step 1 of the build order.
