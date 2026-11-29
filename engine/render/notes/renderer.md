# renderer

Raylib window, camera, overlay, and graybox rendering boundary.

BSP polygon rendering lives beside this module in quake.jac. Both use native
C FFI to the staged vendor/raylib library. Small camera and color structs
cross the FFI by value; sized casts specify the C parameter widths.

Method and ability bodies live in impl/renderer.impl.jac.

Implementations for the render module: the Renderer wall methods and the
RenderPass walker abilities. Declarations (and the raylib import) live in
renderer.jac.

## SMOKE_VIDEO

The window a QP_SMOKE validation run captures from, as console lines run
after the game's default.cfg (Quake II's asks for fullscreen): the capture
checks expect this window (scripts/png_checks.jac).

## BATCH_BUFFERS

rlgl's default batch has one vertex buffer, so every flush refills the
buffer the GPU may still be drawing from and waits for it. Rotating through
several lets a flush fill one the GPU has finished with.

## BATCH_ATTRIBUTES_VS

A shader reading every batch vertex attribute, active while the batch loads:
each buffer's vertex array enables only the attributes the current shader has.

## FRAME_SPIN

raylib ConfigFlags.
How much of a frame's wait is spent watching the clock rather than asleep.

## RenderCvars

The cvars the renderer owns: the view angle, the frame rate cap, PVS
culling, Q3 curve detail and the window (Q1/Q2 vid_*, Q3 r_* names).

## Renderer.fov

The live view: refdef.fov_y from the fov cvar, and the window's size
in screen units (2D drawing) and in pixels (framebuffers).

## Renderer.view_span

The view being drawn: how much of the world fits its height when it
is orthographic (nothing in perspective), and its size.

## Renderer.declare

Register the renderer's cvars.

## Renderer.pace_frame

Wait out the rest of this frame's turn, so frames come evenly at the
rate host_maxfps asks (no wait when it asks none).

A frame late starts the count over rather than hurrying to catch up.

The system's sleep overshoots by milliseconds: sleep part of the way,
then watch the clock for the rest.

## Renderer.sync

Follow the window each frame: its live size (a resize is remembered in
vid_width / vid_height), the view angle and the frame rate cap.

A window the player resizes keeps its size; a fullscreen one covers the
monitor and leaves the windowed size alone.

SCR_CalcRefdef: fov is the horizontal angle of a 4:3 view; the vertical
angle stays and wider windows see more to the sides.

## Renderer.apply_video

vid_restart: apply vid_fullscreen, vid_width and vid_height.

Fullscreen is a window without decorations covering its monitor at the
desktop resolution. Putting the window on the monitor itself (exclusive
or GLFW "borderless" fullscreen) makes macOS switch the display to the
nearest video mode, which loses the desktop resolution and HiDPI.

## Renderer.begin_frame

Begin a frame: clear and install a z-up perspective camera. The camera is
raylib's own `Camera3D` with up = +Z (Quake's convention) and a target one
forward-vector ahead of the eye — exactly the view the @sv renderer built.

A rolled view tilts the camera's up vector about the line of sight.

## Renderer.begin_screen

Begin a frame of screen-space drawing only, over black (cinematics).

## Renderer.begin_views

Begin a frame made of several views of the level (the studio's).

## Renderer.begin_view

Start drawing the level from a camera into a rectangle of the window,
in screen units. A positive `span` draws orthographically, that many
world units across the rectangle's height.

Looking straight up or down, "up" on screen is the way the yaw faces.

The rectangle in framebuffer pixels, counted from the bottom.

Kept, for a band of depth set over the view.

Orthographic views see both ways along their axis.

## Renderer.view_depth

Hold an orthographic view to what lies between `near` and `far` along
its line of sight, or with both nothing let it see every depth again.

## Renderer.end_view

End a view: back to the whole window and screen space.

## Renderer.clear_rect

Clear a rectangle of the window, in screen units: its colour and how
deep anything in it was drawn, for a view that lies over others.

## Renderer.wire

Draw what follows in a view as the edges of its triangles, or go back
to filling them.

## Renderer.draw_area

Draw an area's graybox surfaces as solid cubes with wireframe edges.

## Renderer.end_scene

End the 3D pass; raylib restores 2D screen space for overlays.

## Renderer.draw_loading

The loading screen of a level being made: its name, the stage it is
at and, when `share` is 0 to 1, how far it has got.

## Renderer.draw_aim

Beside an original status bar: the crosshair, the hit marker and the
arena score line.

## Renderer.screenshot

Save the frame's pixels (the framebuffer's full resolution) as a PNG
at `path`.

raylib's TakeScreenshot scales the framebuffer size by the display's
DPI again under FLAG_WINDOW_HIGHDPI, reading past the frame; read the
framebuffer's own size instead.

## RenderPass

Draw dispatch as graph traversal: visit exactly the areas VisPass collected
and hand each to the renderer. Lives in the render layer (not world) so its
`renderer` field is a concrete `Renderer` — no `any` — without creating a
world->renderer import cycle. Every raylib call stays behind the Renderer wall.

## Renderer.open_window

A resizable window; with vid_highdpi the framebuffers are the display's
pixels while 2D drawing stays in screen units.

Run without showing a window: scripts drive it and read what it prints and captures.

Escape belongs to the level menu.

raylib keeps a pointer to the active batch, so it lives in a pin. Each
buffer's vertex array enables only the attributes of the shader current
while it loads; rlglInit pretends the default shader has vertexNormal for
its own batch. Load ours under a shader with all four, or the normals
that carry Q3 lightmap coordinates never reach any shader.

Default to uncapped rendering; a user-selected limit only paces frames.
Simulation keeps its independent fixed timestep.

## Renderer.draw_combat

A Passion player's gun says whose it is.

## Renderer.draw_projectiles

Styled rails and beams are drawn by the effect scene.

Q2 target_laser palette colours.

Impact and explosion particles are drawn by the effect scene; plain
projectile markers go to the instanced cube batch.
