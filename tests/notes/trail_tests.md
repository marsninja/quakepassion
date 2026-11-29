# trail_tests

## test the player drops a crumb when the last goes out of sight, and Q2 monsters follow them

Screens across the way every 64 units: each step forward hides where
the player stood before.

Each step hid the last crumb, so each dropped one where the player
stood (ClientBeginServerFrame). Eight are kept: 256 to 704.

Standing still with the last one in sight, no more are dropped.

Server frames are a tenth of a second: ticks between them do nothing.

With the last crumb in sight a step drops none, however far it is.

A dead player leaves none.

The monster stands where it last saw them.

Its first frame out of sight makes for where it saw the player
(AI_PURSUIT_LAST_SEEN); already there, the next takes the first crumb
(PlayerTrail_PickFirst) and turns to the heading it was laid on.

With no crumb newer the ring comes round to its oldest again.
