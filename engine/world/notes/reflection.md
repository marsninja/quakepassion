# reflection

The player's own body, which Q3 draws only where the player can see
themselves: in mirrors and portals (RF_THIRD_PERSON), and in the death view
(cg.renderingThirdPerson), where it is seen dying and lying dead. It follows
the player each frame on the same rig as every other Q3 body, holding the
current weapon.

## PlayerBody

`cues` are the sounds its poses have cued that nobody has played yet.

## player_body

A body wearing `rig`, hidden until a portal view shows it.

## pose_player_body

Put the body where the player is, with the weapon they hold, and pose its
rig from their movement. The sounds the pose cues wait on the body. The dead
hold nothing (player_die: WP_NONE), and a body gibbed at its death makes no
death cry (EV_GIB_PLAYER); the rig starts to die once the body has taken its
death and that is known.

## follow_body

Keep the body on the player (pose_player_body) and return the sounds its
poses have cued since they were last played (cg_event.c: pain, death, jumps,
landings and footsteps). `shots` counts the player's shots so the torso
plays its attacks.

## show_body

Pose the body where the player is and show it, or hide it again. A body
that has gibbed is not there to show (GibEntity: ET_INVISIBLE).
