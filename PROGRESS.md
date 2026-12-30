# KAREN SIMULATOR

## Status

Phase 5 in progress. The first sandbox mission is playable in Godot 4.8 stable.
The project targets Windows x86-64, Forward+, 1920 × 1080 with a 1280 × 720 initial window.

## Running

Import project.godot in Godot 4.8 stable and press F5. Select New Game.
Move with WASD, run with Shift, look with the mouse. Use E to interact, Q for social actions,
F to complain, R to call management, Tab for objectives and Escape to pause or close a menu.
Sensitivity is adjustable in Settings. For Windows export, install matching official export templates,
create the build directory and select the Windows Desktop preset.

## Conversations and checkout pacing

- Q pauses the clock, the line and action cooldowns. Karen faces the selected speaker.
  Closing the menu resumes play. A reply holds the line for six seconds.
  Move or look around to break the camera focus early. Reopen Q to reread the last answer.
- Try “How's your day going?” and then “Tell me more.” Each of the eight customers
  has a story. Small talk does not request priority or give up a place in line.
  Customers remember repeated requests and may withdraw their help after a scene.
- Normal service takes 42 seconds per customer plus movement. Each person starts
  0.26 seconds after the previous one and walks at 0.64 m/s in the lane.
  E joins the line. Hold Space after joining to accelerate just the checkout timer
  by 14×. Releasing it restores normal speed.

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
4. For normal checkout press E beside a waiting customer and hold Space to pass time.
   For defeat, escalate to 100 chaos and stay near security.
5. Restart from the result screen. Check the original eight customers and an empty inventory.

## Architecture and replacements

Game.gd assembles the market and cast. Register new locations and missions there and extend
the mission selector. OneItem.gd owns checkout-specific rules. Queue, Social and Audio
are separate systems. Edit resources/actions.json to tune the ordered choices.
Each entry contains text, cooldown seconds, gesture, chaos delta, power delta and attention delta.
resources/customers.json defines the cast in queue order and supplies each customer's lines.
Queue.gd controls service time, step speed and spacing between starts.
NPC.gd contains personality defaults and state transitions. Replace Model.gd internals with
an imported humanoid and AnimationTree while keeping build, pose and animate. Use meters,
feet at the origin and local -Z forward. Replace Market.gd geometry behind its products
and slide interface and regenerate the navigation grid when fixture dimensions change.

## Validation

Run bash tests/run.sh with Godot 4.8 stable on PATH. All five headless suites passed on Linux.

- camera.gd checks spring arm shortening, recovery and solid shelving.
- queue.gd checks personality differences, offense memory, cooldown, decay, all seven
  reassigned positions and departure through the entrance.
- conversation.gd leaves the menu open for a simulated minute before a scan, checks
  a conversation during movement, history, gestures, repeated requests and small talk.
- routes.gd checks polite, manager, pressure, drama, ordinary and removal outcomes.
  It moves the player between interaction points and simulates NPC travel.
- play.gd uses movement and action inputs and button signals to complete a continuous
  walk from the main menu through the purchase and exit, then checks scene restart.

The dialogue menu, reply framing and follow-up panel were also checked on Linux at
1280 × 720 with the Compatibility renderer. The project still defaults to Forward+.

## Phase 5 • Character performance and checkout presentation

- Model, Wardrobe and Performance share a CC0-derived head with 54 relative shape keys.
  Twelve expressions blend with gaze, blinks, breathing and text-driven jaw movement.
  The live controller drives 25 keys. See assets/CREDITS.md for sources and Blender handoff.
- NPC and OneItem add delayed reactions and attention to nearby events. Karen wears
  a coral blazer, blonde bob, hoops, sunglasses and a shoulder bag. The cashier wears teal.
  Market adds checkout details, surface shading and adjusted light and shadow settings.
- Hold Alt and move the mouse to orbit. Settings include camera distance, automatic
  framing, optional Forward+ reaction depth of field and Low through Custom quality.
- From the main menu press F7, then left/right for expressions and up/down for
  strength. F8 plays a 24-second, 16-shot expired coupon rehearsal. Escape returns
  to the menu. Both modes use the game actors with mission simulation paused.

### Verification

Godot 4.8 stable on Linux. Run godot --headless --import then bash tests/run.sh.
All six suites passed, including visual.gd for quality settings, active shape
weights, shot progression and coupon orientation. The Windows Desktop preset PCK
started headlessly. Inspected 800 × 450 Compatibility frames via Mesa llvmpipe.
The coupon had been edge-on. Its stamp now faces the camera.

One headless tests/play.gd run at fixed simulation rate 60 before and after the
overhaul used 1.077 and 1.976 CPU seconds respectively, with 151644 and 163764 KiB
peak RSS. These single runs include startup and vary with host load. They provide
no GPU frame time or evidence of 60 fps. Next measure 1080p Forward+ on Windows
with a Ryzen 5 5600, RTX 3060 and 16 GB, especially with a full queue.

## Known limitations and next work

- The shared head limits individual likeness. Prioritize distinct sculpted faces,
  detailed skin maps, hair cards, a skinned body and articulated hands. Speech uses
  text timing. Recorded phonemes and synchronized mouth shapes are still needed.
  Accessories sway procedurally. Clothing simulation and motion blur remain open.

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
  The Windows executable and Forward+ performance remain unverified.
