# studio

The studio: QuakePassion's editing mode.

`edit` (F8) turns the running game into a document. The level's entities
become a Scene (document/scene.jac), shown in a tree and an inspector built
from the interface toolkit (ui/), and in the level itself as boxes that can be
picked. Play rebuilds the world from the document and hands the window back
to the game; Stop returns to the document as it was left.

Everything the studio does is a console command (`ed_*`), which is what its
buttons, menus and keys run. The `ui_*` commands script the pointer and the
keyboard, so a config file can drive the interface for validation.

raylib's immediate batch, for the faces of the model being edited.

The studio's archives changed in place: a PAK's or a PK3's files listed,
one put in or put in place of another, one or a folder dropped.
Declarations live in studio.jac.

The studio's asset explorer and archive packing. Declarations live in
studio.jac.

The studio's bones for a model being edited: made and jointed, given
points to carry by weight, turned by command or by dragging an end, spread
between frames, and shown with the points they carry in their colours.
Declarations live in studio.jac.

The studio's level converter, leak finder and duplicators. Declarations
live in studio.jac.

The studio's entity classes: the inspector's typed fields, the class
list, options as boxes to tick, and the shapes built of brushes.
Declarations live in studio.jac.

Axis views held to a band of depth, with what lies outside it greyed or
left out and the band drawn in the other views; and axis views turned off
their axes, with a compass that says how. Declarations live in studio.jac.

The studio's table of the Passion districts' materials: listed, a slot
given another material, a district another name, checked against the
archives, and put back. Declarations live in studio.jac.

The studio's open documents, the files opened lately, the selection's
menu, the console's last lines and how maps are written. Declarations live
in studio.jac.

More than one document of each kind open at once: the models being
edited, the shader scripts and the textures. The one in hand is where it
always was (the model in `model_doc`, the script in `shader_file` and the
rest); the others are parked beside it, each with what is its own, and a
tab takes one in hand by parking the one that was. Declarations live in
studio.jac.

Things dragged from the side panels and dropped in a view: a material on
the face under the pointer, an entity of a class where the pointer is, a
prefab resting there. The press that began the drag has already done what a
click does (taken the material in hand, added the entity or the prefab where
the camera looks); the drop puts it where it was dropped. Declarations live
in studio.jac.

The studio's look at the level as a skill or mode would spawn it, the
skill options in an entity's form, and values replaced across entities.
Declarations live in studio.jac.

The studio's edits by face: faces dropped and turned, brushes stood on
faces, side flags, detail and diggers. Declarations live in studio.jac.

The studio's figures: a Quake III body put together from its legs,
torso and head as the game joins them, and a weapon as it is held in view,
each shown as one model. Declarations live in studio.jac.

The studio's finding: tags hung on the explorer's files, and what there
is to know of a texture. Declarations live in studio.jac.

Entities that carry the game whose rules they run under, and the spots
bots camp at. A scene of the studio's own is no one game's: an item, a
monster or a fixture in it spawns by the rules of the game named in its
`asset_game` field, as in a generated level. Declarations live in
studio.jac.

The studio's groups: their rows in the scene tree and the switches each
keeps for itself (how it shows, whether clicks pass it by, whether builds
leave it out, the colour of its outlines). Declarations live in studio.jac.

Help for the control under the pointer, hints that fly beside it, and a
name typed over a row of the scene list. Declarations live in studio.jac.

Faces laid through whole points again, and tilted to whole angles.
Declarations live in studio.jac.

The studio's handles on a face for its material: a dot that slides it,
and an arm along each way it runs that stretches and swings that way, or
turns both. Declarations live in studio.jac.

How the level views share the room, which side each side panel is on, and
layouts kept by name. Declarations live in studio.jac.

The studio's clipboard, prefabs, library and logic graph. Declarations
live in studio.jac.

The studio's box handle: one handle round the selection that moves it,
turns it, sizes it and shears it; and the same changes said in numbers.
Declarations live in studio.jac.

Faces linked to stay in one plane, two brushes cut to meet in a seam,
and corners merged. Declarations live in studio.jac.

A game played from the studio, watched: which of its signals fire and in
what order, firings that hold the game still, and the live player and
signals looked at and changed while it is held. Declarations live in
studio.jac.

A held game's opponents, doors and pickups: called over, and changed by
their numbers. Declarations live in studio.jac.

The studio's log panel: the console's last lines kept in sight along the
foot of the level views, and scrolled back through. Declarations live in
studio.jac.

The studio's colours, its bars shown, hidden and moved, the floating
windows kept between sessions, and the shape dialog. Declarations live in
studio.jac.

The model editor: a model as a graph to edit, shown in the explorer's
model view; its points and triangles picked, moved and reshaped; its frames
copied, named and dropped; read and written as MD3 and OBJ. Declarations
live in studio.jac.

The studio's model files: a model written as each game's own file or as
a work file that keeps everything, and read from them. Declarations live in
studio.jac.

How the model being edited is shown and handled in its view: its faces
drawn solid or with its skin, how the view turns, the three handles of what
is picked and the axes it may not move along, how its marks are drawn, and
its points' own colours. Declarations live in studio.jac.

The studio's navigation: a built scene's level graph (`engine/level/`),
read off the level as the game plays it, routed over by the games' bots,
drawn in the views, and proven: a scene can be finished when its graph
proves clean. Declarations live in studio.jac.

What an entity needs that is not there: a class its game has, and the
sounds and models its fields name. Declarations live in studio.jac.

Programs outside the studio (one kept for each kind of file, files opened
with it, image files read again when one changes them) and how the mouse
steers the views. Declarations live in studio.jac.

The studio's overlays for brushes that are not walls: the volumes that
set things off, and the brushes a player never sees. Declarations live in
studio.jac.

The studio's curved patches. Declarations live in studio.jac.

The patch's material box: the selected patch's material, with the places
its control points lie at on it drawn over it to be dragged, and fields to
set one point, slide a row, a column or the whole by numbers. Declarations
live in studio.jac.

A game played from the studio held still and stepped, and how the level
is built. Declarations live in studio.jac.

How the explorer's model is offered and drawn: how fast, which frames,
with frames between; with or without the faces turned away; every point
ticked; and its box kept as a part. Declarations live in studio.jac.

Entities drawn as the game would show them: a pickup, a monster or a
fixture as the model its own game's rules give it, standing where the entity
is and facing the way it faces. Declarations live in studio.jac.

Projects (a folder with a manifest, scenes, prefabs and textures of its
own), add-ons of entity classes read from text files, and what each game
is set up with. Declarations live in studio.jac.

The studio's pruning: sides that make no face taken out of brushes, and
brushes that enclose nothing taken out of the scene. Declarations live in
studio.jac.

The studio's maps for other tools: a scene written as a map in Valve's
form, the classic one or Quake III's own, and a Quake III map's materials
found among the game's when it is opened. Declarations live in studio.jac.

What clicks pick, and editing kept to the selection. Declarations live in
studio.jac.

The studio's scene tree said in words: every row it shows now, for a
script or a person at the console to read. Declarations live in studio.jac.

The studio's scenes of brushes: building them into levels, opening and
saving them as maps, and drawing, picking and reshaping their brushes.
Declarations live in studio.jac.

The studio's clicks through what is in front, steps to the selection's
kin, kept sets, the tour of a selection and the swap. Declarations live in
studio.jac.

The studio's keys bound by hand, its list of settings, the numbers along
the grid and the developer's readout. Declarations live in studio.jac.

The studio's settings by subject in a box, each also a console variable,
and colours of the studio's own set by hand. Declarations live in
studio.jac.

The shader box: the shader in hand as a list of its own lines and of its
stages' lines, each a field to change, with stages added, moved and
dropped; and its preview, drawn on a square in the explorer's model view
by the engine's own model shader stages. Declarations live in studio.jac.

Quake III shader scripts opened, changed a line or a stage at a time,
checked and saved. Declarations live in studio.jac.

The shader script as text in a box, with what is wrong with it by line
and the shader in hand in brief beside it. Declarations live in studio.jac.

The studio's grid, remembered views, hiding, history and autosave.
Declarations live in studio.jac.

The model editor's skin: where a part's points lie on its picture, moved,
stretched, turned, flipped and laid flat; and the picture itself, painted on
the skin or through the model. Declarations live in studio.jac.

The studio's loop selection and its moves that end on something there.
Declarations live in studio.jac.

Sounds brought in and converted, a Quake II texture's own facts read and
changed, and the frames of animated textures. Declarations live in
studio.jac.

Seeing what a bake made, recipes of build commands, steps run by other
programs over the scene's map, and what they say gone to. Declarations live
in studio.jac.

Sweeps: an outline carried along a line or a path of entities, kept as a
group that remembers what it was swept from, to be swept again when the path
has moved. Declarations live in studio.jac.

Tabs beside the menu bar when more than one document is open (maps
and scenes, the model being edited, the shader script), and a list to
choose a field's file from. Declarations live in studio.jac.

The studio's terrain: making one, the sculpting brush, and heights as
grey images. Declarations live in studio.jac.

Folders of image files used as materials where they lie, and lists of
materials kept by name. Declarations live in studio.jac.

Boxes that tools show floating over the studio: words to edit with
their lines numbered, what the tool says of them, and buttons. Declarations
live in studio.jac.

The studio's faces, corners, wider selections and brush tools: their
commands, the face inspector, the rectangle that selects, the materials
gallery and the map check. Declarations live in studio.jac.

Fine work on a terrain: a corner shifted with the corners that go with it,
a plot of adjoining cells picked, outlined and worked on, and a terrain's
top or bottom shifted on its own. Declarations live in studio.jac.

The studio's turn and size handles, the pivot, inflating and the texture
lock. Declarations live in studio.jac.

Rows carried within the side panels' lists: a brush put on the entity
that is to hold it, a favourite put before another or in the trash.
Declarations live in studio.jac.

What a scene uses and what uses a thing: the materials on its brushes and
the sounds and models its entities name, each with whether an archive holds
it; and, for one of them, every brush and entity that uses it. Declarations
live in studio.jac.

The studio's small tools: a material replaced, snapping, lining up, face
picks spread, glue and counts. Declarations live in studio.jac.

The studio's views: zoom, the ruler along the selection, names on every
entity, a picture laid behind an axis view, the list of remembered views and
the camera swung round what is selected. Declarations live in studio.jac.

The weights dialog: the bone in hand, the weight it takes of the picked
points, and what carries each of them. Declarations live in studio.jac.

The studio's floating 3D windows: further views of the level, each in a
window of its own over the others, with a camera and a way of drawing of
its own. Declarations live in studio.jac.

## STUDIO_COMMANDS

The studio's commands: name, usage, description.

## Shape

An entity as the level view draws and picks it: its box and colour.

## class_tone

The colour a class of entity is drawn in.

## item_shape

An entity's box in the world: a brush entity's is its model's bounds; a
point entity's is sized by what it is. None for the world and for entities
that are nowhere.

## SolidLook

A brush as the level view draws and picks it: its outlines and the box
around them.

## SolidLook.dim

Its group shows it as outlines only, or keeps clicks off it, or
gives its outlines a colour of the group's own (-1 for none).

