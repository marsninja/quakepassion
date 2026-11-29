# city2

Prefabs drawn from Quake II's city2, the Lower Palace: a palace of door
after door, its force fields brought down from lever rooms, laser fences
blinking across its galleries, colonnades of bays where berserkers are
let loose, the throne hall where the tank commander waits, the treasury of
the data CD, and the chamber of the communication laser. Raised in
city2's own palette.

- `PalaceSteps`: the start. A court, broad steps up to the gate's double
  doors, a vestibule beyond under a gallery up steps a button raises;
  panels spark at random; a wall in the vestibule that opens when shot
  (a secret); "Obtain the data CD. Shut down
  the communication laser".
- `RedField`: a hall cut in two rooms by the red force field, a gallery over its near
  end; its lever in a side room through double doors (or up on the
  gallery), a laser fence blinking
  across the way to it; the field down, the sparks stop and the guards
  behind it come on.
- `Colonnade`: a long hall, bays between its columns on both sides under
  galleries; walking down it lets the berserkers out of the bays, and
  their deaths count down to the far doors opening.
- `ThroneHall`: the throne on a dais under balconies on three walls up
  stairs (a button on the throne's back calls the guard), double doors on every side; climbing to the throne brings in
  the tank commander; a panel on the far balcony breaks on a stash. A hub.
- `YellowGate`: a gallery over a hall and a mezzanine across its end, the way on through a door
  "opened elsewhere": its lever at the gallery's far end behind a laser
  fence; pressing it opens the door and the lasers go dark.
- `Treasury`: the data CD (the key) on a pedestal in the treasury behind
  double doors, steps up to it a button raises; taking it opens the
  closets and the guards come in.
- `CommLaser`: the end. A door (a key's, as a gate), the chamber where the
  communication laser beams across, its lever on the gallery; shut down,
  the charges go off and the way out opens.

## CITY2_FOES

city2's foes: elite guards, berserkers and floaters, brains and a tank
commander deeper in.

## double_doors

The palace's double doors in a wall a cell thick: across x (the wall
the cell line x0, its opening y0..y0+4) or across y (the wall at y0, the
opening x0..x0+4), on lift `z`: two halves, each opening when touched,
in air carved for them in `space`.

## laser_fence

A laser fence: two beams from the cell point (x, y) out the way
`direction` goes (0 +x ... 3 -y), a lift and two and a half lifts over
lift `z`, burning while on, blinking on and off every `seconds` (a timer
toggling them). Answers the beams' cue, to lever them off for good.

## random_sparks

Panels that spark at random: one timer each at the points `at` ([x, y,
z, direction] each), every `seconds` or so.

## PalaceSteps

The start: a court, broad steps up to the gate's double doors, a
vestibule under a gallery beyond.

## PalaceSteps.rise

The broad steps up to the terrace before the gate.

The vestibule's gallery over its floor along the far wall, up a
stair; a wall in the court that opens when shot.

A guard room under the gallery's far end.

Guards come out onto the terrace as the player climbs the steps, and
into the vestibule as the gate opens; one walks the court.

## RedField

A hall cut by the red force field; its lever in a side room through
double doors, a laser fence across the way to it.

## RedField.rise

The red force field across the hall.

The lever room beyond the near wall through double doors, or up on
a gallery over the hall's near end.

The field down: the sparks stop, the guards behind it come on.

## Colonnade

A long hall, bays between its columns under galleries; the berserkers
let out of the bays, their deaths count down to the far doors.

## Colonnade.rise

The galleries over the bays on both sides, the stairs up at the near
end; the columns along the floor.

The upper gallery over the near one, up a stair from its far end.

An arch across the nave at its middle, on a sill.

The bays under the galleries, their foes let out as the player walks
down the hall; their deaths open the far doors.

A lever on the upper gallery opens the far doors too.

## ThroneHall

The throne on a dais under balconies on three walls, double doors on
every side; the tank commander comes in.

## ThroneHall.rise

Vestibules on three sides through double doors.

The balconies on three walls, stairs up at the near corners.

The dais and the throne at the far end; a stash in the far balcony
behind a panel that breaks when shot.

A wall on arches before the throne's end of the hall, under the
balconies and up to the roof between them.

A button on the throne's back brings the palace guard down.

Guard rooms under the balconies at the throne's end.

Climbing to the throne brings in the tank commander and his guard.

## YellowGate

A gallery over a hall, the way on through a door opened elsewhere: its
lever at the gallery's far end behind a laser fence.

## YellowGate.rise

The gallery along the near wall, up a stair; the lever at its far
end behind a laser fence.

A mezzanine across the hall's far end, joined to the gallery.

A wall across the floor beside the stair, the way through on a sill.

Rooms under the gallery off the far floor, a closet by the near door.

Guards come out on the gallery as the player climbs; the floor's
berserkers come on as the lever is pressed.

## Treasury

The data CD on a pedestal in the treasury behind double doors, steps up
to it a button raises; taking it opens the closets.

## Treasury.rise

A gallery along the vault's near wall up a stair.

The pedestal, the steps up to it a button on the wall raises.

## CommLaser

The end: a door into the chamber of the communication laser, its lever
on the gallery; shut down, the way out opens.

## CommLaser.rise

The laser's emitter and the beam across the chamber high up.

The gallery along the near wall, up a stair, the lever at its end.

A bridge from the gallery out across the chamber.

A wall on an arch under the bridge, cutting the chamber's floor.

The floor under the gallery walled off from the chamber.

The way out in an alcove behind a door the lever opens.

A store beside the emitter, its shutter opening as the laser dies.

## CITY2_STRETCHES

city2's stretches: [name, role].

## make_city2

One of city2's stretches by its name.
