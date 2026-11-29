# collision_tests

## ramp_map

A 35 degree ramp rising along +x (walkable: normal z 0.82), topped by a
flat floor at z 40 when `crest` is set.

## slab_map

A Q1-style clip hull, top down: open above z=60, a slab from 50 to 60
(split at 55 into two solid leaves when `split`), open from 0 to 50 and
solid below the floor at 0.

## test an escaping trace leaves the solid it starts in as SV_RecursiveHullCheck does

Normally a start in solid is where the trace ends.

Escaping, it runs on out of the slab and stops on the floor below.

Out of the slab with nothing below: no floor, fraction 1.

Never out of it: all solid.

From open space an escaping trace is an ordinary one.

Solid meeting solid before any open space gives up all solid, even
though open space lies beyond ("never got out of the solid area").
