# turrets

Q2 gun turrets (g_turret.c). A turret_breach brush swings toward the angles
its driver asks for, at most `speed` degrees a second on each axis and within
its pitch and yaw limits; its turret_base turns with it in yaw. The
turret_driver, an infantry soldier riding behind the gun, spots the player,
aims the breach at their eyes and, once its reaction time has passed, fires a
rocket from the muzzle point the breach targets. A dead driver levels the gun
and leaves it idle.

## Turret

The breach. Angles are Quake degrees: pitch positive looking down.

## Mans

A driver riding a breach: its offset from the breach as distance, bearing
and height (turret_driver_link's move_origin), and its targeting state.

## normalize_angle

AnglesNormalize: into [0, 360).

## snap_eighths

SnapToEights: round to the nearest eighth of a unit.

## turret_axes

Q2 AngleVectors for pitch and yaw (no roll): forward, right, up.

## load_turrets

SP_turret_breach, SP_turret_base and turret_breach_finish_init. Drivers
join once opponents are populated (link_turret_drivers).

The muzzle offset is the world-space vector to the target, reused as
forward/right/up distances when firing, as the original does.

## link_turret_drivers

turret_driver_link: a driver spawned at a breach's driver spot rides it.

## TurretTick.swing

turret_driver_die: level the gun and let go of it.

## TurretTick.swing_clear

SV_Push for the breach and its base as they turn from `pitch` and
`yaw`: riders and what they swing into turn with them, or the turret
stays put and turret_blocked hurts the obstacle by the breach's dmg.

## TurretTick.think

turret_driver_think: find the player, aim the breach at their eyes and
ask it to fire once the reaction time has passed.

## TurretTick.turn

turret_breach_think: clamp the wanted angles, then turn toward them.

## TurretTick.carry

Keep the driver seated behind the gun, and fire when asked.

turret_breach_fire: a 100-150 damage rocket at 550 + 50 per skill.
