# studio_project_tests

## test a project is read from its manifest and written back the same

Scenes are written in order whatever order they were added in, so two
versions of a manifest compare line by line.

## test a manifest keeps what it does not understand and refuses what would mislead

An unknown game, a build it has no word for and an add-on outside the
project are not taken; a scene named twice is there once.

## test an add-on names the folders of textures and prefabs beside its file

Nothing above the add-on's own file, and nothing from the root.
