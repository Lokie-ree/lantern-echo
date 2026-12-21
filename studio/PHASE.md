# Lantern Echo: current phase

**Phase:** 5 of 5, Finish. Started 2026-12-16
**Sittings used:** 2 of about 3
**Gate to pass:** the done checklist at the bottom of this page. **Every box checked 2026-12-17: prototype complete.**
**Rule:** wrap up, don't add. New ideas go to the parking lot in `GAME_BRIEF.md`.
**PC remote setup:** works, checked 2026-12-21 (work on the PC, started from a Claude project).

## Baseline to measure against (from the Phase 2 student playtest, 2026-12-14)
| Measure | Value |
| --- | --- |
| Student record (whiteboard) | **11.80 s**, traded 23 times from 15.12 |
| Touch, before the ghost (Randall, 2026-12-15) | "A little slower but not by much... all within 2 seconds total time". No exact times written down |
| Bot clever-line full run | 13.33 s |
| Bot clever line per stage (2026-12-12) | 4.55 s / 4.43 s / 4.28 s |
| Runs on Randall's PC | 250, stopped there |
| Movement | speed 420, acceleration 4200, braking 5200 |
| Call | reach 320, lasts 1.8 s |
| Creatures | notice 0.35 s, react 320, return 220, Shy One flees 260 |
| Save layout version | 3 |

Main finding: once students solved the puzzles, **movement lines** (tight turns, path choice) became the skill ceiling. The ~12 s run is fine, because rematches carry the session.

## Randall's answers about the 250-run playtest (2026-12-14, Phase 3 sitting 1)
- **Where time came from:** cutting corners, calling earlier, and calling from new spots to catch more creatures in one call
- **Corners:** players clipped corners "quite a few times". One student called the game "rage-baiting". One wanted an exploit or a speed burst
- **Devices:** almost all controller. Touch looked harder to control
- **Nobody** asked for momentum or said steering was too easy
- **Gaps:** fast players found all kinds of clever tricks, and no stage stalled them
- **Catches:** top players got caught less, but they rushed as the record dropped, and then got caught more by creatures and corners
- **A catch** got a groan, and then another try
- **Attention** went to the finish screen and new records. Watching each other's runs gave "aha" moments. The hype came mostly from the students and the whiteboard
- **Sound:** nobody was annoyed by it
- **Turn-taking:** it started at 5 tries each, then became "play until you beat the record, then hand it over", for about 90 minutes

### Follow-up from the three record traders (2026-12-14)
- **Snags:** "overwhelmingly" their own fault, not the wall's or the creature's. So corners and catches read as fair, and corner forgiveness isn't needed
- **New record:** they looked at the screen first, then the whiteboard. So the new-record moment on screen is worth juicing
- **Touch:** none of them has played much on a phone yet, so touch tuning waits for touch feedback

## This phase's list
Proposed in the Phase 4 closing meeting, 2026-12-16. The title and end screens stay as they are: Randall counts the end screen among the things this prototype improved.
- [x] Check the game against the Brief on touch, keyboard, and controller, including whether leaving the page pauses a run. Fix only what's broken
  - Scripted 2026-12-16 in desktop Chrome with simulated devices: nothing broken, so no fix PR. Title, frozen start, move, call, restart, finish, save wipe, and go again worked on touch and controller. Keyboard did the same, and its wipe (holding Backspace) was run on 2026-12-17. The finishes used a throwaway copy with the creatures removed and the player placed by each exit
  - Leaving the page pauses the run. Switching tabs for 8 s mid-run added about 0.6 s to the clock, from the moments around the switch. Turning the phone upright pauses it too
  - The run keeps going if the page is still visible behind another window, and it resumes at once when you come back, with no countdown
  - The live site serves the same `index.pck` as this repo
  - Randall on his phone, 2026-12-16, locking it mid-run: the clock "picks up at about where it stopped but not exactly", and the browser drops out of full screen, so "clicking back in wastes some time". That breaks the Brief's rule that a locked screen doesn't ruin a time. Approved and built 2026-12-16: the run stays frozen on return until the next move or call, and a tap that brings back full screen does nothing else
    - Scripted in desktop Chrome with simulated devices: the clock and creatures stayed frozen on return with a key held down, and a key, the stick, or a drag picked the run up. The first tap brought back full screen without calling. With full screen unavailable (as on an iPhone), the first drag moved. Restart works while frozen. Merged by Randall 2026-12-16 (PR 16): "Smooth work!"
  - A real controller works in the browser (Randall, on his phone, 2026-12-16)
  - The ghost, same session: he "found myself chasing the ghost and eventually it got very cognitively demanding to beat my own run, which is what I think we were going for"
