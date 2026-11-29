import math;
import os;
import time;

import from vendor.raylib {
    def rlDisableDepthTest -> None;
    def rlEnableDepthTest -> None;
    def rlDrawRenderBatchActive -> None;
    def rlDisableBackfaceCulling -> None;
    def rlEnableBackfaceCulling -> None;
    def BeginBlendMode(mode: i32) -> None;
    def EndBlendMode -> None;
    def rlSetTexture(id: u32) -> None;
    def rlBegin(mode: i32) -> None;
    def rlEnd -> None;
    def rlTexCoord2f(x: f32, y: f32) -> None;
    def rlVertex3f(x: f32, y: f32, z: f32) -> None;
    def rlColor4ub(r: u8, g: u8, b: u8, a: u8) -> None;
}

glob STUDIO_COMMANDS: list[tuple[str, str, str]] = [
    ("edit", "edit", "enter or leave the studio"),
    ("ed_play", "ed_play [here]", "play the document from its start, or from the camera"),
    ("ed_stop", "ed_stop", "stop playing and return to the document"),
    (
        "ed_select",
        "ed_select "
        "[serial|solid:<n>|class:<name>|material:<name>|all|brushes|entities|invert|parent|child|next|prev|brush "
        "<e> [b]] [add]",
        "select an entity, a brush, a class, everything of a kind, the rest, or nothing",
    ),
    ("ed_fold", "ed_fold <class>", "open or close a class in the scene list"),
    ("ed_filter", "ed_filter <text>", "show only matching entities in the scene list"),
    ("ed_focus", "ed_focus [serial]", "look at the selection, or at an entity"),
    ("ed_set", "ed_set <key> <value>", "set a field on the selection"),
    ("ed_unset", "ed_unset <key>", "remove a field from the selection"),
    ("ed_add", "ed_add", "add the inspector's new key and value to the selection"),
    ("ed_new", "ed_new [classname]", "add an entity in front of the camera"),
    ("ed_delete", "ed_delete", "delete the selection"),
    ("ed_duplicate", "ed_duplicate", "copy the selection"),
    ("ed_move", "ed_move <dx> <dy> <dz>", "move the selection"),
    ("ed_undo", "ed_undo", "undo the last edit"),
    ("ed_redo", "ed_redo", "redo the edit last undone"),
    ("ed_save", "ed_save", "save the document's entities for this map"),
    ("ed_revert", "ed_revert", "discard every edit and return to the map as shipped"),
    ("ed_cam", "ed_cam <x> <y> <z> [yaw pitch]", "place the camera (angles in degrees)"),
    ("ed_dump", "ed_dump [label]", "print the document's state (after `STEP label`)"),
    ("ed_scene", "ed_scene [name]", "start a new scene of brushes"),
    ("ed_open", "ed_open <file.map>", "open a map file as a scene"),
    ("ed_save_as", "ed_save_as <file.map>", "save the scene to another file"),
    ("ed_box", "ed_box [width depth height]", "add a box brush where the camera looks"),
    (
        "ed_cylinder",
        "ed_cylinder [width depth height sides]",
        "add an upright prism of that many sides",
    ),
    ("ed_wedge", "ed_wedge [width depth height]", "add a ramp rising toward +y"),
    (
        "ed_clip",
        "ed_clip <x|y|z> <coordinate> [back|front|both]",
        "cut the selected brushes along a plane",
    ),
    (
        "ed_rotate",
        "ed_rotate [degrees] [x|y|z]",
        "turn the selection about its middle (90 about z without words)",
    ),
    ("ed_mirror", "ed_mirror <x|y|z>", "mirror the selection along an axis through its middle"),
    (
        "ed_resize",
        "ed_resize <fx> [fy fz]",
        "stretch the selection about its middle by a factor along each axis",
    ),
    (
        "ed_carve",
        "ed_carve [link]",
        "cut the selected brushes out of every other brush they reach; with link, the faces the "
        "cut divides stay linked",
    ),
    ("ed_intersect", "ed_intersect", "replace the selected brushes with what they all share"),
    (
        "ed_hollow",
        "ed_hollow [thickness]",
        "turn the selected brushes into shells of walls (16 thick)",
    ),
    ("ed_merge", "ed_merge", "join the selected brushes into one, when together they are convex"),
    (
        "ed_mode",
        "ed_mode <brush|face|corner|sculpt|clip|draw>",
        "what the pointer does in the level: pick brushes, pick faces, show corners, sculpt, cut "
        "along a line, draw a box",
    ),
    (
        "ed_clip_line",
        "ed_clip_line <view> <x0> <y0> <x1> <y1> [back|front|both]",
        "cut the selected brushes along a line drawn across a view",
    ),
    (
        "ed_box_draw",
        "ed_box_draw <view> <x0> <y0> <x1> <y1>",
        "add a box over a rectangle drawn in a view: in the 3D view, on the level it stands on",
    ),
    (
        "ed_tree",
        "ed_tree [text]",
        "say every row the scene tree shows, or those that hold some text",
    ),
    (
        "ed_terrain",
        "ed_terrain [cols rows cell] | export <file.pgm> | import <file.pgm> [tallest] | lift <x0> "
        "<y0> <x1> <y1> <amount> [falloff|n%] | pattern <same|alt|other> | free",
        "add a terrain where the camera looks; write or read its heights as a grey image; lift a "
        "rectangle of it; split its cells another way; or leave it as plain brushes",
    ),
    (
        "ed_sculpt",
        "ed_sculpt <raise|lower|smooth|flatten|noise|erode|paint> [radius] [amount] [at <x> <y>]",
        "a stroke of the sculpting brush on a terrain, where the camera looks or at a point",
    ),
    (
        "ed_brush",
        "ed_brush <radius> <amount> | rect [on|off] [falloff|n%]",
        "the sculpting brush's width and strength; rect makes a drag in sculpt mode draw a "
        "rectangle that is lifted whole",
    ),
    (
        "ed_replace",
        "ed_replace <old> <new> [all]",
        "give sides of one material another, in the selection or everywhere",
    ),
    (
        "ed_snap",
        "ed_snap [all] [size]",
        "put the selection's corners and origins on the grid, or everything's (a map off the grid "
        "mended)",
    ),
    (
        "ed_align",
        "ed_align <x|y|z> <low|high|middle> [to <set>]",
        "line the selected brushes up along an axis, with one another or with a kept set",
    ),
    (
        "ed_prune",
        "ed_prune [all]",
        "take out the sides that make no face, and the brushes that enclose nothing",
    ),
    (
        "ed_faces",
        "ed_faces <all|invert|extend|adjoining|beside|next|prev>",
        "spread the face pick over the whole brush, to its other faces, across the plane, to the "
        "faces that adjoin it in its plane or to those beside it; or step to the next face",
    ),
    (
        "ed_tag",
        "ed_tag [add|list|clear]",
        "remember the picked face, to glue brushes against and take its material from; add more "
        "faces to those remembered; say them; or forget them",
    ),
    (
        "ed_glue",
        "ed_glue [face [link]]",
        "move the selection against the tagged face, or put the picked face in its plane (and link "
        "it to what lies there)",
    ),
    (
        "ed_paintface",
        "ed_paintface <brush> <side>",
        "give one face the material in hand (Alt and a drag, in face mode)",
    ),
    (
        "ed_reshape",
        "ed_reshape <w d h> [count] [thickness]",
        "build the selected shape again from other numbers, where it stands",
    ),
    (
        "ed_caulk",
        "ed_caulk [material]",
        "give the faces the selected brushes cover of each other a material that is not drawn",
    ),
    (
        "ed_autocaulk",
        "ed_autocaulk [on|off]",
        "whether shapes are built with their inner faces caulked",
    ),
    (
        "ed_bake",
        "ed_bake [planes|cell|off]",
        "cut the built level into cells that know which others they see (256 units wide unless "
        "told), or by its brushes' own planes into leaves joined by portals, or build it as one "
        "again",
    ),
    (
        "ed_project",
        "ed_project [new|open <folder>] [close] [add] [drop|start <scene>] [set <what> <value>]",
        "a project: a folder with a manifest and scenes, prefabs and textures of its own; with no "
        "word, the one open",
    ),
    (
        "ed_addon",
        "ed_addon [file] [reload|drop [file]]",
        "load a text file of entity classes, read it again, drop it, or list what is loaded",
    ),
    (
        "ed_game",
        "ed_game [game] [material|build|bake|dir] [value]",
        "what a scene of a game begins with and the folder its files are in, or what each game is "
        "set up with",
    ),
    (
        "ed_models",
        "ed_models [on|off|list] | skins [on|off]",
        "draw entities in the 3D view as the models and sprites their game would show them as, "
        "with their skins or as edges, or list them",
    ),
    (
        "ed_sound",
        "ed_sound info <file> | convert <file> <name> [rate] [bits] [loud]",
        "say what a WAV file is, or make it one channel at a game's rate and width among the "
        "project's sounds",
    ),
    (
        "ed_wal",
        "ed_wal <file.wal|q2:name> [flag <name> on|off] [flags|contents|value <number>] [next "
        "<name>|none]",
        "a Quake II texture's own flags, contents, value and the texture that follows it: read, or "
        "changed in a copy among the project's textures",
    ),
    (
        "ed_frames",
        "ed_frames [material]",
        "the frames of an animated texture: a Quake + name's row, or a Quake II texture's chain",
    ),
    (
        "ed_shader",
        "ed_shader [open <file>|take|new <name>|pick <name>|show|set <key> <value>|unset "
        "<key>|stage ...|drop|check|save|preview|text [open|close]|write <words>]",
        "a Quake III shader script: open one (or take the one the explorer shows), change a "
        "shader's lines and stages or its text in a box with the faults by line beside it, check "
        "it for what the game would trip on, and save it",
    ),
    (
        "ed_assetgame",
        "ed_assetgame <q1|q2|q3|none|fill>",
        "the game whose rules the selected entities are spawned by in a scene of no one game; fill "
        "gives every entity its class's",
    ),
    (
        "ed_camps",
        "ed_camps [routes [on|off]]",
        "list the spots bots camp at and roam through; routes draws the ways bots take between "
        "them, or from the one thing picked to each",
    ),
    (
        "ed_touch",
        "ed_touch <x> <y> <amount> [variance]",
        "move the corner of the terrain nearest a place, and the corners that stand with it",
    ),
    (
        "ed_plot",
        "ed_plot <x> <y> [variance] [add] | clear | variance <units> | lift <amount> | paint",
        "pick the cells of the terrain that adjoin one at about its height (outlined), and lift "
        "them or paint their tops",
    ),
    (
        "ed_facelink",
        "ed_facelink [clear]",
        "link the picked faces, or the selected brushes' faces that lie in one plane, so that "
        "pushing one pushes all; or take the links away",
    ),
    ("ed_miter", "ed_miter", "cut the two selected brushes to meet in a seam where they overlap"),
    (
        "ed_merge",
        "ed_merge <x y z> <x y z>",
        "move a corner of the selected brush onto another of its corners",
    ),
    (
        "ed_model",
        "ed_model [new|add <kind>] [edit] [open|save <file>] [part <n>] [frame ...] [tag ...] "
        "[skin ...] [check] [match] [box] [axes] [marks <style>] [shade wire|solid|textured] "
        "[about model|origin|view|free] [layout 1|4] [float [close]] [undo|redo] [close]",
        "the model editor: make a model from a primitive, edit the one shown in the explorer, open "
        "or save one (OBJ, MD3, MD2), and look after its parts",
    ),
    (
        "ed_pick",
        "ed_pick points|faces <numbers|all> [add] | front | back | none | mode points|faces|paint",
        "pick points or triangles of the model's part in hand, or say what a click in its view does",
    ),
    (
        "ed_integral",
        "ed_integral [grid]",
        "lay the picked faces (or every face of the selected brushes) through whole points again",
    ),
    (
        "ed_faceangle",
        "ed_faceangle [degrees]",
        "tilt the picked faces to whole steps of heading and of slope, each about its own middle",
    ),
    (
        "ed_matfind",
        "ed_matfind <text>",
        "find materials by name across every game, and show them as a shelf in the Materials tab",
    ),
    (
        "ed_pickmode",
        "ed_pickmode <all|brushes|entities>",
        "what a click in a view picks: everything, brushes only, or entities only",
    ),
    (
        "ed_restrict",
        "ed_restrict [on|off]",
        "keep editing to the selection: everything else is put away, and brought back when it is "
        "let go",
    ),
    ("ed_toolpanel", "ed_toolpanel close <name>", "close a box that a tool is showing"),
    (
        "ed_playtest",
        "ed_playtest [bake]",
        "say whether the scene can be finished: what its logic can never set off, then the first "
        "key, opener or way out that cannot be reached from the start over the baked floors (bake: "
        "walk the floors as they are now)",
    ),
    (
        "ed_nav",
        "ed_nav [bake [cell] [open] | check | route <from xyz> <to xyz> | show [on|off] | write "
        "[file.aas] | clear]",
        "navigation for bots: bake the built scene's floors into the areas and ways the games' "
        "bots route over, check what can be reached, and draw the ways",
    ),
    (
        "ed_window",
        "ed_window [list] | new [outlines] | close <n|all> | <n> outlines|solid | <n> at <x> <y> "
        "[w h] | <n> cam <x y z> [yaw pitch] | <n> here",
        "floating 3D windows: further views of the level, each with a camera and a way of drawing "
        "of its own",
    ),
    (
        "ed_district",
        "ed_district [list] | <n> <floor|wall|ceiling|trim|accent> [material] | <n> name <words> | "
        "check | reset [n]",
        "the materials generated levels are built of: list each district's slots, give one another "
        "material (the one in hand), name a district, check them against the archives, or put them "
        "back",
    ),
    (
        "ed_body",
        "ed_body [character|list] [weapon|none] [legs <sequence>] [torso <sequence>]",
        "show a Quake III body put together as the game joins it: legs, torso and head by their "
        "tags, a weapon in its hand, through the frames of two sequences",
    ),
    (
        "ed_viewweapon",
        "ed_viewweapon <q1|q2|q3> [slot] [out]",
        "show a game's weapon as it is held in view, at rest and through a shot",
    ),
    (
        "ed_bone",
        "ed_bone [list] | add <name> <head> <tail> [parent] | chain <name> <tail> | pick <name> | "
        "hold [weight] | release [all] | auto | weights | tint <rrggbb> | turn <x|y|z> <degrees> | "
        "move <d> | end <head|tail> <at> [all] | drop [name] | spread <first> <last> | colours "
        "[on|off] | save|load [file]",
        "the model's bones: make and joint them, give them points to carry by weight, pose with "
        "them, and spread the frames between two poses",
    ),
    (
        "ed_skin",
        "ed_skin [move|scale|turn|flip|project ...] [new <w h>|open|save <file.tga>|import "
        "<game>:<file> [n]] [colour <r g b>] [brush <radius> [soft]] [pattern <name> [grain]] "
        "[pick <u v>] [pickat <u v> [add]] [dab <u v>] [show]",
        "the model's skin: move, stretch, turn, flip or lay flat where the picked points lie on "
        "it; make, open, paint and save its picture",
    ),
    (
        "ed_mesh",
        "ed_mesh move|turn|scale|mirror|flip|subdivide|cut|extrude ... | lock <axes|off> | colour "
        "<rrggbb|none> | colours [on|off]",
        "move, turn or stretch the picked points; mirror the part; turn triangles round, cut them "
        "in 2, 3 or 4, or push them out; keep drags off some axes; give points colours of their "
        "own",
    ),
    (
        "ed_sweep",
        "ed_sweep <outline|brush> [wide tall] [count] along <name> | line <points> [closed] | again",
        "carry an outline (square, round, ridge, ell, tee, channel, rail, or the selected brush's) "
        "along a path of named entities or a line of points; or sweep the sweeps again",
    ),
    (
        "ed_layer",
        "ed_layer [name|all] [hide|show|only]",
        "a kept set as a layer: hide or show what it holds, show it alone, or list the layers",
    ),
    (
        "ed_depth",
        "ed_depth [top|front|side] <low> <high> | selection | off",
        "hold an axis view to a band of depth, measured along the axis it looks along",
    ),
    (
        "ed_outside",
        "ed_outside [whole|grey|hide]",
        "how a view held to a band of depth shows what lies outside it",
    ),
    (
        "ed_oblique",
        "ed_oblique [top|front|side] <yaw> <pitch> | off",
        "turn an axis view off its axis, or straighten it",
    ),
    (
        "ed_mouse",
        "ed_mouse [look <rate>] [invert on|off] [wheel <rate>] [reverse on|off]",
        "how fast and which way the mouse turns the camera and the wheel moves it",
    ),
    (
        "ed_assoc",
        "ed_assoc [ending] [command line]",
        "keep a program for files of an ending (%file% is the file), forget one, or list them",
    ),
    (
        "ed_openwith",
        "ed_openwith [file]",
        "open a file, or the image file that is the material in hand, with the program kept for "
        "its ending",
    ),
    ("ed_reload", "ed_reload", "read the project's image files again and build the level afresh"),
    (
        "ed_watch",
        "ed_watch [on|off]",
        "whether image files are read again when they change on disk",
    ),
    (
        "ed_cells",
        "ed_cells [on|off]",
        "draw the cells of a bake: the one looked from, what it sees and what it does not",
    ),
    (
        "ed_portals",
        "ed_portals [on|off] | load [file.prt] | write [file.prt] | forget",
        "draw the portals of a bake by planes, read a compiler's portal file to draw, or write the "
        "bake's",
    ),
    (
        "ed_recipe",
        "ed_recipe [name] [commands]",
        "keep a row of commands, apart at semicolons, under a name; forget one; or list them",
    ),
    ("ed_make", "ed_make <name>", "run a recipe's commands"),
    (
        "ed_run",
        "ed_run <command line>",
        "run another program over the scene written as a map (%map%), and list what it says of "
        "entities and brushes",
    ),
    (
        "ed_logic",
        "ed_logic [kind]",
        "add a piece of logic (a relay, a delay, a counter ...) as the scene's game has it, or "
        "list the kinds",
    ),
    ("ed_fav", "ed_fav <classname>", "keep a class as a favourite, or stop keeping it"),
    (
        "ed_bind",
        "ed_bind <key> <command>",
        "give a key (a, ctrl+k, shift+f2) an editor command of your own",
    ),
    ("ed_unbind", "ed_unbind <key>", "give a key back what the studio gives it"),
    ("ed_binds", "ed_binds", "list the keys bound by hand"),
    (
        "ed_settings",
        "ed_settings [box [general|display|view|map|model|files|colours|close] | vars [word]]",
        "list the studio's settings, each a click to change; open them by subject in a box; or "
        "print them as the console variables they also are",
    ),
    (
        "ed_texlink",
        "ed_texlink [<name> <folder> | drop <name>]",
        "use a folder of image files as materials where it lies, under a name: nothing is copied "
        "(kept in the open project, or in the settings)",
    ),
    (
        "ed_texlist",
        "ed_texlist [<name> [add|drop [material ...] | remove]]",
        "a list of materials kept by name and shown as a shelf of the Materials tab: add the "
        "material in hand or those named, take them off, or show the list",
    ),
    (
        "ed_colour",
        "ed_colour <accent|select|text|panel|all> <rrggbb|default>",
        "one of the studio's colours set by hand over its theme, as six digits, or given back",
    ),
    ("ed_dev", "ed_dev [on|off]", "show frame and build times and counts in the status bar"),
    ("ed_docs", "ed_docs", "list the open documents"),
    ("ed_doc", "ed_doc <name|next|prev>", "go to another open document"),
    ("ed_theme", "ed_theme [dark|light]", "the studio's colours: dark, or light for a bright room"),
    (
        "ed_bar",
        "ed_bar <tools|status> [show|hide] | tools <above|below>",
        "show or hide the row of tools and the status bar, and put the tools over or under the "
        "views",
    ),
    (
        "ed_shapebox",
        "ed_shapebox [open|close|kind <kind>|set <w|d|h|count|thick> <value>|build|at <x> <y>]",
        "the shape dialog: choose a kind of shape and its sizes in a window, and build it",
    ),
    (
        "ed_weights",
        "ed_weights [open|close]",
        "the weights dialog: the bone in hand, the weight it takes of the picked points, and what "
        "carries each of them",
    ),
    (
        "ed_tab",
        "ed_tab <doc:game/name|model[:n]|shader[:n]|texture:game:file>",
        "go to an open document by its tab: a map or scene, a model being edited, a shader script "
        "or a texture",
    ),
    (
        "ed_pickfile",
        "ed_pickfile <noise|music|model|model2>",
        "choose the selected entities' sound or model from the files of their game, in a list that "
        "is typed in to find one",
    ),
    (
        "ed_close",
        "ed_close [force]",
        "close this document (force, when it has edits that are not saved)",
    ),
    (
        "ed_documents",
        "ed_documents",
        "list the documents open: scenes, models, shader scripts and textures",
    ),
    (
        "ed_texture",
        "ed_texture open <game:file> | close [game:file]",
        "open a picture as a document of its own, with a tab, or close one",
    ),
    (
        "ed_recent",
        "ed_recent [number]",
        "list the files opened and saved lately, or open one of them",
    ),
    (
        "ed_log",
        "ed_log [lines] | panel [on|off] [rows] | panel up|down [n] | panel end",
        "show the console's last lines; panel keeps them in sight along the foot of the views, and "
        "scrolls back through them",
    ),
    (
        "ed_mapopts",
        "ed_mapopts [comments|whole] [on|off]",
        "how maps are written: with numbered comments, with whole coordinates only",
    ),
    (
        "ed_overlay",
        "ed_overlay [triggers|unseen|portals|leaves] [on|off] | width <1..4> | overdraw [on|off]",
        "outline trigger volumes, or clip, hint and caulk brushes, in colours of their own, or a "
        "bake's portals or leaves; how wide the studio's lines are drawn; how many faces the "
        "renderer draws over each place; alone, count them",
    ),
    (
        "ed_export",
        "ed_export <file.map> [valve|classic|q3]",
        "write the scene as a map for another tool: Valve's form, the classic one, or Quake III's "
        "brush primitives and patches",
    ),
    (
        "ed_fire",
        "ed_fire <targetname>",
        "set off what has that name, in a game played from the studio",
    ),
    (
        "ed_spawn",
        "ed_spawn <all|easy|normal|hard|deathmatch>",
        "show the level as it would spawn at a skill or in a mode",
    ),
    (
        "ed_refield",
        "ed_refield <key> <old> <new> [all]",
        "replace part of a field's value across the selection, or every entity",
    ),
    ("ed_pause", "ed_pause [on|off]", "hold a game played from the studio still, or let it run"),
    ("ed_tick", "ed_tick [count]", "let a held game's time move by so many sixtieths of a second"),
    ("ed_played", "ed_played [label]", "print how a game played from the studio stands"),
    (
        "ed_break",
        "ed_break [targetname|clear]",
        "hold a played game still when what has that name fires; or stop doing so; or list them",
    ),
    (
        "ed_trace",
        "ed_trace [on|off] | graph [on|off]",
        "name each firing in a played game as it happens; or draw the scene's logic over the game, "
        "lit as it fires",
    ),
    (
        "ed_fired",
        "ed_fired [label]",
        "print what has fired in the game played from here, how often and in what order",
    ),
    (
        "ed_live",
        "ed_live [player health <n> | player at <x y z> | signal <name> on|off | opponents | doors "
        "| pickups | opponent <n> health <h>|at <x y z> | door <n> open|lock|unlock | pickup <n> "
        "at <x y z>]",
        "look at a played game's player, signals, opponents, doors and pickups, or change them",
    ),
    (
        "ed_build",
        "ed_build [full|quick|flat|fresh] | background [on|off] | cancel",
        "build the level again now; how it is lit: finely, coarsely, or not at all; or fresh, "
        "forgetting what was built before; light baked a slice a frame while the studio goes on, "
        "or that bake given up",
    ),
    (
        "ed_group_view",
        "ed_group_view <shown|grey|hidden>",
        "how the selected groups show: whole, as outlines only, or not at all",
    ),
    (
        "ed_group_lock",
        "ed_group_lock [on|off]",
        "keep clicks in the views from selecting the selected groups",
    ),
    (
        "ed_group_skip",
        "ed_group_skip [on|off]",
        "leave the selected groups out of what is built and played",
    ),
    (
        "ed_group_tint",
        "ed_group_tint <r g b|none>",
        "the colour of the selected groups' outlines (0 to 255 each)",
    ),
    ("ed_groups", "ed_groups", "list the groups and their switches"),
    (
        "ed_zoom",
        "ed_zoom <in|out|units>",
        "zoom the axis views (so many units fit their height), or move the 3D camera",
    ),
    (
        "ed_ruler",
        "ed_ruler [on|off]",
        "show the selection's size along its edges in the axis views",
    ),
    ("ed_names", "ed_names [on|off]", "show every entity's name in the views"),
    (
        "ed_backdrop",
        "ed_backdrop <file|off> [top|front|side] [across up] [units per pixel] [alpha]",
        "lay a picture behind an axis view, to draw over",
    ),
    ("ed_marks", "ed_marks", "list the remembered views"),
    ("ed_unmark", "ed_unmark <name>", "forget a remembered view"),
    ("ed_behind", "ed_behind", "take the 3D camera behind the picked face, looking at its back"),
    ("ed_swing", "ed_swing <yaw> <pitch>", "swing the 3D camera round the selection (degrees)"),
    (
        "ed_face_delete",
        "ed_face_delete",
        "take the picked faces off their brushes, where the others close without them",
    ),
    (
        "ed_face_flip",
        "ed_face_flip",
        "turn the picked face to face the other way, leaving what lay beyond it",
    ),
    ("ed_cone", "ed_cone [height]", "stand a cone on each picked face"),
    ("ed_extrude", "ed_extrude [depth]", "push each picked face out into a brush of its own"),
    ("ed_walls", "ed_walls [depth] [thickness]", "stand walls round the edge of each picked face"),
    (
        "ed_sideflag",
        "ed_sideflag [names] [as q2|q3] | <contents|flags> <name> [on|off] | "
        "<contents|flags|value> <number> [set|clear|put]",
        "set, clear or replace bits on the picked faces or the selected brushes' sides, by number "
        "or by the name a game has for the bit",
    ),
    (
        "ed_detail",
        "ed_detail [on|off]",
        "mark the selected brushes as detail, or as structural again",
    ),
    (
        "ed_digger",
        "ed_digger [on|off]",
        "make the selected brushes holes, cut out of the rest when the level is built",
    ),
    ("ed_keep", "ed_keep [name]", "keep the selection as a named set (the sets, without a name)"),
    (
        "ed_recall",
        "ed_recall <name> [add]",
        "select a set kept before, alone or added to the selection",
    ),
    ("ed_forget", "ed_forget <name>", "drop a kept set"),
    ("ed_swap", "ed_swap", "the two selected things change places"),
    (
        "ed_uses",
        "ed_uses [material|file]",
        "what the scene uses, with what no archive holds marked; or select every brush and entity "
        "that uses one material or file",
    ),
    (
        "ed_marked",
        "ed_marked [set|clear|take|pick|swap]",
        "mark the selected entity for later; then take hands it the selected brushes, pick selects "
        "it, swap changes its place with the selection's",
    ),
    ("ed_browse", "ed_browse [next|prev]", "look at each selected thing in turn"),
    (
        "ed_gizmo",
        "ed_gizmo <move|turn|size|box|next>",
        "which handles a selection shows: arrows, rings, boxes, or one box round it all that "
        "moves, turns, sizes and shears",
    ),
    (
        "ed_texhandles",
        "ed_texhandles [on|off]",
        "show handles on the one picked face for its material: a dot that slides it and two arms "
        "that stretch, swing and turn it",
    ),
    (
        "ed_texlay",
        "ed_texlay <s axis: x y z> <t axis: x y z> <s shift> <t shift> <s scale> <t scale>",
        "lay the material on the picked faces exactly so",
    ),
    (
        "ed_shear",
        "ed_shear <x|y|z> <x|y|z> <amount>",
        "shear the selection: slide it along one axis by so much for each unit along another",
    ),
    (
        "ed_linear",
        "ed_linear <nine numbers> [about <x> <y> <z>] [Turn|Stretch|Shear]",
        "carry the selection through a change of the world: what the x, y and z axes become, about "
        "a point",
    ),
    (
        "ed_pivot",
        "ed_pivot [x y z | middle | clear]",
        "what the selection turns and stretches about; a group keeps its own",
    ),
    (
        "ed_axes",
        "ed_axes [world|local|view] | lock <x|y|z|off>",
        "what the move arrows run along: the world's axes, the selection's own or the view's; and "
        "keep a dragged selection to one of them",
    ),
    ("ed_anglesnap", "ed_anglesnap [degrees]", "what a dragged turn snaps to"),
    (
        "ed_inflate",
        "ed_inflate <units|up|down>",
        "push every side of the selected brushes out (or in) by a distance",
    ),
    (
        "ed_texlock",
        "ed_texlock [on|off|axis]",
        "whether materials go with the faces a move, turn or stretch carries; axis: with a move, "
        "but kept to the world's axes through a turn or stretch",
    ),
    (
        "ed_stats",
        "ed_stats [file]",
        "count what the document holds, or write the materials it uses to a file",
    ),
    ("ed_step", "ed_step <next|prev>", "select the entity after, or before, the selected one"),
    (
        "ed_freeze",
        "ed_freeze [on|off]",
        "keep clicks in the level from changing the selection, or let them",
    ),
    (
        "ed_assetfind",
        "ed_assetfind <words> [kind:<image|text|sound|model|map>] [game:<q1|q2|q3>] [tag:<word>]",
        "list the files of every game whose names hold the words, of a kind, of a game, or with a "
        "tag",
    ),
    (
        "ed_assettag",
        "ed_assettag <word> | drop <word> | list",
        "hang a word on the file the explorer shows, to find it by again; or take one off; or list "
        "every tagged file",
    ),
    (
        "ed_texinfo",
        "ed_texinfo [material]",
        "what there is to know of a texture: its size, its flags and contents, its frames, the "
        "colours it uses",
    ),
    (
        "ed_patch",
        "ed_patch <sheet|arch|bevel|cylinder|cone|endcap> [w d h] | grow <u|v> | shrink <u|v> | "
        "thick <units> | fine <n> | preview [on|off|<subdivision>] | uv [fit [n [m]] | project | "
        "point <col> <row> <s> <t> | row <n> <ds> <dt> | col <n> <ds> <dt> | all <ds> <dt> | "
        "clear]",
        "add a curved patch where the camera looks; give the selected one another curve, thickness "
        "or fineness; or say where its control points lie on its material",
    ),
    (
        "ed_patch_point",
        "ed_patch_point <patch> <point> <dx> <dy> <dz>",
        "move one control point of a patch",
    ),
    (
        "ed_shaderbox",
        "ed_shaderbox [open|close]",
        "a box with the shader in hand: its lines and its stages' lines to change, stages to add, "
        "move and drop, and its preview",
    ),
    (
        "ed_shaderline",
        "ed_shaderline <stage|-1> <line|add> [words]",
        "change, add or (with no words) drop a line of the shader in hand, or of one of its stages",
    ),
    (
        "ed_patchbox",
        "ed_patchbox [open|close]",
        "a box with the selected patch's material and where its control points lie on it, to drag "
        "them or set them by numbers",
    ),
    ("ed_face", "ed_face <brush> <side> [add]", "select a face of a brush"),
    (
        "ed_tex",
        "ed_tex <shift|shiftto|scale|turn|turnto|fit|minfit|flat|reset|wrap|project> [a] [b]",
        "change how the material lies on the selected faces, or on every side of the selected "
        "brushes; wrap and project take it from the tagged face",
    ),
    (
        "ed_pickmat",
        "ed_pickmat [brush side]",
        "take the material of a face as the one new brushes and faces get",
    ),
    (
        "ed_boxselect",
        "ed_boxselect <view> <x0> <y0> <x1> <y1> [add]",
        "select what lies in a rectangle of a view",
    ),
    (
        "ed_lasso",
        "ed_lasso <view> <x> <y> <x> <y> ... [add]",
        "select what lies inside a loop drawn in a view (Alt and a drag draws one)",
    ),
    (
        "ed_snapto",
        "ed_snapto <grid|corners|edges|faces> [reach]",
        "what a move ends on: where it is asked, or a corner, edge or face of another brush it "
        "comes within reach of",
    ),
    (
        "ed_corner",
        "ed_corner <dx> <dy> <dz> <x> <y> <z> [...] | lock [on|off]",
        "move the corners of the selected brush at those points; with the lock on, the corners of "
        "other brushes at those points go with them",
    ),
    (
        "ed_display",
        "ed_display <wire|textured> [3d|axis|all]",
        "draw views as edges or textured (the axis views without a word)",
    ),
    (
        "ed_check",
        "ed_check [number]",
        "list what is wrong with the document, or select the thing a finding is about",
    ),
    ("ed_shelf", "ed_shelf <group>", "show a group's materials in the materials tab"),
    (
        "ed_material",
        "ed_material <name> [side] | recent",
        "set the material of the selected brushes, and of new ones; or list those lately in hand",
    ),
    (
        "ed_push",
        "ed_push <side> <distance>",
        "move one side of the selected brush along its normal",
    ),
    (
        "ed_tie",
        "ed_tie [classname]",
        "hand the selected brushes to a new entity, or back to the world",
    ),
    (
        "ed_matfilter",
        "ed_matfilter <text> [size:<WxH|N|>=N|<=N>]",
        "show only matching materials in the materials list, and only those of a size",
    ),
    (
        "ed_layout",
        "ed_layout <1|2|3|4|4b|logic|assets> | save <name> | load <name> | drop <name> | list",
        "one level view, four (3D, top, front and side), the logic graph, or the asset explorer; "
        "or keep the layout as it stands under a name and bring it back",
    ),
    (
        "ed_help",
        "ed_help [command|doc]",
        "what the control under the pointer is for and the command it asks for (F1), or a command "
        "by name; doc opens the studio's book",
    ),
    (
        "ed_flyover",
        "ed_flyover [on|off]",
        "whether a control's hint is shown beside the pointer when it rests there",
    ),
    (
        "ed_rename",
        "ed_rename [name]",
        "name the selected entity (a group's own name, or the name it is fired by): typed over its "
        "row of the scene list (F2), or said",
    ),
    (
        "ed_split",
        "ed_split [x|y] <percent> | even",
        "how the level views share the room: the left views' share of the width, the upper views' "
        "of the height",
    ),
    (
        "ed_dock",
        "ed_dock <tabs|inspector> <left|right|float> | <panel> at <x> <y>",
        "dock a side panel on the left or the right (both on one side are stacked), or float it in "
        "a window of its own; at a point: where a panel's grip was let go",
    ),
    (
        "ed_sides",
        "ed_sides [swap|left|right]",
        "which side the scene list is on: the inspector takes the other",
    ),
    ("ed_palette", "ed_palette", "open the list of every studio command, to find one by typing"),
    ("ed_grid", "ed_grid <size|up|down>", "the grid moves and resizes snap to (1 to 256)"),
    ("ed_mark", "ed_mark [name]", "remember where the camera is, in the document"),
    ("ed_goto", "ed_goto <name|next>", "put the camera where it was remembered"),
    (
        "ed_hide",
        "ed_hide [others]",
        "put the selection, or everything else, out of sight while editing",
    ),
    ("ed_show", "ed_show", "bring back everything hidden"),
    ("ed_drop", "ed_drop", "let the selection down onto what is beneath it"),
    (
        "ed_history",
        "ed_history [steps] | redo <steps> | list",
        "list the edits made and those undone, undo so many, or do so many again",
    ),
    (
        "ed_recover",
        "ed_recover [<n>]",
        "the steps the autosaved journal of the scene in hand kept, or the state one of them left "
        "it in opened as a scene of its own",
    ),
    (
        "ed_autosave",
        "ed_autosave [every <seconds>]",
        "write the scene to its autosave file now, or say how often a changed scene is (0 for "
        "never)",
    ),
    (
        "ed_asset",
        "ed_asset <dir:game:folder|file:game:name>",
        "open or close a folder of the explorer, or show a file",
    ),
    (
        "ed_framedrop",
        "ed_framedrop <row> <what>",
        "what a row of the model's frame list let go on another asks for: that frame put there in "
        "the order",
    ),
    (
        "ed_assetdrop",
        "ed_assetdrop <row> <what>",
        "what a row of the explorer let go on the project's rows asks for: the file or folder "
        "copied into the project",
    ),
    (
        "ed_extract",
        "ed_extract [to] | folder <game>:<folder> [to]",
        "write the file the explorer shows to disk, or every file under a folder of a game's "
        "archives",
    ),
    ("ed_listen", "ed_listen", "play the sound the explorer shows"),
    (
        "ed_frame",
        "ed_frame <number|next|prev|play|stop> | fps <n> | range <first> <last>|all | smooth "
        "on|off|<frames between> | once | loop | clip <sequence|list>",
        "the frame of the model the explorer shows, and how its frames are played",
    ),
    ("ed_orbit", "ed_orbit <yaw> <pitch> [distance]", "turn the model view (angles in degrees)"),
    (
        "ed_pack",
        "ed_pack <folder|scene> <out.pak|out.pk3> | list <archive> | add <archive> <file> [name "
        "inside] | drop <archive> <name, or folder/>",
        "pack a folder's files, or the scene with the textures it uses, into an archive",
    ),
    ("ed_copy", "ed_copy", "copy the selection (as map text)"),
    ("ed_cut", "ed_cut", "copy the selection and delete it"),
    (
        "ed_paste",
        "ed_paste [here]",
        "paste what was copied: beside where it was, or where the camera looks",
    ),
    ("ed_group", "ed_group [name]", "hold the selected brushes together as a group"),
    (
        "ed_nest",
        "ed_nest [<group's name|#number> | out]",
        "put the selected groups in another group, which is then picked, moved, copied and deleted "
        "with them; or take them out; alone, list what is in what",
    ),
    (
        "ed_prefab",
        "ed_prefab <save|add|link|unlink> [name] | move <name> <new name> | swap|put|names|plain "
        "... | turn <degrees> [pitch|roll] | scale <times>|<x y z>",
        "keep the selection as a prefab, add a copy of one, place a linked one, turn linked ones "
        "into copies, or change, turn and size the selected linked ones",
    ),
    (
        "ed_import",
        "ed_import <file.map> [group]",
        "add a map file's entities and brushes to the scene",
    ),
    (
        "ed_library",
        "ed_library [row]",
        "list the saved scenes and prefabs, or open the one a row names",
    ),
    (
        "ed_libfind",
        "ed_libfind [words]",
        "show only the scenes and prefabs of the Library tab whose names hold the words",
    ),
    (
        "ed_treedrop",
        "ed_treedrop <row> <what>",
        "what a row of the scene list let go on another asks for: a brush handed to the entity on "
        "that row",
    ),
    (
        "ed_libdrop",
        "ed_libdrop <row> <what>",
        "what a row of the Library tab let go on another asks for: a favourite put before another, "
        "or in the trash",
    ),
    (
        "ed_shape",
        "ed_shape "
        "<cone|pyramid|ball|dome|stairs|spiral|arch|pipe|bicone|torus|xtree|cap|corner|bevel|column|landing|fan|free> "
        "[w d h] [count] [thickness]",
        "add a shape built of brushes where the camera looks",
    ),
    (
        "ed_class",
        "ed_class <classname>",
        "add an entity of a class, or make the selected brushes one",
    ),
    ("ed_classfilter", "ed_classfilter <text>", "show only matching classes in the class list"),
    (
        "ed_flag",
        "ed_flag <bit> <0|1>",
        "clear or set one of the selection's spawnflags (bit 0 is the value 1)",
    ),
    ("ed_bump", "ed_bump <key> <amount>", "add to a number field of the selection"),
    ("ed_light", "ed_light <on|off>", "light scenes from their own lights, or leave them flat"),
    ("ed_convert", "ed_convert", "turn the level being looked at into a scene of its own brushes"),
    ("ed_leak", "ed_leak [clear]", "look for a way from the entities out to the void, and draw it"),
    (
        "ed_dup",
        "ed_dup <copies> <dx> <dy> <dz> [turn] | mirror <axes> | axis <x|y|z> | grow <f> | at "
        "<name> | path <name> | materials <names> | each [on|off] | hide | show | off | apply | "
        "images",
        "make the selected group build copies of itself (in a row, mirrored, at named points, "
        "along a path), stop it, or make the copies real",
    ),
    ("ed_link", "ed_link <from> <to>", "make one entity fire another"),
    ("ed_unlink", "ed_unlink <from> [to]", "stop an entity firing another, or anything"),
    ("ed_exec", "ed_exec <file>", "run a file of console commands"),
    ("ui_move", "ui_move <x> <y>", "script: move the pointer"),
    ("ui_click", "ui_click <x> <y> [button]", "script: click"),
    ("ui_double", "ui_double <x> <y>", "script: double click"),
    ("ui_drag", "ui_drag <x0> <y0> <x1> <y1> [button] [frames]", "script: drag"),
    ("ui_press", "ui_press <x> <y> [button]", "script: press a button and hold it"),
    ("ui_release", "ui_release <x> <y> [button]", "script: let the held button go"),
    ("ui_wheel", "ui_wheel <amount>", "script: turn the wheel"),
    ("ui_key", "ui_key <name>", "script: press a key"),
    ("ui_type", "ui_type <text>", "script: type text"),
    ("ui_mod", "ui_mod <shift|ctrl|alt> <0|1>", "script: hold or let go a modifier"),
    ("ui_idle", "ui_idle <frames>", "script: let frames pass"),
    ("ui_sync", "ui_sync", "script: wait until the scripted input has played"),
];

