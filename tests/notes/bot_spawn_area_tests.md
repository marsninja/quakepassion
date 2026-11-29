# bot_spawn_area_tests

Q3 bots find their AAS area from where they stand: an origin on the plane
where a grounded area begins is looked up in that area, not the solid below
it or the air above.

## floor_aas

Solid below z=24, a thin grounded area with a way out up to z=26, and air
above it with none (q3dm10's spawn spots sit on such a floor).
