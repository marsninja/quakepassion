# orientation

Orthonormal model frames: local +X forward, +Y left and +Z up.

## quake_basis

Quake `[pitch, yaw, roll]` degrees (AngleVectors: positive pitch looks down).

## change_yaw

Q1 PF_changeyaw / Q2 M_ChangeYaw: turn from `current` toward `ideal`
(radians) by at most `speed` degrees, the short way round.

## blend_basis

`share` of the way from one orientation to another (no turn is the
identity), re-orthonormalised: a mover's turn between two physics ticks.
