# q3tourney6

Prefabs drawn from Quake III's q3tourney6, The Very End of You: Xaero's
arena, platforms floating in the void at many heights, its floors laid
with trapdoors that slide open when a button is shot (the foes on them
falling to the void), platforms bobbing and shuttling between islands,
a launch high up to the BFG's platform, low terraces thrown up from by
jump pads. Quake III's arenas hold no foes of their own; q3tourney6's
are hell_knight, shalrath, shambler. Raised in q3tourney6's own palette.
The sky stands far overhead; the void's floor, too far down to reckon
on, burns whoever falls, and jump pads at its foot throw them back up (as
the original's do).

- `EndPlatform`: the start. A platform over the void, a stair down its
  side to a terrace, a pad from the terrace up to the far deck, and a long
  pad from the far deck back over the void.
- `TrapdoorBridge`: a wide bridge over the void whose middle is laid with
  trapdoors; shooting the button on the far pillar slides them open,
  dropping whoever stands on them; by the seed a ledge over the far deck
  thrown up to from the bridge.
- `LaunchSpire`: a deck over the void, the BFG's platform high over its
  far end thrown up to by a pad (or by way of a perch), a teleporter back
  down.
- `VoidCross`: the hub. A cross of decks over the void, a dais at the
  crossing, terraces low in one or two of the quarters between the arms
  (pads up from them, drops down to them), trapdoors along one arm opened
  by a button shot on the dais.
- `XaeroAltar`: the key room. A pad down from the entry ledge to an
  island, a platform bobbing up from it to the altar, the key there;
  taking it opens closets on the ledge, a teleporter back.
- `VeryEnd`: the end (or a gate, the door a key's). A hall, a deck over
  the void, a pad over to the last platform, and the way out in an alcove
  behind a door that opens when the button beside it is shot.

## END_FOES

A foe for q3tourney6's stretches.

## trapdoors

Trapdoors laid along the cells x0..x1, y0..y1 of a floor at lift `z`:
panels four cells long, each sliding aside (alternately +y and -y) into
the floor beside it when the cue they answer fires, back five seconds
on (the original's doors under the button). Answers their cue.

## EndPlatform

The start: a platform over the void, a terrace down its side, a pad up
to the far deck and a long pad back.

## EndPlatform.rise

The long pad from the platform straight over the void to the far
deck, beside the one back.

From the terrace, the far deck's guards come on.

## TrapdoorBridge

A wide bridge over the void, its middle laid with trapdoors that slide
open when the button on the far pillar is shot.

## TrapdoorBridge.rise

The bridge: firm along both sides, trapdoors down its middle.

The button on the far pillar, shot to open them.

The yard's long pad along the bridge's side, deck to deck.

A ledge over the far deck, thrown up to from the bridge; its
lip over the bridge's side left open to drop back.

Foes holding the trapdoors, more coming on from the far deck.

## LaunchSpire

A deck over the void, the BFG's platform high over its far end thrown
up to by a pad (or by way of a perch), a teleporter back down.

## LaunchSpire.rise

Landing up top, a moment on, what waits there turns.

## VoidCross

The hub: a cross of decks over the void, a dais at the crossing,
terraces low between the arms, trapdoors along one arm.

## VoidCross.rise

The cross of decks, the dais at the crossing.

The terraces low in the quarters between the arms: a pad up from
each to the arm, a drop off the arm's edge down to each.

Trapdoors along the far arm, a button on the dais shot to open them.

A pad from the +y arm's end over the corner of the void to the +x
arm's end.

Up on the dais, the far arms' guards come on.

## XaeroAltar

The key room: a pad down to an island, a platform bobbing up from it to
the altar, the key there.

## XaeroAltar.rise

The platform bobbing from the island up to the altar.

## VeryEnd

The end (or a gate): a hall, a deck over the void, a pad over to the
last platform, the way out in an alcove behind a door a button opens.

## VeryEnd.rise

The alcove behind its wall, the door shot open by its button.

## Q3TOURNEY6_STRETCHES

q3tourney6's stretches: [name, role].

## make_q3tourney6

One of q3tourney6's stretches by its name.