obj Shape {
    has item: Item,
        low: Vec3,
        high: Vec3,
        tone: Ink;

    def center -> Vec3;
}

def class_tone(classname: str) -> Ink;
def item_shape(item: Item, models: list[Model]) -> Shape | None;

obj SolidLook {
    has solid: Solid,
        outlines: list[list[Vec3]],
        low: Vec3,
        high: Vec3,
        dim: bool = False,
        locked: bool = False,
        tint: int = -1;

    def center -> Vec3;
}

obj Aim {
    has item: Item | None = None,
        solid: Solid | None = None,
        side: int = -1,
        reach: float = -1.0;
}

obj Port {
    has view: ViewArea,
        camera: EditCamera,
        title: str = "3D",
        window: Floater | None = None,
        number: int = 0,
        wire: bool = False;
}

obj StudioUi {
    has menu: MenuBar,
        tree: TreeView,
        search: TextField,
        view: ViewArea,
        form: Box,
        new_class: TextField,
        play: PushButton,
        stop: PushButton,
        save: PushButton,
        undo: PushButton,
        redo: PushButton,
        title: Label,
        hint: Label,
        summary: Label,
        place: Label,
        materials: TreeView,
        gallery: Gallery,
        checks: TreeView,
        library: TreeView,
        classes: TreeView,
        assets: TreeView,
        asset_box: Box,
        asset_form: Box,
        doc_strip: Box,
        top: Box,
        bar_row: Box,
        tools_row: Box,
        status_row: Box,
        model_view: ViewArea,
        frame_list: TreeView,
        logic: GraphView,
        prefab_name: TextField,
        modes: list[PushButton],
        center: Box,
        body: Box,
        left: Box,
        right: Box,
        new_key: TextField | None = None,
        new_value: TextField | None = None;
}

