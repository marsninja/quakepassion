# studio_lightjob_tests

## test a level lit a few faces at a time comes out as one lit at once

No lamps: no job.

## floor_top

The floor's top face of a compiled yard.

## sample_light

The light of one sample of a face's steady layer: column x, row y.

## test light bounces off what it lights into the shadows

The wall's side the lamp lights takes light back from the lit floor
before it, more toward its foot.

The floor takes some back from the wall, and never loses any.

## test a face whose material glows lights what is near it

In the dark, so the world's least light does not hide what the glow gives.

The wall's side facing the floor's west half glows (Quake II's light flag and value).

## test a switched light and a flickering one each light a layer of their own

A layer of samples for each style the face has.

The switched lamp is not in the steady layer: lit without it, that
layer is the same.

## test a grid of light for models, dark only inside the brushes

Beside the lamp it is lit.

Kept with the build and given back.
