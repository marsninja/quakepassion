impl Shape.center -> Vec3 {
    return self.low.add(self.high).scale(0.5);
}

impl class_tone(classname: str) -> Ink {
    if classname.startswith("monster_") or classname.startswith("misc_explobox") {
        return ink(0xe5484d);
    }
    if classname.startswith("light") {
        return ink(0xf5d90a);
    }
    if classname.startswith("info_player") {
        return ink(0x4cc38a);
    }
    if classname.startswith("trigger_") {
        return ink(0xb36bff);
    }
    if classname.startswith("func_") {
        return ink(0xff7a18);
    }
    if classname.startswith("item_")
        or classname.startswith("weapon_")
        or classname.startswith("ammo_")
        or classname.startswith("key_")
        or classname.startswith("holdable_")
    {
        return ink(0x4aa3ff);
    }
    if classname.startswith("path_")
        or classname.startswith("target_")
        or classname.startswith("info_")
    {
        return ink(0x38d6d6);
    }
    return ink(0xa39b90);
}

impl item_shape(item: Item, models: list[Model]) -> Shape | None {
    classname = item.classname();
    at = item.origin();
    index = item.model();
    if index > 0 and index < len(models) {
        shift = at if at is not None else Vec3();
        return Shape(
            item=item,
            low=models[index].mins.add(shift),
            high=models[index].maxs.add(shift),
            tone=class_tone(classname),
        );
    }
    if at is None or classname == "worldspawn" {
        return None;
    }
    low = Vec3(x=-8.0, y=-8.0, z=-8.0);
    high = Vec3(x=8.0, y=8.0, z=8.0);
    if classname.startswith("monster_") or classname.startswith("info_player") {
        low = Vec3(x=-16.0, y=-16.0, z=-24.0);
        high = Vec3(x=16.0, y=16.0, z=32.0);
    } elif classname.startswith("light") {
        low = Vec3(x=-4.0, y=-4.0, z=-4.0);
        high = Vec3(x=4.0, y=4.0, z=4.0);
    }
    return Shape(item=item, low=at.add(low), high=at.add(high), tone=class_tone(classname));
}

impl SolidLook.center -> Vec3 {
    return self.low.add(self.high).scale(0.5);
}

impl StudioHost.say(message: str) {
    self.studio.say(message);
}

impl StudioHost.navigation -> NavMesh | None {
    baked = self.studio.nav_mesh;
    if baked is not None {
        return baked;
    }
    app = self.studio.app;
    if app is None {
        return None;
    }
    meshes = [app.world ->:HasNavMesh:->][?:NavMesh];
    return meshes[0] if len(meshes) > 0 else None;
}

impl StudioHost.navigation_mark -> int {
    atlas = self.studio.nav_atlas;
    return len(level_places(atlas)) if atlas is not None else 0;
}

impl StudioHost.line(start: Vec3, finish: Vec3, color: Ink) {
    wire_line(start, finish, color);
}

impl StudioHost.listing -> AssetIndex | None {
    stock = self.studio.archive;
    known = self.studio.asset_index;
    if known is None and stock is not None {
        known = AssetIndex(shelf=stock);
        self.studio.asset_index = known;
    }
    return known;
}

impl StudioHost.picture(material: str) -> Texture | None {
    stock = self.studio.archive;
    found = stock.fetch(material) if stock is not None else None;
    if found is None {
        return None;
    }
    colours = texture_rgba(found);
    wide = found.width;
    tall = found.height;
    if len(colours) == 0 and len(found.encoded) > 0 {
        read = self.studio.canvas.decoded(found.extension, found.encoded);
        wide = read[0][0];
        tall = read[0][1];
        colours = read[1];
    }
    if wide <= 0 or tall <= 0 or len(colours) < wide * tall * 4 {
        return None;
    }
    return Texture(name=material, width=wide, height=tall, rgba=colours);
}

impl StudioHost.palette(game: str) -> bytes {
    known = self.listing();
    if known is None {
        return b"";
    }
    if game == "q1" {
        colours = known.read("q1", "gfx/palette.lmp");
        return colours if colours is not None and len(colours) == 768 else b"";
    }
    if game == "q2" {
        held = known.read("q2", "pics/colormap.pcx");
        return held[len(held) - 768:] if held is not None and len(held) > 769 else b"";
    }
    return b"";
}

impl StudioHost.folder(kind: str) -> str {
    if kind == "textures" {
        stock = self.studio.archive;
        return stock.files_folder() if stock is not None else "";
    }
    if kind == "scenes" {
        return os.path.dirname(self.studio.scene_path("x"));
    }
    if kind == "scripts" {
        if self.studio.project_folder {
            return self.studio.project_folder + "/scripts";
        }
        kept = os.getenv("QP_SCRIPTS", "");
        return kept or os.getcwd() + "/scripts/user";
    }
    return self.studio.project_folder;
}

impl StudioHost.read_file(game: str, name: str) -> bytes | None {
    known = self.listing();
    return known.read(game, name) if known is not None else None;
}

impl StudioHost.file_names(game: str) -> list[str] {
    known = self.listing();
    return known.names(game) if known is not None and game in known.games() else [];
}

impl StudioHost.materials_shown -> list[str] {
    panel = self.studio.ui;
    return [tile.key for tile in panel.gallery.tiles] if panel is not None else [];
}

impl StudioHost.frames_of(material: str) -> list[str] {
    return self.studio.material_frames(material);
}

impl StudioHost.warps(material: str) -> bool {
    return self.studio.material_warps(material);
}

impl StudioHost.show_picture(material: str, width: int, height: int, rgba: bytes) {
    self.studio.canvas.keep_picture(material, width, height, rgba);
}

impl StudioHost.panel(key: str, spec: PanelSpec) {
    self.studio.tool_panel_set(key, spec);
}

impl StudioHost.panel_text(key: str) -> str {
    return self.studio.tool_panel_text(key);
}

impl StudioHost.panel_close(key: str) {
    self.studio.tool_panel_close(key);
}

impl StudioHost.playing -> bool {
    return self.studio.playing;
}

impl StudioHost.fired_log -> list[str] {
    return list(self.studio.fire_log);
}

impl StudioHost.files_changed {
    stock = self.studio.archive;
    if stock is not None {
        stock.found = {};
        stock.listed = {};
    }
    self.studio.folds += 1;
    self.studio.materials_changed += 1;
}

impl StudioHost.run(words: list[str]) {
    self.studio.command(words);
}

impl StudioHost.scene_now -> Scene | None {
    return self.studio.scene;
}

impl Studio.declare(shell: Shell) {
    for (name, usage, description) in STUDIO_COMMANDS {
        shell.command(name, "studio", usage, description);
    }
    self.declared = True;
    for tool in self.tools {
        for (name, usage, description) in tool.commands() {
            shell.command(name, "studio", usage, description);
        }
    }
}

impl Studio.host -> dyn ToolHost {
    known = self.tool_host;
    if known is None {
        known = StudioHost(studio=self);
        self.tool_host = known;
    }
    return known;
}

impl Studio.add_tool(tool: dyn StudioTool) {
    self.tools.append(tool);
    app = self.app;
    if self.declared and app is not None {
        for (name, usage, description) in tool.commands() {
            app.shell.command(name, "studio", usage, description);
        }
    }
}

impl Studio.plugin_command(scene: Scene, args: list[str]) -> bool {
    for tool in self.tools {
        if tool.command(self.host(), scene, args) {
            return True;
        }
    }
    return False;
}

impl Studio.say(message: str) {
    self.note = message;
    app = self.app;
    if app is not None {
        app.shell.print(message);
    }
}

impl Studio.enter(reset_camera: bool = True) {
    self.read_settings();
    app = self.app;
    if app is None or not app.level.active {
        return;
    }
    self.active = True;
    self.playing = False;
    self.restore_mouse = mouse_captured();
    _release();
    app.controls.release_all();
    level = app.level;
    key = level.bsp.game + "/" + level.name;
    found = self.scenes.get(key);
    if found is None {
        found = scene_of(level.bsp.game, level.name, level.source_entities);
        self.scenes[key] = found;
    }
    self.scene = found;
    self.seen_revision = -1;
    self.seen_picks = -1;
    if self.stage is None {
        self.build();
    }
    if reset_camera {
        player = app.player;
        self.main.eye = Vec3(
            x=player.pos.x, y=player.pos.y, z=player.pos.z + level.collision.eye_height
        );
        self.main.yaw = player.yaw;
        self.main.pitch = player.pitch;
        for port in self.ports[1:] {
            port.camera.eye = self.main.eye;
        }
    }
}

impl Studio.leave {
    app = self.app;
    self.active = False;
    self.looking = False;
    stage = self.stage;
    if stage is not None {
        stage.dismiss();
        stage.focus_on(None);
    }
    if app is not None and (self.restore_mouse or app.walking) {
        _capture();
    }
}

impl Studio.load(game: str, name: str, quiet: bool = False) -> bool {
    app = self.app;
    if app is None {
        return False;
    }
    waiting = app.shell.pending;
    app.shell.pending = "";
    before = app.level;
    app.quiet_load = quiet;
    app.load_destination(game, name);
    app.quiet_load = False;
    app.shell.add_text(waiting);
    if app.level is before {
        app.menu.opened = False;
        self.say(app.menu.message);
        return False;
    }
    if self.nav_mesh is not None {
        self.nav_mesh = None;
        self.nav_atlas = None;
    }
    return True;
}

impl Studio.play(at_camera: bool, only: bool = False) {
    app = self.app;
    scene = self.scene;
    if app is None or scene is None {
        return;
    }
    if only and not (scene.selection() or scene.selected_solids()) {
        self.say("Select what to play alone");
        return;
    }
    if only and not self.is_built_scene() {
        self.say("Only a scene of brushes can be played in part");
        return;
    }
    if scene.game != "passion" {
        app.staged_entities[scene.game + "/" + scene.name] = scene.text();
    }
    self.leave();
    self.play_build = True;
    self.play_only = only;
    loaded_now = self.load(scene.game, scene.name);
    self.play_build = False;
    self.play_only = False;
    if not loaded_now {
        self.enter(reset_camera=False);
        return;
    }
    self.playing = True;
    self.holding = False;
    self.steps_owed = 0;
    baked = self.nav_aas;
    if baked is not None {
        for old_mesh in [app.world ->:HasNavMesh:->][?:NavMesh] {
            app.world del ->:HasNavMesh:-> old_mesh;
        }
        build_navmesh(app.world, baked, app.level.bsp);
        print("studio: bots route over the baked navigation areas=" + str(len(baked.areas) - 1));
    }
    self.fired_seen = [];
    self.fired_names = {};
    self.fire_log = [];
    if at_camera or only {
        player = app.player;
        level = app.level;
        player.pos = Vec3(
            x=self.main.eye.x, y=self.main.eye.y, z=self.main.eye.z - level.collision.eye_height
        );
        player.yaw = self.main.yaw;
        player.pitch = self.main.pitch;
        player.velocity = Vec3();
        move_to_area(player, level.areas[level.locate(player.pos)]);
    }
    _capture();
    app.show_notice("Playing from the studio - F8 returns to it");
}

impl Studio.stop {
    app = self.app;
    scene = self.scene;
    if app is None or scene is None {
        return;
    }
    self.holding = False;
    self.steps_owed = 0;
    self.load(scene.game, scene.name);
    self.enter(reset_camera=False);
}

impl Studio.save {
    scene = self.scene;
    if scene is None {
        return;
    }
    if self.is_built_scene() {
        self.save_scene();
        return;
    }
    if scene.game == "passion" {
        self.say("Generated Passion levels cannot be saved yet");
        return;
    }
    path = override_path(scene.game, scene.name);
    os.makedirs(os.path.dirname(path), exist_ok=True);
    with open(path, "w") as file {
        file.write(scene.text());
    }
    scene.dirty = False;
    self.say("Saved " + path);
}

impl Studio.revert {
    app = self.app;
    scene = self.scene;
    if app is None or scene is None {
        return;
    }
    path = override_path(scene.game, scene.name);
    if os.path.isfile(path) {
        os.remove(path);
    }
    key = scene.game + "/" + scene.name;
    app.staged_entities[key] = "";
    self.scenes.pop(key, None);
    self.load(scene.game, scene.name);
    app.staged_entities.pop(key, None);
    self.enter(reset_camera=False);
    self.say("Reverted " + scene.name + " to the map as shipped");
}

