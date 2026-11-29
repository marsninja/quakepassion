# entitylook

An entity as its game shows it when it is spawned: which model or sprite,
with which skin, at which frame; and where the corners of a sprite stand
when it faces the eye.

## is_sprite

Whether a file is a sprite: a flat picture that always faces the eye.

## class_sprite

The sprite a game shows for a class whose rules name no model (""
when it shows none): Quake's bubbles rising through water.

## EntityLook

What an entity is shown as: the game whose files it is read from, the
model's or sprite's file there, and the skin and frame it is spawned with.

## EntityLook.key

What it is kept under once read: the frame is not part of it, since
every frame of a model is read with it.

## PreviewLook

A look once read: a model with a kept picture's name for each of its
surfaces ("" for a surface whose skin did not read), or a sprite's one
picture and how large it stands in the world.

## PreviewLook.skinned

Whether there is anything of it to draw with its own colours.

## sprite_corners

The four corners of a sprite that faces the eye, about a point: top
left, top right, bottom right, bottom left, as the eye sees them. `right`
and `up` are the view's own.

## stood_at

A point of a model where it stands in the level: turned about the
upright axis (by the turn's cosine and sine) and moved to where the entity is.

## frame_shown

The frame of a model that is shown when frame `wanted` is asked for and
it has `count`: the last when there are not so many, the first when there
are none to choose from.
