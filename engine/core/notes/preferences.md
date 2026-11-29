# preferences

The user's configuration, independent of world snapshots: the engine-wide
archived cvars in one settings file and each game's key bindings beside it,
both written as console scripts the shell runs (Host_WriteConfiguration's
config.cfg), so a line typed at the console reads the same in the file.

The settings file began as a row of numbers (versions 1 to 3); such a file is
read as the cvars that replaced those settings.

## Preferences.folder

Where the files live: `home`, else QP_CONFIG_DIR, else HOME.

## Preferences.bindings_path

A game's key bindings (the part of each game's config.cfg that stays
with that game).

## Preferences.current

Whether the settings file is the current, complete kind.

## Preferences.settings_text

The settings as console text: the file itself, or an earlier version's
numbers as the cvars that replaced them ("" when there is no file).

## Preferences.save

Write the archived cvars (Cvar_WriteVariables' seta lines).

## Preferences.forget_bindings

Drop a game's saved bindings, so its defaults apply again.

## Preferences.save_bindings

Write a game's bindings (Key_WriteBindings).

## legacy_settings

Settings versions 1 to 3 (fov, sensitivity, invert, fly speed, frame
limit, culling, overlay, volume, then god mode and skill) as the cvars that
replaced them. The vertical field of view becomes fov's 4:3 horizontal angle
and radians per pixel become sensitivity at m_yaw 0.022, so the view and the
mouse feel as they did.

## legacy_number

`value` rounded to 1/`scale`, written without a trailing ".0".