impl Studio.build {
    self.canvas.open(os.getenv("QP_UI_FONT", ""));
    stage = Stage(canvas=self.canvas);
    top = Box();
    menu = MenuBar(
        titles=["File", "Edit", "View", "Brush", "Play", "Window"],
        menus=[
            [
                MenuItem(text="Save", command="ed_save", keys="Ctrl+S"),
                MenuItem(text="New scene", command="ed_scene"),
                MenuItem(text="Turn this level into brushes", command="ed_convert"),
                MenuItem(text="Revert to the shipped map", command="ed_revert"),
                MenuItem(rule=True),
                MenuItem(text="Run a command", command="ed_palette", keys="Ctrl+P"),
                MenuItem(text="Leave the studio", command="edit", keys="F8"),
                MenuItem(text="Quit", command="quit"),
                MenuItem(rule=True),
                MenuItem(text="Make a starter project to play in", command="ed_starter"),
            ],
            [
                MenuItem(text="Undo", command="ed_undo", keys="Ctrl+Z"),
                MenuItem(text="Redo", command="ed_redo", keys="Ctrl+Y"),
                MenuItem(text="History", command="ed_history"),
                MenuItem(rule=True),
                MenuItem(text="Cut", command="ed_cut", keys="Ctrl+X"),
                MenuItem(text="Copy", command="ed_copy", keys="Ctrl+C"),
                MenuItem(
                    text="Paste where the camera looks", command="ed_paste here", keys="Ctrl+V"
                ),
                MenuItem(text="Paste beside the original", command="ed_paste"),
                MenuItem(text="Duplicate", command="ed_duplicate", keys="Ctrl+D"),
                MenuItem(text="Delete", command="ed_delete", keys="Del"),
                MenuItem(rule=True),
                MenuItem(text="Select all", command="ed_select all", keys="Ctrl+A"),
                MenuItem(text="Select the rest", command="ed_select invert", keys="Ctrl+I"),
                MenuItem(text="Select nothing", command="ed_select", keys="Esc"),
                MenuItem(rule=True),
                MenuItem(text="Next entity", command="ed_step next", keys="Tab"),
                MenuItem(text="The owner of the selected brushes", command="ed_select parent"),
                MenuItem(text="The brushes of the selected entities", command="ed_select child"),
                MenuItem(text="Look at each selected in turn", command="ed_browse", keys="N"),
                MenuItem(text="Swap the two selected", command="ed_swap"),
                MenuItem(text="Freeze the selection", command="ed_freeze"),
                MenuItem(text="Hide the selection", command="ed_hide", keys="H"),
                MenuItem(text="Hide everything else", command="ed_hide others", keys="Ctrl+H"),
                MenuItem(text="Show everything", command="ed_show", keys="Shift+H"),
                MenuItem(text="Drop to the floor", command="ed_drop", keys="End"),
                MenuItem(rule=True),
                MenuItem(text="Pick brushes and entities", command="ed_mode brush", keys="1"),
                MenuItem(text="Pick faces", command="ed_mode face", keys="2"),
                MenuItem(text="Move corners and edges", command="ed_mode corner", keys="3"),
                MenuItem(text="Sculpt terrain", command="ed_mode sculpt", keys="4"),
                MenuItem(text="Cut along a drawn line", command="ed_mode clip", keys="5"),
                MenuItem(text="Draw boxes in the axis views", command="ed_mode draw", keys="6"),
                MenuItem(rule=True),
                MenuItem(text="Check the map", command="ed_check"),
                MenuItem(text="Count what it holds", command="ed_stats"),
                MenuItem(text="Look for a leak", command="ed_leak"),
                MenuItem(rule=True),
                MenuItem(text="Put everything on the grid", command="ed_snap all"),
                MenuItem(text="Keep editing to the selection", command="ed_restrict"),
                MenuItem(text="Clicks pick everything", command="ed_pickmode all"),
                MenuItem(text="Clicks pick brushes only", command="ed_pickmode brushes"),
                MenuItem(text="Clicks pick entities only", command="ed_pickmode entities"),
            ],
            [
                MenuItem(text="One view", command="ed_layout 1"),
                MenuItem(text="Two views", command="ed_layout 2"),
                MenuItem(text="Three views", command="ed_layout 3"),
                MenuItem(text="Four views", command="ed_layout 4"),
                MenuItem(text="Four views, the axis views in a column", command="ed_layout 4b"),
                MenuItem(rule=True),
                MenuItem(text="Zoom in", command="ed_zoom in", keys="="),
                MenuItem(text="Zoom out", command="ed_zoom out", keys="-"),
                MenuItem(text="Ruler on the selection", command="ed_ruler"),
                MenuItem(text="Names on every entity", command="ed_names"),
                MenuItem(text="Behind the picked face", command="ed_behind"),
                MenuItem(text="The remembered views", command="ed_marks"),
                MenuItem(rule=True),
                MenuItem(text="Logic graph", command="ed_layout logic", keys="L"),
                MenuItem(text="Asset explorer", command="ed_layout assets"),
                MenuItem(rule=True),
                MenuItem(text="Axis views as edges", command="ed_display wire axis"),
                MenuItem(text="Axis views textured", command="ed_display textured axis"),
                MenuItem(text="3D view as edges", command="ed_display wire 3d"),
                MenuItem(text="3D view textured", command="ed_display textured 3d"),
                MenuItem(rule=True),
                MenuItem(text="Light from the scene's lights", command="ed_light on"),
                MenuItem(text="Flat light", command="ed_light off"),
                MenuItem(rule=True),
                MenuItem(text="Look at the selection", command="ed_focus", keys="F"),
                MenuItem(text="Look at everything", command="ed_focus all"),
                MenuItem(text="Remember this view", command="ed_mark"),
                MenuItem(text="Next remembered view", command="ed_goto next"),
                MenuItem(text="Finer grid", command="ed_grid down", keys="["),
                MenuItem(text="Coarser grid", command="ed_grid up", keys="]"),
                MenuItem(text="Console", command="toggleconsole", keys="`"),
                MenuItem(rule=True),
                MenuItem(
                    text="Hold this view to the selection's depth", command="ed_depth selection"
                ),
                MenuItem(text="Show every depth in this view", command="ed_depth off"),
                MenuItem(text="Outside the depth: whole, grey or hidden", command="ed_outside"),
                MenuItem(text="Straighten this view", command="ed_oblique off"),
                MenuItem(text="Layers", command="ed_layer"),
                MenuItem(text="Entities as their models", command="ed_models"),
            ],
            [
                MenuItem(text="Box", command="ed_box", keys="B"),
                MenuItem(text="Cylinder", command="ed_cylinder"),
                MenuItem(text="Wedge", command="ed_wedge"),
                MenuItem(text="Cone", command="ed_shape cone"),
                MenuItem(text="Pyramid", command="ed_shape pyramid"),
                MenuItem(text="Ball", command="ed_shape ball"),
                MenuItem(text="Dome", command="ed_shape dome"),
                MenuItem(text="Stairs", command="ed_shape stairs"),
                MenuItem(text="Spiral stairs", command="ed_shape spiral"),
                MenuItem(text="Arch", command="ed_shape arch"),
                MenuItem(text="Pipe", command="ed_shape pipe"),
                MenuItem(text="Terrain", command="ed_terrain"),
                MenuItem(text="Curved sheet", command="ed_patch sheet"),
                MenuItem(text="Curved arch", command="ed_patch arch"),
                MenuItem(text="Curved corner", command="ed_patch bevel"),
                MenuItem(text="Curved cylinder", command="ed_patch cylinder"),
                MenuItem(text="Curved cone", command="ed_patch cone"),
                MenuItem(text="The patch's material...", command="ed_patchbox open"),
                MenuItem(rule=True),
                MenuItem(text="Turn a quarter", command="ed_rotate 90", keys="R"),
                MenuItem(text="Tip a quarter about x", command="ed_rotate 90 x"),
                MenuItem(text="Tip a quarter about y", command="ed_rotate 90 y"),
                MenuItem(text="Mirror along x", command="ed_mirror x"),
                MenuItem(text="Mirror along y", command="ed_mirror y"),
                MenuItem(text="Mirror along z", command="ed_mirror z"),
                MenuItem(rule=True),
                MenuItem(text="Handles that move", command="ed_gizmo move"),
                MenuItem(text="Handles that turn", command="ed_gizmo turn"),
                MenuItem(text="Handles that size", command="ed_gizmo size", keys="G"),
                MenuItem(text="Pivot at the selection's middle", command="ed_pivot middle"),
                MenuItem(text="No pivot", command="ed_pivot clear"),
                MenuItem(text="Grow by a grid step", command="ed_inflate up"),
                MenuItem(text="Shrink by a grid step", command="ed_inflate down"),
                MenuItem(text="Materials stay with their faces", command="ed_texlock"),
                MenuItem(rule=True),
                MenuItem(text="Carve out of the others", command="ed_carve"),
                MenuItem(text="Keep what they share", command="ed_intersect"),
                MenuItem(text="Hollow", command="ed_hollow"),
                MenuItem(text="Merge", command="ed_merge"),
                MenuItem(rule=True),
                MenuItem(text="Snap to the grid", command="ed_snap"),
                MenuItem(text="The brush's next face", command="ed_faces next"),
                MenuItem(text="The brush's face before", command="ed_faces prev"),
                MenuItem(text="Delete the picked faces", command="ed_face_delete"),
                MenuItem(text="Turn the picked face round", command="ed_face_flip"),
                MenuItem(text="Cone on the picked faces", command="ed_cone"),
                MenuItem(text="Extrude the picked faces", command="ed_extrude"),
                MenuItem(text="Walls round the picked faces", command="ed_walls"),
                MenuItem(text="Make detail", command="ed_detail"),
                MenuItem(text="Make structural", command="ed_detail off"),
                MenuItem(text="Dig: make these brushes holes", command="ed_digger"),
                MenuItem(text="Fill in: solid again", command="ed_digger off"),
                MenuItem(text="Tag the picked face", command="ed_tag"),
                MenuItem(text="Glue to the tagged face", command="ed_glue"),
                MenuItem(text="Group", command="ed_group", keys="Ctrl+G"),
                MenuItem(text="Four in a row", command="ed_dup 3 64 0 0"),
                MenuItem(text="Four round the middle", command="ed_dup 3 0 0 0 90"),
                MenuItem(text="Mirror image along x", command="ed_dup mirror x"),
                MenuItem(text="Make the copies real", command="ed_dup apply"),
                MenuItem(text="Hand to the world", command="ed_tie"),
                MenuItem(rule=True),
                MenuItem(text="Fit the material, keeping its scale", command="ed_tex minfit"),
                MenuItem(text="Wrap the tagged face's material round", command="ed_tex wrap"),
                MenuItem(text="Lay the tagged face's material on", command="ed_tex project"),
                MenuItem(text="Put the picked face in the tagged plane", command="ed_glue face"),
                MenuItem(text="Forget the tagged face", command="ed_tag clear"),
                MenuItem(rule=True),
                MenuItem(text="Sweep the sweeps along their paths again", command="ed_sweep again"),
                MenuItem(rule=True),
                MenuItem(
                    text="Link the picked faces, or the selected brushes' shared planes",
                    command="ed_facelink",
                ),
                MenuItem(text="Take their links away", command="ed_facelink clear"),
                MenuItem(text="Carve, keeping divided faces linked", command="ed_carve link"),
                MenuItem(text="Mitre the two selected brushes", command="ed_miter"),
                MenuItem(rule=True),
                MenuItem(
                    text="Spread the material over the selected patch", command="ed_patch uv fit"
                ),
                MenuItem(
                    text="Lay the tagged face's material on the selected patch",
                    command="ed_patch uv project",
                ),
                MenuItem(rule=True),
                MenuItem(
                    text="One handle that moves, turns, sizes and shears", command="ed_gizmo box"
                ),
                MenuItem(text="Lean a quarter along x", command="ed_shear x z 0.25"),
                MenuItem(
                    text="Handles on the picked face for its material", command="ed_texhandles"
                ),
                MenuItem(rule=True),
                MenuItem(text="Lay the picked faces through whole points", command="ed_integral"),
                MenuItem(text="Tilt the picked faces to whole angles", command="ed_faceangle"),
                MenuItem(rule=True),
                MenuItem(text="Build a shape...", command="ed_shapebox open"),
            ],
            [
                MenuItem(text="Play", command="ed_play", keys="F5"),
                MenuItem(text="Play from here", command="ed_play here", keys="F6"),
                MenuItem(text="Play only the selection", command="ed_play selection"),
                MenuItem(text="Show as on easy", command="ed_spawn easy"),
                MenuItem(text="Show as on hard", command="ed_spawn hard"),
                MenuItem(text="Show as in deathmatch", command="ed_spawn deathmatch"),
                MenuItem(text="Show everything that spawns", command="ed_spawn all"),
                MenuItem(rule=True),
                MenuItem(text="Build again now", command="ed_build"),
                MenuItem(text="Light finely", command="ed_build full"),
                MenuItem(text="Light coarsely (quicker)", command="ed_build quick"),
                MenuItem(text="No light (quickest)", command="ed_build flat"),
                MenuItem(rule=True),
                MenuItem(text="Bake what each part can see", command="ed_bake"),
                MenuItem(text="Build as one again", command="ed_bake off"),
                MenuItem(text="Show the bake's cells", command="ed_cells"),
                MenuItem(
                    text="Show how much is drawn over each place", command="ed_overlay overdraw"
                ),
                MenuItem(rule=True),
                MenuItem(text="Recipes", command="ed_recipe"),
                MenuItem(rule=True),
                MenuItem(text="What fired in the last game", command="ed_fired"),
                MenuItem(text="Name each firing as it happens", command="ed_trace"),
                MenuItem(text="The logic over the game, lit as it fires", command="ed_trace graph"),
                MenuItem(text="Firings that hold the game", command="ed_break"),
                MenuItem(rule=True),
                MenuItem(text="Bake navigation for bots", command="ed_nav bake"),
                MenuItem(text="What the baked navigation cannot reach", command="ed_nav check"),
                MenuItem(text="Draw the baked ways", command="ed_nav show"),
                MenuItem(
                    text="Draw the ways bots take between camp spots", command="ed_camps routes"
                ),
                MenuItem(rule=True),
                MenuItem(text="Bake by the brushes' own planes", command="ed_bake planes"),
                MenuItem(text="Show the bake's portals", command="ed_portals"),
                MenuItem(text="Load a portal file", command="ed_portals load"),
                MenuItem(text="Write the bake's portal file", command="ed_portals write"),
            ],
            [
                MenuItem(text="Next document", command="ed_doc next"),
                MenuItem(text="The document before", command="ed_doc prev"),
                MenuItem(text="Save all", command="ed_save all"),
                MenuItem(text="Close this document", command="ed_close"),
                MenuItem(rule=True),
                MenuItem(text="Recent files", command="ed_recent"),
                MenuItem(text="The console's last lines", command="ed_log"),
                MenuItem(rule=True),
                MenuItem(text="Settings", command="ed_settings"),
                MenuItem(text="Keys bound by hand", command="ed_binds"),
                MenuItem(text="Developer's readout", command="ed_dev"),
                MenuItem(rule=True),
                MenuItem(text="The project", command="ed_project"),
                MenuItem(text="Add-ons", command="ed_addon"),
                MenuItem(text="Games", command="ed_game"),
                MenuItem(rule=True),
                MenuItem(text="The mouse", command="ed_mouse"),
                MenuItem(text="Programs kept for files", command="ed_assoc"),
                MenuItem(text="Open the material's file", command="ed_openwith"),
                MenuItem(text="Read image files again", command="ed_reload"),
                MenuItem(rule=True),
                MenuItem(text="Edit the model shown", command="ed_model edit"),
                MenuItem(text="Check the model", command="ed_model check"),
                MenuItem(text="Undo in the model", command="ed_model undo"),
                MenuItem(rule=True),
                MenuItem(text="The shader script's shaders", command="ed_shader"),
                MenuItem(text="The shader in hand, stage by stage...", command="ed_shaderbox open"),
                MenuItem(text="Check the shader script", command="ed_shader check"),
                MenuItem(rule=True),
                MenuItem(text="The model's bones", command="ed_bone"),
                MenuItem(text="Give every point to the bone nearest it", command="ed_bone auto"),
                MenuItem(text="Points in their bones' colours", command="ed_bone colours"),
                MenuItem(rule=True),
                MenuItem(text="A Quake III body, put together", command="ed_body"),
                MenuItem(text="Quake's shotgun as held in view", command="ed_viewweapon q1 2"),
                MenuItem(rule=True),
                MenuItem(text="The districts' materials", command="ed_district"),
                MenuItem(text="Check the districts' materials", command="ed_district check"),
                MenuItem(rule=True),
                MenuItem(text="Another 3D window", command="ed_window new"),
                MenuItem(text="Another 3D window, in outlines", command="ed_window new outlines"),
                MenuItem(text="Close the floating windows", command="ed_window close all"),
                MenuItem(rule=True),
                MenuItem(text="Log panel along the foot of the views", command="ed_log panel"),
                MenuItem(rule=True),
                MenuItem(text="Light or dark colours", command="ed_theme"),
                MenuItem(text="Show or hide the row of tools", command="ed_bar tools"),
                MenuItem(text="Tools over or under the views", command="ed_bar tools flip"),
                MenuItem(text="Show or hide the status bar", command="ed_bar status"),
                MenuItem(rule=True),
                MenuItem(text="The picked points' weights...", command="ed_weights open"),
                MenuItem(text="The shader script as text...", command="ed_shader text open"),
                MenuItem(text="Play the materials that move", command="ed_animate"),
                MenuItem(text="Settings by subject...", command="ed_settings box open"),
                MenuItem(text="Playtest: can it be finished?", command="ed_playtest bake"),
            ],
        ],
    );
    bar_row = Box(across=True, fill="header");
    top.adopt(bar_row);
    bar_row.adopt(menu);
    doc_strip = Box(across=True, gap=2, grow=1, fill="header");
    bar_row.adopt(doc_strip);

