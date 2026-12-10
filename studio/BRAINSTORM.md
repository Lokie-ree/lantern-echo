# Prototype 2: brainstorm notes

Open ideas, not decisions. Randall's calls go in `DECISIONS.md`.

## 2026-12-09, sitting 1

**What Randall said**
- First lean: direction A (can a small place stay curious after you've explored it?), with the strange creature from C moved into it.
- Students rarely pick up a pencil in math unless the incentive is something they care about.
- The creature-trust idea seems "a little too simple and stagnant" for his students. They're very competitive, mostly play competitive sports games, and bonded over Among Us, so they like a good mystery.
- They mostly play on separate devices, but partner up on one console for competitive sports games.

**Ideas so far (Claude's proposals)**
1. *The wary creature:* earn a shy creature's trust over several visits, and it remembers you. Variants: it copies you, or it needs something. Weak spot: nobody is on the other side, so there's no opponent and nothing to brag about.
2. *The fake in the crowd (current front-runner, not approved):* about 20 identical creatures, one of them a fake that removes the others over time. Walk among them, ring a bell to test reactions (limited uses), then accuse. Score is a streak of fakes caught. Solo first, with a second player taking over the fake as the Phase 4 twist.

**Where we stopped**
- Randall could see his most competitive student checking out of idea 2, though he said that might be him playing the worst case in his head.
- Claude's proposed fix, not yet answered: accusing the fake makes it run, and you chase it through the crowd before it blends back in. The mystery finds it, and skill finishes it. The evidence for skill is the student who beat Randall's 3:01 Lantern Drift run with a 1:44.
- Optional tests before any code: play it live in class (everyone freezes on a clap, the fake freezes a beat late), or ask a competitive student, "What's a game you lost and instantly wanted to play again, and why?"
- **Pick up here:** does the chase fix it, or do we go a different way?

**Later the same night: Randall brought an outside take**
- It frames the Question as speedrunning vs. mystery, with three directions: (1) mystery lives in creature behavior, which racers later exploit; (2) curiosity unlocks faster shortcuts; (3) pick one lane, either a ghost race or a curiosity diorama.
- It also suggests a web export test on day one, no menus (a hub room with doors, or stages that auto-advance), and one new wrinkle per stage.
- Claude's recommendation, waiting on Randall: direction 1 replaces idea 2 as front-runner. Add the ghost of your own best run as the one twist, and a creature that reacts differently from its lookalikes in the last stage. Do the web test first, auto-advance the stages, and use one wrinkle per stage.
- Draft Question, not approved: "Can learning how creatures think make a short run worth racing again and again?"
- Unproven: saves, controllers, and itch.io access on the school's Chromebooks.
- Randall then shared a second outside review of direction 1. Its points are folded into the draft `GAME_BRIEF.md`, with one difference: the liar is parked rather than randomized, because a random liar makes some runs luckier than others.
- **Pick up here instead:** Randall reads the draft brief. The open call is the catch rule. Students may mostly play on phones at home (Randall, 2026-12-09), so touch controls are in the draft.

**How idea 2 would use the Foundation four**
- Scene instancing: the crowd · State machine: each creature · Autoload: score between rounds · Save and load: best streak

**Open questions**
- What gives the fake away? Too obvious is boring, and too subtle is guessing.
- What is the new Question? Idea 2 moves away from "a small place that stays curious".
