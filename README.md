# Bus Battle Royale

Open project.godot in Godot 4.7.2 and press F5. The first import builds the model cache. One local player races seven computer drivers.

## Controls

- Click a menu row to cycle options and click Start Race.
- The bus accelerates and follows bends automatically. Move the mouse sideways to change lanes.
- Tap left click to fire a collected cyan pulse at the closest opponent within 95 metres. With no item, a tap uses your bus power.
- Hold left click for 0.21 seconds to brake. Release to accelerate again.
- Hold left click and flick sideways to dash and hit a nearby opponent. Shift and flick also works. A strike cancels braking and consumes no item.
- Right click pauses or resumes. Left click while paused exits to the menu. Click through results to continue.

## Rules

Route Battle awards two points per rider still aboard at the finish plus 25, 18, 14, 10, 8, 6, 4 or 2 points for placement. Ties favor the earlier finisher. Each of six stops offers 10, 8, 6, 5, 4, 3, 2 or 1 seats worth of riders in boarding order. Cross the stop line in either green bay to stop automatically for 0.45 seconds and resume at your approach speed. Red bays are occupied. Drive through the middle to skip. A full bus passes through at speed. Damage reduces satisfaction and hard hits lose riders. A wreck scores zero.

Knockout uses the same scoring on a point-to-point run. When the fourth bus reaches stops three and five, the field shrinks to at most six and four. Each rider counts as ten extra metres for the cut.

Circuit Sprint is two laps without passengers. Passenger Care deducts 12 rating points for missing a stop with available capacity and ranks survivors by satisfaction, breaking ties by finish order. Grand Prix adds three Route Battle results across consecutive environments.

## Development

The roads use procedural scenery and spline-based arcade handling. Riders are counters. Drivers are stat presets. The prototype has no audio, multiplayer or saved progress. The game simulates the remaining racers when you finish or retire.

Run these commands from the project directory with Godot and Blender on PATH.

```sh
# Optional model rebuild with Blender 5.2
blender -b --factory-startup -P build_fleet.py
godot --headless --import
godot --headless --script smoke.gd
```

The smoke test drives all five modes with AI, checks race completion and knockout cuts, and prints the cumulative scores. The optional -- --shots argument instead saves menu and grid screenshots to /tmp in a graphical session.