    tools = Box(across=True, pad=4, gap=4, fill="panel");
    top.adopt(tools);
    play = PushButton(
        text="Play",
        glyph="play",
        command="ed_play",
        bold=True,
        hint="Play the level from its start (F5)",
    );
    tools.adopt(play);
    tools.adopt(
        PushButton(
            text="From here",
            glyph="play",
            command="ed_play here",
            hint="Play from where the camera is (F6)",
        ),
    );
    stop = PushButton(
        text="Stop", glyph="stop", command="ed_stop", enabled=False, hint="Stop playing (F8)"
    );
    tools.adopt(stop);
    tools.adopt(Spacer(size=10));
    undo = PushButton(text="Undo", command="ed_undo", hint="Undo the last edit (Ctrl+Z)");
    tools.adopt(undo);
    redo = PushButton(text="Redo", command="ed_redo", hint="Redo the edit last undone (Ctrl+Y)");
    tools.adopt(redo);
    tools.adopt(Spacer(size=10));
    new_class = TextField(
        ghost="classname",
        command="ed_new",
        size=170,
        hint="Type a classname and press Enter to add an entity",
    );
    tools.adopt(new_class);
    tools.adopt(
        PushButton(text="Add entity", command="ed_new", hint="Add an entity in front of the camera")
    );
    tools.adopt(Spacer(size=10));
    tools.adopt(
        PushButton(text="Box", command="ed_box", hint="Add a box brush where the camera looks (B)")
    );
    tools.adopt(Spacer(size=10));
    modes: list[PushButton] = [];
    for (word, named, told) in [
        (
            "brush",
            "Brushes",
            "A click picks a brush or an entity; a brush shows its sides' handles (1)",
        ),
        ("face", "Faces", "A click picks one face of a brush (2)"),
        ("corner", "Corners", "A brush shows its corners and edges, to drag (3)"),
        ("sculpt", "Sculpt", "A drag raises terrain; Shift lowers it and Ctrl smooths it (4)"),
        ("clip", "Clip", "A line drawn across a view cuts the selected brushes along it (5)"),
        ("draw", "Draw", "A rectangle drawn in an axis view becomes a box (6)"),
    ] {
        chooser = PushButton(text=named, command="ed_mode " + word, hint=told);
        tools.adopt(chooser);
        modes.append(chooser);
    }
    tools.adopt(Spacer(grow=1));
    title = Label(text="", tone="dim");
    tools.adopt(title);
    tools.adopt(Spacer(size=6));
    save = PushButton(text="Save", command="ed_save", hint="Save this map's entities (Ctrl+S)");
    tools.adopt(save);

    body = Box(across=True, grow=1);
    top.adopt(body);
    left = Box(size=280, fill="panel");
    body.adopt(left);
    side = Tabs(titles=["Scene", "Materials", "Checks", "Library", "Classes"], grow=1);
    left.adopt(side);
    left.adopt(
        DockGrip(
            panel="tabs",
            text="Scene, materials, checks, library, classes",
            hint="Drag to dock this panel on the other side, or let go in the middle to float it",
        ),
    );
    scene_page = Box();
    side.adopt(scene_page);
    search_row = Box(pad=4);
    scene_page.adopt(search_row);
    search = TextField(
        ghost="Filter by class or name",
        command="ed_filter",
        live=True,
        hint="Show only matching entities",
    );
    search_row.adopt(search);
    tree = TreeView(
        pick="ed_select",
        toggle="ed_fold",
        open_command="ed_focus",
        drag="tree",
        drop="ed_treedrop",
        grow=1,
        hint="Click selects (Ctrl adds), double click looks at it; drag a brush onto the entity "
            "that is to hold it, or anything into a view",
    );
    scene_page.adopt(tree);
    material_page = Box();
    side.adopt(material_page);
    material_row = Box(pad=4);
    material_page.adopt(material_row);
    material_row.adopt(
        TextField(
            ghost="Filter materials",
            command="ed_matfilter",
            live=True,
            hint="Show only matching materials",
        ),
    );
    material_tree = TreeView(
        pick="ed_shelf", toggle="ed_fold", size=150, hint="Click a group to see its materials below"
    );
    material_page.adopt(material_tree);
    gallery = Gallery(
        pick="ed_material",
        drag="material",
        grow=1,
        hint="Click a material to give it to the selected faces or brushes, and to new brushes; "
            "drag it onto a face",
    );
    material_page.adopt(gallery);
    check_page = Box();
    side.adopt(check_page);
    check_row = Box(pad=4);
    check_page.adopt(check_row);
    check_row.adopt(
        PushButton(
            text="Check the map",
            command="ed_check",
            hint="Look for what would stop the map playing",
        ),
    );
    checks = TreeView(pick="ed_check", grow=1, hint="Click a finding to select what it is about");
    check_page.adopt(checks);
    library_page = Box();
    side.adopt(library_page);
    prefab_row = Box(across=True, pad=4, gap=4);
    library_page.adopt(prefab_row);
    prefab_name = TextField(
        ghost="Save the selection as a prefab",
        command="ed_prefab save",
        grow=1,
        hint="Type a name and press Enter to keep the selection as a prefab",
    );
    prefab_row.adopt(prefab_name);
    prefab_row.adopt(
        PushButton(
            text="List", command="ed_library", hint="Read the scenes and prefabs folders again"
        ),
    );
    library = TreeView(
        pick="ed_library",
        toggle="ed_fold",
        drag="library",
        drop="ed_libdrop",
        grow=1,
        hint="Click a scene to open it, or a prefab to add a copy where the camera looks; drag a "
            "prefab into a view",
    );
    library_page.adopt(library);
    library_view = Picture(
        key="library:preview",
        size=132,
        shown=False,
        hint="The prefab the pointer is on, seen from above one corner",
    );
    library_page.adopt(library_view);
    self.library_view = library_view;
    find_row = Box(pad=4);
    library_page.adopt(find_row);
    find_row.adopt(
        TextField(
            ghost="Find in the library",
            command="ed_libfind",
            live=True,
            hint="Show only the scenes and prefabs whose names hold these words",
        ),
    );
    class_page = Box();
    side.adopt(class_page);
    class_row = Box(pad=4);
    class_page.adopt(class_row);
    class_row.adopt(
        TextField(
            ghost="Filter classes",
            command="ed_classfilter",
            live=True,
            hint="Show only matching classes",
        ),
    );
    class_list = TreeView(
        pick="ed_class",
        toggle="ed_fold",
        drag="class",
        grow=1,
        hint="Click a class to add one where the camera looks, or drag it into a view; a brush "
            "class takes the selected brushes",
    );
    class_page.adopt(class_list);
    sheet = GraphView(
        pick="ed_select",
        open_command="ed_focus",
        link="ed_link",
        grow=1,
        empty="Nothing here fires anything yet. Drag from one entity's box to another's to link "
            "them.",
        hint="Click: select | drag from a box to another: make it fire that | drag the sheet: "
            "slide | double click: look at",
    );
    asset_box = Box(across=True, grow=1, gap=3);
    asset_list = Box(grow=1);
    asset_box.adopt(asset_list);
    asset_search = Box(pad=4);
    asset_list.adopt(asset_search);
    asset_search.adopt(
        TextField(
            ghost="Find a file by name",
            command="ed_assetfind",
            hint="Enter lists every file whose name holds this",
        ),
    );
    asset_tree = TreeView(
        pick="ed_asset",
        toggle="ed_asset",
        drag="asset",
        drop="ed_assetdrop",
        carry_branches=True,
        grow=1,
        hint="Click a folder to open it, a file to see it; drag either onto Your project to copy "
            "it there",
    );
    asset_list.adopt(asset_tree);
    asset_side = Box(size=340);
    asset_box.adopt(asset_side);
    asset_side.adopt(Header(text="File"));
    model_view = ViewArea(grow=1, hint="Drag: turn the model | wheel: nearer or further");
    asset_form = Box(pad=6, gap=4, grow=1);
    asset_side.adopt(asset_form);
    body.adopt(Splitter(target=left, low=160, high=600));
    home = game_directory("passion");
    if os.path.isdir(home) {
        found = ArchiveMaterials(directory=home);
        self.archive = found;
        self.sync_addons();
        self.materials = found;
    }
    view = ViewArea(
        grow=1,
        hint="Right drag + WASD/QE: fly | wheel: dolly | middle drag: pan | click: select | F: "
            "look at selection",
    );
    center = Box(grow=1, gap=3);
    body.adopt(center);
    center.adopt(view);
    self.camera = self.main;
    self.ports = [Port(view=view, camera=self.main, title="3D")];
    for (kind, named) in [("top", "Top  x/y"), ("front", "Front  x/z"), ("side", "Side  y/z")] {
        self.ports.append(
            Port(
                view=ViewArea(
                    grow=1,
                    hint="Right or middle drag: slide | wheel: zoom | click: select | drag a "
                        "selection to move it",
                ),
                camera=axis_camera(kind),
                title=named,
            ),
        );
    }
    right = Box(size=320, fill="panel");
    body.adopt(Splitter(target=right, after=True, low=220, high=640));
    body.adopt(right);
    right.adopt(
        DockGrip(
            panel="inspector",
            text="Inspector",
            heading=True,
            hint="Drag to dock this panel on the other side, or let go in the middle to float it",
        ),
    );
    scroller = Scroll(grow=1);
    right.adopt(scroller);
    form = Box(pad=6, gap=4);
    scroller.adopt(form);

    status = Box(across=True, pad=4, gap=16, fill="header");
    top.adopt(status);
    hint = Label(text="", tone="dim", grow=1, small=True);
    status.adopt(hint);
    summary = Label(text="", tone="text", small=True);
    status.adopt(summary);
    place = Label(text="", tone="dim", small=True);
    status.adopt(place);

    stage.open(top);
    self.stage = stage;
    self.ui = StudioUi(
        menu=menu,
        tree=tree,
        search=search,
        view=view,
        form=form,
        new_class=new_class,
        play=play,
        stop=stop,
        save=save,
        undo=undo,
        redo=redo,
        title=title,
        hint=hint,
        summary=summary,
        place=place,
        materials=material_tree,
        gallery=gallery,
        checks=checks,
        library=library,
        classes=class_list,
        assets=asset_tree,
        asset_box=asset_box,
        asset_form=asset_form,
        doc_strip=doc_strip,
        top=top,
        bar_row=bar_row,
        tools_row=tools,
        status_row=status,
        model_view=model_view,
        frame_list=TreeView(
            pick="ed_frame",
            drag="frame",
            drop="ed_framedrop",
            size=104,
            hint="Click goes to a frame; drag one onto another to put it there in the order",
        ),
        logic=sheet,
        prefab_name=prefab_name,
        modes=modes,
        center=center,
        body=body,
        left=left,
        right=right,
    );
}

impl Studio.refresh {
    scene = self.scene;
    ui = self.ui;
    app = self.app;
    if scene is None or ui is None or app is None {
        return;
    }
    changed = scene.revision != self.seen_revision;
    picked = scene.picks != self.seen_picks;
    listed = changed or picked or self.filter != self.seen_filter or self.folds != self.seen_folds;
    if changed {
        self.shapes = [];
        built = self.is_built_scene();
        for item in scene.items() {
            if item.hidden or item_veil(item) == "hidden" {
                continue;
            }
            owned = [solid for solid in scene.solids_of(item) if not solid.hidden];
            shape = self.owned_shape(item, owned)
                if owned
                else item_shape(item, [] if built else app.level.bsp.models);
            if shape is not None {
                self.shapes.append(shape);
            }
        }
        self.outline_solids(scene);
    }
    if picked {
        for item in scene.selection() {
            self.opened[item.classname()] = True;
        }
    }
    if listed {
        self.list_scene(scene, ui, reveal=picked);
    }
    if changed or picked {
        self.fill_form(scene, ui);
    }
    if self.logic_shown and (changed or picked or self.logic_seen != scene.revision) {
        self.fill_graph(scene, ui);
        self.logic_seen = scene.revision;
    }
    self.seen_revision = scene.revision;
    self.seen_picks = scene.picks;
    self.seen_filter = self.filter;
    self.seen_folds = self.folds;

    journal = scene.journal;
    ui.undo.enabled = bool(journal.done);
    ui.redo.enabled = bool(journal.undone);
    ui.undo.hint = "Undo " + journal.done[-1].label + " (Ctrl+Z)"
        if journal.done
        else "Nothing to undo";
    ui.redo.hint = "Redo " + journal.undone[-1].label + " (Ctrl+Y)"
        if journal.undone
        else "Nothing to redo";
    ui.save.lit = scene.dirty;
    ui.title.text = scene.game.upper() + "  " + scene.name + ("  (edited)" if scene.dirty else "");
    chosen = scene.selection();
    picks = scene.faces();
    brushes = scene.selected_solids();
    if picks {
        ui.summary.text = str(len(picks))
            + (" face selected" if len(picks) == 1 else " faces selected");
    } elif len(chosen) == 1 and not brushes {
        ui.summary.text = chosen[0].title() + "  #" + str(chosen[0].serial);
    } elif chosen or brushes {
        ui.summary.text = (
            (
                str(len(chosen)) + (" entity " if len(chosen) == 1 else " entities ")
                    if chosen
                    else ""
            )
            + (
                str(len(brushes)) + (" brush " if len(brushes) == 1 else " brushes ")
                    if brushes
                    else ""
            )
            + "selected"
        );
    } else {
        ui.summary.text = str(len(scene.items())) + " entities";
    }
    for (index, word) in enumerate(["brush", "face", "corner", "sculpt", "clip", "draw"]) {
        ui.modes[index].lit = self.mode == word;
    }
    eye = self.main.eye;
    concealed = scene.hidden_count();
    lighting = self.light_task;
    ui.place.text = (
        "baking " + str(int(lighting.share() * 100.0)) + "%   " if lighting is not None else ""
    )
        + self.dev_words(scene)
        + ("frozen   " if self.frozen else "")
        + (str(concealed) + " hidden   " if concealed else "")
        + (str(self.build_ms) + " ms   " if self.build_ms > 0 else "")
        + "grid "
        + str(int(self.grid))
        + "   "
        + str(int(eye.x))
        + " "
        + str(int(eye.y))
        + " "
        + str(int(eye.z));
}

