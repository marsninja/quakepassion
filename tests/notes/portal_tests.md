# portal_tests

## test mirrors reflect the view and portals look out of their camera

The eye reflects through the wall and looks back out; left stays left.

Nothing behind the mirror plane is drawn.

A camera portal: misc_portal_camera at (1000, 0, 0) aimed along +y.

Looking into the portal looks along the camera's aim, offset as the eye is.

The default sway swings the camera up to four degrees about its aim.

## test the player's body follows them into portal views only

Running plays the leg cycle at its rate.

## test the dead player's body is shown dying, unarmed, and not at all once gibbed

The view that first sees the death starts the fall; its cry is kept
for whoever plays the body's sounds.

player_die: WP_NONE.

GibEntity: at GIB_HEALTH the body is ET_INVISIBLE, with no death cry.