## Aim

What is under a point of the level view: an entity or a brush (and which
of its sides), and how far away.

## Port

One view of the level: the part of the window it shows through, and the
camera it looks with. The first is the free 3D camera; the others look along
an axis.

## Port.window

A floating window's: the window it is in, its number, and whether
it draws the level as outlines.

## StudioUi

The studio's widgets, kept by name so its code can reach them.

## StudioHost

The studio as its tools see it (see editor/tools/host.jac).

## StudioHost.navigation

A shipped arena's own, when it came with one.

## StudioHost.picture

Kept as a file's own bytes (a PNG, a JPEG, a packed TGA): read as the window reads it.

## StudioHost.palette

The last 768 bytes of Quake II's colour map picture are its palette.

## StudioHost.files_changed

What the project's folder of textures holds is read again.

## Studio.quiet

Frames since the scripted input last had a step to play.

## Studio.main

The free 3D camera, the level views, and the one the pointer is in:
`camera` is that view's, which the pointer's code looks through.

## Studio.floats_made

How many floating windows have been opened, to number the next.

## Studio.pick_kind

What a click in a view picks (all, brushes or entities), and what
was put away to keep editing to a selection.

## Studio.recent_materials

Materials lately taken in hand (the latest first), and those a
search across the games found, with what was searched for.

## Studio.nav_atlas

Navigation baked for the scene: its floors, the ways between
them, the grid they are on, the engine's mesh, and whether the
ways are drawn.

## Studio.nav_proof

The proof the last playtest made of the level graph (its route and
traps are drawn with it).

## Studio.nav_aas

The baked navigation's data, handed to the bots of a game played from the scene.

## Studio.tools

The tools kept in modules of their own, in the order they were added.

## Studio.log_panel

The log panel along the foot of the views: whether it is open,
how many of the console's lines it holds, and how far back it
is scrolled.

## Studio.marked_item

The entity marked for what is done from the mark later (-1: none).

## Studio.frames_listed

Whether the model editor lists the model's frames under its view.

## Studio.tag_held

A sprite's or a film's pictures in the explorer: whether they are
running, the time owed to the next, and which picture is kept.
The tag an Alt press took hold of in the model's view.

## Studio.weights_box

The weights dialog while it is open, and what it was last filled for.

## Studio.script_box

The shader script as text while its box is open: the box, the
words in it, what it was last filled for, words that did not
hold together (kept as typed), and a count of what was asked of
the script.

## Studio.reel_heard

How many bytes of a film's sound were handed to the engine to play.

## Studio.tabs_on

The tabs beside the menu bar: whether they are there (more than
one document is open), and what they were last filled for.

## Studio.theme_name

The colours ("dark" or "light"); whether the row of tools and the
status bar are shown, and whether the tools are under the views.

## Studio.floats_kept

What the floating windows were when the settings were last kept.

## Studio.shape_box

The shape dialog: its window while it is open, where it was left,
and what its fields hold.

## Studio.flyovers

Whether hints fly beside the pointer, and the field a name is
being typed in over a row of the scene list.

## Studio.split_x

How the level views share the room: the left views' share of the
width and the upper views' of the height, in hundredths; the rows
and the column they are laid in; whether the side panels have
changed sides; and layouts kept by name, as the words that set them.

## Studio.dock_tabs

Where each side panel is docked: left, right or float; the windows
the floating ones are in; and each panel's width when it is docked.

## Studio.over_piece

The part of a view its overlays are drawn in, when a floating
window covers the rest (the whole of it when this has no size).

## Studio.playing

A play session started from the document, to return from.

## Studio.moving

Dragging the selection in the level: where on its plane the drag
began, the height of that plane, and how far it has gone.

## Studio.preview_shift

Lights dragged: the level is lit where they would be left, coarsely,
while the drag goes on (by how much, when it was last lit so, and
whether the level shows such a light now).

## Studio.materials

Scenes of brushes: where their materials come from, what the scene
last compiled to, and the document's geometry count it was built at.

## Studio.archive

The same, when the games' archives are at hand, for listing them.

## Studio.resizing

Dragging a side of the selected brush by its handle.

## Studio.mode

What a click picks: "brush" (and entities), "face" or "corner".

## Studio.wire_axis

Views drawn as edges: the axis views, the 3D view.

## Studio.lining

A line or a rectangle being drawn in a view by a tool, and whether
the settings file has been read.

## Studio.boxing

A rectangle dragged out over a view, to select what is in it.

## Studio.corner_by

How far a dragged corner or edge has gone.

## Studio.gizmo

Which handles a selection shows (move, turn or size), how far a
dragged one has turned or stretched it, and what a turn snaps to.

## Studio.gizmo_axes

What the move arrows run along (world, local, view), and the one
of them a dragged selection is kept to (-1 for none).

## Studio.box_pull

What a drag of the box handle asks so far, and whether Shift is held on it.

## Studio.lay_shown

Whether a picked face shows handles for its material, and how the
material would lie as a drag of one stands.

## Studio.pivot_at

A pivot set by hand, and whether it is in force.

## Studio.tex_lock

Whether materials go with the faces a move, turn or stretch carries.

## Studio.tex_axis

Materials go with a move but keep to the world's axes through a
turn, a stretch or a shear (with `tex_lock`).

## Studio.gizmo_ways

The three ways the turn rings and size boxes go by, as last worked out.

## Studio.corner_lock

A corner moved takes with it the corners of other brushes that stand at the same point.

## Studio.ruler

A ruler along the selection in the axis views, a name on every
entity, and the picture laid behind an axis view.

## Studio.click_x

Where the last click was and how deep it went, so another there
goes to what is behind; and where a tour of the selection has got to.

## Studio.shelf

The group the materials tab shows, and pictures still to load.

## Studio.logic_shown

The logic graph in place of the level views.

## Studio.clip

What was last copied, as map text.

## Studio.lit

Scenes lit from their own lights, and how many samples the last was.

## Studio.assets_shown

The asset explorer in place of the level views: the games' files,
which folders are open, and the file being shown.

## Studio.model_now

The model the explorer shows: its frame, whether it plays, the
edges drawn, and the camera that goes round it.

## Studio.model_rate

How the model is played and drawn: frames a second, the frames
played (all when the last is below zero), round again or once,
with frames between, with the faces turned away, every point ticked.

## Studio.shader_box

Patches shown as the games make them, at the renderer's subdivision.
The shader box: its window and what it was last made for; and the
shader's preview, drawn by the engine's model renderer.

## Studio.patch_box

The patch's material box: its window, its picture pane, what it was
last made for, the material's size in texels, and a place being dragged.

## Studio.model_float_box

The model's floating window: its window, its view, and its own
way of looking at the model (turned and drawn nearer by itself).

## Studio.journal_of

The overdraw view: every face the renderer would draw from the eye,
added up, and how many there were in the view last drawn.
The journal kept for a crash: the scene it is of, the last step
seen, the states its latest steps left it in (each under the step's
name), and when one was last taken.

## Studio.light_background

Light baked a slice a frame, the studio going on meanwhile: whether
it is, and the bake under way.

## Studio.model_marks

How the marks on the model's points are drawn; the model being
edited as edges, filled or with its skin; and what its view turns about.

## Studio.model_lock

The axes picked points are not dragged along, and the handle held (-1 for none).

## Studio.points_tinted

The model's points shown in the colours they were given.

## Studio.skin_pattern

What the skin's brush lays its colour in, and how wide its squares are.

## Studio.frozen

Clicks in the level leave the selection alone.

## Studio.build_ms

How long the level last took to build, in milliseconds.

## Studio.tagged

The face brushes are glued against, as its plane and what it was.

## Studio.tagged_side

The tagged face itself, for its material and how it lies; and a
stroke of the material in hand across faces, with the last one it touched.

## Studio.tag_planes

Every tagged face: its plane and what it was called; and the first one's brush and side.

## Studio.brush_radius

The sculpting brush, whether a stroke is being drawn, drags since
its last dab, and where on a terrain the pointer is.

## Studio.sculpt_land

The terrain under the pointer, by its number (-1 when none).

## Studio.rect_brush

The rectangle brush: whether a drag in sculpt mode draws a
rectangle to lift, how far outside it the lift falls away (units,
or a share of its shorter side as "50%"), its two corners while it
is drawn and the terrain it is drawn on.

## Studio.play_build

A build for playing takes everything; one for editing leaves out
what is hidden.

## Studio.play_only

Playing only what is selected; and how coarse the light is baked
(world units to a lightmap texel).

## Studio.vis_cell

How wide the cells are that a built level is cut into (none when
it is zero: the level is one leaf), and what the last bake did.

## Studio.cells_shown

The bake's cells drawn; recipes of commands by name; and the
light and cells of levels already built, by a mark of what they
were built of.

## Studio.portals_shown

The bake's portals drawn, and those read from a portal file.

## Studio.built_patched

Whether the last build was brought in line in place: only the
faces and brushes an edit changed packed again (patch_built).

## Studio.project

The project open and its folder; the add-ons loaded (each file's
classes), those of them kept in the settings; and what each game
is set up with ("q1.material" and the like).

## Studio.addon_labels

What add-ons bring beside classes: each one's name by its file,
and its folders of image files and of prefabs by its name.

## Studio.tex_links

Folders of image files used where they lie, by a name for each,
and lists of materials kept by name: those of the studio's own
settings (a project keeps its own in its manifest).

## Studio.assoc

The program kept for each ending of file; the image files in use
and when each was last changed, looked at twice a second; and how
the mouse turns the camera and the wheel moves it.

## Studio.outside

How a view held to a band of depth shows what lies outside it
("whole", "grey" or "hide"), and the camera of the view being drawn.

## Studio.fired_seen

A played game watched: each signal's count when last looked at,
how often each name has fired and in what order, the names whose
firing holds the game, and whether each firing is named aloud.

## Studio.graph_over

The scene's logic drawn over the game as it runs: whether it is,
the game's own time played since it began, and when each name last fired.

## Studio.shader_file

The model being edited (none when the explorer only shows one),
the revision of it that is drawn, and whether its box and its axes
are drawn with it.
A plot of a terrain: the cells picked to work on, whose terrain
they are, and how far apart in height cells and corners may be
and still go together.
The shader script open: its file, its shaders, which is in hand,
what was wrong with how it was put together when read, and
whether it has been changed since.

## Studio.models_parked

The other documents open: models and shader scripts not in hand,
and the textures open as documents (by "game:file") with the one shown.

## Studio.models_shown

Entities drawn as their game's models in the 3D view: whether,
each model's edges once read, and how many were drawn last.

## Studio.models_skinned

Entities drawn with their skins (and sprites as their pictures),
not as edges; what was read for that, by look; and how many were
drawn so in the view last drawn.

## Studio.model_skin

What a click in the model's view picks ("faces" or "points"), how
far the pointer has gone since it was pressed there, and how far
the picked points are being dragged.
The picture being painted for the model, the colour and brush it
is painted with, how many dabs it has had, whether it is shown
under the model, and the widget that shows it.

## Studio.skin_drag

A drag on the skin's picture: how far the picked points' places
would go (a share of the picture across and down), and where it began.