impl Studio.list_scene(scene: Scene, ui: StudioUi, reveal: bool) {
    wanted = self.filter.lower();
    classes: dict[str, list[Item]] = {};
    for item in scene.items() {
        name = item.classname();
        if wanted
            and wanted not in name.lower()
            and wanted not in item.fields.get("targetname", "").lower()
            and wanted not in item.fields.get("target", "").lower()
        {
            continue;
        }
        if name not in classes {
            classes[name] = [];
        }
        classes[name].append(item);
    }
    names = sorted(classes.keys());
    if "worldspawn" in names {
        names.remove("worldspawn");
        names = ["worldspawn"] + names;
    }
    rows: list[TreeRow] = [];
    first_picked = -1;
    for name in names {
        members = classes[name];
        shown = self.opened.get(name, False) or bool(wanted);
        rows.append(
            TreeRow(
                key="class:" + name, text=name, branch=True, opened=shown, note=str(len(members))
            ),
        );
        if not shown {
            continue;
        }
        for item in members {
            words = item.fields.get("targetname", "");
            if not words {
                words = item.fields.get("origin", "");
            }
            if not words {
                words = item.fields.get("model", name);
            }
            picked = scene.is_selected(item);
            if picked and first_picked < 0 {
                first_picked = len(rows);
            }
            if name == "func_group" and scene.nested_in(item) is not None {
                continue;
            }
            if name == "func_group" {
                self.list_group(scene, rows, item, picked);
                continue;
            }
            rows.append(
                TreeRow(
                    key=str(item.serial),
                    text=words,
                    depth=1,
                    picked=picked,
                    note="#" + str(item.serial),
                ),
            );
        }
    }
    self.list_solids(scene, rows, wanted);
    ui.tree.rows = rows;
    if reveal and first_picked >= 0 {
        ui.tree.reveal(first_picked);
    }
}

impl Studio.fill_form(scene: Scene, ui: StudioUi) {
    stage = self.stage;
    form = ui.form;
    if stage is not None {
        held = stage.focus;
        if held is not None
            and held.parent() is not None
            and held is not ui.search
            and held is not ui.new_class
            and not isinstance(held, ViewArea)
        {
            stage.focus_on(None);
        }
    }
    for row in form.kids() {
        row.clear();
    }
    form.clear();
    ui.new_key = None;
    ui.new_value = None;
    chosen = scene.selection();
    if scene.faces() {
        self.fill_face_form(scene, ui);
        return;
    }
    if not chosen and scene.selected_solids() {
        self.fill_solid_form(scene, ui);
        return;
    }
    if not chosen {
        form.adopt(Label(text="Nothing is selected.", tone="dim"));
        form.adopt(
            Label(
                text="Click an entity or a brush in the level or the list.",
                tone="faint",
                small=True,
            ),
        );
        return;
    }
    heading = chosen[0].title() if len(chosen) == 1 else str(len(chosen)) + " entities";
    form.adopt(Label(text=heading, tone="accent"));
    self.fill_fields(scene, ui, chosen);
    adder = Box(across=True, gap=4);
    form.adopt(adder);
    new_key = TextField(ghost="new key", size=104, hint="The name of a field to add");
    adder.adopt(new_key);
    new_value = TextField(ghost="value", grow=1, command="ed_add", hint="Enter adds the field");
    adder.adopt(new_value);
    adder.adopt(PushButton(glyph="plus", command="ed_add", size=22, hint="Add the field"));
    ui.new_key = new_key;
    ui.new_value = new_value;
    form.adopt(Spacer(size=6));
    actions = Box(across=True, gap=4);
    form.adopt(actions);
    actions.adopt(
        PushButton(
            text="Look at", command="ed_focus", grow=1, hint="Move the camera to the selection (F)"
        ),
    );
    actions.adopt(
        PushButton(
            text="Duplicate", command="ed_duplicate", grow=1, hint="Copy the selection (Ctrl+D)"
        ),
    );
    actions.adopt(
        PushButton(text="Delete", command="ed_delete", grow=1, hint="Delete the selection (Del)")
    );
    self.fill_class(scene, ui, chosen);
    self.fill_group(scene, ui, chosen);
    self.fill_skill(scene, ui, chosen);
    self.fill_controls(scene, ui, chosen);
}

impl Studio.frame(dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool) {
    app = self.app;
    stage = self.stage;
    ui = self.ui;
    if app is None or stage is None or ui is None {
        return;
    }
    self.frame_ms = self.frame_ms * 0.9 + dt * 100.0;
    if self.dev_shown {
        self.memory_due -= dt;
        if self.memory_due <= 0.0 {
            self.sample_memory();
            self.memory_due = 1.0 if self.memory_mb > 0.0 else 0.25;
        }
    }
    if self.source.pending() > 0 {
        self.quiet = 0;
    } else {
        self.quiet += 1;
    }
    input = self.source.read(dt, keys, text, shift, ctrl, alt);
    stage.frame(input, app.renderer.width, app.renderer.height, dt);
    ui.menu.track(stage);
    ui.tree.track(stage);
    self.main.fov = app.renderer.fov;
    self.turn_model(dt);
    self.steer(dt);
    self.shortcuts(stage.loose_keys, input.shift, input.ctrl);
    asked = stage.take_commands();
    if asked {
        app.shell.insert_text("\n".join(asked));
    }
    self.refresh();
    if self.materials_shown != self.materials_changed {
        self.list_materials(ui);
        self.materials_shown = self.materials_changed;
    }
    ui.materials.track(stage);
    ui.gallery.track(stage);
    ui.checks.track(stage);
    ui.library.track(stage);
    self.preview_library(ui);
    ui.classes.track(stage);
    ui.assets.track(stage);
    ui.frame_list.track(stage);
    if self.assets_shown and self.assets_listed != self.folds {
        self.list_assets(ui);
        self.assets_listed = self.folds;
    }
    for layer in stage.layers() {
        layer.track(stage);
    }
    signature = self.class_game() + "|" + self.class_filter + "|" + str(self.folds);
    if signature != self.classes_seen {
        self.list_classes(ui);
        self.classes_seen = signature;
    }
    if len(ui.library.rows) == 0 {
        self.list_library(ui);
    }
    self.keep_tabs(ui);
    self.keep_floats();
    self.keep_weights_box();
    self.keep_patch_box();
    self.keep_shader_box();
    self.patch_box_events();
    self.keep_script_box();
    self.keep_tool_panels();
    self.watch_settings();
    self.keep_settings_box();
    doc_now = self.scene;
    if doc_now is not None and doc_now.picks != self.nest_picks {
        doc_now.pick_nested();
        self.nest_picks = doc_now.picks;
    }
    for tool in self.tools {
        tool.tick(self.host(), dt);
    }
    ui.logic.track(stage);
    self.load_thumbs();
    self.keep_built();
    self.keep_journal(dt);
    self.step_light();
    self.autosave(dt, False);
    self.watch_files(dt);
    hint = stage.hint();
    ui.hint.text = hint or self.note;
    ui.stop.enabled = self.playing;
}

impl Studio.steer(dt: float) {
    app = self.app;
    stage = self.stage;
    ui = self.ui;
    scene = self.scene;
    if app is None or stage is None or ui is None or scene is None {
        return;
    }
    typed = self.rename_field;
    if typed is not None and not typed.focused {
        stage.close(typed);
        self.rename_field = None;
    }
    input = stage.input;
    happened: list[tuple[int, UiEvent]] = [];
    for (index, port) in enumerate(self.ports) {
        for taken in port.view.take() {
            happened.append((index, taken));
        }
    }
    for (index, event) in happened {
        self.watch(index);
        if event.kind == "drop" {
            self.dropped(scene, event.x, event.y, event.text);
            continue;
        }
        if event.kind == "press" and event.button == 1 {
            self.looking = True;
            self.right_x = event.x;
            self.right_y = event.y;
        } elif event.kind == "press" and event.button == 2 {
            self.panning = True;
        } elif event.kind == "click" and event.button == 1 {
            if abs(event.x - self.right_x) + abs(event.y - self.right_y) <= 3 {
                under_click = self.aim(event.x, event.y);
                clicked_solid = under_click.solid;
                clicked_item = under_click.item;
                if (clicked_solid is not None and scene.is_solid_selected(clicked_solid))
                    or (clicked_item is not None and scene.is_selected(clicked_item))
                {
                    self.selection_menu(scene, event.x, event.y);
                }
            }
        } elif event.kind == "press" and event.button == 0 {
            self.moved = False;
            self.press_x = event.x;
            self.press_y = event.y;
            if self.camera.oblique() {
                dial = self.compass_at(self.view_area());
                if abs(event.x - dial[0]) <= dial[2] and abs(event.y - dial[1]) <= dial[2] {
                    stage.emit("ed_oblique " + self.ports[index].title.split()[0].lower() + " off");
                    self.moved = True;
                    continue;
                }
            }
            if self.mode == "clip" or self.mode == "draw" {
                self.lining = True;
                self.box_port = index;
                continue;
            }
            if self.mode == "face" and event.alt {
                self.painting = True;
                self.painted_solid = -1;
                self.painted_side = -1;
                continue;
            }
            if self.mode == "sculpt" and event.alt {
                spot = self.drop_point(scene, event.x, event.y, 0.0);
                stage.emit(
                    "ed_plot "
                        + str(int(spot.x))
                        + " "
                        + str(int(spot.y))
                        + (" add" if event.shift else ""),
                );
                self.moved = True;
                continue;
            }
            if self.mode == "sculpt" and self.rect_brush {
                corner = self.terrain_point(scene, event.x, event.y);
                if corner is not None {
                    self.rect_from = corner;
                    self.rect_to = corner;
                    self.rect_land = self.sculpt_land;
                }
                continue;
            }
            if self.mode == "sculpt" {
                self.sculpting = True;
                self.sculpt_drags = 0;
                self.dab(scene, event.x, event.y, event.shift, event.ctrl);
                continue;
            }
            if self.grab_handle(scene, event.x, event.y) {
                continue;
            }
            under = self.aim(event.x, event.y);
            grabbed: Vec3 | None = None;
            if not (event.ctrl or event.shift) {
                under_item = under.item;
                under_solid = under.solid;
                if under_solid is not None and scene.is_solid_selected(under_solid) {
                    seen = self.look_of(under_solid);
                    grabbed = seen.center() if seen is not None else None;
                } elif under_item is not None and scene.is_selected(under_item) {
                    boxed = self.shape_of(under_item);
                    grabbed = boxed.center() if boxed is not None else None;
                }
            }
            if grabbed is not None and self.mode != "face" {
                self.moving = True;
                self.move_by = Vec3();
                self.move_from = grabbed;
            } elif self.mode == "brush" and not event.alt {
                self.boxing = True;
                self.box_port = index;
            } elif self.mode == "brush" {
                self.lassoing = True;
                self.lasso = [event.x, event.y];
                self.box_port = index;
            }
        } elif event.kind == "release" {
            if event.button == 1 {
                self.looking = False;
            }
            if event.button == 2 {
                self.panning = False;
            }
            if event.button == 0 and self.sculpting {
                self.sculpting = False;
                self.moved = True;
            }
            if event.button == 0 and self.rect_from is not None {
                self.rect_lift(event.shift);
                self.moved = True;
            }
            if event.button == 0 and self.lining {
                self.lining = False;
                self.moved = True;
                if abs(event.x - self.press_x) + abs(event.y - self.press_y) > 6 {
                    ends = str(self.box_port)
                        + " "
                        + str(self.press_x)
                        + " "
                        + str(self.press_y)
                        + " "
                        + str(event.x)
                        + " "
                        + str(event.y);
                    if self.mode == "clip" {
                        stage.emit(
                            "ed_clip_line "
                                + ends
                                + (" back" if event.shift else (" front" if event.ctrl else "")),
                        );
                    } else {
                        stage.emit("ed_box_draw " + ends);
                    }
                }
            }
            if event.button == 0 and self.lassoing {
                self.lassoing = False;
                if len(self.lasso) >= 8 {
                    self.moved = True;
                    stage.emit(
                        "ed_lasso "
                            + str(self.box_port)
                            + " "
                            + " ".join([str(value) for value in loop_thinned(self.lasso, 48)])
                            + (" add" if event.ctrl or event.shift else ""),
                    );
                }
                self.lasso = [];
            }
            if event.button == 0 and self.boxing {
                self.boxing = False;
                if abs(event.x - self.press_x) + abs(event.y - self.press_y) > 6 {
                    self.moved = True;
                    stage.emit(
                        "ed_boxselect "
                            + str(self.box_port)
                            + " "
                            + str(self.press_x)
                            + " "
                            + str(self.press_y)
                            + " "
                            + str(event.x)
                            + " "
                            + str(event.y)
                            + (" add" if event.ctrl or event.shift else ""),
                    );
                }
            }
            if event.button == 0 and self.painting {
                self.painting = False;
            }
            if event.button == 0 and self.resizing and self.resize_side >= 910 {
                self.resizing = False;
                self.moved = True;
                order = self.transform_words(scene);
                self.turn_by = 0.0;
                self.size_by = Vec3(x=1.0, y=1.0, z=1.0);
                self.corner_by = Vec3();
                self.box_pull = BoxDrag();
                self.lay_pull = None;
                if order {
                    stage.emit(order);
                }
            }
            if event.button == 0 and self.resizing {
                self.resizing = False;
                self.moved = abs(event.x - self.press_x) + abs(event.y - self.press_y) > 3;
                bent = self.patch_now(scene);
                if self.mode == "corner" and bent is not None {
                    pulled = self.corner_by;
                    if pulled.length() > 0.0 {
                        stage.emit(
                            "ed_patch_point "
                                + str(bent.serial)
                                + " "
                                + str(self.resize_side)
                                + " "
                                + str(int(pulled.x))
                                + " "
                                + str(int(pulled.y))
                                + " "
                                + str(int(pulled.z)),
                        );
                    }
                    self.corner_by = Vec3();
                } elif self.mode == "corner" {
                    gone = self.corner_by;
                    if gone.length() > 0.0 {
                        words = "ed_corner "
                            + str(int(gone.x))
                            + " "
                            + str(int(gone.y))
                            + " "
                            + str(int(gone.z));
                        for spot in self.grip_spots(scene, self.resize_side) {
                            words += " "
                                + str(round(spot.x, 2))
                                + " "
                                + str(round(spot.y, 2))
                                + " "
                                + str(round(spot.z, 2));
                        }
                        stage.emit(words);
                    }
                    self.corner_by = Vec3();
                } elif self.resize_by != 0.0 {
                    stage.emit("ed_push " + str(self.resize_side) + " " + str(int(self.resize_by)));
                }
                self.resize_by = 0.0;
            }
            if event.button == 0 and self.moving {
                self.moving = False;
                shift = self.move_by;
                self.move_by = Vec3();
                self.moved = abs(event.x - self.press_x) + abs(event.y - self.press_y) > 3;
                if shift.length() > 0.0 {
                    stage.emit(
                        "ed_move "
                            + str(int(shift.x))
                            + " "
                            + str(int(shift.y))
                            + " "
                            + str(int(shift.z)),
                    );
                }
            }
        } elif event.kind == "drag" and self.painting {
            brushed = self.aim(event.x, event.y);
            brushed_solid = brushed.solid;
            if brushed_solid is not None
                and (
                    brushed_solid.serial != self.painted_solid or brushed.side != self.painted_side
                )
            {
                self.painted_solid = brushed_solid.serial;
                self.painted_side = brushed.side;
                self.moved = True;
                stage.emit("ed_paintface " + str(brushed_solid.serial) + " " + str(brushed.side));
            }
        } elif event.kind == "drag" and self.rect_from is not None {
            other = self.terrain_point(scene, event.x, event.y);
            if other is not None and self.sculpt_land == self.rect_land {
                self.rect_to = other;
            }
        } elif event.kind == "drag" and self.sculpting {
            self.sculpt_drags += 1;
            if self.sculpt_drags % 3 == 0 {
                self.dab(scene, event.x, event.y, event.shift, event.ctrl);
            }
        } elif event.kind == "drag" and self.resizing {
            self.held_shift = event.shift;
            self.drag_handle(scene, event.x, event.y, event.ctrl);
        } elif event.kind == "drag" and self.lassoing {
            if abs(event.x - self.lasso[-2]) + abs(event.y - self.lasso[-1]) >= 4 {
                self.lasso.append(event.x);
                self.lasso.append(event.y);
            }
        } elif event.kind == "drag" and self.moving {
            self.drag_selection(event.x, event.y, event.shift, event.ctrl);
        } elif event.kind == "drag" {
            if self.camera.span > 0.0 {
                if self.looking and event.alt {
                    self.camera.turn(
                        -float(event.dx) * 0.005 * self.look_rate,
                        -float(event.dy)
                            * 0.005
                            * self.look_rate
                            * (-1.0 if self.look_flipped else 1.0),
                    );
                } elif self.looking or self.panning {
                    self.camera.pan(self.view_area(), event.dx, event.dy);
                }
            } elif self.looking and event.alt {
                self.swing(
                    scene,
                    -float(event.dx) * 0.005 * self.look_rate,
                    -float(event.dy)
                        * 0.005
                        * self.look_rate
                        * (-1.0 if self.look_flipped else 1.0),
                );
            } elif self.looking {
                self.camera.turn(
                    -float(event.dx) * 0.005 * self.look_rate,
                    -float(event.dy)
                        * 0.005
                        * self.look_rate
                        * (-1.0 if self.look_flipped else 1.0),
                );
            } elif self.panning {
                scale = 1.0 if not event.shift else 4.0;
                self.camera.eye = self.camera.eye.sub(
                    self.camera.right().scale(float(event.dx) * scale)
                ).add(self.camera.up().scale(float(event.dy) * scale));
            }
        } elif event.kind == "wheel" {
            turned = event.wheel * self.wheel_rate * (-1.0 if self.wheel_flipped else 1.0);
            if self.camera.span > 0.0 {
                self.camera.zoom(0.85 ** turned);
            } else {
                self.camera.fly(turned * (256.0 if event.shift else 64.0), 0.0, 0.0);
            }
        } elif event.kind == "click" and event.button == 0 {
            if self.moved {
                self.moved = False;
                continue;
            }
            found = self.aim(event.x, event.y);
            found_item = found.item;
            found_solid = found.solid;
            if self.frozen and not event.alt {
                continue;
            }
            if event.alt {
                if found_solid is not None {
                    stage.emit("ed_pickmat " + str(found_solid.serial) + " " + str(found.side));
                }
                continue;
            }
            if self.mode == "face" {
                if found_solid is not None {
                    stage.emit(
                        "ed_face "
                            + str(found_solid.serial)
                            + " "
                            + str(found.side)
                            + (" add" if event.ctrl or event.shift else ""),
                    );
                } elif not (event.ctrl or event.shift) {
                    stage.emit("ed_select");
                }
                continue;
            }
            if self.mode == "brush" and not (event.ctrl or event.shift) {
                deeper = self.aim_through(scene, event.x, event.y);
                found_item = deeper.item;
                found_solid = deeper.solid;
            }
            words = "ed_select";
            if found_solid is not None {
                words += " solid:" + str(found_solid.serial);
            } elif found_item is not None {
                words += " " + str(found_item.serial);
            }
            if event.ctrl or event.shift {
                if found_item is None and found_solid is None {
                    continue;
                }
                words += " add";
            }
            stage.emit(words);
        }
    }
    held_view = False;
    over_view = False;
    for (index, port) in enumerate(self.ports) {
        if stage.held is port.view {
            held_view = True;
        }
        if stage.hover is port.view {
            over_view = True;
            if stage.held is None {
                self.watch(index);
            }
        }
    }
    if not held_view {
        self.looking = False;
        self.panning = False;
        self.moving = False;
        self.resizing = False;
        self.boxing = False;
        self.sculpting = False;
        self.lining = False;
    }
    if self.looking and self.camera.span <= 0.0 and not self.source.scripted {
        speed = app.host.flyspeed.number * (4.0 if input.shift else 1.0) * dt;
        keyboard = app.keyboard;
        ahead = (1.0 if keyboard.is_down("w") else 0.0) - (1.0 if keyboard.is_down("s") else 0.0);
        side = (1.0 if keyboard.is_down("d") else 0.0) - (1.0 if keyboard.is_down("a") else 0.0);
        rise = (1.0 if keyboard.is_down("e") else 0.0) - (1.0 if keyboard.is_down("q") else 0.0);
        self.camera.fly(ahead * speed, side * speed, rise * speed);
    }
    self.hover = None;
    self.hover_solid = None;
    self.hover_side = -1;
    if over_view
        and not self.looking
        and not self.panning
        and not self.moving
        and not self.resizing
        and not self.boxing
    {
        pointed = self.aim(input.x, input.y);
        self.hover = pointed.item;
        self.hover_solid = pointed.solid;
        self.hover_side = pointed.side;
    }
    self.sculpt_at = None;
    if over_view and self.mode == "sculpt" and not self.looking and not self.panning {
        self.sculpt_at = self.terrain_point(scene, input.x, input.y);
    }
}

