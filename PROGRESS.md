# KAREN SIMULATOR

## Status

Phase 5 in progress. The first sandbox mission is playable in Godot 4.7.2.
The project targets Windows x86-64, Forward+, 1920 × 1080 with a 1280 × 720 initial window.

## Running

Import project.godot in Godot 4.7.2 and press F5. Select New Game.
Move with WASD, run with Shift, look with the mouse. Use E to interact, Q for social actions,
F to complain, R to call management, Tab for objectives and Escape to pause or close a menu.
Sensitivity is adjustable in Settings. For Windows export, install matching official export templates,
create the build directory and select the Windows Desktop preset.

## Completed

- Phase 1. CharacterBody3D movement, shoulder camera with spring arm, collision fixtures,
  automatic entrance, retail floor, aisles, products, staff area and parking.
- Phase 2. Grid navigation mesh, NavigationAgent3D customers, eight indexed queue slots,
  checkout service, queue progression and departure routes. Passing by has no social cost.
- Phase 3. Persistent offense flags, personality parameters, gestures, dialogue choices,
  cooldowns, escalating and decaying meters, manager travel and security response.
- Phase 4. Pickup, priority negotiation, normal service, purchase, exit, removal,
  six rankings including a partial skip, score summary, pause and restart.
- Phase 5. Procedural models and gestures, material variations, instanced stock,
  signage, menu and HUD, audio buses and synthesized scanner, steps, door, hum and reaction cues.

## Play checks

1. Walk inside and collect the item from the red stand on the right with E.
2. Ask a Friendly customer near the tail for a favor with Q and the first choice.
   Walk along the right side of the line, pay at 01 with E and return through the entrance.
3. On separate runs try F then the one-star review, R then meeting the manager at 01,
   or public drama followed by the identity and review choices beside the line.
4. For normal checkout press E beside a waiting customer and wait until the line clears.
   For defeat, escalate to 100 chaos and stay near security.
5. Restart from the result screen. Check the original eight customers and an empty inventory.

## Architecture and replacements

Game.gd assembles the market and cast. Register new locations and missions there and extend
the mission selector. OneItem.gd owns checkout-specific rules. Queue, Social and Audio
are separate systems. Edit resources/actions.json to tune the ordered choices.
Each entry contains text, cooldown seconds, gesture, chaos delta, power delta and attention delta.
NPC.gd contains personality defaults and state transitions. Replace Model.gd internals with
an imported humanoid and AnimationTree while keeping build, pose and animate. Use meters,
feet at the origin and local -Z forward. Replace Market.gd geometry behind its products
and slide interface and regenerate the navigation grid when fixture dimensions change.

## Validation

Run bash tests/run.sh with Godot 4.7.2 on PATH. All four headless suites passed on Linux.

- camera.gd checks spring arm shortening, recovery and solid shelving.
- queue.gd checks personality differences, offense memory, cooldown, decay, all seven
  reassigned positions and departure through the entrance.
- routes.gd checks polite, manager, pressure, drama, ordinary and removal outcomes.
  It moves the player between interaction points and simulates NPC travel.
- play.gd uses movement and action inputs and button signals to complete a continuous
  walk from the main menu through the purchase and exit, then checks scene restart.

## Known limitations and next work

- Visual quality is prototype level. Replace geometric characters, simple carts, parked cars,
  food and gesture loops with rigged models, authored animations and textured PBR props.
  The staff door is decorative. The manager uses the side opening.
- Fixed queue spacing and scripted destinations can allow transient overlap with passing NPCs.
  Improve local avoidance and add alternate lanes. Priority is a service permission rather
  than physically inserting Karen into a slot. One friendly endorsement can clear the entire line.
- Expand dialogue and staff reactions. Balance pressure and scoring in live playtests.
- Add cart rattles, background conversations, PA announcements and recorded reactions.
  Music bus reserved. Audio playback is skipped on the dummy driver.
- Verify appearance, mouse feel, sound and 1080p frame times on Windows hardware.
  No Windows executable, visual review or 60 FPS benchmark was produced here.
