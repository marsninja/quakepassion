# validate_studio

Drive the studio in the real game and check what it did.

Runs `qp` (build it first, or pass --binary) on an active desktop with
scripts/studio/shell_session.cfg: the interface is clicked, typed into and
dragged by scripted input, the document is printed after each step, and
screenshots are taken along the way. A second run without the studio checks
that the saved entities are what the level loads.

    jac run scripts/validate_studio.jac [--binary ./qp] [--only <session>] [--jobs <n>] [--hidden]

`--only shell` is the first session alone. `--jobs <n>` runs the sessions
`n` at a time, each as a run of this script with `--only`: they keep their
settings and scenes in folders of their own, so they do not meet (the three
that pack archives into one folder go one after another). `--hidden` runs
them with no window shown (QP_HEADLESS=1): a desktop is still needed for
the graphics, but nothing appears on it.

Output: .jac/screenshots/studio/.

## studio_steps

The lines `ed_dump` printed after `echo STEP <name>`, by step.

## check_capture

A capture of the default window (1280 by 720, or twice that on a dense
display) that is not blank.

## brush_box

A brush's box from its `brush #` line: [low, high] as number lists.

## tally

The line counting the document's brushes and its builds.

## scene_session

A session: a scene of brushes made, shaped, saved, reopened and
played.

The box lands on the floor, and the level is rebuilt with it.

The top handle went up: taller, on the grid, nothing else moved.

The brush went sideways: same size, somewhere else along x, on the grid.

Four views show; a click in the top view picks the door's brush, and a
drag there moves it across the floor only.

A ramp 48 high and an eight-sided pillar 128 high, both on the floor.

Cut at half height: two brushes selected, one below 64 and one above.

R turned both a quarter about their middle: still two, same heights.

Every geometry edit was followed by a rebuild.

The door's brush came back where it was left, with its material.

A blockout is flat swatches: far fewer colours than a shipped map.

## faces

The face lines of a dump: `face #<brush>/<side> ...`.

## tools_session

A session: faces and materials, corners, a rectangle that
selects, hollowing, carving and the map check.

A click on the block's top in face mode picks that face alone.

A click on a picture in the Materials tab gives the face that material.

Fit lays the 32-texel picture once across the 128-unit face.

Ctrl adds the side toward the camera; the first keeps what it was given.

Back in brush mode the faces' brush is selected, and Hollow makes six walls of it.

An edge's handle lifts two corners (six sides still); a corner's splits the top.

A rectangle dragged round it in the top view selects it again.

Sunk eight units and carved, the floor is five pieces round and under it.

The check finds the button that fires nothing; a click on the finding selects it.

## logic

The line counting the logic graph's boxes and arrows.

## logic_session

A session: the logic graph, the clipboard, prefabs and groups.

L opens the graph; the two selected entities stand in it, linked to nothing.

A drag from the button's box to the relay's names the relay and aims the button at it.

A second drag, from the relay to the door, makes a chain of three.

A click on the door's box, now two columns on, selects it alone.

Ctrl+C and Ctrl+V: a second door with a brush of its own, fired by the same relay.

Saved as a prefab from the Library tab, and a copy added by a click on its row.

A linked prefab is one entity; the level is built again where it stands and where it is moved to.

Ctrl+G holds the two boxes together as one group.

## lit

How many light samples the level was built with (0 when lit flat).

## build_session

A session: shapes, light, the class list and the typed inspector.

Stairs and an arch are groups of eight brushes; a cone is a group of one, with its numbers kept.

A shape of several brushes keeps the numbers it was built from.

No light, no lightmap; a light lights the level; flat and lit again on request.

A click on func_door in the class list makes a door of a new box.

Options ticked one at a time, a sound chosen from a list, an angle typed and turned.

The arrow beside a button's target selects what it fires.

While it is played the real pointer may turn the view to the floor: fewer colours, and still a picture.

## convert_session