impl Studio.shortcuts(keys: list[str], shift: bool, ctrl: bool) {
    stage = self.stage;
    if stage is None {
        return;
    }
    for key in keys {
        bound_order = chord_command(
            self.key_layers, ("ctrl+" if ctrl else "") + ("shift+" if shift else ""), key
        );
        if bound_order {
            stage.emit(bound_order);
            continue;
        }
        if key == "F8" {
            stage.emit("edit");
        } elif key == "F1" {
            stage.emit("ed_help");
        } elif key == "F2" {
            stage.emit("ed_rename");
        } elif key == "F5" {
            stage.emit("ed_play");
        } elif key == "F6" {
            stage.emit("ed_play here");
        } elif key == "ESCAPE" {
            if self.over_layers(stage) > 0 {
                stage.dismiss();
            } else {
                stage.emit("ed_select");
            }
        } elif ctrl and key == "z" {
            stage.emit("ed_redo" if shift else "ed_undo");
        } elif ctrl and key == "y" {
            stage.emit("ed_redo");
        } elif ctrl and key == "s" {
            stage.emit("ed_save");
        } elif ctrl and key == "d" {
            stage.emit("ed_duplicate");
        } elif ctrl and key == "c" {
            stage.emit("ed_copy");
        } elif ctrl and key == "x" {
            stage.emit("ed_cut");
        } elif ctrl and key == "v" {
            stage.emit("ed_paste" if shift else "ed_paste here");
        } elif ctrl and key == "g" {
            stage.emit("ed_group");
        } elif ctrl and key == "a" {
            stage.emit("ed_select all");
        } elif ctrl and key == "i" {
            stage.emit("ed_select invert");
        } elif self.looking {
            continue;
        } elif key == "DEL" or key == "BACKSPACE" {
            stage.emit("ed_delete");
        } elif key == "f" {
            stage.emit("ed_focus");
        } elif key == "b" {
            stage.emit("ed_box");
        } elif key == "r" {
            stage.emit("ed_rotate 90");
        } elif key == "g" and not ctrl {
            stage.emit("ed_gizmo next");
        } elif key == "=" or key == "+" {
            stage.emit("ed_zoom in");
        } elif key == "-" and not ctrl {
            stage.emit("ed_zoom out");
        } elif key == "n" and not ctrl {
            stage.emit("ed_browse prev" if shift else "ed_browse next");
        } elif ctrl and key == "p" {
            stage.emit("ed_palette");
        } elif ctrl and key == "h" {
            stage.emit("ed_hide others");
        } elif key == "h" {
            stage.emit("ed_show" if shift else "ed_hide");
        } elif key == "TAB" {
            stage.emit("ed_step prev" if shift else "ed_step next");
        } elif key == "END" {
            stage.emit("ed_drop");
        } elif key == "[" {
            stage.emit("ed_grid down");
        } elif key == "]" {
            stage.emit("ed_grid up");
        } elif key == "l" {
            stage.emit("ed_layout " + (str(self.layout) if self.logic_shown else "logic"));
        } elif key == "1" {
            stage.emit("ed_mode brush");
        } elif key == "2" {
            stage.emit("ed_mode face");
        } elif key == "3" {
            stage.emit("ed_mode corner");
        } elif key == "4" {
            stage.emit("ed_mode sculpt");
        } elif key == "5" {
            stage.emit("ed_mode clip");
        } elif key == "6" {
            stage.emit("ed_mode draw");
        } elif key in ["LEFTARROW", "RIGHTARROW", "UPARROW", "DOWNARROW", "PGUP", "PGDN"] {
            step = 64 if shift else 16;
            moves = {
                "LEFTARROW": "0 " + str(step) + " 0",
                "RIGHTARROW": "0 " + str(-step) + " 0",
                "UPARROW": str(step) + " 0 0",
                "DOWNARROW": str(-step) + " 0 0",
                "PGUP": "0 0 " + str(step),
                "PGDN": "0 0 " + str(-step),
            };
            stage.emit("ed_move " + moves[key]);
        }
    }
}

impl Studio.shape_of(item: Item) -> Shape | None {
    for shape in self.shapes {
        if shape.item is item {
            return shape;
        }
    }
    return None;
}

impl Studio.on_view_plane(x: int, y: int, anchor: Vec3) -> Vec3 {
    line = self.camera.sight(self.view_area(), x, y);
    ahead = self.camera.forward();
    closing = line[1].dot(ahead);
    if closing < 0.001 {
        return anchor;
    }
    return line[0].add(line[1].scale(anchor.sub(line[0]).dot(ahead) / closing));
}

impl Studio.drag_selection(x: int, y: int, one_axis: bool, free: bool) {
    start = self.on_view_plane(self.press_x, self.press_y, self.move_from);
    now = self.on_view_plane(x, y, self.move_from);
    shift = now.sub(start);
    if self.axis_lock >= 0 and self.scene is not None {
        self.move_by = kept_to_axis(
            shift, self.gizmo_basis(self.scene)[self.axis_lock], 1.0 if free else self.grid
        );
        return;
    }
    if one_axis {
        if abs(shift.x) >= abs(shift.y) and abs(shift.x) >= abs(shift.z) {
            shift = Vec3(x=shift.x);
        } elif abs(shift.y) >= abs(shift.z) {
            shift = Vec3(y=shift.y);
        } else {
            shift = Vec3(z=shift.z);
        }
    }
    step = 1.0 if free else self.grid;
    self.move_by = Vec3(
        x=float(round(shift.x / step)) * step,
        y=float(round(shift.y / step)) * step,
        z=float(round(shift.z / step)) * step,
    );
}

impl Studio.view_area -> Rect {
    if self.port_now < len(self.ports) {
        return self.ports[self.port_now].view.area;
    }
    return Rect();
}

impl Studio.watch(index: int) {
    if index >= 0 and index < len(self.ports) {
        self.port_now = index;
        self.camera = self.ports[index].camera;
    }
}

impl Studio.showing -> int {
    if self.logic_shown or self.assets_shown {
        return 0;
    }
    return min(len(self.ports), 4 if self.layout >= 4 else self.layout);
}

impl Studio.arrange_views(count: int) {
    ui = self.ui;
    stage = self.stage;
    if ui is None or len(self.ports) < 4 {
        return;
    }
    if stage is not None {
        stage.focus_on(None);
    }
    for row in ui.center.kids() {
        row.clear();
    }
    ui.center.clear();
    self.layout = count if count in [2, 3, 4, 5] else 1;
    self.watch(0);
    if self.logic_shown {
        ui.center.adopt(ui.logic);
        self.logic_seen = -1;
        return;
    }
    if self.assets_shown {
        ui.center.adopt(ui.asset_box);
        self.assets_listed = -1;
        return;
    }
    ui.center.gap = 0 if self.layout == 4 else 3;
    if self.layout == 1 {
        ui.center.adopt(self.ports[0].view);
        return;
    }
    upper = Box(across=True, grow=1);
    ui.center.adopt(upper);
    upper.adopt(self.ports[0].view);
    upper.adopt(Sash(command="ed_split x", hint="Drag to make the views wider or narrower"));
    self.split_rows = [upper];
    self.split_column = None;
    if self.layout == 2 {
        upper.adopt(self.ports[1].view);
        self.apply_split();
        return;
    }
    if self.layout == 3 or self.layout == 5 {
        column = Box(grow=1, gap=3);
        upper.adopt(column);
        for index in range(1, 3 if self.layout == 3 else 4) {
            column.adopt(self.ports[index].view);
        }
        self.split_column = column;
        self.apply_split();
        return;
    }
    ui.center.adopt(Sash(command="ed_split y", hint="Drag to make the views taller or shorter"));
    lower = Box(across=True, grow=1);
    ui.center.adopt(lower);
    upper.adopt(self.ports[1].view);
    lower.adopt(self.ports[2].view);
    lower.adopt(Sash(command="ed_split x", hint="Drag to make the views wider or narrower"));
    lower.adopt(self.ports[3].view);
    self.split_rows = [upper, lower];
    self.apply_split();
}

impl Studio.pick(x: int, y: int) -> Item | None {
    app = self.app;
    if app is None {
        return None;
    }
    line = self.camera.sight(self.view_area(), x, y);
    eye = line[0];
    along = line[1];
    tried: list[Item] = [];
    for attempt in range(6) {
        best: Shape | None = None;
        reach = 1000000.0;
        for shape in self.shapes {
            if shape.item in tried
                or item_veil(shape.item) != ""
                or item_switched(shape.item, LOCK_KEY)
                or self.unpickable(shape.low, shape.high)
            {
                continue;
            }
            enters = ray_enters_box(eye, along, shape.low, shape.high);
            if enters > 0.0 and enters < reach {
                reach = enters;
                best = shape;
            }
        }
        if best is None {
            return None;
        }
        trace = app.level.collision.trace_point(eye, eye.add(along.scale(reach)));
        if trace.start_solid or trace.fraction >= 1.0 or reach * (1.0 - trace.fraction) < 8.0 {
            return best.item;
        }
        tried.append(best.item);
    }
    return None;
}

