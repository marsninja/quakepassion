# host

What a tool of the studio is, and what it may ask of the studio.

A tool lives in a module of its own and imports this module, never the
studio: a native build analyses again, from source, everything a changed
module imports, so a tool that imported the studio would cost as much to
rebuild as the studio does. The studio hands each tool a ToolHost and
implements it; a tool keeps its own state.

The methods are abstract so that what is defined in other modules is reached
through the bases (see Workbench).

## PanelSpec

A box a tool shows floating over the studio: words to edit, with their
lines numbered, what the tool has to say of them beside, and buttons. When
the words are let go (Ctrl+Enter, a press elsewhere) the studio runs
`order`; the tool then asks for the words as they stand.

## PanelSpec.bars

Bars to drag: what each is called, how far along it is from 0 to
1, and the command run with the new value when it is let go.
With no `order` the box has no words to edit, and the bars and
notes are all of it.

## PanelSpec.wide

Where the box first stands: its width and height, and whether
against the right edge (beside the view) rather than in the middle.
None but the defaults when zero.

## ToolHost

What the studio does for its tools.

## ToolHost.say

Say something: in the console, and in the status bar.

## ToolHost.navigation

The level's navigation: what was baked in the studio, or a shipped
arena's own. None when there is neither.

## ToolHost.navigation_mark

A number that changes when the baked navigation does.

## ToolHost.line

Draw a line in the level view being drawn.

## ToolHost.picture

A material's picture with its colours in `rgba`, four bytes a texel,
however the material is kept (a game's texture, an image file of the
project's). None when nothing holds that material.

## ToolHost.palette

A game's 256 colours, 768 bytes; nothing when its archives are not here.

## ToolHost.folder

Where files of a kind are kept: "textures" for the image files that
are materials, "scenes" for saved scenes, "scripts" for a project's
scripts, "" for the open project's own folder ("" back when there is
none).

## ToolHost.read_file

A file out of a game's archives, or None; and every file's name there.

## ToolHost.files_changed

Files have been written where the studio lists them: list them again.

## ToolHost.run

Run one of the studio's own commands, as its words; and the scene
being edited now (a command may have changed which that is).

## ToolHost.materials_shown

The materials the browser lists now; the row of frames a material
is one of (itself alone when it does not move); and whether a
material is drawn warping, as the games draw their liquids.

## ToolHost.show_picture

Show a picture in the browser in place of a material's own: `rgba`
is four bytes a texel.

## ToolHost.panel

Show a box of the tool's own under a name (or show it anew), give
the words in it as they stand ("" when it is not open), and close it.

## ToolHost.playing

Whether a game is being played from the studio, and the names that
have fired in it so far, in order.

## StudioTool

A tool: the studio asks its tools each command before its own, lets them
draw in the level views, and takes their lines of the dump and settings.

## StudioTool.commands

The commands it answers that the studio does not already declare:
name, usage, description.

## StudioTool.command

Run a command if it is this tool's. False when it is not.

## StudioTool.draw_through

Draw in a level view as its camera sees, through the walls.

## StudioTool.tick

A frame of the studio has passed: `dt` seconds of it.

## StudioTool.dump_lines

Its lines of the dump, each beginning "studio: "; none when it has
nothing to say.

## StudioTool.settings_lines

The commands that would set it again as it stands, for the settings.
