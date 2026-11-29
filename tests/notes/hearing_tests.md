# hearing_tests

Which sounds reach the player: Q2's PHS and area test for started sounds
(SV_StartSound, SV_Multicast), the frame test for looping ones
(SV_BuildClientFrame's fat PVS), Q3's PVS for everything, and Quake's
sending every sound to everyone.

## row_level

Three leaves in a row along x, one cluster each: leaf 0 is x > 0, leaf 1
between -64 and 0, leaf 2 beyond -64. `areas` gives each leaf's area.

## q2_vis

A Q2 visibility lump of three clusters: each cluster's PVS and PHS row
as one byte of bits.

## reach

The listener at `eye`, 22 units above its origin.

## test CM_ClusterPVS and CM_ClusterPHS rows answer one cluster at a time

CM_DecompressVis: a zero byte and its count stand for that many empty bytes.

Q3: rows of cluster_bytes bytes after the two counts.

An unvised map hears and sees everything.

SV_FatPVS: the leaves within eight units of the eye.

## test Q2 sends a started sound to its PHS and a loop with its entity's frame

From cluster 0: 1 is seen, 2 is not. Cluster 2's sounds carry to 1 only.

ATTN_NONE and CHAN_NO_PHS_ADD sounds go to everyone.

A loop is heard while its entity is in the frame: the eye's fat PVS.

Within eight units of the next leaf, its PVS counts too (SV_FatPVS).

Explosions are multicast to the PHS, impacts to the PVS; a missile's
flight loop rides on the missile.

## test SV_Multicast sends a sound only across connected areas

Use_Areaportal opens it: the same sound now carries.

## test Q3 sends sounds with their entities: the eye's PVS, no PHS

EV_GENERAL_SOUND rides on an entity outside the PVS; EV_GLOBAL_SOUND
is broadcast.

No fat PVS: the eye's own cluster decides.