impl Studio.views -> list[SceneView] {
    seen: list[SceneView] = [];
    built = self.is_built_scene();
    shown_model = self.model_now;
    if self.assets_shown and shown_model is not None and ui_model_area(self.ui).w > 0 {
        spot = ui_model_area(self.ui);
        seen.append(
            SceneView(
                x=spot.x,
                y=spot.y,
                width=spot.w,
                height=spot.h,
                eye=self.model_camera.eye,
                yaw=self.model_camera.yaw,
                pitch=self.model_camera.pitch,
                span=0.0,
                everything=True,
                bare=True,
            ),
        );
        for (kind, quarter) in model_quarters(self.ui) {
            flat = axis_camera(kind, self.model_reach * 1.1);
            seen.append(
                SceneView(
                    x=quarter.x,
                    y=quarter.y,
                    width=quarter.w,
                    height=quarter.h,
                    eye=self.model_middle.sub(flat.forward().scale(self.model_reach * 4.0)),
                    yaw=flat.yaw,
                    pitch=flat.pitch,
                    span=flat.span,
                    everything=True,
                    bare=True,
                ),
            );
        }
        pane = self.model_float_pane;
        if pane is not None and pane.parent() is not None and pane.area.w > 0 {
            lens = self.model_float_lens;
            seen.append(
                SceneView(
                    x=pane.area.x,
                    y=pane.area.y,
                    width=pane.area.w,
                    height=pane.area.h,
                    eye=lens.eye,
                    yaw=lens.yaw,
                    pitch=lens.pitch,
                    span=0.0,
                    everything=True,
                    bare=True,
                    over=True,
                ),
            );
        }
    }
    for (index, port) in enumerate(self.ports[:self.showing()]) {
        area = port.view.area;
        if area.w <= 0 or area.h <= 0 {
            continue;
        }
        edges = self.wire_main if index == 0 else self.wire_axis;
        band = depth_cut(port.camera) if self.outside != "whole" else [0.0, 0.0];
        seen.append(
            SceneView(
                x=area.x,
                y=area.y,
                width=area.w,
                height=area.h,
                eye=port.camera.eye,
                yaw=port.camera.yaw,
                pitch=port.camera.pitch,
                span=port.camera.span,
                everything=True,
                wire=edges and not built,
                bare=edges and built,
                near=band[0],
                far=band[1],
            ),
        );
    }
    for floating in self.float_views(built) {
        seen.append(floating);
    }
    return seen;
}

impl Studio.draw_grid(view: SceneView) {
    ahead = forward_from(view.yaw, view.pitch);
    across = right_from(view.yaw);
    up = across.cross(ahead);
    tall = view.span * 0.5;
    wide = tall * float(max(1, view.width)) / float(max(1, view.height));
    step = max(1.0, self.grid);
    while view.span / step > 40.0 {
        step *= 4.0;
    }
    back = view.eye.add(ahead.scale(30000.0));
    faint = ink(0x2a2723);
    strong = ink(0x3d3832);
    middle_x = view.eye.dot(across);
    middle_y = view.eye.dot(up);
    base = back.sub(across.scale(middle_x)).sub(up.scale(middle_y));
    first = int(math.floor((middle_x - wide) / step));
    last = int(math.ceil((middle_x + wide) / step));
    for i in range(first, last + 1) {
        at = float(i) * step;
        wire_line(
            base.add(across.scale(at)).add(up.scale(middle_y - tall)),
            base.add(across.scale(at)).add(up.scale(middle_y + tall)),
            strong if i % 4 == 0 else faint,
        );
    }
    first = int(math.floor((middle_y - tall) / step));
    last = int(math.ceil((middle_y + tall) / step));
    for i in range(first, last + 1) {
        at = float(i) * step;
        wire_line(
            base.add(up.scale(at)).add(across.scale(middle_x - wide)),
            base.add(up.scale(at)).add(across.scale(middle_x + wide)),
            strong if i % 4 == 0 else faint,
        );
    }
}

impl Studio.draw_scene(view: SceneView) {
    scene = self.scene;
    if scene is None {
        return;
    }
    _pen.hold(view, self.main.fov, self.line_width);
    if self.assets_shown {
        drawer = self.shader_drawer;
        shown_now = self.model_now;
        if drawer is not None and shown_now is not None and shown_now.name.startswith("shader:") {
            rlDrawRenderBatchActive();
            drawer.draw_immediate(
                Vec3(), 0.0, 0, 0, 0.0, view.eye, time.time() - _shader_clock.began
            );
            rlDrawRenderBatchActive();
            return;
        }
        filled = self.model_doc is not None and self.model_shade != "wire";
        if filled {
            self.draw_model_faces();
            rlDrawRenderBatchActive();
        }
        if not (filled and self.model_shade == "textured") {
            for pair in self.model_edges {
                wire_line(pair[0], pair[1], ink(0x1b1916, 120) if filled else ink(0xe6dfd4));
            }
        }
        self.draw_model_ticks();
        self.draw_model_marks();
        self.draw_model_handles();
        return;
    }
    self.lens_now = self.lens_of(view);
    seeing = self.lens_now;
    if view.span > 0.0 and self.grid_shown and (seeing is None or not seeing.oblique()) {
        self.draw_grid(view);
    }
    self.bare_now = view.bare;
    chosen: list[Shape] = [];
    for shape in self.shapes {
        if scene.is_selected(shape.item) {
            chosen.append(shape);
        } else {
            veil = self.veiled(shape.low, shape.high);
            if veil < 2 {
                wire_box(shape.low, shape.high, shape.tone.faded(200 if veil == 0 else 45));
            }
        }
    }
    self.draw_entity_skins(scene);
    if self.overdraw and view.span <= 0.0 {
        self.overdraw_faces = self.draw_overdraw(view);
    }
    rlDrawRenderBatchActive();
    rlDisableDepthTest();
    if self.resizing
        and self.resize_side >= 910
        and (self.resize_side < 940 or (self.resize_side >= 950 and self.resize_side <= 958))
    {
        self.draw_transform_preview(scene);
    }
    self.draw_paths();
    self.draw_camps();
    self.draw_patch_preview(scene);
    for tool in self.tools {
        tool.draw_through(self.host(), scene);
    }
    self.draw_nav();
    self.draw_entity_models(scene);
    for shape in chosen {
        if self.moving {
            wire_box(shape.low.add(self.move_by), shape.high.add(self.move_by), ink(0xff7a18));
        }
        wire_box(shape.low, shape.high, ink(0xffffff));
        self.draw_marks(shape);
        target = shape.item.fields.get("target", "");
        name = shape.item.fields.get("targetname", "");
        for other in self.shapes {
            if other.item is shape.item {
                continue;
            }
            if target and other.item.fields.get("targetname", "") == target {
                wire_line(shape.center(), other.center(), ink(0x4cc38a));
                wire_box(other.low, other.high, ink(0x4cc38a));
            }
            if name and other.item.fields.get("target", "") == name {
                wire_line(other.center(), shape.center(), ink(0xf5d90a));
                wire_box(other.low, other.high, ink(0xf5d90a));
            }
            doomed = shape.item.fields.get("killtarget", "");
            if doomed and other.item.fields.get("targetname", "") == doomed {
                wire_line(shape.center(), other.center(), ink(0xe5484d));
                wire_box(other.low, other.high, ink(0xe5484d));
            }
        }
    }
    hovered = self.hover;
    if hovered is not None and not scene.is_selected(hovered) {
        for shape in self.shapes {
            if shape.item is hovered {
                wire_box(shape.low, shape.high, shape.tone);
            }
        }
    }
    ring = self.sculpt_at;
    if ring is not None and not self.rect_brush {
        for i in range(24) {
            first = 2.0 * math.pi * float(i) / 24.0;
            second = 2.0 * math.pi * float(i + 1) / 24.0;
            wire_line(
                Vec3(
                    x=ring.x + self.brush_radius * math.cos(first),
                    y=ring.y + self.brush_radius * math.sin(first),
                    z=ring.z + 2.0,
                ),
                Vec3(
                    x=ring.x + self.brush_radius * math.cos(second),
                    y=ring.y + self.brush_radius * math.sin(second),
                    z=ring.z + 2.0,
                ),
                ink(0xff7a18),
            );
        }
    }
    self.draw_rect_brush();
    for i in range(1, len(self.leak)) {
        wire_line(self.leak[i - 1], self.leak[i], ink(0xe5484d));
    }
    self.draw_cells(scene);
    self.draw_portals(scene);
    self.draw_plot(scene);
    self.draw_depth_lines(view);
    rlDrawRenderBatchActive();
    rlEnableDepthTest();
    self.draw_solids(scene);
}

impl Studio.draw(width: int, height: int) {
    stage = self.stage;
    scene = self.scene;
    if stage is None or scene is None {
        return;
    }
    stage.paint();
    self.draw_skin_marks();
    self.draw_patch_box();
    if self.over_layers(stage) > 0 {
        self.canvas.unclip();
        return;
    }
    watched = self.port_now;
    floating = [layer for layer in stage.layers() if isinstance(layer, Floater)];
    covered = [layer.area for layer in floating];
    for index in range(self.showing()) {
        self.watch(index);
        for piece in rects_outside(self.view_area(), covered) {
            self.over_piece = piece;
            self.draw_over_view(scene, self.ports[index].title if self.layout != 1 else "");
        }
    }
    self.over_piece = Rect();
    for index in range(4, len(self.ports)) {
        self.watch(index);
        casing = self.ports[index].window;
        above: list[Rect] = [];
        reached = False;
        for layer in floating {
            if layer is casing {
                reached = True;
            } elif reached {
                above.append(layer.area);
            }
        }
        for piece in rects_outside(self.view_area(), above) {
            self.over_piece = piece;
            self.draw_over_view(scene, "");
        }
    }
    self.over_piece = Rect();
    self.watch(watched);
    self.canvas.unclip();
    self.draw_log_panel();
}

