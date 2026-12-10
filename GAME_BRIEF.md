# Prototype 2 (placeholder name): Game Brief

**Phase 1 draft, 2026-12-09. Nothing here is locked until Randall approves the whole brief.** Only the learning goal and controller support are his decisions so far. Everything else is a proposal.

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
2. **Call:** drop a call that pulls it somewhere else.
3. **Slip past** while it's busy.
4. **Finish, see your time, and go again faster.**

## Win and lose
- **Win:** reach the end of stage 3. You see your time next to your best.
- **A creature catches you:** it shoves you back and stuns you briefly. It costs time, but the run goes on.
- **Lose:** the run clock reaches its limit (an `@export` number, set by playtesting).
- **Restart:** one button restarts the whole run, never a single stage.

## Who plays, and on what
From Randall, 2026-12-09: school Chromebooks are likely locked down, and he can't ask for a game to be whitelisted. A handful of students have Windows laptops. Students may end up playing at home on mobile devices and bringing him feedback the next day.

Proposed plan:
- **Phone first, at home,** in the browser. Left thumb drags to move, right thumb taps to call.
- **Most students have iPhones, and Randall tests on Android** (Randall, 2026-12-09). An Android pass doesn't prove it works on an iPhone, so every build students get needs a check on a borrowed iPhone first.
- **Keyboard and controller** for Randall's PC and the Windows laptops.
- **Two kinds of feedback:** a few students watched in person, plus phone players reporting their time and where they got stuck.

## Design pillars
1. **The mystery is in behavior, not the map.** Knowing the rooms should never be enough.
2. **Every creature state is readable on a phone with the sound off.** Color, posture, or a light ring carries it. Sound only backs it up.
3. **Creatures play fair.** The same situation always gets the same reaction, so a fast run is skill and never luck.
4. **Learn it from one safe encounter, with no text.**
5. **One new wrinkle per stage, and each stage is harder than the last.**

## Stages
| Stage | What it teaches |
| --- | --- |
| 1 | One creature: a call pulls it away from the doorway |
| 2 | *To design:* one new creature behavior |
| 3 | Two creatures whose reactions overlap |

## Features (7 or fewer, locked when the brief is approved)
1. Movement and a call you can drop, on touch, keyboard, and controller
2. One creature with a state machine and clear visual states
3. Three stages that flow into each other, with one wrinkle each
4. Run clock that starts on your first input, with a whole-run restart
5. The catch rule (shove and stun) and the clock limit
6. Best time saved, a finish that shows this time against your best, one button to go again, and a hidden reset for shared devices
7. **The twist (Phase 4):** a ghost of your best run. It's visual only, records position about 10 times a second, and never touches anything

That's all seven. Anything new goes to the parking lot.

## Build order
1. **Web test first:** a moving square on itch.io, before any game code. Use the single-threaded export. Try it on an iPhone, Randall's Android, and his PC. Include a sound and leave it running for 10 minutes, because players have reported iPhone crashes and lost itch.io saves with past Godot web builds. Check that it loads and runs smoothly, that touch, keyboard, and controller all work once the frame is tapped or clicked, and that a save survives closing the browser. Godot's docs say saves inside an embedded page need third-party cookies allowed, so saving could fail there. If it does, try hosting the game on its own page.
2. One creature in one room. If baiting it isn't fun, stop and rethink.
3. The other stages, then the clock and best time.
4. The ghost, only after the Phase 3 gate.

## Keep
What Randall loves as built, never changed without asking. Add the values behind each line.

## Avoid
- Guessing: a creature whose reaction looks random
- A secret that's spoiled once one student shares it

## Out of scope
- Custom Resources, and menus built with Containers and Themes (prototype 3)
- Title screen, level select, and hub room
- Online leaderboard
- Imported art, music, pickups, and custom transitions between stages
- A fixed or random "liar" creature (see the parking lot)

## Parking lot
New ideas during a locked phase go here with a date. Reviewed only at the next Brief phase.
- 2026-12-09: **The liar**, a creature that looks like the others but reacts differently. If it's always the same one, one student spoils it. If it's random, some runs are luckier than others, which breaks a fair race.
- 2026-12-09: **The fake in the crowd**, with a second player as the fake. Notes are in `studio/BRAINSTORM.md`.
- 2026-12-09: **Hidden shortcuts** that curious players find. Easily spoiled.

Carried over from Lantern Drift:
- **Curiosity, competition, and difficulty order** are in this brief.
- **Web build on itch.io** is step 1 of the build order.
