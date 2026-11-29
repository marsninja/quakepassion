# world

The world is a graph. Areas joined by Portals, Entities living In areas,
and engine systems as walkers that travel it. Read this file top to bottom
and you understand how the engine thinks.

Nothing here knows raylib exists. Rendering hands happen in engine/render;
this module owns structure and traversal only. Walker abilities and the graph
helpers are bodied in impl/world.impl.jac; this file is the declaration
surface.

RenderPass — the third engine pass — lives in engine/render/renderer.jac,
not here. It must hold a concrete `renderer: Renderer`, and typing it here
would create a world->renderer import cycle. Keeping it in the render layer
leaves this module raylib-free and every field in it strongly typed.

Implementations for the world module: walker abilities and the graph
query/rewire helpers. Declarations live in world.jac.

## Surface

A single axis-aligned box of world geometry (phase 1 graybox).

## World.item_serial

Bumped whenever items are dropped into or leave the world at runtime.

## Area

A region of the map. Phase 2 builds these from BSP leafs/clusters;
phase 1 builds them by hand.

## Area.occupants

Entities In this area, kept by move_to_area; ThinkPass skips empty
areas, which are most of a BSP level's leaves.

## BspArea

A leaf of a BSP level's tree: its index among the BSP's leaves and the
faces it marks.

## Occupied

Indexes the areas holding entities (occupants above zero), kept by
move_to_area: passes over the world's entities visit these few rather than
every leaf of the level.

## Portal

Connects two Areas through an opening. Visibility floods through these.

## In

An Entity lives In exactly one Area. The edge is rewired as it moves.

## Entity.tick_pose

Where it stood when the physics tick in progress began, for drawing
it between ticks (engine/math/interpolation.jac).

## Actor.hurt_by

Q3 G_Damage's bookkeeping: who last hurt this actor and how
(client->lasthurt_client, lasthurt_mod), and how many hits it has
landed on others (PERS_HITS).

## Player.water_current

The current pushing at its feet (Immersion.current).

## Player.knockback_time

Movement memory: Q3 PMF_TIME_KNOCKBACK, PMF_JUMP_HELD / Q1 FL_JUMPRELEASED,
the last airborne fall speed (Q1 jump_flag), Q1 FL_WATERJUMP, Q2
PMF_TIME_LAND (no jumping just after a hard landing) and Q1
teleport_time (no backing up just after a teleport).

## Player.damage_blood

Hits taken since the view last read them (Q1 dmg_take/dmg_save,
Q2 damage_blood/damage_armor/damage_from).

## Player.immerse

Stand as deep in liquid as `immersed` says (Level.immersion): the
water level, the worst liquid touched and the current at the feet.

## ThinkPass

Per-tick entity logic. Phase 1 is a deliberate stub that still runs every
tick so the dispatch pattern is locked in: entity subtypes (Door, Monster...)
will answer with their own `can think with ThinkPass entry` abilities —
Quake's think-function-pointers reborn as ability dispatch.

## VisPass

Visibility as graph traversal: flood outward from the camera's Area,
crossing only portals the eye could plausibly see through. The walker
carries its own seen-list — revisiting is opt-in in jac, and portals
are bidirectional, so the guard is what terminates the flood.

## portal_visible

Can the eye see through this portal opening? Phase 1 keeps it honest and
simple: the portal is visible when it sits in front of the camera's facing
hemisphere (with a little slack), or the eye is practically inside it.
Phase 2 graduates to real portal-frustum clipping.

## area_containing

Which area contains this point? The spatial query behind In-edge rewiring.

## area_of

Current area of an entity via its In edge.

## move_to_area

Rewire an entity's In edge when it crosses into a new area.

## index_occupancy

Bring an area's Occupied edge from its world in line with its count of
occupants (after a move, or a pass that recounted them).

## ThinkPass.at_area

Entities removed without move_to_area leave a stale count; fix it.