impl Studio.draw_over_view(scene: Scene, title: str) {
    area = self.view_area();
    canvas = self.canvas;
    canvas.clip(area.within(self.over_piece) if self.over_piece.w > 0 else area);
    self.draw_view_extras(scene, area);
    if title {
        canvas.text(title, area.x + 8, area.y + 6, canvas.theme.dim, canvas.theme.small);
    }
    for shape in self.shapes {
        picked = scene.is_selected(shape.item);
        if not picked and shape.item is not self.hover {
            continue;
        }
        top = Vec3(x=shape.center().x, y=shape.center().y, z=shape.high.z);
        at = self.camera.project(area, top);
        if at is None {
            continue;
        }
        words = shape.item.title();
        wide = canvas.text_width(words, canvas.theme.small) + 8;
        tag = Rect(x=at[0] - wide // 2, y=at[1] - 20, w=wide, h=16);
        canvas.fill(tag, canvas.theme.header.faded(210));
        canvas.label(
            words, tag, canvas.theme.text if picked else canvas.theme.dim, 0, 0, canvas.theme.small
        );
    }
    self.draw_handles(scene, area);
    self.draw_depth_knobs(area);
    stage = self.stage;
    if self.lining and stage is not None and self.port_now == self.box_port {
        if self.mode == "clip" {
            canvas.line(
                self.press_x, self.press_y, stage.input.x, stage.input.y, canvas.theme.accent
            );
        } else {
            drawn = Rect(
                x=min(self.press_x, stage.input.x),
                y=min(self.press_y, stage.input.y),
                w=abs(stage.input.x - self.press_x),
                h=abs(stage.input.y - self.press_y),
            );
            canvas.outline(drawn, canvas.theme.accent);
        }
    }
    if self.lassoing and self.port_now == self.box_port and len(self.lasso) >= 4 {
        turns = len(self.lasso) // 2;
        for turn in range(turns) {
            onward = (turn + 1) % turns;
            canvas.line(
                self.lasso[turn * 2],
                self.lasso[turn * 2 + 1],
                self.lasso[onward * 2],
                self.lasso[onward * 2 + 1],
                canvas.theme.accent if onward != 0 else canvas.theme.accent.faded(110),
            );
        }
    }
    if self.boxing and stage is not None and self.port_now == self.box_port {
        x0 = min(self.press_x, stage.input.x);
        y0 = min(self.press_y, stage.input.y);
        band = Rect(
            x=x0, y=y0, w=abs(stage.input.x - self.press_x), h=abs(stage.input.y - self.press_y)
        );
        if band.w + band.h > 6 {
            canvas.fill(band, canvas.theme.accent.faded(40));
            canvas.outline(band, canvas.theme.accent);
        }
    }
}

impl Studio.tex_turns -> bool {
    return self.tex_lock and not self.tex_axis;
}

impl Studio.command(args: list[str]) {
    app = self.app;
    if app is None or not args {
        return;
    }
    name = args[0];
    if name == "edit" {
        if self.active {
            self.leave();
        } elif self.playing {
            self.stop();
        } else {
            self.enter();
        }
        return;
    }
    if name == "ed_stop" {
        if self.playing {
            self.stop();
        }
        return;
    }
    if name == "ed_pause" or name == "ed_tick" or name == "ed_played" or name == "ed_fire" {
        self.play_command(args);
        return;
    }
    if name == "ed_break" or name == "ed_trace" or name == "ed_fired" or name == "ed_live" {
        self.live_command(args);
        return;
    }
    if name == "ed_exec" {
        if len(args) > 1 and os.path.isfile(args[1]) {
            with open(args[1], "r") as file {
                app.shell.insert_text(file.read());
            }
        } else {
            self.say("ed_exec: no such file");
        }
        return;
    }
    if name.startswith("ui_") {
        self.script(args);
        return;
    }
    if name == "ed_scene" {
        self.new_scene(args[1] if len(args) > 1 else "untitled");
        return;
    }
    if name == "ed_open" {
        if len(args) > 1 {
            self.open_map(args[1]);
        } else {
            self.say("ed_open <file.map>");
        }
        return;
    }
    scene = self.scene;
    if scene is not None and scene.picks != self.nest_picks {
        scene.pick_nested();
        self.nest_picks = scene.picks;
    }
    if not self.active or scene is None {
        self.say(name + ": the studio is not open (edit opens it)");
        return;
    }
    if name == "ed_play" {
        self.play(len(args) > 1 and args[1] == "here", len(args) > 1 and args[1] == "selection");
    } elif name == "ed_select" {
        self.select(scene, args);
    } elif name == "ed_fold" {
        if len(args) > 1 {
            group = args[1][6:] if args[1].startswith("class:") else args[1];
            self.opened[group] = not self.opened.get(group, False);
            self.folds += 1;
            self.materials_changed += 1;
        }
    } elif name == "ed_filter" {
        self.filter = args[1] if len(args) > 1 else "";
    } elif name == "ed_focus" {
        self.focus(scene, args);
    } elif name == "ed_set" {
        if len(args) > 2 {
            reason = scene.refuses(args[1], args[2]);
            if reason {
                self.say(reason);
                self.seen_revision = -1;
            } else {
                scene.set_field(args[1], args[2]);
            }
        }
    } elif name == "ed_unset" {
        if len(args) > 1 and not scene.unset_field(args[1]) {
            self.say("Cannot remove " + args[1]);
        }
    } elif name == "ed_add" {
        ui = self.ui;
        if ui is not None {
            new_key = ui.new_key;
            new_value = ui.new_value;
            if new_key is not None and new_value is not None and new_key.text_now().strip() {
                reason = scene.refuses(new_key.text_now().strip(), new_value.text_now());
                if reason {
                    self.say(reason);
                } else {
                    scene.set_field(new_key.text_now().strip(), new_value.text_now());
                }
            }
        }
    } elif name == "ed_new" {
        self.create(scene, args);
    } elif name == "ed_delete" {
        if not scene.remove_selection() {
            self.say("Nothing to delete");
        }
    } elif name == "ed_duplicate" {
        if not scene.clone_selection(Vec3(x=32.0)) {
            self.say("Nothing to duplicate (brush entities cannot be copied)");
        }
    } elif name == "ed_move" {
        if len(args) > 3 {
            scene.shift_selection(
                self.snap_delta(scene, Vec3(x=float(args[1]), y=float(args[2]), z=float(args[3]))),
                self.tex_lock,
            );
        }
    } elif name == "ed_undo" {
        label = scene.undo();
        self.say("Undid " + label if label else "Nothing to undo");
    } elif name == "ed_redo" {
        label = scene.redo();
        self.say("Redid " + label if label else "Nothing to redo");
    } elif name == "ed_save" {
        if len(args) > 1 and args[1] == "all" {
            count = self.save_all();
            self.say(
                "Saved " + str(count) + " documents" if count else "Nothing open has been edited"
            );
        } else {
            self.save();
        }
    } elif name == "ed_revert" {
        self.revert();
    } elif name == "ed_cam" {
        if len(args) > 3 {
            self.main.eye = Vec3(x=float(args[1]), y=float(args[2]), z=float(args[3]));
        }
        if len(args) > 5 {
            self.main.yaw = math.radians(float(args[4]));
            self.main.pitch = math.radians(float(args[5]));
        }
    } elif name == "ed_layout"
        and len(args) > 1
        and args[1] in ["save", "load", "drop", "list", "keep"]
    {
        self.layouts_command(scene, args);
    } elif name == "ed_layout" {
        self.logic_shown = len(args) > 1 and args[1] == "logic";
        self.assets_shown = len(args) > 1 and args[1] == "assets";
        if self.logic_shown or self.assets_shown {
            self.arrange_views(self.layout);
        } else {
            wanted_layout = args[1] if len(args) > 1 else "1";
            self.arrange_views(
                5
                    if wanted_layout == "4b"
                    else (int(wanted_layout) if wanted_layout in ["2", "3", "4"] else 1),
            );
            self.keep_settings();
        }
    } elif name == "ed_dump" {
        if len(args) > 1 {
            print("STEP " + args[1]);
        }
        self.dump(scene);
    } elif not self.plugin_command(scene, args)
        and not self.weights_command(scene, args)
        and not self.looks_command(scene, args)
        and not self.tabs_command(scene, args)
        and not self.help_command(scene, args)
        and not self.layouts_command(scene, args)
        and not self.uses_command(scene, args)
        and not self.marked_command(scene, args)
        and not self.treedrop_command(scene, args)
        and not self.logpanel_command(scene, args)
        and not self.overlay_command(scene, args)
        and not self.q3map_command(scene, args)
        and not self.snapto_command(scene, args)
        and not self.prune_command(scene, args)
        and not self.rows_command(scene, args)
        and not self.finding_command(scene, args)
        and not self.archive_command(scene, args)
        and not self.modelview_command(scene, args)
        and not self.patch_box_command(scene, args)
        and not self.shader_box_command(scene, args)
        and not self.docset_command(scene, args)
        and not self.playview_command(scene, args)
        and not self.links_command(scene, args)
        and not self.prefab_change(scene, args)
        and not self.scene_command(scene, args)
        and not self.tool_command(scene, args)
        and not self.library_command(scene, args)
        and not self.class_command(scene, args)
        and not self.build_command(scene, args)
        and not self.asset_command(scene, args)
        and not self.shell_command(scene, args)
        and not self.touchup_command(scene, args)
        and not self.terrain_command(scene, args)
        and not self.patch_command(scene, args)
        and not self.transform_command(scene, args)
        and not self.linear_command(scene, args)
        and not self.lay_command(scene, args)
        and not self.selection_command(scene, args)
        and not self.face_command(scene, args)
        and not self.view_command(scene, args)
        and not self.group_command(scene, args)
        and not self.build_mode_command(scene, args)
        and not self.step_command(scene, args)
        and not self.project_command(scene, args)
        and not self.outside_command(scene, args)
        and not self.depth_command(scene, args)
        and not self.sweep_command(scene, args)
        and not self.model_command(scene, args)
        and not self.skin_command(scene, args)
        and not self.bone_command(scene, args)
        and not self.figure_command(scene, args)
        and not self.district_command(scene, args)
        and not self.window_command(scene, args)
        and not self.nav_command(scene, args)
        and not self.restrict_command(scene, args)
        and not self.integral_command(scene, args)
        and not self.games_command(scene, args)
        and not self.script_command(scene, args)
        and not self.texlink_command(scene, args)
        and not self.toolpanel_command(args)
        and not self.shader_command(scene, args)
        and not self.sound_command(scene, args)
        and not self.preview_command(scene, args)
        and not self.entity_command(scene, args)
        and not self.doc_command(scene, args)
        and not self.settings_command(scene, args)
    {
        self.utility_command(scene, args);
    }
}

impl Studio.select(scene: Scene, args: list[str]) {
    add = len(args) > 2 and args[2] == "add";
    if len(args) < 2 {
        scene.select(None);
        return;
    }
    if self.select_wide(scene, args) or self.select_more(scene, args) {
        return;
    }
    if args[1].startswith("solid:") and args[1][6:].isdigit() {
        brush = scene.find_solid(int(args[1][6:]));
        if brush is not None {
            scene.select_solid(brush, add=add);
        } else {
            self.say("ed_select: no brush " + args[1][6:]);
        }
        return;
    }
    if args[1] == "class:brushes" {
        if not add {
            scene.clear_selection();
        }
        for brush in scene.solids() {
            if not scene.is_solid_selected(brush) {
                scene.select_solid(brush, add=True);
            }
        }
        return;
    }
    if args[1].startswith("class:") {
        wanted = args[1][6:];
        if not add {
            scene.clear_selection();
        }
        for item in scene.items() {
            if item.classname() == wanted and not scene.is_selected(item) {
                scene.select(item, add=True);
            }
        }
        return;
    }
    if args[1].isdigit() {
        found = scene.find(int(args[1]));
        if found is not None {
            scene.select(found, add=add);
            return;
        }
    }
    self.say("ed_select: no entity " + args[1]);
}

impl Studio.focus(scene: Scene, args: list[str]) {
    wanted: list[Item] = scene.selection();
    everything = len(args) > 1 and args[1] == "all";
    if len(args) > 1 and args[1].isdigit() {
        found = scene.find(int(args[1]));
        if found is not None {
            wanted = [found];
            if not scene.is_selected(found) {
                scene.select(found);
            }
        }
    }
    low = Vec3(x=1000000.0, y=1000000.0, z=1000000.0);
    high = Vec3(x=-1000000.0, y=-1000000.0, z=-1000000.0);
    seen = 0;
    for shape in self.shapes {
        if everything or shape.item in wanted {
            low = Vec3(
                x=min(low.x, shape.low.x), y=min(low.y, shape.low.y), z=min(low.z, shape.low.z)
            );
            high = Vec3(
                x=max(high.x, shape.high.x),
                y=max(high.y, shape.high.y),
                z=max(high.z, shape.high.z),
            );
            seen += 1;
        }
    }
    for look in self.looks {
        if everything or scene.is_solid_selected(look.solid) {
            low = Vec3(
                x=min(low.x, look.low.x), y=min(low.y, look.low.y), z=min(low.z, look.low.z)
            );
            high = Vec3(
                x=max(high.x, look.high.x), y=max(high.y, look.high.y), z=max(high.z, look.high.z)
            );
            seen += 1;
        }
    }
    if seen == 0 {
        self.say("Nothing to look at");
        return;
    }
    for port in self.ports {
        port.camera.frame(low.add(high).scale(0.5), high.sub(low).length() * 0.5);
    }
}

impl Studio.create(scene: Scene, args: list[str]) {
    app = self.app;
    ui = self.ui;
    if app is None or ui is None {
        return;
    }
    classname = args[1].strip() if len(args) > 1 else ui.new_class.text_now().strip();
    if not classname {
        self.say("Type a classname first");
        return;
    }
    eye = self.main.eye;
    ahead = self.main.forward();
    trace = app.level.collision.trace_point(eye, eye.add(ahead.scale(192.0)));
    at = eye.add(ahead.scale(max(32.0, 192.0 * trace.fraction - 24.0)));
    made = scene.create(
        classname, Vec3(x=float(round(at.x)), y=float(round(at.y)), z=float(round(at.z)))
    );
    carried = self.game_for(scene, classname);
    if carried {
        made.fields["asset_game"] = carried;
        scene.revision += 1;
    }
    self.say("Added " + classname + (" (" + carried + "'s)" if carried else ""));
}

impl Studio.dump(scene: Scene) {
    eye = self.main.eye;
    lines = [
        "studio: "
            + scene.game
            + "/"
            + scene.name
            + " entities="
            + str(len(scene.items()))
            + " dirty="
            + ("1" if scene.dirty else "0")
            + " undo="
            + str(len(scene.journal.done))
            + " redo="
            + str(len(scene.journal.undone)),
        "studio: camera " + str(int(eye.x)) + " " + str(int(eye.y)) + " " + str(int(eye.z)),
        "studio: view "
            + str(self.view_area().x)
            + " "
            + str(self.view_area().y)
            + " "
            + str(self.view_area().w)
            + " "
            + str(self.view_area().h)
            + " of "
            + str(self.showing()),
        "studio: views layout="
            + ("4b" if self.layout == 5 else str(self.layout))
            + " span="
            + str(int(self.ports[1].camera.span) if len(self.ports) > 1 else 0)
            + " ruler="
            + ("1" if self.ruler else "0")
            + " names="
            + ("1" if self.names else "0")
            + " backdrop="
            + (scene.world().fields.get("_backdrop_at", "none").replace(" ", ",")),
        "studio: tree rows=" + str(len(self.ui.tree.rows) if self.ui is not None else 0),
        "studio: sets="
            + (
                ",".join([
                    each + ":" + str(len(scene.set_items(each)) + len(scene.set_solids(each)))
                    for each in scene.set_names
                ])
                    if scene.set_names
                    else "none"
            ),
        "studio: handles="
            + self.gizmo
            + " anglesnap="
            + str(int(self.angle_snap))
            + " texlock="
            + ("axis" if self.tex_axis else ("1" if self.tex_lock else "0"))
            + " pivot="
            + (
                str(int(self.pivot_at.x))
                    + ","
                    + str(int(self.pivot_at.y))
                    + ","
                    + str(int(self.pivot_at.z))
                    if self.pivot_set
                    else "none"
            )
            + (" axes=" + self.gizmo_axes if self.gizmo_axes != "world" else "")
            + (" lock=" + "xyz"[self.axis_lock] if self.axis_lock >= 0 else ""),
    ];
    for item in scene.selection() {
        pairs = " ".join([key + "=" + value for (key, value) in item.fields.items()]);
        owned = len(scene.solids_of(item));
        lines.append(
            "studio: selected #"
                + str(item.serial)
                + " "
                + pairs
                + (" owns=" + str(owned) if owned else ""),
        );
    }
    if scene.solids() {
        lines.append(
            "studio: brushes="
                + str(len(scene.solids()))
                + " geometry="
                + str(scene.geometry)
                + " built="
                + str(self.built_geometry),
        );
    }
    if self.vis_cell == BAKE_BY_PLANES {
        done = self.vis_done;
        lines.append(
            "studio: bake planes leaves="
                + str(done.leaves)
                + " cells="
                + str(done.cells)
                + " portals="
                + str(done.portals)
                + " areas="
                + str(done.areas)
                + " buried="
                + str(done.buried)
                + " hidden="
                + str(done.hidden)
                + " capped="
                + ("1" if done.capped else "0")
                + " leaked="
                + ("1" if done.leaked else "0"),
        );
    } elif self.vis_cell > 0.0 {
        done = self.vis_done;
        lines.append(
            "studio: bake cell="
                + str(int(self.vis_cell))
                + " cells="
                + str(done.cells)
                + " hidden="
                + str(done.hidden)
                + " pairs="
                + str(done.pairs)
                + " capped="
                + ("1" if done.capped else "0"),
        );
    }
    if self.project is not None {
        lines.append(self.project_words());
    }
    if self.cells_shown {
        lines.append(
            "studio: cells from="
                + str(self.eye_cell(scene))
                + " sees="
                + str(self.cells_seen(scene))
                + " of="
                + str(self.vis_done.cells),
        );
    }
    if scene.solids() {
        lines.append(
            "studio: build from="
                + ("patch" if self.built_patched else ("copy" if self.built_reused else "new"))
                + " copies="
                + str(len(self.built_copies)),
        );
    }
    built_now = self.live;
    if scene.solids() and built_now is not None {
        lines.append("studio: made brushes=" + str(built_now.brushes));
    }
    for brush in scene.selected_solids() {
        box = brush.bounds();
        holder = scene.owner_of(brush);
        if box is not None {
            lines.append(
                "studio: brush #"
                    + str(brush.serial)
                    + " low="
                    + str(int(round(box[0].x)))
                    + ","
                    + str(int(round(box[0].y)))
                    + ","
                    + str(int(round(box[0].z)))
                    + " high="
                    + str(int(round(box[1].x)))
                    + ","
                    + str(int(round(box[1].y)))
                    + ","
                    + str(int(round(box[1].z)))
                    + " sides="
                    + str(len(brush.sides))
                    + " material="
                    + brush.sides[0].material
                    + " owner="
                    + (holder.classname() if holder is not None else ""),
            );
        }
    }
    for face in scene.faces() {
        side = face.solid.sides[face.side];
        lay = side.mapping;
        lines.append(
            "studio: face #"
                + str(face.solid.serial)
                + "/"
                + str(face.side)
                + " material="
                + side.material
                + " shift="
                + str(round(lay.s_shift, 2))
                + ","
                + str(round(lay.t_shift, 2))
                + " scale="
                + str(round(lay.s_scale, 3))
                + ","
                + str(round(lay.t_scale, 3))
                + " turn="
                + str(round(lay.rotation, 1))
                + (
                    " contents="
                        + str(side.contents)
                        + " flags="
                        + str(side.flags)
                        + " value="
                        + str(side.value)
                        if side.contents != 0 or side.flags != 0 or side.value != 0
                        else ""
                ),
        );
    }
    placed = scene.logic_nodes();
    arrows = 0;
    for slot in placed {
        arrows += len(scene.fires(slot.item));
    }
    lines.append(
        "studio: logic nodes="
            + str(len(placed))
            + " links="
            + str(arrows)
            + " shown="
            + ("1" if self.logic_shown else "0")
            + " leak="
            + str(len(self.leak)),
    );
    for item in scene.items() {
        shape_now = scene.terrain_grid(item);
        if shape_now is None {
            continue;
        }
        heights = heights_from(
            item.fields.get("_heights", ""), int(shape_now[0]), int(shape_now[1])
        );
        if heights is not None {
            lines.append(
                "studio: terrain #"
                    + str(item.serial)
                    + " "
                    + str(int(shape_now[0]))
                    + "x"
                    + str(int(shape_now[1]))
                    + " cell="
                    + str(int(shape_now[2]))
                    + " tallest="
                    + str(int(max(heights)))
                    + " raised="
                    + str(len([value for value in heights if value > 0.0])),
            );
        }
    }
    for item in scene.items() {
        control = scene.patch_control(item);
        bend = scene.patch_grid(item);
        if control is None or bend is None {
            continue;
        }
        lines.append(
            "studio: patch #"
                + str(item.serial)
                + " "
                + str(int(bend[0]))
                + "x"
                + str(int(bend[1]))
                + " top="
                + str(int(round(max([point.z for point in control]))))
                + " prisms="
                + str(len(scene.solids_of(item))),
        );
    }
    seen_model = self.model_now;
    if seen_model is not None {
        lines.append(
            "studio: model "
                + seen_model.game
                + ":"
                + seen_model.name
                + " surfaces="
                + str(len(seen_model.model.surfaces))
                + " frames="
                + str(seen_model.frames)
                + " triangles="
                + str(seen_model.triangles)
                + " frame="
                + str(self.model_frame)
                + " edges="
                + str(len(self.model_edges))
                + " yaw="
                + str(int(round(math.degrees(self.model_yaw))))
                + " playing="
                + ("1" if self.model_playing else "0"),
        );
    }
    if seen_model is not None
        and (
            self.model_rate != 10.0
            or self.model_last >= 0
            or self.model_smooth
            or not self.model_backs
            or self.model_ticks > 0.0
            or not self.model_loops
        )
    {
        lines.append(self.playview_words());
    }
    if self.model_marks != "cross"
        or self.model_shade != "wire"
        or self.model_about != "model"
        or self.model_lock
        or self.points_tinted
        or self.skin_pattern != "solid"
        or _model_split.four
        or self.model_float_box is not None
    {
        lines.append(self.modelview_words());
    }
    seen_asset = self.asset_now;
    if seen_asset is not None {
        lines.append(
            "studio: asset "
                + seen_asset.game
                + ":"
                + seen_asset.name
                + " kind="
                + seen_asset.kind
                + " size="
                + str(seen_asset.size)
                + " note="
                + seen_asset.note.replace(" ", "")
                + " lines="
                + str(len(seen_asset.lines))
                + " material="
                + seen_asset.material,
        );
    }
    if self.models_shown {
        lines.append(
            "studio: models shown=1 drawn="
                + str(self.models_drawn)
                + " skinned="
                + str(self.skins_drawn)
                + ("" if self.models_skinned else " skins=off"),
        );
    }
    for window_line in self.window_lines() {
        lines.append(window_line);
    }
    if self.nav_mesh is not None {
        lines.append(self.nav_words());
    }
    for tool in self.tools {
        for tool_line in tool.dump_lines(self.host(), scene) {
            lines.append(tool_line);
        }
    }
    if self.log_panel {
        lines.append(self.log_panel_words());
    }
    if self.split_x != 50
        or self.split_y != 50
        or self.sides_swapped
        or len(self.kept_layouts) > 0
    {
        lines.append(
            "studio: split x="
                + str(self.split_x)
                + " y="
                + str(self.split_y)
                + " sides="
                + ("swapped" if self.sides_swapped else "usual")
                + " kept="
                + ",".join(sorted(self.kept_layouts.keys())),
        );
    }
    if self.dock_tabs != "left" or self.dock_inspector != "right" {
        lines.append("studio: dock tabs=" + self.dock_tabs + " inspector=" + self.dock_inspector);
    }
    if self.theme_name != "dark"
        or not self.tools_shown
        or not self.status_shown
        or self.tools_below
        or self.shape_box is not None
    {
        lines.append(
            "studio: looks theme="
                + self.theme_name
                + " tools="
                + ("below" if self.tools_below else "above")
                + ("" if self.tools_shown else ",hidden")
                + " status="
                + ("shown" if self.status_shown else "hidden")
                + " shapebox="
                + (self.shape_kind if self.shape_box is not None else "shut"),
        );
    }
    if self.tabs_on {
        lines.append(
            "studio: tabs " + str(self.tabs_count()) + " " + self.tabs_words().replace(" ", "_")
        );
    }
    if self.rect_brush {
        lines.append("studio: rectbrush falloff=" + (self.rect_fall or "0"));
    }
    if self.marked_item >= 0 {
        lines.append("studio: marked #" + str(self.marked_item));
    }
    if self.pick_kind != "all" or len(self.kept_out_items) + len(self.kept_out_solids) > 0 {
        lines.append(
            "studio: picks="
                + self.pick_kind
                + " put_away="
                + str(len(self.kept_out_items) + len(self.kept_out_solids)),
        );
    }
    handles_line = self.lay_line(scene);
    if handles_line {
        lines.append(handles_line);
    }
    if self.model_doc is not None {
        lines.append(self.model_words());
        lines.append(self.skin_words());
        for bone_line in self.bone_lines() {
            lines.append(bone_line);
        }
    }
    if self.script_box is not None {
        lines.append(self.script_words());
    }
    if self.settings_box is not None {
        lines.append("studio: settings box subject=" + self.settings_subject);
    }
    if len(self.all_links()) > 0 or len(self.all_lists()) > 0 {
        both_lists = self.all_lists();
        lines.append(
            "studio: materials links="
                + ",".join(sorted(self.all_links().keys()))
                + " lists="
                + ",".join([
                    each + ":" + str(len(both_lists[each]))
                    for each in sorted(both_lists.keys())
                ]),
        );
    }
    if self.library_filter or self.library_previewed {
        lines.append(
            "studio: library find="
                + (self.library_filter or "-")
                + " preview="
                + (self.library_previewed or "-"),
        );
    }
    if len(self.user_inks) > 0 {
        lines.append(
            "studio: colours "
                + " ".join([
                    each + " " + self.user_inks[each]
                    for each in sorted(self.user_inks.keys())
                ]),
        );
    }
    if self.shader_file {
        lines.append(self.shader_words());
    }
    if scene.link_count() > 0 {
        lines.append("studio: links=" + str(scene.link_count()));
    }
    if scene.layers_off {
        lines.append("studio: layers off=" + ",".join(sorted(scene.layers_off)));
    }
    for words in self.depth_words() {
        lines.append(words);
    }
    if self.snap_to != "grid" {
        lines.append(
            "studio: snapto " + self.snap_to + " reach=" + str(int(round(self.snap_reach)))
        );
    }
    if self.patch_preview {
        lines.append(self.patch_preview_words(scene));
    }
    if len(self.models_parked) > 0 or len(self.shaders_parked) > 0 or len(self.textures_open) > 0 {
        lines.append(self.docset_words());
    }
    if self.overdraw {
        lines.append("studio: overdraw faces=" + str(self.overdraw_faces));
    }
    if self.show_triggers or self.show_unseen or self.line_width != 1 {
        lines.append(
            "studio: overlays triggers="
                + ("1" if self.show_triggers else "0")
                + " unseen="
                + ("1" if self.show_unseen else "0")
                + " width="
                + str(self.line_width),
        );
    }
    lit_level = self.live;
    if self.lit and lit_level is not None and lit_level.light_notes {
        lines.append("studio: light " + lit_level.light_notes);
    }
    lines.append(self.mouse_words());
    lines.append(
        "studio: mode="
            + self.mode
            + " material="
            + self.material
            + " wire="
            + ("1" if self.wire_axis else "0")
            + ("1" if self.wire_main else "0")
            + " lit="
            + str(self.lit_samples if self.lit else 0)
            + " grid="
            + str(int(self.grid))
            + " hidden="
            + str(scene.hidden_count())
            + " frozen="
            + ("1" if self.frozen else "0"),
    );
    app = self.app;
    for line in lines {
        print(line);
        if app is not None {
            app.shell.print(line);
        }
    }
}

impl Studio.script(args: list[str]) {
    app = self.app;
    if app is None {
        return;
    }
    name = args[0];
    numbers: list[int] = [];
    for word in args[1:] {
        if word.lstrip("-").isdigit() {
            numbers.append(int(word));
        }
    }
    if name == "ui_sync" {
        if self.active and (self.source.pending() > 0 or self.quiet < 3) {
            app.shell.insert_text("wait\nui_sync");
        }
        return;
    }
    if name == "ui_move" and len(numbers) >= 2 {
        self.source.script(UiStep(kind="move", x=numbers[0], y=numbers[1]));
    } elif name == "ui_click" and len(numbers) >= 2 {
        script_click(self.source, numbers[0], numbers[1], numbers[2] if len(numbers) > 2 else 0);
    } elif name == "ui_double" and len(numbers) >= 2 {
        script_click(self.source, numbers[0], numbers[1], 0, True);
    } elif name == "ui_drag" and len(numbers) >= 4 {
        script_drag(
            self.source,
            numbers[0],
            numbers[1],
            numbers[2],
            numbers[3],
            numbers[4] if len(numbers) > 4 else 0,
            numbers[5] if len(numbers) > 5 else 6,
        );
    } elif name == "ui_press" and len(numbers) >= 2 {
        self.source.script(UiStep(kind="move", x=numbers[0], y=numbers[1]));
        self.source.script(
            UiStep(
                kind="down",
                x=numbers[0],
                y=numbers[1],
                button=numbers[2] if len(numbers) > 2 else 0,
            ),
        );
    } elif name == "ui_release" and len(numbers) >= 2 {
        self.source.script(UiStep(kind="move", x=numbers[0], y=numbers[1]));
        self.source.script(
            UiStep(
                kind="up", x=numbers[0], y=numbers[1], button=numbers[2] if len(numbers) > 2 else 0
            ),
        );
    } elif name == "ui_wheel" and len(args) > 1 {
        self.source.script(UiStep(kind="wheel", amount=float(args[1])));
    } elif name == "ui_key" and len(args) > 1 {
        self.source.script(UiStep(kind="key", words=args[1]));
    } elif name == "ui_type" and len(args) > 1 {
        self.source.script(UiStep(kind="type", words=" ".join(args[1:])));
    } elif name == "ui_mod" and len(args) > 2 {
        self.source.script(UiStep(kind=args[1], button=1 if args[2] != "0" else 0));
    } elif name == "ui_idle" {
        for _ in range(numbers[0] if numbers else 1) {
            self.source.script(UiStep(kind="idle"));
        }
    }
    self.quiet = 0;
}

impl wire_color(color: Ink) -> Color {
    return Color(r=u8(color.r), g=u8(color.g), b=u8(color.b), a=u8(color.a));
}

impl WirePen.hold(view: SceneView, fov: float, width: int) {
    self.shifts = thick_shifts(width);
    self.eye = view.eye;
    self.ahead = forward_from(view.yaw, view.pitch);
    self.right = right_from(view.yaw);
    self.up = self.right.cross(self.ahead);
    self.tall = view.height;
    self.span = view.span;
    self.fov = fov;
}

impl wire_box(low: Vec3, high: Vec3, color: Ink) {
    if len(_pen.shifts) > 0 {
        xs = [low.x, high.x];
        ys = [low.y, high.y];
        zs = [low.z, high.z];
        for a in range(2) {
            for b in range(2) {
                wire_line(Vec3(x=low.x, y=ys[a], z=zs[b]), Vec3(x=high.x, y=ys[a], z=zs[b]), color);
                wire_line(Vec3(x=xs[a], y=low.y, z=zs[b]), Vec3(x=xs[a], y=high.y, z=zs[b]), color);
                wire_line(Vec3(x=xs[a], y=ys[b], z=low.z), Vec3(x=xs[a], y=ys[b], z=high.z), color);
            }
        }
        return;
    }
    DrawCubeWires(
        Vector3(
            x=f32((low.x + high.x) * 0.5),
            y=f32((low.y + high.y) * 0.5),
            z=f32((low.z + high.z) * 0.5),
        ),
        f32(high.x - low.x),
        f32(high.y - low.y),
        f32(high.z - low.z),
        wire_color(color),
    );
}

impl wire_line(start: Vec3, finish: Vec3, color: Ink) {
    tone = wire_color(color);
    DrawLine3D(
        Vector3(x=f32(start.x), y=f32(start.y), z=f32(start.z)),
        Vector3(x=f32(finish.x), y=f32(finish.y), z=f32(finish.z)),
        tone,
    );
    if len(_pen.shifts) == 0 {
        return;
    }
    over = line_across(start, finish, _pen.right, _pen.up);
    here_reach = pixel_reach(start.sub(_pen.eye).dot(_pen.ahead), _pen.tall, _pen.span, _pen.fov);
    there_reach = pixel_reach(finish.sub(_pen.eye).dot(_pen.ahead), _pen.tall, _pen.span, _pen.fov);
    for shift in _pen.shifts {
        first = start.add(over.scale(shift * here_reach));
        second = finish.add(over.scale(shift * there_reach));
        DrawLine3D(
            Vector3(x=f32(first.x), y=f32(first.y), z=f32(first.z)),
            Vector3(x=f32(second.x), y=f32(second.y), z=f32(second.z)),
            tone,
        );
    }
}

impl LightTask.share -> float {
    light = self.job;
    lit = light.share() if light is not None else 1.0;
    if self.cell <= 0.0 {
        return lit;
    }
    cut = self.cells;
    cells_share = cut.share() if cut is not None else 0.0;
    return (lit + cells_share) * 0.5 if light is not None else cells_share;
}

impl ui_model_area(ui: StudioUi | None) -> Rect {
    if ui is None or ui.model_view.parent() is None {
        return Rect();
    }
    whole = ui.model_view.area;
    if _model_split.four {
        return Rect(x=whole.x, y=whole.y, w=whole.w // 2 - 1, h=whole.h // 2 - 1);
    }
    return whole;
}

impl model_quarters(ui: StudioUi | None) -> list[tuple[str, Rect]] {
    if not _model_split.four or ui is None or ui.model_view.parent() is None {
        return [];
    }
    whole = ui.model_view.area;
    half_w = whole.w // 2;
    half_h = whole.h // 2;
    return [
        ("top", Rect(x=whole.x + half_w + 1, y=whole.y, w=whole.w - half_w - 1, h=half_h - 1)),
        ("front", Rect(x=whole.x, y=whole.y + half_h + 1, w=half_w - 1, h=whole.h - half_h - 1)),
        (
            "side",
            Rect(
                x=whole.x + half_w + 1,
                y=whole.y + half_h + 1,
                w=whole.w - half_w - 1,
                h=whole.h - half_h - 1,
            ),
        ),
    ];
}

impl scene_game(scene: Scene | None) -> str {
    return scene.game if scene is not None else "";
}

impl attach_studio(app: App) -> Studio {
    studio = Studio(app=app);
    app.workbench = studio;
    return studio;
}