## Studio.library_view

The Library tab's picture of a prefab, which prefab it is of, and
the words its rows are found by.

## Studio.tool_boxes

Boxes that tools show: each one's window and words by its name,
what it is to show, and those to be filled again.

## Studio.nest_picks

The collision hulls a navigation bake leaves out (what moves, when doors are taken as open).
The scene's count of picks when its groups' groups were last picked with them.

## Studio.bone_now

The bone in hand, whether points show their bones' colours, and a
bone's end being dragged: which, from where, and how far round.

## Studio.favourites

The classes kept as favourites.

## Studio.grid_shown

The axis views' grid shown, with numbers along its edges; levels
drawn in flat tones in place of their textures; keys bound by
hand; and the developer's readout in the status bar.

## Studio.key_layers

Keys bound by hand: a keyboard of the engine's for each way Ctrl
and Shift are held (document/chords.jac), apart from every game's.

## Studio.memory_mb

What the program holds in memory, asked of the system once a
second while the readout is shown (0 until it has answered).

## Studio.line_width

How many pixels wide the studio's own lines are drawn in the views.

## Studio.autocaulk

Whether a shape is built with the faces inside it caulked.

## Studio.images_shown

Whether duplicators' images are in what is built.

## Studio.doc_views

Where each open document's 3D camera was left, how maps are
written, and where a right press began.

## Studio.spawn_mode

The skill or mode the level is shown as it would spawn for, and
what that hides.

## Studio.autosave_clock

Seconds since the scene was last autosaved, and the revision it was at.

## Studio.setting_table

The settings as a table (document/settingstable.jac): what each
is now, the console variable that says so, a count of how often
they have been kept and the mark the variables were last set at;
the box of them by subject, and colours set by hand.

## Studio.leak

The way out the leak finder last found.

## Studio.host

The studio as its tools see it.

## Studio.add_tool

Take a tool on: its commands are the studio's from now on.

## Studio.plugin_command

Offer a command to the tools, first added first. False when it is none of theirs.

## Studio.say

Say something: in the console, and in the status bar.

## Studio

------------------------------------------------------------------
Entering, leaving, playing

------------------------------------------------------------------
The interface

------------------------------------------------------------------
The frame

------------------------------------------------------------------
Drawing

------------------------------------------------------------------
Scenes and brushes (impl/studio.scenes.impl.jac)

------------------------------------------------------------------
Faces, corners, wider selections and brush tools (impl/studio.tools.impl.jac)

------------------------------------------------------------------
The clipboard, prefabs, the library and the logic graph (impl/studio.library.impl.jac)

------------------------------------------------------------------
Entity classes, typed fields and shapes (impl/studio.classes.impl.jac)

------------------------------------------------------------------
Converting levels, the leak finder and duplicators (impl/studio.build.impl.jac)

------------------------------------------------------------------
The asset explorer and archive packing (impl/studio.assets.impl.jac)

------------------------------------------------------------------
The grid, remembered views, hiding, history and autosave (impl/studio.shell.impl.jac)

------------------------------------------------------------------
Terrain (impl/studio.terrain.impl.jac)

------------------------------------------------------------------
Curved patches (impl/studio.patch.impl.jac)

------------------------------------------------------------------
The patch's material box (impl/studio.patchbox.impl.jac)

------------------------------------------------------------------
Several documents of each kind (impl/studio.docset.impl.jac)

------------------------------------------------------------------
The shader box and preview (impl/studio.shaderbox.impl.jac)

------------------------------------------------------------------
Turn and size handles, the pivot, inflating and the texture lock (impl/studio.transform.impl.jac)

------------------------------------------------------------------
The box handle, and shears and other changes by number (impl/studio.linear.impl.jac)

------------------------------------------------------------------
Handles on a face for its material (impl/studio.layhandle.impl.jac)

------------------------------------------------------------------
Keys bound by hand, the settings list, flat tones, grid numbers, readouts (impl/studio.settings.impl.jac)

------------------------------------------------------------------
Open documents, recent files, the selection's menu, the log (impl/studio.docs.impl.jac)

------------------------------------------------------------------
Entities by skill and mode, values replaced, the logic audit (impl/studio.entities.impl.jac)

------------------------------------------------------------------
A played game held still and stepped; how the level is built (impl/studio.play.impl.jac)

------------------------------------------------------------------
A played game watched (impl/studio.live.impl.jac)

------------------------------------------------------------------
A bake seen, recipes, and other programs' steps (impl/studio.steps.impl.jac)

------------------------------------------------------------------
Projects, add-ons and what each game is set up with (impl/studio.project.impl.jac)

------------------------------------------------------------------
Programs outside the studio, files that change, the mouse (impl/studio.outside.impl.jac)

------------------------------------------------------------------
Bands of depth and oblique views (impl/studio.depth.impl.jac)

------------------------------------------------------------------
Sweeps: an outline carried along a path (impl/studio.sweep.impl.jac)

------------------------------------------------------------------
Sounds, texture facts and animated textures (impl/studio.sounds.impl.jac)

------------------------------------------------------------------
Entities as their game's models (impl/studio.previews.impl.jac)

------------------------------------------------------------------
Shader scripts (impl/studio.shaders.impl.jac)

------------------------------------------------------------------
Entities' games and bots' camp spots (impl/studio.games.impl.jac)

------------------------------------------------------------------
Linked faces, seams and merged corners (impl/studio.links.impl.jac)

------------------------------------------------------------------
Things dropped in a view (impl/studio.drops.impl.jac)

------------------------------------------------------------------
The model editor (impl/studio.model.impl.jac)

------------------------------------------------------------------
How the explorer's model is played and drawn (impl/studio.playback.impl.jac)

------------------------------------------------------------------
The model being edited in its view (impl/studio.modelview.impl.jac)

------------------------------------------------------------------
Faces on whole points and whole angles (impl/studio.integral.impl.jac)

------------------------------------------------------------------
What clicks pick, and editing kept to the selection (impl/studio.restrict.impl.jac)

------------------------------------------------------------------
Navigation for bots, baked (impl/studio.nav.impl.jac)

------------------------------------------------------------------
Floating 3D windows (impl/studio.windows.impl.jac)

------------------------------------------------------------------
The Passion districts' materials (impl/studio.districts.impl.jac)

------------------------------------------------------------------
Bodies and weapons in view, put together (impl/studio.figures.impl.jac)

------------------------------------------------------------------
The model's bones (impl/studio.bones.impl.jac)

------------------------------------------------------------------
The model's skin (impl/studio.skin.impl.jac)

------------------------------------------------------------------
Groups: their rows in the tree and their own switches (impl/studio.groups.impl.jac)

------------------------------------------------------------------
Zoom, the ruler, names, a backdrop, remembered views, orbit (impl/studio.views.impl.jac)

------------------------------------------------------------------
Faces dropped, turned and built on; side flags; diggers (impl/studio.faces.impl.jac)

------------------------------------------------------------------
Clicks through, kin, sets, the tour and the swap (impl/studio.select.impl.jac)

------------------------------------------------------------------
Materials replaced, snapping, lining up, face picks, glue, counts (impl/studio.utility.impl.jac)

------------------------------------------------------------------
Commands

## Studio.enter

Take the window: the current level becomes the document.

## Studio.leave

Hand the window back to the game as it stands.

## Studio.load

Load a level on the studio's behalf. Commands still waiting (the rest
of a script) are held back until it is loaded: a load that changes game
runs that game's configuration, and with it everything waiting. False
when the level did not load; the host has said why.

Navigation baked for the level that was is of a world that is
gone: its areas went with it, and are not to be asked the way.

## Studio.play

Rebuild the world from the document and play it.

What is hidden while editing is in the level that is played.

The document does not load: back to it.

The navigation baked for the scene is the played game's: its bots route over it.

What fires is counted from the start of each game.

## Studio.stop

Return from a play session: the world is rebuilt as the document has
it, and the camera is where it was left.

## Studio.save

Write the document's entities where the level loader looks for them.

## Studio.revert

Forget every edit, saved or not, and reload the map as shipped.

## Studio.build

The menu bar, and beside it in the same row the open documents' tabs.

At the panel's foot, so that what is above it stands where it did.

At the foot, so that the rows above stay where they were: a
picture of the prefab the pointer is on, and a field to find by.

No fill: the model is drawn before the interface, and shows through.

## Studio.refresh

Bring the panels in line with the document when it has changed.

A scene's brush entities are their brushes; a shipped
map's are the map's models.

A selection made in the level opens its class in the list.

## Studio.list_scene

Fill the scene list: a row per class, and under an open class a row
per entity.

Listed under the group that holds it.

A group by its own name, with its switches, and its
brushes under it when it is opened.

## Studio.fill_form

Fill the inspector with the selection's fields.

## Studio.frame

A running mean of how long a frame takes, for the developer's readout.

The first answer is looked for sooner than the rest.

Ahead of anything already waiting, so a script's next line sees
what its click did.

A list opened by a dropdown follows the pointer too.

A group picked in a view or the list shows what it holds as picked.

## Studio.steer

The camera and the pointer in the level view.

The name typed over a row is done with: entered, or left as it was.

The pointer's code looks through the view the event was in.

Something dragged from a side panel and let go here.

A right click that did not travel, on something selected:
the selection's menu.

A press on a side handle resizes; one on something selected
starts moving the selection.

A press on the compass straightens the view.

A line, or a rectangle, from here to where the button is let go.

Alt and a drag paints the material in hand across faces.

With Alt a press picks the plot of cells there.

One corner of a rectangle drawn on the terrain.

The first dab of a stroke.

A press on nothing selected may become a rectangle.

With Alt it becomes a loop drawn freehand round what is wanted.

A turn or size handle let go: the drag becomes its command.
A press on a handle is never a click on what lies under it.

A press that travelled is a drag, whether or not it got
as far as a grid step: its end is not a click.

Each face once, as the pointer comes onto it.

The rectangle's other corner, while the pointer is over its terrain.

A dab every few moves of the pointer, so a stroke builds up evenly.

A point of the loop wherever the pointer has gone a little way on.

With Alt an axis view is turned off its axis.

An axis view slides under either button.

With Alt the camera goes round what is selected.

The end of a drag is not a click.

The selection is frozen: a click is only a click.

The eyedropper: the material under the pointer.

Clicked again in the same place, a click goes to what is behind.

## Studio.shortcuts

The keys no field took.

A key bound by hand comes before what the studio gives it.

Flying: the letter keys move the camera.

## Studio.on_view_plane

Where the line of sight through a point of the view meets the plane
that faces the camera through `anchor`.

## Studio.drag_selection

Follow the pointer with the selection, as seen: it moves in the plane
that faces the camera, so looking down drags it across the floor and
looking level drags it sideways and up. Shift keeps the move to the axis
it has gone furthest along; moves snap to the grid unless Ctrl is held.

Kept to one of the axes the handles run along.

## Studio.view_area

The rectangle of the level view the pointer's code is looking
through.

## Studio.watch

Look through one of the level views.

## Studio.showing

The level views showing: the first alone, or all four.

Two and three views are the first ports; both layouts of four show all.

