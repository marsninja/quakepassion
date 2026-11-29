# portal

An offscreen view through a Q3 portal or mirror. The view renders into its
own framebuffer before the main view, with the near plane tilted onto the
portal plane (an oblique projection standing in for Q3's glClipPlane) so
nothing behind the portal camera shows. A mirror's image is flipped left to
right, and its faces wind the other way.

## PortalTarget.prepare

Make (or remake, when the window size changed) the framebuffer.

## PortalTarget.prepare_size

Make (or remake) a framebuffer of the given size.

## PortalTarget.begin

Start drawing the view from `origin` along `forward` with `up`, clipped
to the side of the plane (normal, dist) that the normal faces.

## PortalTarget.finish

Leave the framebuffer before EndMode3D: raylib restores the screen's
HiDPI scale only when it ends 3D mode on the window's framebuffer.

## oblique_near_plane

Lengyel's oblique near plane: tilt the projection's near plane onto the
eye-space form of the world plane, so geometry on its back side is clipped.
Skipped when the plane passes (nearly) through the eye, where the near plane
already does the job.

## draw_portal_view

tr_main.c R_SortDrawSurfs: before the main view, render the view through the
first on-screen portal or mirror surface (only one a frame) and hand it to the
world renderer. A mirror always renders; a portal only within its shader's
portalRange. With `flares` the view draws its own light flares, tested
against its own depth buffer (RB_RenderFlares runs after each view). Returns
whether a view was rendered.