- [x] Fill in the done checklist: the Question's answer, the Keep list, and Randall's "what I learned" note
- [x] Tag v1.0

## Phase 4 list (passed 2026-12-16)
- [x] **Step 1: race a ghost, without saving it.** Your fastest run since the game was opened replays as a faint violet light, on one clock for the whole run. Approved and built 2026-12-15 (PR 13)
  - Scripted runs with the creatures cleared out of the way (they only test the ghost, so their times don't compare with the baseline): an 11.58 s run with one catch, then 9.83 s racing it, then 10.67 s racing the 9.83. The ghost walked in late when the bot was ahead and left early when it was behind, and the slower run didn't replace it. Clearing the best time also cleared the ghost
  - The ghost stayed within about 5 px of the real run while moving, and within 37 px during a catch's fast shove
  - Randall played it 2026-12-15. Does chasing it make him want another run? "I'm honestly not sure yet". It's visible and "not distracting". He suspects that falling behind it "will push them competitively" (students). Not a pass yet
  - The student session planned for 2026-12-16 didn't happen: the day was too busy, and the holiday break is close
- [x] **Step 2: save the ghost.** Approved and built 2026-12-16 (PR 14), because saving a ghost is part of the Brief's learning goal
  - Randall tested it 2026-12-16 in Godot and on his phone. The ghost came back after he closed and reopened the game in the browser. It's "a nice touch that may be a strategic tool for those trying to beat their own scores", and the touch controls "feel really nice compared to where we were"
  - Old bests like the 11.80 stay, but they were never recorded. Until one is beaten, the ghost is the fastest run that was recorded
  - Scripted launches in a throwaway copy: the ghost came back after reopening and stayed within about 5 px of an identical run. A slower run didn't replace it, and a faster one did. An old save kept its best and run count. Damaged ghost data and another room layout gave no ghost and no errors. The wipe cleared it for good. The save file is about 1.5 KB
- [x] A short Designer, Producer, and Builder meeting before closing the phase, 2026-12-16. Randall: nothing more is needed to get students to start a run ("most of them couldn't put it down"), and "the disciplined move would be to wrap this one up"
- [x] Student playtest with the ghost, 2026-12-17, after the phase closed: "students loved the ghost". One said he would've requested it to keep things fresh and competitive. They also played more Lantern Drift

## Phase 3 list (passed 2026-12-15)
Each target gets 2 tune rounds, then keep, cut, or park.
- [x] **The new-record beat** (juice, no change to run times). Built 2026-12-14: on a new best, the final time pops in at 1.25x and settles over 0.35 s, a warm flash fades over 0.6 s, a longer six-note rising tune plays instead of the finish tune, the tag reads "NEW BEST  -0.20" with the margin, and the old best shows below, struck through ("was 12.03"). Scripted checks: beating 12.03 with 11.83, a first-ever run (no margin, no struck line), and a slower run (plain "Best")
  - Round 1, Randall played it 2026-12-14: "a brief flash and a different tune". He wants "a little more". He didn't notice the pop. Yes to a longer moment, maybe to watching it happen step by step, a sparklier tune (not heavier), no need to scale with the margin, and no favorite reference game
  - Round 2 proposed: a ~1.5 s sequence (old best shows, the clock counts down to the new time with sparkly ticks, a 1.5x pop and flash, then NEW BEST, the margin, and the strike), and "Go again" waits for it. Randall said go, 2026-12-15
  - Round 2 built 2026-12-15: the old best shows for 0.15 s, the clock counts down to the new time over 0.7 s (easing out) with a high tick every 0.05 s, then the time lands with a 1.5x pop over 0.45 s, the flash, and a new tune an octave higher with an echo tail. After 0.25 s, NEW BEST and the margin pop in, and the struck old best appears. "Go again" shows after about 1.4 s. A first-ever run skips the countdown. Scripted with screenshots at 0.1, 0.45, 0.95, 1.2 and 1.8 s
  - **Keep** (Randall, 2026-12-15). Students "barely noticed it and were rushing to get back to their next run", so it's a nice-to-have
- [x] **The touch stick** (PRs 9 and 11). Randall on his Android, 2026-12-14: it stops fine and can creep, but he loses the knob with his eyes on the room, turning around is slow, and it's "a little loose" next to the controller's fine precision. Built a follow stick: past the edge, the center slides along behind the thumb. Scripted drag: 200 px right, then back 100 px reads -0.06 (starting left) instead of full right. Diagonals already reach full speed
  - Round 1 playtest, 2026-12-15: students noticed the same thing as Randall. Touch movement "feels slower and less precise" than a controller. Randall thinks touch may just have these disadvantages
  - Measured 2026-12-15 (scripted): at a full push, touch is about as quick as a key (turn-around 0.22 s against 0.20 s, with an assumed thumb speed of 800 px/s). A half push (40 of 80 px) gives only 38% speed, and glass has no rim to tell you you're short of full. That may be the "slower"
  - Round 2 (the last), built 2026-12-15 after Randall's yes: `full_speed_at` 0.5, so full speed comes at half the drag (40 px). Scripted drags, old against new: a 40 px push gives 100% speed instead of 38%, a 20 px push 38% instead of 6%, and a full reverse takes 120 px of thumb travel instead of 160. Setting it to 1.0 brings the round 1 stick back
  - **Keep** (Randall, 2026-12-15). Asked whether it feels faster without feeling twitchy: "Yes, it feels much better to both me and other students who felt the same thing"
- Left alone, from the playtest answers: corners and collision (snags felt fair) and gap timing (no stage stalled anyone)

## Phase 2 list (passed 2026-12-14)
- [x] Step 2: one Seeker in one room, with a plain title screen and a bare run clock. Built 2026-12-11 and passes scripted runs on touch, keyboard, and controller input
  - Scripted runs of the room: 3.2 s calling in stride, 4.8 s playing it safe, caught when calling late
  - Randall played it on his PC 2026-12-11: the controller works, and the sounds "feel really good"
- [x] Check-in: is baiting the Seeker fun? If it feels flat, stop and rethink. Answered by the baseline playtest below
  - Randall, 2026-12-11: "too simple right now to judge", but played at least 8 times on impulse and thinks that impulse may be safe to trust. Ask again once step 3 is playable
- [x] iPhone sound check: **pass** in the student playtest, 2026-12-14 (sound worked on an iPhone)
- [ ] Step 3, split into three PRs (Randall, 2026-12-11):
  - [ ] 3a: the Shy One and stage 2
    - First layout, 2026-12-11: Randall played it. The feel is right, but it was too easy: walking up and calling worked, so it was "all about the race and little about strategy"
    - Corridor layout, 2026-12-11: the Shy One guards a T-junction. Calling from behind pushes it down the tunnel ahead of you. Calling from the side pocket below pushes it up into a dead-end alcove. Scripted stage 2 times: pocket route 4.42 s with no catches, walking up and calling 5.55 s with 2 catches. Waiting on Randall's playtest
    - Playtest of stage 1, 2026-12-11: two first-time players both took 30+ seconds. The first time the Seeker opened its eye, it startled them
    - PR 3 merged 2026-12-12 (Randall wanted to test on his phone). On 2026-12-12 Randall didn't pass stages 1 and 2: they were too easy to reason through. That called for a design pass
  - [ ] Chain rooms, all three stages rough, built 2026-12-12 from the skill ladder (see DECISIONS.md). Bot times for each stage, with no catches unless noted:
    - Stage 1, two doors and one call: brave clever line 4.55 s. Cautious clever line loses the race home and gets blocked. Safe two-call line 7.93 s (1 catch, bot dodge). Naive call in front of A 4.95 s with 1 catch, because a catch is cheap
    - Stage 2, the herd: clever deep-pocket call 4.43 s. The pocket-mouth call, calling from behind, and the bot's two-call try all ended up blocked
    - Stage 3, the squeeze: clever pocket call (reaches all three creatures) 4.28 s. Straight at the gap and calling from up-left both ended up blocked
    - Finding: an expert run is about 13 to 14 s, under the 30+ s target, and expert seconds are flat across stages. Difficulty shows in tries and catches more than in seconds
    - Randall played it on mobile 2026-12-12 (merged as PR 4): first run 36 s, second run 24 s. "It feels a lot better"
  - [x] Catches send you back through the puzzle (PR 5, merged by Randall 2026-12-12). Bot: the smart lines didn't change, and mashing through no longer clears any stage
  - [ ] Best time saved to disk, and the end screen. Built 2026-12-14: the save holds best time, run count, and layout version. The end screen shows time, NEW BEST or best, catches, run number, and input used. The title shows your best. Two bot launches in a row read the save back correctly, and an old-layout best was cleared while the run count was kept. Waiting on Randall's playtest
  - [ ] Save wipe, built 2026-12-14: hold the best time (touch or mouse), Y / Triangle, or Backspace for 3 seconds. It clears the best and keeps the run count. Scripted holds: a touch or click on the best time wipes it, a touch or click elsewhere doesn't, and a controller hold wipes it. Waiting on Randall's playtest
- [x] Baseline student playtest before Phase 3, 2026-12-14 (students' own phones, plus Randall's PC with a controller)
  - At least 10 students tried it. Most played more than 3 runs, and Randall stopped them at **run #250** on his PC. The Brief's Question (3 of 5 start another run unasked) is a clear yes for this build
  - They worked it out over time, and then it became a race to shave fractions of a second. The most frequent players took tighter turns and noticed that their path mattered even after the creatures were cleared
  - Students kept their own leaderboard on the whiteboard. Three of them traded the record 23 times, from 15.12 down to **11.80**. For comparison, my bot's clever-line run is 13.33
  - Some kept going to win back a beaten best, so the best wasn't wiped between students
  - Sound worked on an iPhone

## Passed gates
- Phase 1, Brief: approved by Randall on 2026-12-11
- **Phase 2, Core slice: passed by Randall on 2026-12-14**, after the baseline student playtest. "A mix of fun, competitiveness, and addictiveness... the most convincing 'pass' we could've imagined." Next: Phase 3, tune and juice, with this playtest as the baseline
- **Phase 3, Tune and juice: passed by Randall on 2026-12-15**, in 2 sittings. Both targets used their 2 rounds and were kept: the new-record beat and the touch stick. Next: Phase 4, the ghost. Controller and keyboard movement, the rooms, and the creatures didn't change, so the baseline above (11.80 s) still holds for comparing. It was almost all controller play, so touch times have no baseline yet
- **Phase 4, One twist: closed by Randall on 2026-12-16**, in 2 sittings, on his own playtest and without the student playtest the gate asks for. The ghost is kept and saved to disk. Still unproven: whether the ghost itself makes anyone start another run. Next: Phase 5, Finish

## Web test (build step 1)
The page is https://phone-web-test.vercel.app, built from the `feature/web-test` branch.

| Where | Result |
| --- | --- |
| Randall's Android, plain site | **Pass** 2026-12-10: 10:09 running, 60 FPS, slowest frame 30 ms, saves lasted across 3 opens, sound worked, movement "smooth as butter" |
| Randall's Android, full screen and 2:1 view | **Pass** 2026-12-10: full screen on, the view fills nearly the whole screen, 72 FPS, slowest frame 16 ms, saves up to 7 opens |
| iPhone, plain site | **Pass, except sound** 2026-12-11 (Randall): touch works, movement is just as smooth, saves last after closing the browser. 60 FPS, slowest frame 23 ms. Full screen isn't offered by the browser, but the whole view fits. No sound, and the phone was not on silent. 10-minute run not reported yet |
| iPhone, sound test 1 | **Fail** 2026-12-11: the browser's own beeps play, but Godot's two players (sample and stream) are silent even though the sound system reports "running". Both players wait on AudioWorklet files, and blocking those files on the PC gives the same result. Not confirmed as the cause |
| iPhone, sound test 2 | **Fail, but it found the cause** 2026-12-11: nothing was heard, yet the page measured all four sounds at full level and the AudioWorklet files loaded. So the phone mutes the page, and the AudioWorklet theory was wrong. Test 1 was only audible around its "play on silent" step (`navigator.audioSession.type = 'playback'`), which test 2 had removed |
| iPhone, sound test 3 | Not tested yet. Always asks for `playback`. Check it with the first playable room, not by borrowing the phone again |
| Randall's Android, sound test 1 | **Pass** 2026-12-11: all four sounds heard |
| Controller in a browser | **Pass** 2026-12-16 (Randall, on his phone) |

## Tune rounds (2 per target, then keep / cut / park)
| Target | Rounds used | Status |
| --- | --- | --- |
| New-record beat (pop 1.25 over 0.35 s, flash 0.35 over 0.6 s, new-best tune -6 dB, struck best 30 px) | 2 of 2 | Round 1 played 2026-12-14: "a little more". Round 2 (countdown, 1.5x pop, sparkle tune) built and played 2026-12-15. **Keep** |
| Touch stick: follows the thumb past its edge (radius 80), full speed at half the drag | 2 of 2 | Round 1 (PR 9), students 2026-12-15: still "slower and less precise". Round 2 (PR 11) played 2026-12-15: "much better". **Keep** |

## Done checklist (whole prototype, checked in Finish)
- [x] The Question has a written answer, even if it's "no" (half yes: worth racing again, but not because of how creatures think. See `WHAT_I_LEARNED.md`)
- [x] Every Feature is built, or cut with a reason (all 7 built)
- [x] Godot headless check passes with no errors (2026-12-17, main after PR 16)
- [x] Everything works on keyboard and controller (and touch)
- [x] At least one round of student playtests, with notes (2026-12-14, and the ghost on 2026-12-17)
- [x] Keep list written, with the values behind it (`GAME_BRIEF.md` → Keep)
- [x] "What I learned" note: Godot concepts used, what to do differently (`WHAT_I_LEARNED.md`, with Randall's answers)
- [x] Merged to main and tagged v1.0 (2026-12-17, tag `v1.0` on PR 17's merge)
