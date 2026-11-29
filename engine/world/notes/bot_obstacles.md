# bot_obstacles

What a Q3 bot does about a door in its way, after ai_dmq3.c
BotGetActivateGoal. A shut door that something else opens is no obstacle a
bot can walk through, so the bot finds what opens it and goes there first:
a button to walk into (BotFuncButtonActivateGoal), a trigger to stand in
(BotTriggerMultipleActivateGoal), or a button or door to shoot
(BotFuncDoorActivateGoal).

What opens a door is read off the level's own activation graph: the door's
`Signal` and the `Targets` edges into it from the buttons, triggers, relays
and delays that fire it. A `FindActivator` walker starts at the door and
walks those edges backwards, through relays and delays up to ten deep, as
BotGetActivateGoal's "tree-like activation" follows target and targetname
keys through the BSP entities.

## CROUCH_MINS

be_aas_sample.c AAS_PresenceTypeBoundingBox for PRESENCE_CROUCH.

## mover_offset

How far the mover with BSP `model` stands from where the map has it
(its entity's currentOrigin).

## model_box

ai_dmq3.c BotModelMinsMaxs: the world box of the entity with BSP `model`
where it stands now, or None when the map has no such model.

## activator_movedir

ai_dmq3.c BotSetMovedir from an entity's `angle` key: -1 is up, -2 down,
anything else a yaw.

## brush_model

The BSP model an entity's `model` key names ("*N"), or 0.

## reachable_area_below

The first (or with `last`, the last) area with reachabilities on the line
from `start` down `depth` units (AAS_TraceAreas and AAS_AreaReachability),
with the point where the line enters it; area 0 when there is none.

## touch_distance

How far in front of a button's middle a bot stands to touch it: half the
button's size along its move direction plus the crouching bot's own box.

## pressed_box

A goal box widened a unit on the side the button is pressed from
(BotFuncButtonActivateGoal's extramins and extramaxs).

## button_goal

ai_dmq3.c BotFuncButtonActivateGoal for the button entity `fields` with
BSP `model`. A button with health is shot: from where the bot stands when it
sees the button's face from its `eye`, otherwise from the nearest spot under
the button's front. Any other button is walked into: the goal is the button
itself, in the area under its front. Returns False when no area serves.

The original builds this box inside out (mins 8, maxs -8); the
bot's own box still overlaps it (BotTouchingGoal).

## door_goal

ai_dmq3.c BotFuncDoorActivateGoal: a door with health is shot at its
middle from where the bot stands.

## trigger_goal

ai_dmq3.c BotTriggerMultipleActivateGoal: the goal is the trigger's box,
in the first area with reachabilities under its middle.

## FindActivator

ai_dmq3.c BotGetActivateGoal for a bot stopped (or about to be) by the
mover with BSP `model`: what the bot has to activate to get it out of the
way. `found` is the activate goal when `entity`, the BSP entity to
activate, is not 0.

- A door with health is shot (BotFuncDoorActivateGoal).
- A door that starts open, or is open or opening already, needs nothing.
- A button in the way needs nothing either.
- Otherwise the mover's activators are tried in the map's entity order: a
  func_button or trigger_multiple that fires it, or one behind a
  target_relay or target_delay, followed depth first up to ten deep.
  func_timers are passed over. An activator the bot has been at for over
  two seconds already is passed over too.
- A shut door's areas are stored with the goal and closed to routing
  before an activator's travel time is asked for, so one that can only be
  reached through the door does not count. They stay closed: the caller
  opens them again when the bot does not go (`found.enable_areas`).

`origin`, `eye`, `area` and `flags` are the bot's; `top` is the activate
goal it is at now.

## FindActivator.entity_of

The BSP entity with brush `model` ("no entity found with model").

## FindActivator.obstacle

The mover itself: what it is decides whether anything is needed.

"if the door starts open then just wait for the door to return"
and "if the door is open or opening already".

## FindActivator.store_areas

"store all the areas the door is in": the mover areas its box
touches, those with reachabilities first.

## FindActivator.sources

What fires `signal`, in the map's entity order.

## FindActivator.at_it_already

"if the bot tries to activate this button already": the goal on top
of its stack is this one, still running, begun over two seconds ago.

## FindActivator.within_reach

From a reachability area the activator has to be reachable with the
door's areas closed; the bot gets that travel time and 5 seconds.

## FindActivator.activators

A signal that fires the mover, with those that fire it in turn. The
walker goes down into a relay or delay and comes back up when nothing
there serves, picking up where it left (`trail`, `resume`).

## activate_weapon

ai_dmnet.c BotSelectActivateWeapon: the weapon number a bot shoots a
button or door with, the first it holds with ammo (`armed`) of the machine
gun, shotgun, plasma gun, lightning gun, railgun, rocket launcher and BFG;
-1 when it has none of them.