## Studio.arrange_views

Lay the level views out: one, or four in a square.

A bar lies between the rows of four views, in place of the gap.

The views share the room by weight; a bar between them, where a
gap was, is dragged to share it out otherwise (ed_split).

The classic pair: the 3D view beside the plan.

The 3D view beside a column of axis views: two, or all three.

## Studio.apply_split

Share the room among the level views by the split now set.

## Studio.layouts_command

The views' split, the side panels' sides and layouts kept by name.

Where the panel's grip was let go: near an edge it docks there, else it floats.

Its width as docked, kept for when it is docked again.

As the settings have it: the name and the words that set it.

## Studio.tabs_words

The open documents and which is shown, as one line: the tab strip is
filled again when it changes.

## Studio.tabs_command

Go to an open document by its tab, or choose a field's file from the
game's own.

Back to the level views first.

The model, not a texture, is what the explorer shows now.

## Studio.place_bars

Put the menu bar, the tools, the views and the status bar in the
order now set, leaving out what is hidden.

## Studio.float_settings

The floating windows as the commands that open them again.

Opened again in this order they take these numbers.

## Studio.keep_floats

Keep the settings when a floating window has been moved, sized or flown.

Moved, sized or flown since the settings were kept.

## Studio.show_shape_box

Open the shape dialog, or fill it again from what its fields hold.

## Studio.looks_command

The colours, the bars, and the shape dialog.

A field still being typed in is kept first.

## Studio.reel_step

Go to the next picture of the sprite or film shown (the one before,
going `back`). False when there is none to go to.

A film played has its sound played with it, through the cinematic channel.

## Studio.tag_under

The tag nearest a point of the model's view, within reach of the pointer ("" for none).

## Studio.tag_seen

Where a place of the model shows in its view, as "x,y" ("nowhere" when it does not).

## Studio.skin_from

A picture of a game's as a skin: a PCX, WAL or plain TGA, or the
n-th skin a Quake model carries. None when it does not read.

A Quake model carries its skins inside it.

A skin is solid all over: the games mark some colours by their alpha, which a picture to paint on has no use for.

## Studio.keep_weights_box

Fill the weights dialog again when what it shows has changed.

## Studio.material_frames

The row of frames a material is one of (itself alone when it does
not move), and whether it is drawn warping (impl/studio.sounds.impl.jac).

Each names the one shown after it, until the chain comes round.

## Studio.keep_script_box

The shader script as text (impl/studio.shadertext.impl.jac)

Fill the script's box again when the script has changed.

A button of the box may be held (a press on Save is what read the
words): it is filled again once the button is up.

Words that do not hold together are kept as typed until they do.

## Studio.tool_panel_set

Boxes that tools show (impl/studio.toolpanel.impl.jac)

## Studio.keep_tool_panels

Open and fill the tools' boxes that have something new to show.

A button of a box may be held: it is filled once the button is up.

What the tool says and the bars it offers scroll when they are many.

## Studio.script_command

Open or close the script's box, or read its words as the script.
False for every other shader command, which goes on to its own.

Whatever is asked of the script, the box shows it afterwards.

The box's own words when it is open (a command's words lose their
quotation marks on the way); else the words given, breaks as \n.

## Studio.help_lines

What the command table says of a command: its usage and what it does.

## Studio.help_command

Help for what the pointer is on or for a command by name, hints
beside the pointer, and an entity named over its row.

The studio's own book, in whatever program is kept for such files.

What the pointer is on: its hint, and the command it asks for.

A group picked with the groups it holds is the one to name.

The name itself: typed over the row, or said outright.

A field over the entity's row of the scene list, with its name to type over.

## Studio.layout_words

The layout as it stands, as the words that would set it again.

## Studio.place_sides

Put the side panels on the sides now set.

Each panel taken from wherever it was: a column, a floating window, the body.

Both on one side: one over the other in a column as wide as the wider.

Nothing on the left: the views first.

## Studio.pick

The entity under a point of the level view: the nearest whose box the
line of sight enters before it meets a wall.

What is tried, shown as outlines only, locked, or left out of this view.

A box the camera is inside is not something to click on.

A camera inside a wall sees through it, so nothing is hidden.

## Studio.views

The explorer's model, alone in its own view (in the first of
four, with views from above, the front and the side, when it is
laid out so).

The model's floating window, with its own way of looking at it.

A view held to a band of depth shows the level only within it
(unless what lies outside is to be shown whole).

A scene's own brushes are drawn by their outlines; a
shipped map has only its triangles to show.

The floating windows after, so that they are drawn over the rest.

## Studio.draw_grid

The grid behind an axis view: lines far down its line of sight, so
the level covers them. They are 16 units apart when that reads, else 64,
256 or 1024, and every fourth is brighter.

## Studio.draw_scene

The only view then is the explorer's model.

The shader as the game draws a model with it, moving as it moves.

Over faces that are filled the edges are fainter; over the skin there are none.

A view off its axis has no plane of its own to rule.

Outside the band of depth this view is held to: fainter, or not there.

The selection, what it targets and what is pointed at show through
the walls.

Where the drag would leave it, over where it is.

What it removes when it fires, in red.

Where the sculpting brush would fall, and how wide.

The way out of a level that leaks.

## Studio.draw

Over each level view, through its own camera: unless a menu, a
list or the palette is open over them.

Whatever floats over the views: their own windows, and the boxes.

Only where no floating window covers the view.

A floating window says its own name on its bar; and it draws
nothing where a window opened after it floats above it.

## Studio.draw_over_view

Names over the selection and over what the pointer is on, the selected
brush's handles, and the view's title.

The loop as drawn so far, and the line that would close it.

## Studio.is_built_scene

Whether the document is a scene of its own brushes rather than a
shipped map's entities.

## Studio.new_scene

Start a scene: a floor and a player start.

## Studio.show_scene

Load a scene's level and edit it.

Where the camera stands in the document being left, to come back to.

Above and behind the start, looking down at it.

## Studio.keep_built

Rebuild the level when the document's brushes have changed.

The drag is over: the level as the scene now has it, finely lit.

A way out found before the brushes changed may not be one now.

Loading a level takes the mouse for the game; the studio keeps it free.

## Studio.patch_built

Bring the level in line with the document in place, where only the
world's brushes moved or changed shape: False when it must be built
again.

The renderer packs the faces again where they were, and the world's
collision takes the brushes' new planes; if either cannot, the level
is built again whole.

## Studio.outline_solids

Bring the brushes' outlines in line with the document.

What it is for, when it is not a wall: shown in that kind's own colour.

## Studio.owned_shape

The shape of an entity made of brushes: the box around them.

## Studio.list_materials

Fill the materials list: the games' groups, and under an open group
its materials.

The words of the filter; what it says of size is the gallery's to answer.

The project's own image files, when it has a folder of them.

Folders from elsewhere, each under its name: what add-ons bring,
and folders linked to. Then the lists of materials kept by name.

A filter looks inside the groups already listed once, so typing
does not read every map.

After the games' own: what was lately in hand, and what a search found.

## Studio.aim

The entity or brush under a point of the level view.

Clicks pass every brush.

A click passes what is shown as outlines only, and what is locked.

An entity in front of every brush is what the pointer is on; a
brush entity's own brushes come before its box.

## Studio.handles

Where the selected brush's side handles are (when one brush alone is
selected): each side's index and the middle of its outline.

A patch shows the points that bend it.

One more, at their middle: the whole patch goes with it.

Anything but one lone brush: three arrows from the selection's
middle, one along each axis, to move it by.

Along the world's axes, the selection's own, or the view's.

Its corners, then the middles of its edges.

## Studio.grab_handle

Start dragging a side handle under the pointer.

An arrow seen end on cannot be taken hold of.

A mark's handle says nothing until it has been dragged.

An edge of another view's band: the drag starts where it is.

## Studio.preview_light

While only lights are dragged, light the level as they would be left,
at most four times a second and coarsely. True while that is so.

The lights put where the drag would leave them, the level lit, and the
lights put back: the scene itself is not changed until the drag ends.

## Studio.add_shape

Add a brush of a shape ("box", "cylinder" or "wedge") where the
camera looks, resting on what is beneath it.

Resting on what the camera looks at.

Let it down onto whatever is beneath it.

## Studio.scene_command

Run a scene or brush command. False when it is not one.

Kept among those lately in hand, the latest first.

## Studio.tool_command

Run a face, corner, selection or brush-tool command. False when it is
not one.

The picked faces' brushes become the selection.

From the tagged face on round its own brush, face to face.

The inspector shows what the document still has.

Flat tones in place of textures, a tone a material.

## Studio.select_wide

The wider selections of ed_select. False when the word is not one.

## Studio.grip_spots

The corners a handle of the selected brush stands for in corner mode:
one for a corner, two for an edge.

## Studio.select_in_box

Select what lies in a rectangle of a view.

A brush entity's brushes come with the entity.

## Studio.material_sizes

The size in texels of every material the selection's sides have.

## Studio.fill_gallery

Show a group's materials in the gallery.

A list of materials kept by name, in the order they were put on it.

What has been taken in hand, the latest first.

Only those of the size asked for: each is read to know its size.

## Studio.load_thumbs

Load a few of the pictures the gallery is waiting for.

Quake III keeps its images as files; the canvas decodes them.

## Studio.library_command

Run a clipboard, prefab, library or logic command. False when it is
not one.

Map text copied in another editor pastes too.

What it stood for, where it stood, sized and turned as it was.

Another name, or another folder of the shelf: the file goes there.

A linked prefab: one entity that stands for the file's contents.

A folder of prefabs: opened, or shut.

Shown in the explorer, as any file of a game is.

## Studio.read_fragment

A map file's entities and brushes, or none (and why is said).

## Studio.prefab_items

A prefab's entities and brushes with the prefabs it holds put in.

The prefabs it holds, each read the same way: not one that holds
itself, however far down, and no deeper than eight.

## Studio.prefab_change

Change how the selected instances differ from their prefab. False
when the command is not one of those.

Round the upright through where it stands, by so much more.

Only round the upright: the one number every entity has.

One more pair, after those it has.

## Studio.place_fragment

Add a map's contents so they rest where the camera looks.

Its middle over the point, its underside on it.

## Studio.expanded

The scene with every linked prefab put in as its entities and
brushes: what is built and played.

Makers' brushes are made before the diggers cut: a hole goes through a made wall too.
Each duplicator's images, made again only where what they copy has changed.

With the prefabs it holds put in, and changed as this instance says.

A linked prefab stands with the middle of its underside on its origin, sized and turned as it says.

## Studio.preview_library

Sketch the prefab the pointer is on in the Library tab.

What was last looked at stays until another thing with a picture is.

A model as its first frame's edges.

A sound as its shape.

## Studio.class_command

Run a class, option or shape command. False when it is not one.

Build the level again, lit or flat.

A shape left as the plain brushes it is made of.

A shape is a group that keeps its numbers, to be built again from
others: one brush (a cone, a ball) as much as many.

Where it stands: the low_corner corner of the brushes it has now.

## Studio.fill_fields

The inspector's rows for the fields the selection has, each edited
by its kind.

