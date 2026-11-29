# qp

What a script of a QuakePassion project may touch: the level it is run
on, as a graph of its entities, and the few things it may ask of the studio.
A script is a walker; it is set down on the entity it is attached to (or on
the level itself) and walks from there. Nothing it does reaches the studio
but what it asks for here.

## ASKED

What the script has asked for, in order: the studio reads these.

## word

One word of a request: spaces and line ends cannot break it.

## Thing

An entity of the level: its number in the document, its class and its
fields as the map has them.

## Thing.put

Ask that a field of it be set.

## Thing.fire

Ask that it be fired, as what targets it would fire it.

## Thing.pick

Ask that it be selected in the studio.

## Level

The level: what holds every entity.

## Level.say

Say something in the studio's status bar and console.

## Level.add

Ask for a new entity of a class at a place, with fields.

## Holds

The level holds an entity; an entity fires another (its `target` is the
other's `targetname`); an entity is in the group that holds it.

## read_level

Build the level's graph from what the studio wrote: every entity a
Thing the Level holds, with a Fires edge wherever one targets another.

## attached

The entity the script is attached to, when it is attached to one (the
studio says a number below zero for the level itself).

## write_asked

Write what the script asked for, for the studio to read.
