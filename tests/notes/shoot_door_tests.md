# shoot_door_tests

## test a Q3 door at rest opens for any damage, and only at rest

Think_SpawnNewDoorTrigger makes a door that opens by its own field
shootable too; G_Damage uses a mover resting at its first position.

A targeted door is left to its target; one given health is shot only.

## test Q3 splash reaches a door by the nearest point of its box

107 units from the door's side but 140 from its middle: inside a
120-unit blast only by G_RadiusDamage's measure, and for less than one
point of damage, which G_Damage does not ask a mover about.
