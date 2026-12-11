# Motion Lab — Lab Notes

## Part 1 · Setup and the ten types

**First question of the implicit/explicit decision tree (docs.flutter.dev/ui/animations → "Choosing an approach")**
"Is my animation more like a drawing?" If yes, use a designer tool (Lottie / Rive) or a `CustomPainter`; if no, the tree goes on to ask whether the animation repeats forever, is discontinuous, or involves several widgets moving together. If any of those is true, use an explicit animation (`AnimationController`). Otherwise use an implicit `Animated…` widget.

**Which three rows of T2 are really uses of a controller even if I never create one?**
- **3 · Pre-canned**: `OpenContainer` / `PageTransitionSwitcher` create and drive their own controllers.
- **8 · Shared element**: `Hero` flies on the route's transition controller.
- **10 · Animated list**: `AnimatedList` creates one controller per inserted or removed item.

(Implicit widgets also own a controller internally, but those rows are "implicit" by definition.)

**With `timeDilation = 5.0`, which built-in animation that I did not write also became slow?**
The page transition of `MaterialPageRoute` (push and pop), plus the ink ripple on the list tiles and buttons. `timeDilation` slows every ticker in the app, not only my own.

## Part 2 · Implicit and tween animations

**T4 – what `Curves.easeOutBack` adds:** the padding overshoots its target slightly and then settles back, which gives a small "springy" feel.

**T5 – removing `ValueKey(count)`:** without the key, `AnimatedSwitcher` sees the same widget type (`Text`) both times. It treats the change as an update of the same child rather than a new child, so no fade/scale transition runs and the number just changes instantly.

**Tapping the FAB twice quickly while the box grows:** it does not jump or restart. It turns around smoothly from wherever it currently is. So an implicit animation always starts from the value it is showing right now, not from the old end value.

**`begin: 0` → `begin: 0.5` in the tween demo:** on the first build, the logo starts at 0.5 and animates to the end value. After that, `begin` is ignored: each new `end` animates from the current value. `begin` is used only once, the first time the widget is built (and again if the screen is reopened).

**Which curve in T6 goes past its end and comes back?** `Curves.elasticOut`. It is still a tween between two values. The curve only maps time `t` to a progress that is temporarily above 1.0, so the tween extrapolates past `end` before settling on it.

## Part 3 · Explicit, staggered and physics

**Commenting out `_controller.dispose()` after pressing Repeat, then going back:**
The console shows:
`_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker. _ExplicitDemoState created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active.`
It is thrown from `super.dispose()` (the mixin's dispose), and the cause is the still-running controller started by my `_controller.repeat()` line, which was never disposed.

**`damping: 12` → `damping: 30`:** with 12 the card overshoots the centre and wobbles a few times before it stops. With 30 it slides back smoothly with no wobble, but more slowly. Critical damping = 2 × √(180 × 1) ≈ **26.8**, so any damping ≥ ~26.8 gives no overshoot at all.

**Which parts of the staggered animation run at the same time?**
Width (0.25–0.6) and border radius (0.5–0.8) overlap between 0.5 and 0.6. Radius and colour (0.75–1.0) also overlap between 0.75 and 0.8. For a strict sequence, use:
`opacity 0.0–0.25`, `width 0.25–0.5`, `radius 0.5–0.75`, `colour 0.75–1.0`.

**Why `AnimatedBuilder` and not `setState` inside `addListener`?**
With `setState` the whole `build` method runs again on every frame: the `Scaffold`, `AppBar`, buttons and everything else. `AnimatedBuilder` listens to the animation itself and rebuilds only its `builder` subtree (here only the box / the percentage text), which is cheaper and keeps the logic out of `build`.

**T10 implementation note:** the ball's controller is bounded (0 = top, 1 = floor). After `GravitySimulation(2.0, 0, 1, 0)` completes, a short `SpringSimulation` starts at the floor with an upward velocity. Values past 1 are clamped by the bounded controller, so the floor acts like a real floor. A `_bouncing` flag stops the status listener from starting the bounce again when the spring itself completes.

## Part 4 · Pre-canned, shared element and animated list

**Pre-canned (`animations` package):** three Material motion patterns, none with a controller of my own.
- *Container transform:* `OpenContainer` grows a grid card into its detail page and shrinks it back on pop.
- *Shared axis:* `PageTransitionSwitcher` + `SharedAxisTransition` (horizontal) between the steps of a 3-step flow; `reverse` is set when going Back so the steps slide the other way.
- *Fade through:* the bottom tabs switch pages through `FadeThroughTransition`.

**Bug I hit:** I first put an `InkWell` inside `closedBuilder`. During the flight the closed card is drawn in the overlay without a `Material` ancestor, so it threw "No Material widget found". `OpenContainer` is tappable by default (`tappable: true`) and draws its own ink, so the `InkWell` was not needed.

**Hero:** each list swatch and the big square on the detail page share the tag `swatch-$i`. The tags must be unique per route: two heroes with the same tag on one page make the flight throw an assertion. The flight is driven by the `MaterialPageRoute` transition controller, which is why `timeDilation` slows it too.

**AnimatedList:** I keep the data list and the `AnimatedListState` in step myself: `_items.add` + `insertItem(index)`, and `_items.removeAt` + `removeItem(index, builder)`. The remove builder gets the removed value from a local variable, because it is no longer in `_items` while it animates out. Its delete button is disabled so a leaving tile cannot be removed twice.

## Part 5 · Custom painter and Lottie / Rive

**CustomPainter (row 6):** `WavePainter` draws a sine wave and a dot riding it. The controller is passed as `super(repaint: progress)`, so every tick calls `paint` directly: no `setState`, no `build`. `shouldRepaint` only compares the settings (amplitude, colours), because the ticks are already covered by `repaint`.

**Bug I hit:** my test counted paints after pausing and still saw one more. The FAB ripple was still animating, and without a layer of its own the wave was repainted with it. Wrapping the `CustomPaint` in a `RepaintBoundary` gives it its own layer: its per-frame repaint stays inside it, and other repaints on the page leave it alone.

**Lottie (row 7):** `Lottie.asset` is given my own `AnimationController`. In `onLoaded` I copy `composition.duration` (op / fr = 120 / 60 = 2 s) into the controller and call `repeat()`. Because I own the controller, the Lottie animation can be paused and scrubbed with a slider like the explicit demo. Without a controller, Lottie creates its own and just loops.

**Rive (row 7):** `RiveAnimation.network` plays a `.riv` file. The timeline (and any state machine) lives inside the file, so the app does not drive frames itself; it would talk to the state machine's inputs instead.

**Lottie vs Rive:** Lottie is a JSON export (usually from After Effects) that plays a fixed timeline. Rive is a binary file with its own runtime and state machines, so it can react to input (hover, tap, values) without new code.

## Assets

| File | Source | Licence |
|---|---|---|
| `assets/lottie/pulse.json` | Written by hand for this lab: a rotating teal square and an orange ring that grows and fades, 200×200, 60 fps, 120 frames (2 s). | Mine, no third-party content. |
| Rive: `https://cdn.rive.app/animations/vehicles.riv` | Rive's own sample file, used in the Rive Flutter runtime docs (`RiveAnimation.network` example). | Rive sample, loaded at run time, not stored in the repo. Needs internet. |

`assets/rive/` stays empty (`.gitkeep`): I could not author a `.riv` file without the Rive editor, so the Rive demo loads the sample from the network.