A session: a shipped Quake II level and a Quake III arena
turned into scenes of their own brushes, and a generated expedition when
one loads.

The expedition itself did not load, in or out of the studio:
nothing here to convert, and not this session's to fix.

The saved map opens as the same scene.

A map file as a Quake III editor writes it opens with its brushDef
brush and its patchDef2 patch.

## assets_session

A session: the asset explorer and archive packing.

Use as material gives the texture to the selected brush.

Extract writes the file as the archive has it: a WAL's name, then its size.

A search by name lists files from the archives (and nothing else when there is none).

Quake's player model: one surface, 143 frames, shown at its first.

A drag to the left turns it about a third of a radian a hundred pixels' worth; > steps a frame.

The scene packed with the texture it uses is a zip any tool reads.

The folder packed as a PAK: its header, and the one file's directory entry.

## setting

A value from the dump's last line: `grid=16` gives 16.

## handy_session

A session: the grid, remembered views, hiding, dropping, the
history list and the autosave.

The grid is 8 to begin with, 32 by command, 64 by ] and 16 by [ twice.

Lifted forty units, End lets the brush down onto the floor again.

The remembered view is where the camera goes back to.

Remembering it is an edit of the document, like any other.

Hidden, the brush is out of the selection and out of the edited level; then back.

The second line of the history list undoes two edits.

The palette runs what is typed with its words, and finds a command by a few letters.

## terrain

The terrain line of a dump as numbers: its tallest corner and how many
corners are raised.

## terrain_session

A session: terrain made, sculpted and read from an image.

Eight by eight cells, two prisms each, on the scene's floor.

A stroke by command raises a hill; dragging the brush raises more, a dab at a time.

Shift lowers: one more edit.

Flattened, then the heights written out before the drag come back.

## patches

The patch lines of a dump: `patch #n WxH top=Z prisms=N`.

## patch_session

A session: curved patches made, bent and moved.

An arch is five by three control points and sixty-four prisms, its crown at the top of its box.

A control point lifted by command, then one dragged thirty-two units sideways in the front view.

Moved as a whole, every control point moved with it.

A cylinder is a tube of nine by three; a cone pinches to a point and so has fewer prisms.

## draw_session

A session: a box drawn in the top view, cut along a drawn
line, and the settings kept between runs.

Opened again, the studio is as it was left: the grid, four views, the axis views as edges.

A rectangle dragged in the top view: a box on the grid, sixty-four high, standing on the floor.

A line drawn down through it leaves two brushes that meet at the line, each of six sides.

With Shift, a line across both keeps only what is behind it.

The player start's red arrow, dragged forty pixels in the top view, takes it 128 units along x.

## bake_word

A word of the line that says what the last bake did.

## bake_session

A session: a walled hall cut into cells that know what
they see, and played with less drawn from one side of its wall.

Cut into cells: more than one, some out of sight of others, and no budget spent.

Played from one side of the wall, fewer faces are drawn than when the level is one leaf.

## line_word

A number from a step's line that begins with `prefix`: the word after `key=`.

## steps_session

A session: a bake's cells shown from where one looks, a
bake kept and given back, recipes, and another program run over the map.

Cells: looked from the west room and from the east, each sees itself
and its own side, not everything; the player start stands in the west.

A bake is worked out once for a thing: after the undo, and after a
game played and stopped, the one kept is given back.

Played with the bake given back, less than all of it is drawn from the west.

Recipes: both listed, each run, one forgotten, the other kept in the settings.

Another program: it was given the scene as a map, stopped with its own
code, and what it said of an entity, a brush and a line is gone to.

## model_word

A word of a step's `modeldoc` line: what follows `key=`.

## model_session

A session: a model made, reshaped, given a frame and a
second part, checked, saved as MD3 and OBJ, and opened again.

An eight-sided cylinder 64 across and 96 tall: closed, and holding what one would.

Its top's eight triangles and their nine points picked, and pushed out 32 on walls.

A second frame, sixteen higher; the first where it was.

Cut in four it holds the same; turned round, less than nothing; undone, the same again.

A ball as a second part, in hand; nothing wrong; both files written.

The panel's buttons: Cut in 4 on the ball, then Undo.

Closed, and opened again from the MD3: both parts and both frames, the second as high as it was.

## lay_numbers

The numbers of a `patch lies` or `patch places` line.

## lay_handles

A `lay` line's handles: where they stand and the two arms, as number lists.

## bone_rows

A step's `bone` lines by the bone's name: its words by key.

## bone_end

A bone's end from its line, as numbers.

## bones_session

A session: a model's bones.

A column with no bones says nothing of bones; then two, the second hanging from the first
and carrying on from its end, with the eighteen points shared out by which is nearer.

Two points of the top ring half given to the lower bone: the upper keeps the other half.

Let go by the lower bone, they are half carried; taken whole by the upper again.

The forearm thirty degrees about x: its end swings over, its joint and the other bone stay,
and the top of the column goes with it.

Its end dragged a quarter of the way round its joint as seen: as long as it was, its joint
where it was, lying level now; and the click that ended the drag picked nothing.

Three frames, the last bent sixty degrees: the one between is set half way, and the first is at rest.

Kept beside the model's file, and back with it when it is opened again.

The lower bone taken away: the other hangs from nothing, where it was.

## float_rows

A step's floating windows by number: their words by key.

## float_session

A session: floating 3D windows.

None to begin with; then one, numbered after the first view, where it was put, looking from where it was told.

Dragged by its bar two hundred left and a hundred and fifty up; then its corner out sixty by forty.

The wheel over it moved its own camera: the first view's stayed where it was.

Looking straight at the box from its own camera, a click in the window picked the box.

Escape let go of the selection and left the window.

A second, in outlines, over the first; its cross closes it and leaves the other.

Sent far off, it stays within the views; told to draw in outlines, it does; a window that is not there changes nothing.

## nav_words

A `nav` line's numbers by key.

## nav_session

A session: navigation for bots, baked.

Nothing is baked for a shipped level, nor for a scene until it is asked for.

A floor 512 square in cells of 32 is sixteen by sixteen: the two boxes' tops stand in for the
floor under them, so the places to stand are as many as that.

Each box is two cells by two, with eight ways across its edge: the low one is jumped onto and
dropped from, the tall one only dropped from; everything else is walked.

Across the floor there is a way; up the tall box none, down from it one; onto the low box one,
longer than the walk; and none to a place off the level.

Of two things added, the one on the tall box cannot be reached.

A coarser bake: cells of 64, fewer places and ways.

Forgotten: nothing is baked, and there is nothing to ask the way of.

## stuck_session

A session: where a map's logic leaves a player stuck, and a side's bits by name.

What a command prints comes before the step that follows it: gathered here under that step.

A button, a relay and a door in a row: nothing hangs and nothing is stuck.

Without the button the relay is the audit's to name, and the door behind it a softlock.

A counter of three fired by two deaths: the door is reached now, the count never made; a
trigger that can be walked into again makes it up.

A scene is of no one game: its sides' bits go by Quake II's names until told otherwise.

One name off again; a name Quake II has not got changes nothing, and is taken as Quake III's
when said to be (a bit Quake II has no name for is given by its number).

The same numbers as Quake III reads them: its bit twenty-nine is another thing.

## q3map_session

A session: a scene written in Quake III's own map form and opened again.

Three files are written, and not a file that is no map or a form that is none. Quake III's has
the floor and the box as brushDef and the sheet as one patchDef2 in place of its 32 prisms.

The box's top in both files, worked out here the way each form says: the same texel at each
of the three points the side is written with (the texture is 256 by 512).

On a floor Quake III's tools measure the texture along +y and then +x.

Opened again, the texture is the game's own by the name the file has for it, and the material
lies on the top as it did: slid, stretched and turned.

And the sheet is a patch still, with its control points and their places on the material.

## treedrop_session

A session: rows carried in the lists: brushes handed to entities, and favourites ordered and forgotten.

What was printed before each step, under that step's name.

A floor and a box of the world's, and a box a wall holds.

The world's box put on the wall's box is the wall's too, and is listed so; it was one step.

On the brushes' heading one goes back to the world; on the wall's class heading it is the wall's again.

Undone, the step is there to do again; then put on the wall's own row.

An entity put on another changes nothing.

The start carried into the view stands on the floor where it was let go, off to one side.

Three favourites: the last put before the first; nothing was added to the scene by carrying it.

A favourite carried into the view is one more entity, where it was let go.

## needs_session

A session: classes a game does not have, and sounds and models no archive holds.

What each check found of these kinds, under the step that follows it.

A shipped level has every class it uses and every file it names.

A railgun in Quake; a sound Quake's archives do not hold, and one they do.

In a scene of the studio's own the model is asked of the game the entity carries.

## uses_session

A session: what a scene uses and what uses a thing, and a project's own files in the explorer.

Three materials, one of them no archive's; a model named by two entities and one that is not there.

What uses the material is one brush, and it is selected; the model, two entities; and nothing, nothing.

With no project there is nowhere to copy to: nothing is written anywhere.

A file dragged onto the project is in it, whole; a folder dragged after it, with every file under it.

The project's own files are in the explorer: the copy is shown from there, as the file it is.

## layouts_session

A session: the views' room shared out, the side panels swapped, and layouts kept by name.

Twice over one home: the second begins with what the first left.

Four views sharing the room evenly say nothing of a split.

By numbers; then the bar between the columns dragged to a third, and the bar between the rows to the middle.

Kept as it stood: four views, the split, the sides and the log panel at four rows.

Brought back whole.

One dropped: it cannot be loaded, and the other is still kept.

The next session opens as the first was left.

## skin_line

A step's `skin` line, the dump's own.

## skin_session

A session: a part laid on its skin and its places changed,
a picture painted on the skin and through the model, shown and saved.

Laid flat into the left half of the skin; then half the size, a quarter across.

A quarter turn swaps how wide and tall it lies; the flip after it was undone.

A picture, a dab on the skin, and a dab where a click on the model lands on it.

The saved picture: red where it was dabbed on the skin, green where the click landed, grey elsewhere.

## tga_texel

The colour of a texel of an uncompressed 32-bit TGA written top row first: [red, green, blue].

## material_sides

How many sides of a written map are brass, slate and blockout.

## shader_word

A word of a step's `shaders` line: what follows `key=`.

## shader_session

A session: a shader script made, changed, checked, mended,
saved and opened again, and a broken one's faults listed.

A new shader: a picture lit by the level's light, two stages.

Three lines of its own, three stages, the added one first; and nothing the game would trip on.

Two mistakes, each said; mended, none.

What was saved is the script, a tab a brace, and it opens again as two shaders.

A script broken by hand: what is wrong is said with the line it is at.

## heights_of

A terrain's heights from a step's dump.

## links_session

A session: faces linked and pushed together, a carve
that keeps divided faces linked, a mitred seam and a merged corner.

Two boxes side by side share four planes: linked, the top of one pushed lifts the other's.

Carved in two with links: the two pieces keep their four divided faces as one, and the map says so.

Two walls through one corner: each gains the seam as a seventh side, as one step.

A top corner moved onto the one beneath: the box keeps its extent and its top is two faces.

## links_counted

How many links a step's dump counts (none when it has no line for them).

## drop_session

A session: a material, a class and a prefab dragged from
the side panels and dropped in the view.

The image dragged from the Materials tab lies on one face of the box, and on no other.

A light dragged from the Classes tab stands where it was dropped: on the floor, off to one side.

The prefab dragged from the Library tab stands on top of the box, not where the camera looked.

## rig_session

A session: a model's triangles and points picked by clicks,
a point dragged, tags, a frame moved in the order, and skins.

A click on the top: one triangle of its eight, with its three points; Shift adds another.

A click on the middle of the top picks that one point; dragged with Ctrl it is moved, as one step.

One of the two points on the cylinder's axis: the view looks straight down it.

Tags: two, one moved at the copied frame only.

Each tag's line ends with where it is seen in the view: left out of what is compared.

The copied frame at the front of the order; one tag and one skin left.

## live_session

A session: a played game's firings counted, a firing
that holds the game, and the live player and signals changed while held.

Nothing has fired until the first relay is set off; then all three have, and the game is held.

The live game as it stood, and as changed: the player's health and place, a relay switched off.

Fired again, the firing stops at the relay that is off; the counts outlast the game.

## off

A step's line of the layers that are off, if it has one.

## project_session

A session: a project made and filled, another opened,
add-ons of classes loaded and dropped, and what a game's scenes begin with.

A project from before: a manifest, a scene and an add-on of its own.

The project made: its manifest says what was set, a line a fact, in a fixed order.

The level in hand is built as the project says: cut into cells.

An add-on's classes: listed, an entity of one made, read again, dropped.

Asked from the Window menu, the project says what it is: once in the
step's own dump, once for the click.

Closed, and the older one opened: its scene shown, its add-on loaded, its manifest as it was.

(The listing goes on to say what it brings beside classes: here, nothing.)

A game's setup: kept in the settings, and the next scene made outside
a project is floored with its material.

## settings_session

A session: keys bound by hand, the settings list, the
grid hidden, flat tones, and the developer's readout, kept between runs.

K made a column (a group of three brushes); Shift+K a cap (eight); unbound, Shift+K makes nothing.

The settings list says what is so; its second line hid the grid.

Flat tones build the level again from other materials, and textures bring it back.

Kept: the key, the grid shown again, the readout on.

## face_word

A word of a face line (`material`, `shift`, `scale`).

## wrap_session

A session: a material wrapped round a corner from a
tagged face, projected, fitted in whole repeats and painted by a drag; and
a face put in the tagged plane.

The next face has the tagged one's material, carried round: another face, laid another way.

The one after has it exactly as the tagged face does.

Fitted in whole repeats: a texel is still near a unit each way.

The drag painted two faces: the box's top and the floor's.

The floor's top in the tagged plane: the floor reaches up to the box's top.

## patch_shape

How many prisms a step's patch line counts, and its grid as "WxH".

## dups_session

A session: copies that grow, mirror on two axes, hide and
show; images at named points and along a path, made real; and a door whose
images are doors of their own.

The floor, the post and its three copies.

Mirrored on x and y: the four of them four times over, and the floor.

Hidden, only the document's two brushes are built; shown, all again; stopped, two for good.

An image at each of two torches; then at each of three path corners instead.

Made real: the group owns four brushes and asks for no more.

One door in the document; three in the game, of which the second is fired by its counted name.

## docs_session

A session: several documents open, switched between,
saved together, closed and reopened from the recent files; the selection's
menu on a right click; a brush's faces stepped through; a map written
without comments and in whole numbers.

Three documents: the level the game began in, and the two scenes, both edited.

Each has a tab beside the menu bar: the one shown marked, the edited ones starred.

Back in the first, the camera is where it was left there; next goes on to the second.

Saved together, then the second closed: it is no longer listed, and another is shown.

The recent files, newest first; the first of them opened again.

A right click on the selected box opens its menu; its second line duplicates the box.

One face picked; the next is another face of the same brush; the one before is the first again.

The map as asked: no numbered comments, and every plane point whole.

## hidden

How many things are hidden at a step.

## entities_session

A session: the level as a skill or a mode would spawn it,
a value replaced across entities, the logic audit, a pasted gadget with
names of its own, and a door fired by hand in a game held still.

One entity is left out on easy, one in deathmatch, none when everything is shown.

The audit says what hangs; the plain check does not.

The pasted pair: a door named anew, and a button that fires that one.

Held still the door is shut; fired by its name and given time, it is not.

## played_word

A word of the line a played game prints about itself (`held`, `owed`,
`made`), and where its player is.

## play_session

A session: the level lit coarsely, finely and not at all; a
game played from the studio held still, stepped by ticks and let run; and
the selection played alone.

Lit coarsely there are fewer samples than lit finely, and without light none.

Held still, the player hangs where the camera was.

Thirty ticks are half a second of falling; then it hangs again.

Played alone, the box is all the level is built from; back in the studio the whole scene is.

## tree_rows

How many rows the scene list has at a step.

## view_word

A word of a step's line about the views (`span`, `layout`, ...).

## camera_at

Where the 3D camera stands at a step.

## views_session

A session: the layouts, the ruler, zoom, names, remembered
views, a backdrop picture, and the camera swung round and taken behind a
face; then the studio opened again with its settings.

Two views, three, and four with the axis views in a column.

Zoom sets every axis view, then = brings the one under the pointer twice as near.

The view remembered first is gone back to.

The world keeps the view still remembered and the picture's place; the forgotten one is gone.

Swung a quarter round the box, the camera is as far from its middle as it was.

It faced along +y; turned a quarter to face -x, it stands on the +x side.

Behind the top face: under it, on the line through its middle.

## made

How many brushes the level was built from at a step.

## faces_session

A session: walls, a cone and a pushed-out brush stood on a
picked face, side flags, and a digger that leaves a shaft in what is built.

The floor and the box.

Four walls round the top's edge, thirty-two high and sixteen thick, inside its outline.

A cone: the top for a base, a point forty-eight above its middle.

The face pushed out: a brush of its own on top of the first.

Detail on every side of it, and a surface flag on the one face picked afterwards.

A box inside the first, then made a digger: the first is built as four pieces round a shaft.

The document still holds the four brushes it did.

## kept_sets

The line of a step that names the kept sets.

## select_session

A session: clicks through two stacked boxes to the floor,
steps to the owner and back to its brushes, a brush by number, kept sets, a
swap and a tour; then the saved map opened again with its sets.

The first click picks the box on top; the next two go down through it.

Entity 0's third brush is the lower box.

Its owner is the world, whose brushes are the floor and the two boxes.

The player start and the upper box, swapped: each stands where the other's middle was.

The tour looks at one, then the other: the camera moves each time.

The sets are in the map as places in it, and come back when it is opened.

## handles

The line of a step that tells which handles show and how they snap.

## transform_session

A session: a box turned by the knob on its ring, stretched by
a handle about its middle and about a pivot, inflated, and grouped with a
pivot of its own.

A box twice as long as it is deep, with its near corner where the pivot will go.

The knob taken a quarter of the way round its ring: the box stands the other way about its middle.

With turns snapping to forty-five degrees, a drag of about forty lands there.

The red box pulled out by the arm's length: twice as long, about the middle.

About a pivot at the near corner, the same pull grows it one way only.

The group's own pivot is a field of the group, and went with it when it moved.

Turned about that pivot, the pivot stays where it is.

## checker_png

A small PNG: `size` texels a side, a checker of two colours.

## run_lane

Run some sessions one after another, each as a run of this script with
`--only`. Answers (name, whether it passed, what it said last) for each.

What a session says of itself: that it passed, and what it had to leave out.

## run_lanes

Run every session, `jobs` lanes at a time. Answers how many failed.

Sessions that write the same folder of the repository go in one lane.

## main

No window is shown: the studio draws and captures as ever, out of sight.

One session alone, while working on what it covers.

Fresh settings (the default window) and a place of its own to save.

The left drag moved it as seen (the camera looks level, so sideways):
same height, somewhere else.

The right drag turned the camera and the wheel moved it.