obj StudioHost(ToolHost) {
    has studio: Studio;

    def say(message: str);

    def navigation -> NavMesh | None;

    def navigation_mark -> int;

    def line(start: Vec3, finish: Vec3, color: Ink);

    def listing -> AssetIndex | None;

    def picture(material: str) -> Texture | None;

    def palette(game: str) -> bytes;

    def folder(kind: str) -> str;

    def read_file(game: str, name: str) -> bytes | None;

    def file_names(game: str) -> list[str];

    def materials_shown -> list[str];

    def frames_of(material: str) -> list[str];

    def warps(material: str) -> bool;

    def show_picture(material: str, width: int, height: int, rgba: bytes);

    def panel(key: str, spec: PanelSpec);

    def panel_text(key: str) -> str;

    def panel_close(key: str);

    def playing -> bool;

    def fired_log -> list[str];

    def files_changed;

    def run(words: list[str]);

    def scene_now -> Scene | None;
}

obj Studio(Workbench) {
    has app: App | None = None,
        canvas: ScreenCanvas = ScreenCanvas(),
        stage: Stage | None = None,
        ui: StudioUi | None = None,
        source: UiSource = UiSource(),
        quiet: int = 0,
        scene: Scene | None = None,
        scenes: dict[str, Scene] = {},
        main: EditCamera = EditCamera(),
        camera: EditCamera = EditCamera(),
        ports: list[Port] = [],
        floats_made: int = 0,
        pick_kind: str = "all",
        recent_materials: list[str] = [],
        found_materials: list[str] = [],
        found_words: str = "",
        kept_out_items: list[Item] = [],
        kept_out_solids: list[Solid] = [],
        nav_atlas: LevelGraph | None = None,
        nav_proof: Proof | None = None,
        nav_mesh: NavMesh | None = None,
        nav_aas: Aas | None = None,
        nav_shown: bool = False,
        tools: list[dyn StudioTool] = [],
        tool_host: dyn ToolHost | None = None,
        declared: bool = False,
        log_panel: bool = False,
        log_rows: int = 6,
        log_back: int = 0,
        marked_item: int = -1,
        frames_listed: bool = False,
        tag_held: str = "",
        weights_box: Floater | None = None,
        weights_for: str = "",
        script_box: Floater | None = None,
        script_area: TextArea | None = None,
        script_for: str = "",
        script_kept: str = "",
        shader_rev: int = 0,
        reel_playing: bool = False,
        reel_heard: int = 0,
        reel_clock: float = 0.0,
        reel_kept: str = "",
        tabs_on: bool = False,
        tabs_for: str = "",
        theme_name: str = "dark",
        tools_shown: bool = True,
        status_shown: bool = True,
        tools_below: bool = False,
        floats_kept: str = "",
        shape_box: Floater | None = None,
        shape_at: list[int] = [360, 120],
        shape_kind: str = "stairs",
        shape_sizes: dict[str, str] = {"w": "128", "d": "128", "h": "96", "count": "", "thick": ""},
        flyovers: bool = True,
        rename_field: TextField | None = None,
        split_x: int = 50,
        split_y: int = 50,
        split_rows: list[Box] = [],
        split_column: Box | None = None,
        sides_swapped: bool = False,
        dock_tabs: str = "left",
        dock_inspector: str = "right",
        dock_windows: dict[str, Floater] = {},
        dock_widths: dict[str, int] = {"tabs": 280, "inspector": 320},
        kept_layouts: dict[str, str] = {},
        over_piece: Rect = Rect(),
        port_now: int = 0,
        layout: int = 1,
        playing: bool = False,
        restore_mouse: bool = False,
        looking: bool = False,
        panning: bool = False,
        moving: bool = False,
        moved: bool = False,
        move_from: Vec3 = Vec3(),
        move_by: Vec3 = Vec3(),
        preview_shift: Vec3 = Vec3(),
        preview_at: float = 0.0,
        previewed: bool = False,
        press_x: int = 0,
        press_y: int = 0,
        materials: Materials = SwatchMaterials(),
        archive: ArchiveMaterials | None = None,
        material_filter: str = "",
        materials_shown: int = -1,
        materials_changed: int = 0,
        live: LiveLevel | None = None,
        built_geometry: int = -1,
        looks: list[SolidLook] = [],
        hover_solid: Solid | None = None,
        material: str = "blockout",
        resizing: bool = False,
        resize_side: int = -1,
        resize_by: float = 0.0,
        grid: float = 8.0,
        mode: str = "brush",
        hover_side: int = -1,
        wire_axis: bool = False,
        wire_main: bool = False,
        bare_now: bool = False,
        lining: bool = False,
        settings_read: bool = False,
        boxing: bool = False,
        lassoing: bool = False,
        lasso: list[int] = [],
        snap_to: str = "grid",
        show_triggers: bool = False,
        show_unseen: bool = False,
        snap_reach: float = 16.0,
        box_port: int = 0,
        corner_by: Vec3 = Vec3(),
        gizmo: str = "move",
        gizmo_axes: str = "world",
        axis_lock: int = -1,
        box_pull: BoxDrag = BoxDrag(),
        box_said: str = "",
        held_shift: bool = False,
        lay_shown: bool = False,
        lay_pull: Mapping | None = None,
        turn_by: float = 0.0,
        size_by: Vec3 = Vec3(x=1.0, y=1.0, z=1.0),
        angle_snap: float = 15.0,
        pivot_at: Vec3 = Vec3(),
        pivot_set: bool = False,
        pivot_picks: int = -1,
        tex_lock: bool = True,
        tex_axis: bool = False,
        gizmo_ways: list[Vec3] = [],
        corner_lock: bool = False,
        ruler: bool = True,
        names: bool = False,
        backdrop_seen: str = "",
        click_x: int = -100,
        click_y: int = -100,
        click_port: int = -1,
        click_turn: int = 0,
        click_serial: int = -1,
        click_solid: bool = False,
        browse_turn: int = -1,
        browse_picks: int = -1,
        shelf: str = "",
        thumbs: list[str] = [],
        findings: list[Finding] = [],
        logic_shown: bool = False,
        logic_seen: int = -1,
        clip: str = "",
        lit: bool = True,
        lit_samples: int = 0,
        assets_shown: bool = False,
        asset_index: AssetIndex | None = None,
        asset_now: AssetLook | None = None,
        assets_listed: int = -1,
        model_now: ModelLook | None = None,
        model_frame: int = 0,
        model_clock: float = 0.0,
        model_rate: float = 10.0,
        model_first: int = 0,
        model_last: int = -1,
        model_loops: bool = True,
        model_smooth: bool = False,
        model_between: int = 0,
        bits_game: str = "q2",
        asset_tags: dict[str, list[str]] = {},
        tags_read: bool = False,
        sized_shown: int = -1,
        shader_box: Floater | None = None,
        shader_box_for: str = "",
        shader_drawer: ModelRenderer | None = None,
        patch_preview: bool = False,
        patch_box: Floater | None = None,
        patch_pane: SkinPane | None = None,
        patch_box_for: str = "",
        patch_box_size: list[float] = [64.0, 64.0],
        patch_held: int = -1,
        patch_press: list[int] = [0, 0],
        patch_drag: list[float] = [0.0, 0.0],
        patch_fineness: float = 4.0,
        preview_edges_kept: dict[str, list[list[list[Vec3]]]] = {},
        model_float_box: Floater | None = None,
        model_float_pane: ViewArea | None = None,
        model_float_lens: EditCamera = EditCamera(),
        model_float_yaw: float = 2.4,
        model_float_pitch: float = -0.35,
        model_float_reach: float = 160.0,
        journal_of: str = "",
        journal_last: Step | None = None,
        journal_kept: list[tuple[str, str]] = [],
        journal_clock: float = 0.0,
        light_background: bool = False,
        light_task: LightTask | None = None,
        overdraw: bool = False,
        overdraw_faces: int = 0,
        model_backs: bool = True,
        model_ticks: float = 0.0,
        model_marks: str = "cross",
        model_shade: str = "wire",
        model_about: str = "model",
        model_lock: str = "",
        model_handle: int = -1,
        points_tinted: bool = False,
        skin_pattern: str = "solid",
        skin_grain: int = 4,
        model_playing: bool = False,
        model_edges: list[list[Vec3]] = [],
        model_camera: EditCamera = EditCamera(),
        model_yaw: float = 0.6,
        model_pitch: float = -0.25,
        model_reach: float = 128.0,
        model_middle: Vec3 = Vec3(),
        frozen: bool = False,
        asset_filter: str = "",
        build_ms: int = 0,
        tagged: Plane3 | None = None,
        tagged_side: Side | None = None,
        painting: bool = False,
        painted_solid: int = -1,
        painted_side: int = -1,
        tagged_words: str = "",
        tag_planes: list[Plane3] = [],
        tag_names: list[str] = [],
        tagged_solid: Solid | None = None,
        tagged_index: int = -1,
        brush_radius: float = 96.0,
        brush_amount: float = 16.0,
        sculpting: bool = False,
        sculpt_drags: int = 0,
        sculpt_at: Vec3 | None = None,
        sculpt_land: int = -1,
        rect_brush: bool = False,
        rect_fall: str = "",
        rect_from: Vec3 | None = None,
        rect_to: Vec3 | None = None,
        rect_land: int = -1,
        play_build: bool = False,
        play_only: bool = False,
        vis_cell: float = 0.0,
        vis_done: VisReport = VisReport(),
        cells_shown: bool = False,
        portals_shown: bool = False,
        portal_lines: list[list[Vec3]] = [],
        portal_file: str = "",
        recipes: dict[str, str] = {},
        built_copies: list[KeptBake] = [],
        built_reused: bool = False,
        built_patched: bool = False,
        project: Project | None = None,
        project_folder: str = "",
        addons: dict[str, list[str]] = {},
        addon_labels: dict[str, str] = {},
        addon_textures: dict[str, str] = {},
        addon_prefabs: dict[str, str] = {},
        tex_links: dict[str, str] = {},
        tex_lists: dict[str, list[str]] = {},
        user_addons: list[str] = [],
        game_setup: dict[str, str] = {},
        game_applied: str = "",
        assoc: dict[str, str] = {},
        watching: bool = True,
        watched: dict[str, float] = {},
        watch_clock: float = 0.0,
        watch_count: int = 0,
        outside: str = "grey",
        lens_now: EditCamera | None = None,
        fired_seen: list[int] = [],
        fired_names: dict[str, int] = {},
        fire_log: list[str] = [],
        breaks: list[str] = [],
        tracing: bool = False,
        graph_over: bool = False,
        play_clock: float = 0.0,
        fired_when: dict[str, float] = {},
        shader_file: str = "",
        shader_list: list[ShaderText] = [],
        shader_now: int = -1,
        shader_broken: list[ShaderFault] = [],
        shader_dirty: bool = False,
        models_parked: list[ModelSlot] = [],
        shaders_parked: list[ShaderSlot] = [],
        textures_open: list[str] = [],
        texture_now: str = "",
        plot: list[int] = [],
        plot_land: Item | None = None,
        plot_variance: float = 0.0,
        models_shown: bool = False,
        preview_models: dict[str, list[list[Vec3]]] = {},
        models_drawn: int = 0,
        models_skinned: bool = True,
        preview_looks: dict[str, PreviewLook] = {},
        skins_drawn: int = 0,
        model_doc: ModelDoc | None = None,
        model_seen: int = -1,
        model_box: bool = False,
        model_axes: bool = False,
        model_skin: Skin | None = None,
        skin_color: list[int] = [255, 122, 24],
        skin_radius: float = 4.0,
        skin_soft: bool = False,
        skin_strength: float = 1.0,
        skin_dabs: int = 0,
        skin_stale: bool = False,
        skin_shown: bool = False,
        skin_view: SkinPane | None = None,
        skin_drag: list[float] = [0.0, 0.0],
        skin_press: list[float] = [],
        library_view: Picture | None = None,
        library_previewed: str = "",
        tool_boxes: dict[str, Floater] = {},
        tool_areas: dict[str, TextArea] = {},
        tool_specs: dict[str, PanelSpec] = {},
        tool_stale: list[str] = [],
        nest_picks: int = -1,
        library_filter: str = "",
        model_painting: bool = False,
        model_pick: str = "faces",
        model_travel: int = 0,
        model_drag: Vec3 = Vec3(),
        bone_now: str = "",
        bones_tinted: bool = False,
        bone_held: str = "",
        bone_press_x: int = 0,
        bone_press_y: int = 0,
        bone_swept: float = 0.0,
        look_rate: float = 1.0,
        look_flipped: bool = False,
        wheel_rate: float = 1.0,
        wheel_flipped: bool = False,
        favourites: list[str] = [],
        grid_shown: bool = True,
        solid_tones: bool = False,
        key_layers: dict[str, Keyboard] = {},
        dev_shown: bool = False,
        frame_ms: float = 0.0,
        memory_mb: float = 0.0,
        memory_due: float = 0.0,
        line_width: int = 1,
        autocaulk: bool = False,
        images_shown: bool = True,
        doc_views: dict[str, list[float]] = {},
        map_comments: bool = True,
        map_whole: bool = False,
        right_x: int = 0,
        right_y: int = 0,
        spawn_mode: str = "all",
        spawn_hidden: list[Item] = [],
        luxel: float = 16.0,
        marks_at: int = -1,
        autosave_clock: float = 0.0,
        autosave_every: float = 30.0,
        setting_table: list[Setting] = [],
        setting_values: dict[str, str] = {},
        setting_cvars: dict[str, Cvar] = {},
        settings_rev: int = 0,
        settings_mark: str = "",
        settings_box: Floater | None = None,
        settings_subject: str = "general",
        settings_for: str = "",
        user_inks: dict[str, str] = {},
        autosaved: int = -1,
        leak: list[Vec3] = [],
        class_filter: str = "",
        classes_seen: str = "",
        hover: Item | None = None,
        shapes: list[Shape] = [],
        opened: dict[str, bool] = {},
        filter: str = "",
        seen_revision: int = -1,
        seen_picks: int = -1,
        seen_filter: str = "",
        seen_folds: int = 0,
        folds: int = 0,
        note: str = "";

    def declare(shell: Shell);
    def host -> dyn ToolHost;
    def add_tool(tool: dyn StudioTool);
    def plugin_command(scene: Scene, args: list[str]) -> bool;
    def say(message: str);
    def enter(reset_camera: bool = True);
    def leave;
    def load(game: str, name: str, quiet: bool = False) -> bool;
    def play(at_camera: bool, only: bool = False);
    def stop;
    def save;
    def revert;

    def build;
    def refresh;
    def list_scene(scene: Scene, ui: StudioUi, reveal: bool);
    def fill_form(scene: Scene, ui: StudioUi);

    def frame(dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool);
    def steer(dt: float);
    def shortcuts(keys: list[str], shift: bool, ctrl: bool);

    def shape_of(item: Item) -> Shape | None;
    def on_view_plane(x: int, y: int, anchor: Vec3) -> Vec3;
    def drag_selection(x: int, y: int, one_axis: bool, free: bool);
    def view_area -> Rect;
    def watch(index: int);
    def showing -> int;
    def arrange_views(count: int);
    def apply_split;
    def layouts_command(scene: Scene, args: list[str]) -> bool;
    def tabs_words -> str;
    def tabs_count -> int;
    def fill_doc_strip(ui: StudioUi);
    def keep_tabs(ui: StudioUi);
    def tabs_command(scene: Scene, args: list[str]) -> bool;
    def place_bars;
    def float_settings -> list[str];
    def keep_floats;
    def show_shape_box;
    def looks_command(scene: Scene, args: list[str]) -> bool;
    def reel_step(back: bool) -> bool;
    def play_reel(dt: float);
    def reel_command(args: list[str]) -> bool;
    def tag_under(x: int, y: int) -> str;
    def tag_seen(at: Vec3) -> str;
    def skin_from(game: str, name: str, number: int) -> Skin | None;
    def keep_weights_box;
    def weights_command(scene: Scene, args: list[str]) -> bool;
    def material_frames(wanted: str) -> list[str];
    def material_warps(name: str) -> bool;
    def keep_script_box;
    def tool_panel_set(key: str, spec: PanelSpec);
    def tool_panel_text(key: str) -> str;
    def tool_panel_close(key: str);
    def keep_tool_panels;
    def toolpanel_command(args: list[str]) -> bool;
    def script_words -> str;
    def script_command(scene: Scene, args: list[str]) -> bool;
    def help_lines(asked: str) -> list[str];
    def help_command(scene: Scene, args: list[str]) -> bool;
    def layout_words -> str;
    def place_sides;
    def pick(x: int, y: int) -> Item | None;

    def views -> list[SceneView];
    def draw_grid(view: SceneView);

    def draw_scene(view: SceneView);

    def draw(width: int, height: int);
    def draw_over_view(scene: Scene, title: str);

    def build_level(game: str, name: str) -> Bsp | None;
    def is_built_scene -> bool;
    def new_scene(name: str);
    def open_map(path: str);
    def show_scene(scene: Scene);
    def scene_path(name: str) -> str;
    def save_scene(path: str = "");
    def keep_built;
    def patch_built(scene: Scene) -> bool;
    def outline_solids(scene: Scene);
    def owned_shape(item: Item, solids: list[Solid]) -> Shape | None;
    def look_of(solid: Solid) -> SolidLook | None;
    def list_materials(ui: StudioUi);
    def aim(x: int, y: int) -> Aim;
    def draw_solids(scene: Scene);
    def handles(scene: Scene) -> list[tuple[int, Vec3]];
    def draw_handles(scene: Scene, area: Rect);
    def grab_handle(scene: Scene, x: int, y: int) -> bool;
    def preview_light(scene: Scene) -> bool;
    def drag_handle(scene: Scene, x: int, y: int, free: bool);
    def add_shape(scene: Scene, args: list[str], shape: str);
    def list_solids(scene: Scene, rows: list[TreeRow], wanted: str);
    def fill_solid_form(scene: Scene, ui: StudioUi);
    def scene_command(scene: Scene, args: list[str]) -> bool;
    def tool_command(scene: Scene, args: list[str]) -> bool;
    def select_wide(scene: Scene, args: list[str]) -> bool;
    def fill_face_form(scene: Scene, ui: StudioUi);
    def grip_spots(scene: Scene, index: int) -> list[Vec3];
    def select_in_box(scene: Scene, port: int, area: Rect, add: bool);
    def draw_faces(scene: Scene);
    def material_sizes(scene: Scene) -> dict[str, list[int]];
    def fill_gallery(ui: StudioUi);
    def load_thumbs;
    def check(scene: Scene, args: list[str]);
    def library_command(scene: Scene, args: list[str]) -> bool;
    def prefab_path(name: str) -> str;
    def read_fragment(path: str) -> list[MapItem] | None;
    def prefab_items(name: str, trail: list[str]) -> list[MapItem] | None;
    def prefab_change(scene: Scene, args: list[str]) -> bool;
    def place_fragment(scene: Scene, found: list[MapItem], label: str, group: str = "") -> bool;
    def expanded(scene: Scene) -> Scene;
    def list_library(ui: StudioUi);
    def preview_library(ui: StudioUi);
    def fill_graph(scene: Scene, ui: StudioUi);
    def class_command(scene: Scene, args: list[str]) -> bool;
    def fill_fields(scene: Scene, ui: StudioUi, chosen: list[Item]);
    def fill_class(scene: Scene, ui: StudioUi, chosen: list[Item]);
    def list_classes(ui: StudioUi);
    def build_command(scene: Scene, args: list[str]) -> bool;
    def asset_command(scene: Scene, args: list[str]) -> bool;
    def list_assets(ui: StudioUi);
    def show_asset(ui: StudioUi);
    def set_frame(frame: int);
    def turn_model(dt: float);
    def shell_command(scene: Scene, args: list[str]) -> bool;
    def autosave(dt: float, now: bool);
    def autosave_path(name: str) -> str;
    def draw_marks(shape: Shape);
    def settings_path -> str;
    def keep_settings;
    def settings_lines -> list[str];
    def setting_lines_all -> list[str];
    def apply_inks;
    def watch_settings;
    def keep_settings_box;
    def settings_box_command(scene: Scene, args: list[str]) -> bool;
    def read_settings;
    def view_point(port: int, x: int, y: int, anchor: Vec3) -> Vec3 | None;
    def terrain_command(scene: Scene, args: list[str]) -> bool;
    def draw_plot(scene: Scene);
    def touchup_command(scene: Scene, args: list[str]) -> bool;
    def terrain_now(scene: Scene) -> Item | None;
    def terrain_point(scene: Scene, x: int, y: int) -> Vec3 | None;
    def rect_lift(lower: bool);
    def draw_rect_brush;
    def dab(scene: Scene, x: int, y: int, lower: bool, smooth: bool);
    def patch_command(scene: Scene, args: list[str]) -> bool;
    def patch_now(scene: Scene) -> Item | None;
    def patch_preview_lines(scene: Scene, item: Item) -> list[list[list[Vec3]]];
    def draw_patch_preview(scene: Scene);
    def patch_preview_words(scene: Scene) -> str;
    def patch_box_state(scene: Scene) -> list[float];
    def keep_patch_box;
    def patch_box_events;
    def draw_patch_box;
    def patch_box_command(scene: Scene, args: list[str]) -> bool;
    def park_model;
    def unpark_model(index: int) -> bool;
    def park_shader;
    def unpark_shader(index: int) -> bool;
    def docset_words -> str;
    def docset_command(scene: Scene, args: list[str]) -> bool;
    def show_texture_doc(key: str);
    def keep_shader_box;
    def shader_box_command(scene: Scene, args: list[str]) -> bool;
    def preview_shader -> str;
    def transform_command(scene: Scene, args: list[str]) -> bool;
    def pivot_for(scene: Scene) -> Vec3 | None;
    def turn_hub(scene: Scene) -> Vec3 | None;
    def arm_of(middle: Vec3) -> float;
    def transform_handles(scene: Scene) -> list[tuple[int, Vec3]];
    def gizmo_basis(scene: Scene) -> list[Vec3];
    def gizmo_way(index: int) -> Vec3;
    def tex_turns -> bool;
    def draw_transform_handles(scene: Scene, area: Rect);
    def drag_transform(scene: Scene, x: int, y: int, free: bool);
    def dragged_point(point: Vec3, middle: Vec3) -> Vec3;
    def draw_transform_preview(scene: Scene);
    def transform_words(scene: Scene) -> str;
    def linear_command(scene: Scene, args: list[str]) -> bool;
    def box_axes -> list[int];
    def box_bounds(scene: Scene) -> list[Vec3] | None;
    def box_handles(scene: Scene) -> list[tuple[int, Vec3]];
    def drag_box(scene: Scene, x: int, y: int, free: bool);
    def box_words -> str;
    def box_says -> str;
    def draw_box_handle(scene: Scene, area: Rect);
    def lay_command(scene: Scene, args: list[str]) -> bool;
    def lay_face(scene: Scene) -> FacePick | None;
    def lay_stand(face: FacePick) -> Vec3 | None;
    def lay_sizes(side: Side) -> list[float];
    def lay_handles(scene: Scene) -> list[tuple[int, Vec3]];
    def drag_lay(scene: Scene, x: int, y: int, free: bool);
    def lay_words -> str;
    def lay_says(scene: Scene) -> str;
    def lay_line(scene: Scene) -> str;
    def draw_lay_handles(scene: Scene, area: Rect);
    def settings_command(scene: Scene, args: list[str]) -> bool;
    def dev_words(scene: Scene) -> str;
    def sample_memory;
    def draw_grid_numbers(area: Rect);
    def doc_command(scene: Scene, args: list[str]) -> bool;
    def doc_keys -> list[str];
    def show_doc(key: str) -> bool;
    def save_all -> int;
    def recent_path -> str;
    def recent_files -> list[str];
    def note_recent(path: str);
    def selection_menu(scene: Scene, x: int, y: int);
    def map_text(scene: Scene) -> str;
    def entity_command(scene: Scene, args: list[str]) -> bool;
    def fill_skill(scene: Scene, ui: StudioUi, chosen: list[Item]);
    def mark_handles(scene: Scene) -> list[tuple[int, Vec3]];
    def spot_of(item: Item) -> Cone | None;
    def cone_knob(middle: Vec3, cone: Cone, half: float) -> Vec3;
    def draw_mark_handles(scene: Scene, area: Rect);
    def drag_mark(scene: Scene, x: int, y: int, free: bool);
    def draw_paths;
    def fill_controls(scene: Scene, ui: StudioUi, chosen: list[Item]);
    def play_command(args: list[str]);
    def build_mode_command(scene: Scene, args: list[str]) -> bool;
    def signal_label(fields: dict[str, str]) -> str;
    def played(dt: float);
    def draw_over_game(width: int, height: int);
    def draw_overdraw(view: SceneView) -> int;
    def keep_journal(dt: float);
    def step_light;
    def journal_path(name: str) -> str;
    def live_command(args: list[str]) -> bool;
    def live_others(args: list[str]) -> bool;
    def eye_cell(scene: Scene) -> int;
    def cells_seen(scene: Scene) -> int;
    def draw_cells(scene: Scene);
    def draw_portals(scene: Scene);
    def portals_command(scene: Scene, args: list[str]);
    def build_mark(whole: Scene) -> str;
    def show_said(scene: Scene, places: list[Place], plain: bool);
    def step_command(scene: Scene, args: list[str]) -> bool;
    def class_game -> str;
    def projects_folder -> str;
    def save_project;
    def project_took(path: str);
    def all_recipes -> dict[str, str];
    def load_addon(path: str) -> int;
    def drop_addon(path: str);
    def sync_addons;
    def addon_words(path: str) -> str;
    def all_links -> dict[str, str];
    def all_lists -> dict[str, list[str]];
    def texlink_command(scene: Scene, args: list[str]) -> bool;
    def apply_game(game: str);
    def close_project;
    def open_project(folder: str) -> bool;
    def project_words -> str;
    def project_command(scene: Scene, args: list[str]) -> bool;
    def file_of(scene: Scene, what: str) -> str;
    def reread(name: str) -> bool;
    def watch_files(dt: float);
    def mouse_words -> str;
    def outside_command(scene: Scene, args: list[str]) -> bool;
    def lens_of(view: SceneView) -> EditCamera | None;
    def port_named(word: str) -> int;
    def veiled(low: Vec3, high: Vec3) -> int;
    def unpickable(low: Vec3, high: Vec3) -> bool;
    def draw_depth_lines(view: SceneView);
    def depth_knobs -> list[tuple[int, Vec3]];
    def drag_depth(x: int, y: int, free: bool);
    def depth_order -> str;
    def draw_depth_knobs(area: Rect);
    def compass_at(area: Rect) -> list[int];
    def draw_compass(area: Rect);
    def depth_words -> list[str];
    def depth_command(scene: Scene, args: list[str]) -> bool;
    def path_of(scene: Scene, name: str) -> list[Vec3];
    def swept(scene: Scene, fields: dict[str, str], material: str) -> list[list[Side]];
    def sweep_command(scene: Scene, args: list[str]) -> bool;
    def sound_path(name: str) -> str;
    def wal_bytes(source: str) -> bytes;
    def sound_command(scene: Scene, args: list[str]) -> bool;
    def entity_model_name(scene: Scene, item: Item) -> str;
    def preview_edges(name: str) -> list[list[Vec3]];
    def draw_entity_models(scene: Scene);
    def entity_look(scene: Scene, item: Item) -> EntityLook | None;
    def preview_look(look: EntityLook) -> PreviewLook;
    def draw_entity_skins(scene: Scene);
    def preview_command(scene: Scene, args: list[str]) -> bool;
    def shader_path(name: str) -> str;
    def shader_in_hand -> ShaderText | None;
    def shader_words -> str;
    def shader_command(scene: Scene, args: list[str]) -> bool;
    def game_for(scene: Scene, classname: str) -> str;
    def game_findings(scene: Scene) -> list[Finding];
    def need_findings(scene: Scene) -> list[Finding];
    def uses_command(scene: Scene, args: list[str]) -> bool;
    def draw_camps;
    def games_command(scene: Scene, args: list[str]) -> bool;
    def links_command(scene: Scene, args: list[str]) -> bool;
    def drop_point(scene: Scene, x: int, y: int, back: float) -> Vec3;
    def dropped(scene: Scene, x: int, y: int, what: str);
    def model_path(name: str) -> str;
    def show_model_doc(reframe: bool);
    def quake_palette -> bytes;
    def model_file_bytes(doc: ModelDoc, path: str) -> bytes;
    def model_file_doc(path: str) -> ModelDoc | None;
    def fresh_model;
    def show_model_form(ui: StudioUi) -> bool;
    def pick_in_model(x: int, y: int, add: bool);
    def model_event(event: UiEvent) -> bool;
    def model_words -> str;
    def draw_model_marks;
    def model_command(scene: Scene, args: list[str]) -> bool;
    def playview_command(scene: Scene, args: list[str]) -> bool;

    def modelview_words -> str;
    def draw_mark(at: Vec3, reach: float, color: Ink);
    def draw_model_faces;
    def handle_reach -> float;
    def handle_under(x: int, y: int) -> int;
    def draw_model_handles;
    def handle_event(event: UiEvent) -> bool;
    def frame_model_about;
    def modelview_command(scene: Scene, args: list[str]) -> bool;
    def turn_model_float;
    def archive_command(scene: Scene, args: list[str]) -> bool;
    def finding_command(scene: Scene, args: list[str]) -> bool;
    def rows_command(scene: Scene, args: list[str]) -> bool;
    def prune_command(scene: Scene, args: list[str]) -> bool;
    def snapto_command(scene: Scene, args: list[str]) -> bool;
    def q3map_command(scene: Scene, args: list[str]) -> bool;
    def overlay_command(scene: Scene, args: list[str]) -> bool;
    def file_material(name: str) -> str;
    def scene_material(name: str) -> str;
    def texture_sizes(names: list[str], as_file: bool) -> dict[str, list[int]];
    def snap_delta(scene: Scene, delta: Vec3) -> Vec3;
    def select_in_loop(scene: Scene, port: int, loop: list[int], add: bool);
    def tags_path -> str;
    def read_tags;
    def shown_edges(frame: int) -> list[list[Vec3]];
    def play_model(dt: float);
    def draw_model_ticks;
    def playview_words -> str;
    def integral_command(scene: Scene, args: list[str]) -> bool;
    def restrict_command(scene: Scene, args: list[str]) -> bool;
    def nav_command(scene: Scene, args: list[str]) -> bool;
    def log_area -> Rect;
    def log_said -> list[str];
    def draw_log_panel;
    def log_panel_words -> str;
    def logpanel_command(scene: Scene, args: list[str]) -> bool;
    def drop_taker(scene: Scene, target: str) -> Item | None;
    def treedrop_command(scene: Scene, args: list[str]) -> bool;
    def marked_command(scene: Scene, args: list[str]) -> bool;
    def nav_words -> str;
    def nav_read(sims: bool) -> LevelGraph | None;
    def draw_nav;
    def nav_findings(scene: Scene) -> list[Finding];
    def window_command(scene: Scene, args: list[str]) -> bool;
    def float_ports -> list[Port];
    def over_layers(stage: Stage) -> int;
    def open_float(wire: bool) -> Port | None;
    def close_float(number: int) -> bool;
    def float_views(built: bool) -> list[SceneView];
    def window_lines -> list[str];
    def district_command(scene: Scene, args: list[str]) -> bool;
    def keep_districts(table: DistrictTable) -> bool;
    def figure_command(scene: Scene, args: list[str]) -> bool;
    def show_figure(game: str, name: str, model: AnimatedModel, words: str, from_eye: bool) -> bool;
    def bone_command(scene: Scene, args: list[str]) -> bool;
    def bone_in_hand -> Bone | None;
    def bone_rig_path -> str;
    def bone_lines -> list[str];
    def bone_event(event: UiEvent) -> bool;
    def draw_bones;

    def skin_words -> str;
    def paint_in_model(x: int, y: int) -> bool;
    def fresh_skin;
    def draw_skin_marks;
    def skin_events;
    def skin_command(scene: Scene, args: list[str]) -> bool;
    def group_command(scene: Scene, args: list[str]) -> bool;
    def list_group(scene: Scene, rows: list[TreeRow], item: Item, picked: bool, depth: int = 1);
    def fill_group(scene: Scene, ui: StudioUi, chosen: list[Item]);
    def view_command(scene: Scene, args: list[str]) -> bool;
    def selection_box(scene: Scene) -> list[Vec3] | None;
    def draw_view_extras(scene: Scene, area: Rect);
    def swing(scene: Scene, yaw: float, pitch: float);
    def face_command(scene: Scene, args: list[str]) -> bool;
    def aim_all(x: int, y: int) -> list[Aim];
    def aim_through(scene: Scene, x: int, y: int) -> Aim;
    def select_more(scene: Scene, args: list[str]) -> bool;
    def selection_command(scene: Scene, args: list[str]) -> bool;
    def utility_command(scene: Scene, args: list[str]) -> bool;

    def command(args: list[str]);

    def select(scene: Scene, args: list[str]);
    def focus(scene: Scene, args: list[str]);
    def create(scene: Scene, args: list[str]);

    def dump(scene: Scene);
    def script(args: list[str]);
}

