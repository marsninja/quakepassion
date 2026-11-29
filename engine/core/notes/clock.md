# clock

Fixed-timestep accumulator. Simulation ticks at a fixed rate (the app's
physics clock runs at 120 Hz) regardless of render framerate; rendering
runs as fast as vsync allows. advance() returns how many ticks the caller owes this frame.

Method bodies live in impl/clock.impl.jac.

Implementations for the Clock object. Declarations live in clock.jac.

## Clock.advance

spiral-of-death guard: if we are still behind after the cap, drop the debt
