# levels

Game-level sources feed the same runtime world and renderer.

## override_folder

Where edited entity lumps are kept: QP_OVERRIDES, else a folder beside the
settings (QP_CONFIG_DIR, else HOME).

## override_path

The file holding a map's edited entities.

## saved_entities

A map's saved entity edits ("" when it has none).

## open_built

A level from data already built: a scene the studio compiled.

## made_sky

A made level's sky, read through the archives its forge has open, else ones
opened for it. A level whose archives lack its sky is drawn without one.

## open_level

Open a level. Its entities are the map's own unless edits were saved for
it (the studio's overrides) or `entities` supplies them; `entities=""` asks
for the map as shipped. `built` is the level's data when it was made rather
than loaded.

The level's graph, which the breadcrumb trail and the player bot plan
by: its essence, as Passion's corpus keeps it (reading one here would
take seconds).