def:priv wire_color(color: Ink) -> Color;

obj WirePen {
    has shifts: list[float] = [],
        eye: Vec3 = Vec3(),
        ahead: Vec3 = Vec3(x=1.0),
        right: Vec3 = Vec3(y=-1.0),
        up: Vec3 = Vec3(z=1.0),
        tall: int = 1,
        span: float = 0.0,
        fov: float = 73.74;

    def hold(view: SceneView, fov: float, width: int);
}

glob _pen: WirePen = WirePen();
def wire_box(low: Vec3, high: Vec3, color: Ink);
def wire_line(start: Vec3, finish: Vec3, color: Ink);

obj LightTask {
    has job: LightJob | None = None,
        scene: Scene | None = None,
        made: LiveLevel | None = None,
        cell: float = 0.0,
        cells: CellJob | None = None,
        mark: str = "",
        plane_base: int = 0,
        warned: int = 0,
        began: float = 0.0,
        samples: int = -1;
    def share -> float;
}

obj ModelSlot {
    has doc: ModelDoc,
        skin: Skin | None = None,
        bone_now: str = "";
}

obj ShaderSlot {
    has file: str,
        shaders: list[ShaderText] = [],
        now: int = -1,
        broken: list[ShaderFault] = [],
        dirty: bool = False;
}

obj ModelSplit {
    has four: bool = False;
}

glob _model_split: ModelSplit = ModelSplit();

obj ShaderClock {
    has began: float = 0.0;
}

glob _shader_clock: ShaderClock = ShaderClock(began=time.time());
def ui_model_area(ui: StudioUi | None) -> Rect;
def model_quarters(ui: StudioUi | None) -> list[tuple[str, Rect]];
def scene_game(scene: Scene | None) -> str;
def attach_studio(app: App) -> Studio;
