# door_support

## DoorFixture.setup

qbsp stores a model's bounds a unit inside its brush, as
Q1's does; loading spreads them back out.

## DoorFixture.tick

A tick with the fixture's player standing (its box's origin) at `origin`.

## DoorFixture.add_floor

World floor (model 0) whose top is at `top`, for bodies to be pinned
against: a mover cannot push them through it.

## DoorFixture.add_ceiling

The same, as a ceiling whose underside is at `bottom`.
