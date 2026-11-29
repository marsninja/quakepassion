# film

Films made by code: the games' cinematics (Quake II's .cin, Quake III's
.RoQ) stood in for by a title card that plays like a film: a slow drift of
nebula behind the film's title, with a low drone under it.

What the bake writes for a film is not pictures but the film's recipe, a
few lines of text under the film's own name: a signature, the title, how
long it runs and its seed. The cinematic player (engine/core/cinematic.jac)
knows the signature and plays it with `GeneratedFilm`, which draws each
picture as it is asked for.

## film_title

What a film's name says it shows, as a title.

## film_recipe

The recipe the bake writes in a film's place.

## GeneratedFilm

A title card that plays as a film.

## GeneratedFilm.next_picture

A small nebula drawn at a quarter size and stretched, moving slowly.

A drone under it: two low tones a fifth apart, fading with the picture.

## open_generated_film

The film a recipe describes.