The class first, then the fields in the order the map has them.

The names links and names are offered, worked out once when asked for.

Words the player reads may run to several lines.

A class of the game's, or a name the map already uses: listed
under the field and narrowed by what is typed.

## Studio.fill_class

Under the fields: what the class is, its options as boxes to tick,
and the fields it knows that the selection does not have yet.

## Studio.build_command

Run a convert, leak or duplicator command. False when it is not one.

The size each of the level's textures is drawn at as a material.

A generated level's Quake textures go by their names alone: as
materials they are found by their maps too.

Looking at it from where the level was being looked at.

Whether what is built has the images in it at all.

The walker's work: which duplicators' images it made again and which it kept.

A group, or any entity made of brushes.

Loose brushes are grouped first.

## Studio.asset_command

Run an explorer or packing command. False when it is not one.

A sprite's or a film's pictures, as a model's frames are stepped.

On through the frames that are played: round again, or to the last of them.

The game's own sound player reads from the game that is loaded.

A file or a folder of a game's archives let go on the project's own rows: copied into it.

Everything under a folder of a game's archives: ed_extract folder <game>:<folder> [to].

The files its materials are in, where the games keep one each.

## Studio.show_asset

Fill the explorer's side with the file being shown.

The model being edited has the panel.

A shader's preview: the square it is drawn on, turned by a drag.

A sprite's or a film's pictures: stepped and played as a model's frames are.

Another picture of the run: it takes the one picture's place.

## Studio.set_frame

Show a frame of the explorer's model.

The model being edited goes to the frame the view shows.

## Studio.turn_model

The model view: turned by a drag, played a frame at a time.

A click or a drag that was for the model being edited.

What the view looks at goes the other way from the drag, so that the model goes with it.

The eye stays where it is: what it looks at swings round it.

At its own pace (ten frames a second unless told, as the games play most of them).

## Studio.shell_command

Run a grid, view, hiding, history or autosave command. False when it
is not one.

The plane that holds the line and the view's own line of sight.

In the 3D view the rectangle is drawn on the level it would stand on: the height of
the selection's middle, or of the origin, on the grid.

The rectangle, and sixty-four units along the line of sight: up
from the anchor's height in the top view, about it in the others.

Every layer that was off is on again too.

The underside of the selection, from the boxes of what is selected.

From just under its middle, straight down to what stops it.

Every edit made, oldest first, and then those undone, the next to be done again first.

The newest edit first: choosing one undoes it and all after it.

And forward again: choosing one does it and all before it again.

The scene in hand's name, or that of the autosave it was opened from.

## Studio.autosave

Write the scene to its autosave file when it has changed and enough
time has passed (or at once, when `now`).

What the latest steps left, taken now if it has not been.

Beside it, the states its latest steps left it in: after a crash
any of them can be opened again (ed_recover).

## Studio.draw_marks

What a selected entity says of itself in the level: the way it
faces, and how far a light reaches.

An arrow the way it faces.

How far it lights, as a ring in each of the three planes.

The cone it shines in: its edge as far as it lights, and the way it points.

## Studio.settings_path

Where the studio's own settings are kept between sessions.

## Studio.keep_settings

Write the settings: the grid, the layout, how views are drawn, the light and the brush.

Not before what was kept has been read: it would be written over.

## Studio.settings_lines

The commands that would set the studio as it stands: what the
settings file holds.

How finely, before whether at all: the second has the last word.

## Studio.setting_lines_all

Settings by subject and as console variables (impl/studio.settingsbox.impl.jac)

The settings file's lines and, before them, what it does not keep.

What is not kept in the settings file first, so that a kept line has
the last word.

## Studio.apply_inks

The theme, with the colours set by hand over it.

## Studio.watch_settings

Keep the console variables saying what is so, and set the studio
to match one that was changed from the console.

What was set from the console is seen to first: setting the studio
below would put every variable back to what was so before it.

Set from the console or a config: the studio is set to match, by
the command that sets it, or the variable is put back.

Whatever the command made of it is what the variable says next.

Something was set: every console variable says what is so now.

## Studio.keep_settings_box

Fill the settings box again when a setting or its subject changed.

A long path is shown by its end, which is what tells them apart.

Where each game's files are looked for: set here, they are kept
beside the settings and the engine starts with them.

## Studio.settings_box_command

Run ed_colour, ed_settings box or ed_settings vars. False otherwise.

## Studio.read_settings

Read the settings once, when the studio is first opened.

## Studio.view_point

A point of a view's own plane (through `anchor`) under a point of
the screen, on the grid.

## Studio.terrain_command

Run a terrain or sculpting command. False when it is not one.

The terrain a drag was drawn on, said by its number.

Left as the plain brushes it is made of.

Words up to "at" are the brush; after it, the point; after "on", the terrain.

The material new brushes get, on the tops within the brush.

## Studio.draw_plot

The edge of the plot picked on a terrain (impl/studio.touchup.impl.jac).

The colour guide: the edge of what the next thing will be done to.

## Studio.touchup_command

Run a touch-up, plot or top-and-bottom command. False when it is not one.

ed_plot: a group of adjoining cells.

The material in hand on the top of every cell of the plot.

## Studio.terrain_now

The terrain a stroke goes to: the selected one, else the only one.

## Studio.terrain_point

Where on a terrain the line of sight through a point of the view
lands, or none when it lands on none.

The nearest terrain brush the line of sight enters. A terrain is a
group, which a click takes whole; the brush needs the surface itself.

## Studio.rect_lift

Lift (or lower) what the rectangle drawn on a terrain encloses, and forget it.

A press that went nowhere encloses nothing.

## Studio.dab

One dab of the sculpting brush under the pointer.

## Studio.patch_command

Run a patch command. False when it is not one.

The renderer's subdivision: smaller is finer.

Where the patch's control points lie on its material, in texels.

A field of the patch's material box hands its numbers as one word.

The material's own size in texels, to spread it by repeats.

Where the camera looks, its middle over the point and its foot on it.

The handle after the last point is the whole patch's.

## Studio.patch_now

The one selected entity, when it is a patch.

## Studio.patch_preview_lines

A patch as the games make it, by the engine's own code: the edges of
the triangles its renderer draws and of the lattice its collision is
traced against (kept until the patch changes); they drawn over every
patch; and a line of the dump saying how many.

Worked out again only when the patch has changed.

## Studio.patch_box_state

The selected patch's places on its material (none when no patch is).

## Studio.keep_patch_box

Make the box again when what it shows has changed; take its pane's
drags; draw the places over the picture; open or close it.

The material's own picture, kept under a name of its own.

## Studio.park_model

Put the model in hand aside (with its skin) to take another, and take
a parked one in hand (by its place among them, -1 the last); the same
for shader scripts. False when there is no such one.

## Studio.docset_command

Run `ed_documents` or `ed_texture`. False when it is neither.

A picture of a game's archives or of the project's own ("own:"), open as a document.

## Studio.show_texture_doc

Show an open texture document in the explorer.

Shown as the explorer shows a file: its picture and what there is to know of it.

## Studio.keep_shader_box

Make the shader box again when the shader in hand has changed; its
commands (`ed_shaderbox`, `ed_shaderline`); and the shader drawn on a
square in the explorer by the engine's model renderer ("" when it is,
else why not).

The preview is drawn again with every change: it is live while the box is open.

## Studio.transform_command

Run one of those commands. False when it is not one.

The inspector's own choice of handles follows.

One group alone: it keeps the pivot for itself, in the document.

## Studio.pivot_for

The pivot in force: one set by hand, else the selected group's own.

A pivot set by hand lasts as long as the selection it was set for.

## Studio.turn_hub

Where the selection turns and stretches about.

## Studio.arm_of

How long a handle's arm is, for the view looked through.

## Studio.transform_handles

The turn or size handles: a knob on each ring that faces the view
(910-912), or a box along each axis and one for all three (920-923), and
the pivot itself (930).

The rings and the boxes go by the same axes as the arrows: the world's,
the selection's own, or the view's. Kept while a handle is held, so
that what is dragged does not change what it is dragged along.

A ring seen edge on cannot be turned by: only those that face the view.

## Studio.gizmo_basis

The three ways the move arrows run now: the world's axes, the
selection's own, or across, into and up the view.

## Studio.gizmo_way

