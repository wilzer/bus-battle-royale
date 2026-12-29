# Bus Battle Royale

Open project.godot in Godot 4.7.2 and press F5. The first import builds the model cache. One local player races seven computer drivers.

## Controls

- Arrow keys or WASD select a setting and cycle options. Enter starts.
- Hold W or Up to accelerate. S or Down brakes. A/D or Left/Right steer.
- Hold Shift across a stop to skip boarding and keep speed in Route Battle, Knockout and Grand Prix.
- Space activates your bus power on a nine-second cooldown.
- Collect cyan cubes and press E to pulse the nearest rival within 95 metres, including behind you.
- Esc pauses or resumes. M returns to the menu while paused. Enter advances results.

## Rules

Route Battle awards two points per rider still aboard at the finish plus 25, 18, 14, 10, 8, 6, 4 or 2 points for placement. Ties favor the earlier finisher. Each of six stops offers 10, 8, 6, 5, 4, 3, 2 or 1 seats worth of riders in crossing order. Boarding costs 16% of current speed. A full bus passes through at speed. Damage reduces satisfaction and hard hits lose riders. A wreck scores zero.

Knockout uses the same scoring on a point-to-point run. When the fourth bus reaches stops three and five, the field shrinks to at most six and four. Each rider counts as ten extra metres for the cut.

Circuit Sprint is two laps without passengers. Passenger Care boards automatically and ranks survivors by satisfaction, breaking ties by finish order. Grand Prix adds three Route Battle results across consecutive environments.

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
