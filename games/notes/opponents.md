# opponents

Campaign rosters and local arena training bots populated from map entities.

## named_frame

The frame a name stands for among `known`. A name the model uses twice
(Jorg's has two "death33", the first standing where death23 belongs) is the
one that follows the frame before it, else the first; -1 when none.

## frame_indices

A rule's frames in a model, by name.

## gait_indices

A locomotion cycle's model frames; its distances must cover each frame.

## reaction_indices

A pain or death sequence's model frames; its distances must cover each frame.

## link_reactions

Resolve the frames of every pain and death sequence a rule authors. Until
a monster dies its death frames are those of the first.

## register_reaction_sounds

Speakers for the sounds a rule's pain and death can make.

## register_speaker

One positional speaker per distinct sound file an opponent can request.

## populate_finale

The teleport train is a point entity with the original spiked ball model.

## prepare_arena

Q3 spawn points become graph nodes; the arena's roster and frag limit come
from scripts/arenas.txt, with a three-bot skirmish for maps outside the ladder.

The bots' own navigation data (botlib AAS) drives map-wide routing.

Brought in as a level graph; the router reads it as the graph's
AAS view (the file's own locating tree kept).

The items bots know (botfiles/items.c) become their level items
once every item is on the map (prepare_arena_links); the map's
camp spots are theirs at once (BotInitInfoEntities).

## attach_leaving

Stand what a monster's death leaves beside it (a death frame's `leaves`,
the Makron's torso) in the world: its own model on the frames named, hidden,
with its looping sound silent, until that frame sets it down
(combat.jac leave_behind).

A Q2 entity's looping sound (s.sound), at the looping falloff.

## successor_body

The form a monster leaves to fight on when it dies (Jorg's Makron),
waiting unseen where the first stands: a monster of the same game, skill
and box rules, of its own class.

## populate_opponents

Path corners and combat points by name; authored duplicates keep the first.

Spawned monsters wait, like TRIGGER_SPAWN ones, for the spawner.

Arena bots run at Q3's g_speed of 320 like any player.

Passion encounters still place Q3 characters at these spots.

Q1 barrels are brush models spanning 0..32 from their origin.

Opponent movement uses the same eye/body contract as the player.
Q3 SelectSpawnPoint lifts a spawn 9 units off its spot (q3dm19's
spots sit that close to the floor), as respawns here do.

G_AddBot's handicap is the bot's maximum health.

A Passion level's monsters are heard from their own archive.

Monsters move with their own box on their own game's maps.

Idle mutterings carry only a short way (ATTN_IDLE).

CG_Player: a Q3 body is three tagged parts on their own
animations, holding one of the shared weapon kits.

Q2 *_pain: below half health a monster shows its next,
bloodied skin (skinnum |= 1).

With the player's box (another game's map) the body's feet
are 24 below its origin; a model whose origin is at its
feet (Q2 mins z 0) is lowered to stand there.

One contiguous run and stand cycle: models such as the
Q2 soldier hold several run and stand families.

The bot's own botlib character, at the Q3 skill for this level.

oldone.qc finale_4 puts a player model down by the pit: 32 and
264 units back from her origin, turned to 290 degrees, on frame
1. It stands hidden until the finale ends.

The item a monster drops waits, hidden, until the monster dies.

The map's targets belong to the last form of the boss.

Q3 single player: the podium and every competitor's stand-in.

Q2 turret drivers ride their breach and fire its rockets.

## prepare_podium

g_arenas.c SpawnPodium and SpawnModelOnVictoryPad need the podium model and a
body for every competitor. Bots' stand-ins share their bodies; the human's is
Sarge, with every weapon it might be holding, and the same body follows the
player to be seen in mirrors.

Keys are "q3:models/players/<model>:<skin>".

The player's own body, seen only in mirrors and portals.

## player_voice

The directory of a model's player sounds; models without their own use
Sarge's, as CG_LoadClientInfo falls back to the default model.