One of the ways the rings and boxes go by (the world's when none are worked out).

## Studio.tex_turns

Whether materials go with their faces through a turn, a stretch or a shear.

## Studio.dragged_point

Where a point goes under the turn or stretch being dragged.

## Studio.draw_transform_preview

The selection as the drag would leave it, drawn as edges.

## Studio.transform_words

The command a finished drag of a turn or size handle stands for.

The way it faces, how far it lights, or how wide its cone is, as the drag left it.

About a way that is not one of the world's: the change itself, as nine numbers.

## Studio.linear_command

Run one of those commands. False when it is not one.

## Studio.box_axes

The two axes the box handle lies along in the view looked through:
the view's own when it looks along an axis, else x and y.

From above, and in the 3D view: the handle lies level, across the box's middle.

## Studio.box_bounds

The box round everything selected: its low and high corners.

## Studio.box_handles

The box handle's parts (950-958, three to a row from the low corner):
its middle moves, its corners turn (with Shift, size) and the middles of
its edges shear along the edge and size across it.

A box with no size as it is seen has only its middle to hold.

## Studio.box_words

The command a finished drag of the box handle stands for, and what
the drag says of itself while it goes on (in the view it is made in).

## Studio.lay_command

Run one of those commands. False when it is not one.

## Studio.lay_face

The one picked face, when faces show handles for their material.

## Studio.lay_stand

Where the handles stand on a face: the middle of its outline.

## Studio.lay_sizes

A side's material's size in texels.

## Studio.lay_handles

The handles: the dot (960), and the ends of the arms along the
material's first way (961) and its second (962), each a repeat long.

While an arm is held the arms are where the drag would leave them.

## Studio.lay_words

The command a finished drag stands for, what the drag says of itself
meanwhile, and the handles as a line of the dump.

## Studio.settings_command

Run one of those commands. False when it is not one.

Held by keyboards of the engine's own, one for each way Ctrl and
Shift are held: its keys and its names for them.

Each line says what is so and does the other thing when clicked.

## Studio.dev_words

What the developer's readout says, when it is shown.

## Studio.sample_memory

Take what the system last said the program holds in memory, and ask
it again.

The system is asked in the background, so a frame never waits for it:
what is read now is what it answered to the asking before.

## Studio.draw_grid_numbers

Numbers along the edges of an axis view, at the grid's stronger lines.

A number at every fourth line, as the stronger lines are drawn.

The world's number there, whichever way the view's right runs.

## Studio.doc_command

Run one of those commands. False when it is not one.

By its whole key, or by the name the title shows.

## Studio.doc_keys

The open documents' keys, in a settled order.

## Studio.show_doc

Go to another open document, leaving this one's camera to come back to.

## Studio.save_all

Save every open document that has been edited. Answers how many.

Each is saved as the one being edited is.

## Studio.recent_files

The files opened and saved lately, newest first.

## Studio.selection_menu

Open the selection's menu at a point of the window.

## Studio.map_text

The map text a scene is written as, by the studio's own options.

## Studio.entity_command

Run one of those commands. False when it is not one.

The pieces this game has, each a line to add one.

## Studio.fill_skill

The options every class shares: which skills and modes leave it out.

Quake III says this in fields of its own (notsingle, notfree, notteam).

## Studio.mark_handles

The handles one selected entity has beside its arrows: the tip of
the arrow it faces along (940), the edge of a light's reach (941), and
the edge of the cone of a light that shines one way (942).

Seen from the side the arrow cannot be swung, so no handle there.

On the edge of its cone, a little way along it.

## Studio.spot_of

The cone a light shines in (none for one that shines every way, or
for what is no light), and where the handle on its edge stands when
half its angle is so many degrees.

## Studio.drag_mark

A drag of one of those: the angle or the reach it would leave.

As wide as a cone whose edge passes where the pointer is, in the plane facing the view.

As far from the light as the pointer is, in the plane facing the view.

Where the line of sight meets the level plane through its middle.

## Studio.draw_paths

Lines along every path, corner to corner.

Each corner of a path to the corner it sends its train on to.

## Studio.fill_controls

Controls to drag for what the selection has: where it is, which way
it faces, and a light's strength and colour.

## Studio.play_command

`ed_pause`, `ed_tick` and `ed_played`, for a game played from here.

The level's entities of that name, and the signals that stand for them.

As if something that targets it had gone off.

## Studio.build_mode_command

Run a build command. False when it is not one.

Nothing built before is taken on trust.

Built again whatever has changed.

## Studio.signal_label

What a signal is known by: its entity's name, else its class and target.

What fires it by, when it has a name; else what it is and what it fires.

## Studio.played

One frame of a game played from here: note what has fired.

The tools are given the frame while a game is played too: a script
attached to what fires is theirs to run.

The level has only now been loaded: from here on is what counts.

A firing to stop at: the game is held as it stands.

## Studio.draw_over_game

The scene's logic over the game as it runs: each entity that fires or
is fired a box, lit as it fires and fading after, with lines to what it
fires, a box that holds the game marked red.

What fires what first, under the boxes.

## Studio.draw_overdraw

Every face the engine would draw from a 3D view's eye (through the
level's PVS when culling is on), each added over what is behind it in
one faint colour, depth ignored: where many lie over one another it
glows. Answers how many faces were drawn.

Additive: each face adds a little of the colour where it lies.

## Studio.keep_journal

Take the state each new step leaves the scene in (no oftener than
twice a second; a step in between is named with the next), for the
journal written beside the autosave.

Another scene: its own journal, begun from how it stands.

Half a second of the clock's own time between states taken.

The steps since the last state taken, by name, and the state they left.

## Studio.step_light

Bake a slice more of the light under way (about a hundredth of a
second's worth), and when it is all lit keep it and build again, which
takes it.

Then its cells, a few lines of sight at a time.

Built again: the build finds this light kept under its mark.

## Studio.journal_path

Where a scene's journal is kept.

## Studio.live_command

Run a breakpoint, trace, fired or live command. False when it is not one.

How the live game stands: the player, and every signal that has a name.

## Studio.live_others

Call over a played game's opponents, doors and pickups, or change
one by its number (impl/studio.liveroll.impl.jac).

A walker goes out from the world to what it holds of each kind.

Where it is, and where its step is taking it: it stands there.

As if it had been used: it opens when the game goes on.

## Studio.eye_cell

The cell the bake's cells are shown from (-1 when nothing is baked).

From a lone selected entity, else from where the 3D camera is.

## Studio.cells_seen

How many cells that one sees, itself among them.

## Studio.build_mark

What a level built of this scene now would be known by.

## Studio.show_said

List what a program said of entities and brushes as findings.

The map was the document as it stands: its numbers are ours.

## Studio.step_command

Run a cells, recipe or outside-step command. False when it is not one.

A project's recipes are kept in its manifest, to go where it goes.

Ahead of whatever waits, each in its turn.

What is built, with copies and prefabs made real; the document as it
stands when it has none, and then the map's numbers are its own.

## Studio.class_game

The game whose classes are offered: the open project's for a scene of
brushes, else the scene's own.

## Studio.projects_folder

Where projects named without a path are kept.

## Studio.project_took

A scene was saved there: one of the project's when among its scenes.

A scene saved among the project's is one of them.

## Studio.all_recipes

The recipes kept in the settings and the open project's, by name.

The project's own have the last word on a name.

## Studio.load_addon

Read an add-on's classes (again). How many it added; -1 when it cannot be read.

What it added before is taken out first, so that a class it no
longer has is gone.

The folders it names beside its file: image files to use as
materials, and prefabs. Each is known by the add-on's name.

## Studio.sync_addons

Hand the add-ons' folders of image files to the archive, and list
materials and the library again.

A project's link may be a path from the project's own folder.

What was read of such folders is read again.

The library lists itself only when asked: what add-ons bring is asked for here.

## Studio.addon_words

An add-on's line of the listing: its classes, name, and how many
materials and prefabs it brings.

## Studio.all_links

Linked folders and lists of materials (impl/studio.texlinks.impl.jac)

The folders linked to and the lists kept: the settings' own, and
over them the open project's.

The project's own have the last word on a name.

## Studio.texlink_command

Run ed_texlink or ed_texlist. False when it is neither.

The project's own: named in its manifest, to come with it.

A project's lists are the project's; the others are the studio's own.

## Studio.apply_game

Take up what a game is set up with, when a scene of it is first shown.

## Studio.project_command

Run a project, add-on or game command. False when it is not one.

A game's folder, or a pack's laid over one; Passion draws on
every game, so its folder is the one they are all under.

Taken up now when the scene in hand is of that game.

The project's own: named in its manifest, to load with it.

The file stays where it is; the project no longer counts it.

The one in hand when none is named.

## Studio.file_of

The file something names: a path, or a `file:` material's image ("" when neither).

## Studio.reread

Read an image file's material again, and build with it.

Fetched afresh; its small picture drawn again; the level built with it.

## Studio.watch_files

Read again the image files that have changed since they were read.

By the clock on the wall: frames come as fast as the display lets them.

As it was when it was first read.

## Studio.outside_command

Run a mouse, program or reload command. False when it is not one.

Left running beside the studio.

## Studio.lens_of

The camera of the view the engine is drawing.

## Studio.port_named

The axis view whose title begins so (-1 when none does).

## Studio.veiled

How the view being drawn shows a box: 0 as ever, 1 greyed, 2 not at all.

## Studio.draw_depth_lines

The edges of the other views' bands of depth, across this one.

The view the band is of, or one that looks the same way.

Where each edge of the band cuts this view: a line across it.

## Studio.depth_knobs

Knobs on the red lines, to drag an edge of another view's band
(970 + the view's number * 2, and one more for the far edge); a drag of
one; the command it ends in; and the knobs drawn.

A knob on each red line, a third of the way from the view's middle.

## Studio.compass_at

Where an oblique view's compass is: its middle and its radius.

## Studio.depth_command

Run a depth or oblique-view command. False when it is not one.

The view last pointed at.

## Studio.path_of

Where a path's entities stand, from the name of its first; its first
point again at the end when the path comes back to it.

Back where it began: the path is a ring.

## Studio.swept

The brushes a sweep's fields make, with its path as it now stands.

The outline it was given, kept corner by corner.

## Studio.sound_path

Where converted sounds are kept.

## Studio.wal_bytes

A Quake II texture's bytes: a file's, or a material's from the archives.

A file on disk, or a Quake II material by its name in the archives.

## Studio.sound_command

Run a sound, texture-facts or frames command. False when it is not one.

Written among the project's own textures, by its own name.

## Studio.entity_model_name

The model an entity's game would show it as: "game:path", or "".

## Studio.preview_edges

A model's edges at its first frame, read once.

Kept, empty or not: a model that does not read is not asked for again.

## Studio.entity_look

What an entity's game shows it as when it is spawned: a model or a
sprite, with its skin and frame (none when its game shows nothing).

By the game it is spawned by: its own in a scene of no one game.

The first of the frames it plays is the one it is spawned at.

## Studio.preview_look

A look's model and pictures, read once.

A texel of a sprite is a unit of the world.

It does not read: it is shown as edges, or as its box.

Kept, read or not: a look that does not read is not asked for again.

## Studio.draw_entity_skins

Entities with their skins on, and sprites, where the level hides them as it hides anything.

A model's triangles are wound as its own game winds them: both sides are drawn.

What is selected is a little warmer than the rest.

A triangle is three corners: one that is not there is put at the entity.

## Studio.shader_path

Where shader scripts named without a path are kept.

## Studio.shader_command

Run a shader command. False when it is not one.

The script in hand stays open beside it (or, when it is this one, is taken again).

The script the asset explorer shows, to change a copy of.

A picture lit by the level's light: what most walls are.

As written, it is put together soundly.

A directive that a shader or a stage may have several of is told
apart by its next word.

## Studio.game_for

The game an entity of a class is spawned by in this scene ("" when
the scene is one game's, or the class is every game's).

A level of one game: everything in it is that game's.

What a game's own rules spawn: its pickups, monsters and fixtures. A
player start, a light or a trigger is the same thing in every game.

## Studio.game_findings

Entities that carry no game, or one that has no such class.

## Studio.need_findings

Entities of a class their game does not have, and the sounds and
models their fields name that no archive holds.

A scene of the studio's own is no one game's: each entity carries its own.

A shipped level's own: the level compiler built them into it, and the files were left out.

That game's archives are not here to ask.

## Studio.uses_command

What the scene uses and what of it is missing; or, of one material
or file, the brushes and entities that use it.

What uses it: brushes with a side of that material, entities that name that file.

Everything it uses, and what of that is not there.

## Studio.games_command

Run an asset-game or camp-spot command. False when it is not one.

Every entity that needs a game and has none takes its class's.

## Studio.links_command

Run a link, mitre or merge command (and carve or glue with a link).
False when it is not one.

The picked faces, or every side of the selected brushes.

Cut, and the faces the cut left in pieces stay one face.

The pieces: brushes that are new, and brushes the cut reshaped.

In the plane first (it may be there already), then tied to what lies in it.

## Studio.drop_point

Where in the level a point of the view is: what the line of sight
first meets, `back` short of it, on the grid.

Where the line of sight first meets a brush: not one of those being
dropped, which stand where the camera looks until they are put here.

A shipped map has no brushes to ask: the level itself is.

Nothing there: a little way off, or on an axis view's own middle plane.

## Studio.dropped

Put what was dragged from a side panel where it was dropped.

A favourite is a class: the press added one, and it is put here.

A row of the scene list, picked by the press: put where it was let go.

A little off what it was dropped on, toward the eye.

Brushes: standing on the place they were dropped at.

## Studio.model_path

Where models named without a path are kept.

## Studio.show_model_doc

Show the model being edited in the explorer's model view.

## Studio.fresh_model

Show it again if it has changed since it was drawn.

The model being edited has changed: drawn as it now is.

## Studio.show_model_form

Fill the explorer's file panel for the model being edited. False
when that is not what the panel shows.

Every frame, a row each: a click goes to it, a drag puts it elsewhere in the order.

The picture being painted, with the part's triangles over it.

## Studio.pick_in_model

Pick the point or triangle under a place in the model's view.

## Studio.model_event

A pointer event in the model's view: true when it was a click or a
drag for the model being edited, not for turning the view.

The left button paints through the model; any other turns the view.

With Alt the colour under the pointer is taken up, not painted over.

With Alt a press takes the tag under the pointer, to be dragged.

Where the drag left it, at this frame (with Shift, by as much at every frame).

With Ctrl the picked points go with the pointer, in the
plane of the view; they are moved when the button is let go.

## Studio.draw_model_marks

What is picked of the model, its box, its axes and its tags.

The model's own axes, from its origin.

Where the drag would leave it.

Each point that was given a colour, in it.

Where the drag would leave it.

## Studio.model_command

Run a model, pick or mesh command. False when it is not one.

A row of the frame list let go on another: that frame put there in the order.

Let go under the last row: to the end.

What was in hand stays open beside it.

Its bones, kept beside it.

The model open beside it, if there is one, is taken in hand.

The list of frames in the panel, shown or put away.

The frame in hand (ed_frame goes from one to another).

Where it is told, or in the middle of what is picked.

The three ways it faces at this frame, a tenth at a time.

The games' formats keep no bones: they go in a file beside the model.

What a click in the view picks.

By its number: picked, and said.

ed_mesh: a tool carried to the part in hand.

Across an axis, where told or through the middle of what is picked.

## Studio.playview_command

Run one of those commands (asked before the model's own, whose words
they share). False when it is not one.

So many frames drawn between one frame and the next, and no more.

Round the whole model at each frame, or round what is picked of the part in hand.

Measured before the box is one of the model's parts.

## Studio.draw_mark

A mark on a point, drawn the way marks are set to be.

## Studio.draw_model_faces

The model's faces, filled or with its skin, when it is not drawn as edges.

The picture being painted, when the model is drawn with it.

A skin is seen for what is painted on it: lit, but less starkly.

A point with a colour of its own is drawn in it; the rest
in the skin's colours, or in grey.

## Studio.handle_reach

How long the handles of what is picked are, which of them is under
the pointer (-1 for none), and they drawn.

## Studio.handle_event

A pointer event for a handle: true when it was.

Only what of the drag runs along the handle.

The click that follows was for the handle: it picks nothing.

Pressed and let go where it was: a click, which picks what is under the handle.

## Studio.frame_model_about

Put what the view turns about where the way it turns says.

Where the model was begun: its own origin.

## Studio.modelview_command

Run one of those commands (asked before the model's own). False when it is not one.

It floats over the model's views, where nothing of the interface is drawn over it.

Shown, now that there is something to show.

## Studio.turn_model_float

The model's floating window: its view's drags and wheel turned into
its own way of looking, each frame.

## Studio.shown_edges

The edges of a frame as they are to be drawn: all, or those of the
triangles that face the eye.

Only the triangles that face the eye.

## Studio.play_model

Play on by a frame's time, and draw every point as a tick when asked.

The eye may have moved: what faces it is found again.

## Studio.integral_command

Run one of those commands. False when it is not one.

The picked faces; or, to put a brush through whole points, every face of the selected brushes.

## Studio.restrict_command

Run one of those commands. False when it is not one.

What this hid, and nothing that was hidden before, comes back when it is let go.

## Studio.nav_command

Run a navigation command. False when it is not one.

What can never be set off, a lock with no key: the logic first;
then the level graph, read with its jumps and falls run, proven.

An arena's file, beside the scene's map unless told where.

## Studio.log_area

Where the log panel lies: along the foot of the level views.

Along the foot of the level views that are showing, across all of them.

## Studio.drop_taker

The entity a brush let go on a row of the scene list is handed to:
the row's own when it holds brushes, the holder of the brush on that
row, or the world for the brushes' heading.

On a brush: beside it, in whatever holds it.

A class's heading stands for its one entity, when it has but one.

## Studio.marked_command

Mark an entity, and later hand the selected brushes to it, pick it,
or change its place with the selection's.

Deleted since it was marked.

A brush stands for what holds it, when the selection has one holder.

## Studio.nav_words

What is read, as a line of the dump.

## Studio.nav_read

Read the level graph of what is built now and give it to the router.

Read the level graph of what is built now (as the game plays it, every
door posed open), give it to the router, and keep it.

## Studio.window_command

Run a window command. False when it is not one.

## Studio.float_ports

The views that float: those after the four that are laid out.

## Studio.over_layers

How many layers are open over the views (menus, lists, the palette):
the floating windows are not counted.

A floating window is a layer too, but not one that is open over the views.

## Studio.open_float

Open a floating window looking where the first 3D view looks, and
close the one with a number.

It looks where the first 3D view looks, until it is taken elsewhere.

## Studio.float_views

What the engine draws in the floating windows, and they as lines of the dump.

The windows opened after it float above it.

They float over the views, not over the panels beside them.

## Studio.district_command

Run a district command. False when it is not one.

One district alone goes back to what it was built with.

What a level is made with, through the game's own way in.

## Studio.keep_districts

Write the districts' table where levels read it. False when it could not be.

## Studio.figure_command

Run a figure command. False when it is not one.

As the engine's own view weapon does: a weapon with no hand of its own takes the shotgun's.

## Studio.show_figure

Show a model made here in the explorer's model view, from outside or
from where the player's eye would be. False when it has no frames.

As the player sees it: from where the model's own origin is, along x.

## Studio.bone_command

Run a bone command. False when it is not one.

## Studio.bone_in_hand

The bone commands work on: the one picked, or the last made.

With none chosen (or the chosen one gone), the last made.

## Studio.bone_rig_path

Where a model's bones are kept beside it.

## Studio.bone_lines

The bones as lines of the dump.

## Studio.bone_event

A pointer event in the model's view that takes hold of a bone's end:
dragged round its joint, the bone turns about the line of sight.

The click that ends this press is the bone's, not a pick of what lies under it.

How far round the bone's joint the pointer has gone, as seen.

The view looks along the line the bone was turned about.

## Studio.paint_in_model

Paint where a place in the model's view meets the model's skin.

## Studio.fresh_skin

Hand the painted picture to the canvas when it has changed.

The picture as it now is, for the panel to show.

## Studio.draw_skin_marks

The part's triangles and picked points as they lie on its picture.

Where the picture itself is drawn in its widget: as large as fits, in its middle.

While picked places are dragged, they are drawn where they would go.

The part's triangles as they lie on the picture, and what is picked.

A picked triangle is outlined on the picture as in the model.

## Studio.skin_events

Clicks and drags on the skin's picture: a click picks the point whose
place is under it (or, picking faces, the triangle), Shift adds, and a
drag from a picked point moves the picked points' places.

A drag from a picked point carries all of the picked.

Let go after a drag: no click follows to pick.

## Studio.skin_command

Run a skin command. False when it is not one.

A picture out of a game's archives: a PCX, a WAL, an uncompressed TGA, or a Quake model's own skin.

What a click on the picture at that place picks.

## Studio.group_command

Run a group command. False when it is not one.

Those picked whose own group is not picked with them: the rest go where they go.

## Studio.list_group

A group's row in the scene tree, and its brushes' when it is open.

Its brushes, and the groups it holds.

It opens and shuts, and is carried onto another group to be held by it.

The groups it holds, each under it as it is under its class.

## Studio.fill_group

The buttons for a selection that is all groups.

## Studio.view_command

Run one of those commands. False when it is not one.

The 3D view goes nearer or farther.

## Studio.selection_box

The box round everything selected, or none.

## Studio.draw_view_extras

What is drawn over a view before its labels and handles: the
backdrop picture, the ruler, the names.

A picture laid behind this view: where the document says, as
faint as it says.

The selection and what is pointed at are named anyway.

Under the selection: how far it runs across the view.

Beside it: how far it runs up the view.

## Studio.swing

Swing the 3D camera round the selection (or what it looks at).

## Studio.face_command

Run one of those commands. False when it is not one.

What was made is selected, as brushes.

The three at once, as the face's form has them.

The game the bits are named by: the scene's own, or for a scene of no one game the one chosen.

What the picked faces (or the selected brushes' sides) have, by name.

No face picked: every side of the selected brushes, and of the selected entities' brushes.

A bit by the name a game has for it: this scene's, or the one named before a colon.

Loose brushes become a group that digs.

## Studio.aim_all

Everything on the line of sight through a point of the view: what a
click picks first, then what lies behind it, nearest first.

An entity made of brushes is clicked by its brushes.

Nearest first, after what is in front.

## Studio.aim_through

What a click picks: what is in front, or, clicked again in the same
place, the next thing behind.

Only while what the last click took is still what is selected:
a selection changed some other way starts from the front again.

A click where the last one was goes one deeper, and round again.

## Studio.select_more

`ed_select parent|child|next|prev|brush`. False for other words.

## Studio.selection_command

Run a set, swap or tour command. False when it is not one.

Every set is a layer: what each holds, and whether it shows.

Another selection: the tour starts over.

## Studio.utility_command

Run one of those commands. False when it is not one.

The whole map forced onto the grid: what would fall flat is left, and counted.

Against a kept set: its low side, high side or middle, where it stands.

More faces beside the first: brushes are glued against the nearest of them.

Of several tagged faces, the one whose plane what is to be glued stands nearest.

Materials by name across every game's groups, shown as a shelf of their own.

The materials it uses, a name a line, for another tool to read.

## Studio.command

These are for a game being played from here.

And these watch one, while it is played and after.

Whatever picked a group, what it holds is picked with it
before anything is done to the selection.

The inspector shows what the document still has.

Where asked, or on to a corner, edge or face it comes within reach of.

## Studio.focus

Look at an entity, or at the whole selection.

## Studio.create

Add an entity where the camera looks: against the wall ahead, or a
little way in front.

In a scene of no one game it is spawned by its own game's rules.

## Studio.dump

How many brushes the level was built from: more than the
document's where copies are made, other where holes are dug.

The mode's line stays the last: sessions look for it there.

## Studio.script

The ui_* commands: queue scripted input.

Hold the rest of the script until the scripted input has played
and a few frames have drawn what it did.

Half a drag: the button goes down and stays down.

## WirePen

How the studio's lines are drawn in the view being drawn now: how wide,
and what the view sees as across and up, where it looks from and how much
of the world a pixel of it covers.

## wire_box

A box's twelve edges, in the level.

Each edge a line, so that each is as wide as lines are.

## wire_line

A line in the level, as wide as the studio's lines are set to be: drawn
again to either side of itself, as the view sees it.

## LightTask

Light being baked while the studio goes on: the job, what it is the
light of (the build's mark), and what the kept bake must measure.

## LightTask.scene

The scene and the copy being baked, how wide its cells are (none
when it is not cut), and the cells' job once the light is done.

## LightTask.samples

The light's samples once it is written (below zero until then).

## LightTask.share

How far the bake has got: the light, then the cells.

## ModelSlot

A model being edited that is not in hand: the model, its skin's picture
and the bone that was in hand.

## ShaderSlot

A shader script open but not in hand: its file, its shaders, which was in
hand, its faults as read, and whether it has been changed.

## ModelSplit

How the explorer's model view is laid out: one view, or four.

## ShaderClock

When the studio began, for a shader's preview to move by.

## ui_model_area

Where the explorer's model view is ([0, 0, 0, 0] when it is not laid
out): the turning view's place, the first quarter when there are four.

The turning view is the first of four.

## model_quarters

The other three of the model's four views: from above, the front and the
side, each its quarter of the model's view (none when there is one view).

## scene_game

The game whose classes a document may hold ("" before there is one).

## attach_studio

Give an App its studio.

## archive_read

The files an archive on disk holds. None when it is not one this reads.

## Studio.archive_command

A game's own archives are left as they are.

Written beside it and put in its place, so a write cut short leaves the archive as it was.

## files_under

Every file under a folder on disk, as names with `/` between their
parts, sorted.

## Studio.list_assets

An open project's folder is listed with the games, and takes what is dragged onto it.

A search: every file that answers it, flat, a few hundred at most.

What is still to list: a folder ("dir") or the files of one
("files"), last in first out, so a folder's own folders come out
under it before its files do.

## Studio.play_reel

No more than a few pictures a frame, however long the frame took.

A film that has run out stops there.

## Studio.reel_command

A film: read on to that picture, if it is still ahead.

## Studio.draw_bones

A cross at the joint, a box at the end it is turned by.

Where the drag would leave it.

Each point in the colours of the bones that carry it.

## dup_numbers

The numbers among a duplicator command's words.

## shared_class

The class every one of the entities has, or "" when they differ.

## shape_numbers

The numbers among a shape command's words.

## band_numbers

The numbers among a command's words, as far as they all are numbers.

## Studio.unpickable

What a view leaves out is not there to be clicked in it.

## Studio.drag_depth

Where the pointer is, in the plane of this view through the line.

## Studio.depth_order

Not moved, or moved past the other edge.

## Studio.draw_compass

The world's three axes as the view sees them.

## Studio.note_recent

The Library tab lists them: it is filled again when next looked at.

## LOGIC_PIECES

The class each game has for a piece of logic, and the fields that make
it that piece: (kind, game, classname, fields as "key=value" words).

## logic_game

The game whose rules a scene's logic runs under: its own, or Quake's for
a scene that names none.

## Studio.draw_mark_handles

Taken hold of, not yet dragged.

## DETAIL_BIT

The contents bit that marks a brush as detail in Quake II and III.

## face_numbers

The numbers a command's words begin with (a form's field hands several
over as one word).

## side_bits

A side's contents and flags by the names its game has for their bits.

## LEGS_SEQUENCES

What a body's sequences are called, by their numbers in animation.cfg.

## Studio.finding_command

Each names the one shown after it, until the chain comes round.

## Studio.draw_camps

How far a bot camps from each camp spot, and where bots are told to roam.

## group_marks

A group's switches as the tree and the list say them.

A duplicator, and what it makes its images by.

## sight_on

Where a line of sight meets a plane. None when it runs along it.

## fragment_box

The box round a map's brushes and origins: [low, high], or none when it
holds nothing that is anywhere.

## Studio.prefab_path

An add-on's own prefab: under the folder its add-on named.

A name may say folders of the shelf: no further up than the shelf itself.

## Studio.list_library

Prefabs are kept in folders: every map under the shelf, by its path from it.

Found by name: listed flat under their shelf, whatever folder they are in.

What add-ons bring: each one's prefabs under its name.

After the shelves of files: what is open now, and what was lately.

Pieces of logic as the scene's game has them.

Materials, models and sounds: so many that they are listed only for
what the find field asks for, forty of each at most.

Those the Materials tab shows, its shelf's, those lately in hand
and those the scene's brushes are made of.

## Studio.fill_graph

In the game last played from here: how often it fired, and
whether its firing holds the game.

What is selected stands in the first column too, so two entities that
fire nothing yet can be picked in the level and linked here.

## on_level

Where a line of sight meets the plane across an axis at a height along
it. None when the line runs along the plane.

## Studio.drag_box

In the plane the handle lies in: level, through the box's middle.

A corner turns, and with Shift sizes; an edge shears or sizes by the way it is dragged, and with Shift sizes.

## Studio.draw_box_handle

The box as it is seen, and as the drag would leave it: its four corners in turn.

Corners turn (blue), edges shear and size (green), the middle moves (red).

## link_numbers

The numbers among a command's words, as far as they all are numbers.

## place_from

Three numbers of a command's words from `at` on, or None.

## Studio.logpanel_command

As it was: nothing to say, and nothing to keep.

## model_numbers

The numbers at the front of a command's words, as far as they are numbers.

## Studio.quake_palette

Without Quake at hand: greys, so a skin keeps its lights and darks.

## Studio.model_file_bytes

Its places on the skin are whole texels of the skin in hand.

The skin in hand goes inside the file, in Quake's own colours.

Every part as it stands at the frame in hand.

## Studio.model_file_doc

The skin an MDL has inside it is the skin in hand.

## Studio.draw_model_handles

From the middle of what is picked, going with it while it is dragged.

## Studio.draw_nav

A walked way is there and back: drawn once.

The graph's gates (amber when they want a key, orange when something
else opens them, grey when they come by themselves), each opener a
cross joined to the places it is done from.

The proof's sure route, white and raised, and its traps in red.

## Studio.overlay_command

A bake's portal and leaf outlines (ed_portals, ed_cells).

How many brushes there are of each kind, whether shown apart or not.

## place_word

A number of texels as the command takes it: whole when it is.

## Studio.patch_box_events

Whole texels, as the numbers say them.

## Studio.draw_patch_box

The picture where its texels lie, once.

To the next along its row, and to the one below it.

## Studio.draw_entity_models

In the 3D view only: an axis view keeps its boxes.

Drawn with its skin already: only what is selected has its edges over that.

## Studio.preview_command

What each entity would be shown as, whether or not models are drawn.

## Studio.close_project

Its links and lists go with it.

## Studio.open_project

Its image files are the ones offered as materials.

The folders it links to are materials now.

## Studio.file_material

Quake III's maps leave the folder every texture is in unsaid.

## Studio.texture_sizes

By the name a file has for it: the size of the texture the scene knows it by.

## Studio.q3map_command

Brushes with a matrix a side, patches as patches, materials as Quake III's tools name them.

## Studio.build_level

Only what is selected, in a world of its own.

What builds are told to skip is left out; while editing, so is
what is hidden or shown as outlines only.

Built of this before (an undo, a game played and stopped): its light
and cells are taken as they were worked out then.

Whatever was being lit was the light of another build.

Shown unbaked now, and lit and cut a slice a frame on a copy of
its own: when that is done it is kept under this build's mark,
and the build that follows takes it.

Cut into cells, each with what it can see.

A scene still being laid out is looked at from somewhere.

## Studio.scene_path

A project keeps its scenes with it.

## Studio.open_map

A Quake III map says how a material lies in repeats of its texture: read again
knowing each texture's size, and call the materials what the game's archives do.

## Studio.draw_solids

Every brush's edges, faintly, so a blockout reads its own shape; when
the level itself is not drawn they are all there is of it.

A group's own colour; outlines only are all there is of a grey group.

Outside the band of depth this view is held to.

## Studio.draw_handles

The last is the whole patch's: while it is held every point goes with it.

Larger, and in another colour, so that it is not taken for a point.

An arrow seen end on is no arrow: its handle would sit on the middle.

An edge's handle is smaller than a corner's or a side's.

Its size, where its top is.

## Studio.drag_handle

An arrow of the selection's own: move along its axis, as far as
the pointer has gone along the arrow as seen.

As a dragged selection goes: in the plane that faces the camera.

How far the pointer has gone along the side's normal as seen.

## Studio.fill_solid_form

Which handles the selection shows.

## plain_number

A number without a needless fraction.

## Studio.shader_box_command

A field hands its words over as one.

## Studio.preview_shader

The shader as it now reads, taken by the game's own parser over what the archives had.

A square standing up, a hundred and twenty-eight units a side, facing the eye.

A model being edited is kept open beside the preview.

The explorer lays out its model view for it.

## level_point

Where a line of sight comes down on a level height, ahead of the eye and
no further than a level is wide. None when it never does.

## skin_numbers

The numbers at the front of a command's words, as far as they are numbers.

## Studio.select_in_loop

A brush entity's brushes come with the entity.

## Studio.snap_delta

What is moving: the corners of the selected brushes and of the selected entities' brushes.

What stands still: every other brush that is shown.

## Studio.material_warps

Quake II says it of the surface: the texture's own flags are what a face starts with.

## Studio.draw_cells

A leaf of a bake by planes: its own outline, drawn a little
toward its middle so that neighbours' lines lie apart.

Drawn a little inside itself, so that neighbours' lines lie apart.

## Studio.draw_portals

A portal file's, as they were read.

The looked-from cluster's own in yellow; between two areas (an
area portal's) in orange; the rest green where in sight, else red.

## Studio.portals_command

Beside the scene's map unless told where.

## sweep_numbers

The numbers at the front of a command's words, as far as they are numbers.

## Studio.sweep_command

Those selected, or every sweep there is, from their paths as they stand.

## terrain_numbers

The numbers among a terrain command's words.

## Studio.draw_rect_brush

And how far outside it the lift falls away.

## Studio.draw_faces

Lines to its middle mark it as a face rather than an edge loop.

## Studio.fill_face_form

What stands on the face, and the face itself taken off or turned.

## field_words

A number as a form shows it: whole numbers without a point.

## numbers_in

The numbers among a command's words (a field hands them over as one
word).

## Studio.check

A row of what the scene uses: select what uses it.

The deeper look at what fires what.

And where it can leave a player stuck.

What the baked navigation says cannot be reached.

Materials named as a game's that no archive holds draw as swatches.

## plot_numbers

The numbers at the front of a command's words, as far as they are numbers.

## size_factor

A factor a dragged size handle may leave: in quarters, or freely.

## ring_angle

Where around a ring a line of sight meets the ring's plane, as an angle
from `across` toward `over`. None when the line runs along the plane.

## Studio.drag_transform

The pivot itself goes where it is dragged, in the plane facing the view.

All three at once: to the right and up grows, to the left and down shrinks.

As far as the pointer has gone along the arm as seen, in arms.

## Studio.draw_transform_handles

How far down the view the handles reach, so what a drag says goes under them.

A ring reaches as far below the middle as its knob is from it.

The ring the knob runs round.

An arm seen end on has no handle to take hold of.

A size handle is a box; a turn handle a smaller one on its ring.

The pivot: a small cross, where everything turns and stretches about.

## Studio.treedrop_command

A group carried: onto a group to be held by it, onto the
groups' heading (or the world's) to be held by none.

A prefab let go on a folder of prefabs, or on the shelf's own heading: kept there.

On a prefab: beside it.

The press that began the drag added a copy, as a click does: carried about the panel, it is taken back.

The press that began the drag added one where the camera looks, as a
click does: carried about the panel, that was not what was meant.

## ruler_words

A length as a ruler shows it: whole when it is whole.
