# Lantern Echo: what I learned

> **Draft.** Facts drafted by Claude on 2026-12-16 from `GAME_BRIEF.md`, `DECISIONS.md`, `PHASE.md`, the scripts, and PRs 1–16. The four **My take** lines are for Randall's own words.

## The prototype in one paragraph
Lantern Echo is a tiny 2D race made in Godot 4.7.2 over eight days (2026-12-09 to 12-16), and a loose sequel to Lantern Drift. You race a small light through three dark rooms guarded by creatures you can't fight. You can call, though: Seekers come to a call and Shy Ones run from it, so you learn how they think and bait them out of your way. Your fastest run comes back as a ghost to chase. It plays on touch, keyboard, and controller, in the browser.

## Did it answer the Question?
*Can learning how creatures think make a short run worth racing again and again?*

**Yes, by the Brief's own test.** It asked for 3 of 5 students to start another run without being asked. On 2026-12-14, at least 10 students played, most of them more than 3 runs, and I stopped them at run #250 on my PC. Three of them kept a leaderboard on the whiteboard and traded the record 23 times, from 15.12 down to 11.80.

Two things to weigh:
- Once students had solved the creatures, the race moved to tight turns and path choice. So learning how creatures think got them in, and movement may be what kept them there.
- That was before the ghost. Students haven't raced it yet.

**My take (1):**

## What went right
- **Lantern Drift's lessons got used.** This time there was a baseline playtest before the twist, every tune round was counted and capped at 2, the Brief was approved before the game was built, and all three rooms were designed together.
- **I stopped a weak design early.** On 2026-12-12 I didn't pass stages 1 and 2, because "a third or fourth grader could easily reason through" them. Designing backwards from stage 3 fixed it: "It feels a lot better."
- **Making a catch cost more kept the puzzle honest.** Players could bully through until a catch sent them back the way they came.
- **Measuring beat guessing on touch.** Touch felt "slower and less precise". A half push gave only 38% speed, so full speed now comes at half the drag: "much better to both me and other students."
- **The ghost works on me.** On 2026-12-15 I was "honestly not sure yet". A day later I "found myself chasing the ghost and eventually it got very cognitively demanding to beat my own run."

**My take (2), my favorite moment:**

## What went wrong, and what I'd do differently
- **The first rooms had one answer that worked everywhere:** walk up and call. *Next time: before building a room, check that the obvious first move isn't the best one.*
- **The run-length target missed.** I wanted a strong run to last a bit over 30 seconds, and the best were about 12. It turned out fine, because rematches filled the time. *Next time: aim for how long a session lasts, not only one run.*
- **iPhone sound took three test builds.** The phone was muting the page, and my second test had removed the one line that fixed it. *Next time: change one thing per test.*
- **Two open PRs collided** over the built web files (PRs 8 to 10). *Next time: one game PR at a time.*
- **A rule in the Brief went untested until the last phase.** Locking the phone was meant to never ruin a time, and it did until PR 16. *Next time: try each Brief rule on a real phone in the phase that builds it.*
- **The ghost's student playtest never happened,** because the break got in the way. *Next time: ask who can playtest, and when, while writing the Brief.*

**My take (3), and what I'd keep exactly the same:**

## Godot concepts I used (with a Roblox / React / Python comparison)
The first four are the ones this prototype was built to teach.

| Godot | What it did here | Comparison |
| --- | --- | --- |
| **Scene instancing** (`instantiate()`) | One creature scene makes every Seeker and Shy One, and one pulse scene makes every call | Cloning a Model / one component with different props |
| **Autoloads** | `Run` (clock, catches, best), `Sfx` (every sound), and `Touch` (fingers into actions) stay alive while rooms come and go | A ModuleScript everyone requires / React context at the top of the app |
| **State machines** (`enum` + `match`) | A creature is always guarding, noticing, reacting, or returning. A run is waiting, running, held, or finished | One `status` value instead of a pile of true/false flags |
| **Save and load** (`FileAccess` + JSON) | Your best time, your run count, and the ghost's path survive closing the browser | DataStore / `json.dump` and `json.load` |
| **Versioned saves** | A room change that affects times clears old bests, so none of them are unfair | A schema version number |
| **Fixed steps** (`_physics_process`) | The clock and creatures count game steps, so every phone runs the same race | `RunService.Stepped` / a loop that counts turns, not seconds |
| **Groups** (`add_to_group`) | A call finds every creature in the room without a list | CollectionService tags |
| **RefCounted** | The ghost's path is plain data, not something in the room | A small class instance |
| **Tween as a sequence** | The new-record moment: count down, land, pop, reveal | A chain of `await`s |
| **JavaScriptBridge** | Hears the browser say the page was hidden, so the run freezes | `addEventListener` in a `useEffect` |

**Could I teach it without notes?** Mark each one *yes*, *almost*, or *fuzzy*: scene instancing / autoloads / state machines / save and load

## For prototype 3
Already waiting from this Brief: custom Resources, and menus built with Containers and Themes. Parked ideas are in `GAME_BRIEF.md` → Parking lot, including a dash, a shared-device leaderboard, and the liar.

**My take (4), what I want to learn next:**
