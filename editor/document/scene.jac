import math;

edge Holds: Scene --> Item {}

edge Owns: Item --> Solid {}

edge Selected: Scene --> Item | Solid {}

edge Fires: Item --> Item {
    has key: str = "target";
}

edge Within: Item --> Item {}

glob GROUP_ID_KEY: str = "_group_id",
     GROUP_IN_KEY: str = "_group_in";

edge Member: Scene --> Item | Solid {
    has name: str = "";
}

edge Linked: Solid --> Solid {
    has side: int = 0;
}

glob LINKS_KEY: str = "_links";
def planes_meet(first: Plane3, second: Plane3) -> bool;

edge Faced: Scene --> Solid {
    has side: int = -1;
}

node Item {
    has serial: int = 0,
        fields: dict[str, str] = {},
        held: bool = True,
        hidden: bool = False;

    def classname -> str;
    def origin -> Vec3 | None;
    def model -> int;
    def title -> str;
}

node Solid {
    has serial: int = 0,
        sides: list[Side] = [],
        held: bool = True,
        hidden: bool = False;
    def outlines -> list[list[Vec3]];
    def bounds -> list[Vec3] | None;
}

glob VIEW_KEY: str = "_view",
     LOCK_KEY: str = "_locked",
     SKIP_KEY: str = "_skip",
     TINT_KEY: str = "_tint";
def item_veil(item: Item) -> str;
def item_switched(item: Item, key: str) -> bool;

glob SET_PREFIX: str = "_set_";

glob LAYERS_KEY: str = "_layers_off";

glob PIVOT_KEY: str = "_center";
def side_loose(after: Side, before: Side) -> Side;
def side_moved(side: Side, delta: Vec3) -> Side;
def sides_enclose(sides: list[Side]) -> bool;
def read_vector(text: str) -> Vec3 | None;
def field_number(value: float) -> str;

def write_vector(value: Vec3) -> str;
def built_from(item: Item) -> bool;

obj Change {
    def undo abst;
    def redo abst;
    def reshapes -> bool abst;
}

obj FieldChange(Change) {
    has item: Item,
        key: str,
        before: str | None = None,
        after: str | None = None;

    def put(value: str | None);

    def undo;

    def redo;

    def reshapes -> bool;
}

obj HoldChange(Change) {
    has item: Item,
        held: bool;

    def undo;

    def redo;

    def reshapes -> bool;
}

obj SolidHold(Change) {
    has solid: Solid,
        held: bool;

    def undo;

    def redo;

    def reshapes -> bool;
}

obj SidesChange(Change) {
    has solid: Solid,
        before: list[Side],
        after: list[Side];

    def undo;

    def redo;

    def reshapes -> bool;
}

obj OwnChange(Change) {
    has solid: Solid,
        before: Item,
        after: Item;

    def hand(giver: Item, taker: Item);

    def undo;

    def redo;

    def reshapes -> bool;
}

obj Step {
    has label: str,
        changes: list[dyn Change] = [];

    def reshapes -> bool;
}

obj Journal {
    has done: list[Step] = [],
        undone: list[Step] = [],
        limit: int = 1000;
}

walker SetField {
    has key: str,
        value: str | None,
        step: Step;

    can start with Scene entry;

    can apply with Item entry;
}

walker Remove {
    has step: Step;

    can start with Scene entry;

    can apply with Item entry;

    can cut with Solid entry;
}

walker Shift {
    has delta: Vec3,
        step: Step,
        slid: list[Solid] = [],
        locked: bool = True;

    can start with Scene entry;

    can apply with Item entry;

    can slide with Solid entry;
}

walker Clone {
    has offset: Vec3,
        step: Step,
        scene: Scene | None = None,
        made: list[Item] = [],
        made_solids: list[Solid] = [],
        copied: list[Solid] = [];

    can start with Scene entry;

    can apply with Item entry;

    can copy_solid with Solid entry;
}

walker Paint {
    has material: str,
        step: Step,
        side: int = -1;

    can start with Scene entry;

    can paint with Solid entry;
}

walker Clip {
    has plane: Plane3,
        keep: str,
        step: Step,
        material: str = "",
        scene: Scene | None = None,
        made: list[Solid] = [];

    can start with Scene entry;

    can cut with Solid entry;
}

walker Turn {
    has pivot: Vec3,
        angle: float,
        step: Step,
        axis: int = 2,
        turned: list[Solid] = [],
        locked: bool = True;

    can start with Scene entry;

    can swing with Item entry;

    can spin with Solid entry;
}

obj FaceEdit {
    has how: str,
        s: float = 0.0,
        t: float = 0.0,
        material: str = "",
        sizes: dict[str, list[int]] = {},
        source: Side | None = None;
    def apply(side: Side, outline: list[Vec3]) -> Side;
}

walker Reface {
    has change: FaceEdit,
        step: Step,
        scene: Scene | None = None,
        seen: list[Solid] = [];

    can start with Scene entry;

    can descend with Item entry;

    can remap with Solid entry;
}

walker Stretch {
    has pivot: Vec3,
        factors: Vec3,
        step: Step,
        seen: list[Solid] = [],
        locked: bool = True;

    can start with Scene entry;

    can place with Item entry;

    can reshape with Solid entry;
}

walker Remap {
    has pivot: Vec3,
        change: Linear,
        step: Step,
        seen: list[Solid] = [],
        locked: bool = True;

    can start with Scene entry;

    can place with Item entry;

    can reshape with Solid entry;
}

walker Carve {
    has cutters: list[Solid],
        step: Step,
        lined: bool = False,
        scene: Scene | None = None,
        made: list[Solid] = [];

    can start with Scene entry;

    can descend with Item entry;

    can cut with Solid entry;
}

walker Hollow {
    has thickness: float,
        step: Step,
        scene: Scene | None = None,
        made: list[Solid] = [];

    can start with Scene entry;

    can shell with Solid entry;
}

obj Finding {
    has words: str,
        item: Item | None = None,
        solid: Solid | None = None,
        grave: bool = False;
}

walker Inspect {
    has findings: list[Finding] = [],
        names: list[str] = [],
        aims: list[tuple[Item, str, str]] = [],
        starts: int = 0,
        worlds: int = 0;

    can start with Scene entry;

    can look with Item entry;

    can measure with Solid entry;
}

walker Reach {
    has seen: list[Item] = [];

    can follow with Item entry;
}

walker Wake {
    has woken: list[Item] = [];

    can follow with Item entry;
}

obj LogicNode {
    has item: Item,
        column: int = 0,
        row: int = 0;
}

walker Nested {
    has top: Item | None = None,
        found: list[Item] = [];

    can gather with Item entry;
}

walker FindSolid {
    has serial: int,
        found: Solid | None = None;

    can start with Scene entry;

    can descend with Item entry;

    can check with Solid entry;
}

walker FindItem {
    has serial: int,
        found: Item | None = None;

    can start with Scene entry;

    can check with Item entry;
}

obj FacePick {
    has solid: Solid,
        side: int;
}

node Scene {
    has game: str = "",
        name: str = "",
        path: str = "",
        revision: int = 0,
        geometry: int = 0,
        picks: int = 0,
        dirty: bool = False,
        linked: int = -1,
        next_serial: int = 0,
        journal: Journal = Journal(),
        set_names: list[str] = [],
        layers_off: list[str] = [];
    def items -> list[Item];

    def selection -> list[Item];
    def selected_solids -> list[Solid];
    def solids_of(item: Item) -> list[Solid];
    def solids -> list[Solid];
    def owner_of(solid: Solid) -> Item | None;
    def world -> Item;

    def find_solid(serial: int) -> Solid | None;
    def add_solid(owner: Item, sides: list[Side]) -> Solid;
    def create_solid(sides: list[Side], owner: Item | None = None) -> Solid | None;

    def is_solid_selected(solid: Solid) -> bool;
    def faces -> list[FacePick];
    def face_sides(solid: Solid) -> list[int];
    def is_face_selected(solid: Solid, index: int) -> bool;
    def select_face(solid: Solid, index: int, add: bool = False);
    def clear_faces;
    def reface(change: FaceEdit, label: str) -> bool;
    def select_all(kind: str = "") -> int;
    def invert_selection -> int;
    def select_material(material: str) -> int;
    def stretch_selection(
        factors: Vec3,
        grid: float = 8.0,
        label: str = "Stretch",
        about: Vec3 | None = None,
        locked: bool = True,
    ) -> bool;
    def remap_selection(
        change: Linear,
        about: Vec3 | None = None,
        label: str = "Shear",
        grid: float = 8.0,
        locked: bool = True,
    ) -> bool;
    def drop_faces -> int;
    def flip_faces -> int;
    def build_on_faces(shape: str, size: float, thickness: float = 16.0) -> int;
    def remake_patch(
        item: Item,
        points: list[Vec3],
        width: int,
        height: int,
        steps: int = 0,
        thickness: float = 0.0,
        label: str = "Patch",
    ) -> bool;
    def grow_patch(item: Item, way: str, more: bool = True) -> bool;
    def patch_places(item: Item) -> list[float];
    def set_patch_places(item: Item, places: list[float], label: str = "Lay material") -> bool;
    def patch_lies(item: Item) -> list[float];
    def lift_terrain(
        item: Item, low: Vec3, high: Vec3, amount: float, falloff: float = 0.0
    ) -> bool;
    def set_pattern(item: Item, pattern: str) -> bool;
    def paint_terrain(item: Item, x: float, y: float, radius: float, material: str) -> int;
    def terrain_origin(item: Item) -> Vec3;
    def touch_terrain(item: Item, x: float, y: float, amount: float, variance: float = 0.0) -> int;
    def lift_cells(item: Item, cells: list[int], amount: float) -> bool;
    def move_terrain(item: Item, part: str, amount: float) -> bool;
    def rebuild_item(
        item: Item, brushes: list[list[Side]], fields: dict[str, str | None], label: str
    ) -> bool;
    def caulk_selection(material: str = "caulk") -> int;
    def paint_face(solid: Solid, index: int, material: str) -> bool;
    def glue_face(plane: Plane3) -> bool;
    def step_face(pace: int = 1) -> bool;
    def flag_sides(key: str, bits: int, how: str = "set") -> int;
    def spawn_excluded(mode: str) -> list[Item];
    def spawn_preview(mode: str, before: list[Item]) -> list[Item];
    def replace_values(key: str, old: str, fresh: str, everywhere: bool = False) -> int;
    def audit -> list[Finding];
    def waits(item: Item) -> bool;
    def woken -> list[Item];
    def softlocks -> list[Finding];
    def groups -> list[Item];
    def built_map(play: bool) -> list[MapItem];
    def filtered(play: bool) -> bool;
    def keep_set(name: str) -> int;
    def set_items(name: str) -> list[Item];
    def set_solids(name: str) -> list[Solid];
    def pick_set(name: str, add: bool = False) -> int;
    def drop_set(name: str) -> bool;
    def layer_shown(name: str) -> bool;
    def show_layer(name: str, shown: bool) -> int;
    def only_layer(name: str) -> int;
    def set_words(name: str) -> str;
    def restore_set(name: str, words: str, placed: list[Item]);
    def select_kin(how: str) -> int;
    def select_numbered(entity: int, brush: int = -1) -> bool;
    def swap_selection -> bool;
    def selection_pivot -> Vec3 | None;
    def selection_hub(grid: float = 8.0) -> Vec3 | None;
    def set_pivot(at: Vec3 | None) -> bool;
    def inflate_selection(amount: float) -> int;
    def carve_selection(lined: bool = False) -> int;
    def intersect_selection -> bool;
    def hollow_selection(thickness: float) -> bool;
    def merge_selection -> bool;
    def move_corners(solid: Solid, spots: list[Vec3], delta: Vec3) -> bool;
    def move_corners_shared(solid: Solid, spots: list[Vec3], delta: Vec3) -> int;
    def problems -> list[Finding];
    def make_terrain(
        origin: Vec3, cols: int, rows: int, cell: float, material: str = "", base: float = 16.0
    ) -> Item | None;
    def terrain_grid(item: Item) -> list[float] | None;
    def set_heights(item: Item, heights: list[float], label: str = "Sculpt") -> bool;
    def sculpt_terrain(
        item: Item, x: float, y: float, radius: float, amount: float, how: str = "raise"
    ) -> bool;
    def replace_material(old: str, fresh: str, everywhere: bool = False) -> int;
    def snap_selection(size: float = 8.0, whole: bool = False) -> int;
    def off_grid(size: float = 8.0) -> int;
    def align_selection(axis: int, how: str = "low", goal: float | None = None) -> bool;
    def set_mark(name: str, axis: int, how: str = "low") -> float | None;
    def pick_all_faces -> int;
    def invert_faces -> int;
    def extend_faces -> int;
    def adjoin_faces -> int;
    def beside_faces -> int;
    def wrap_round(solid: Solid, side: int) -> int;
    def prune_sides(everywhere: bool = False) -> list[int];
    def glue_selection(plane: Plane3) -> bool;
    def statistics -> list[str];
    def make_patch(
        points: list[Vec3],
        width: int,
        height: int,
        material: str = "",
        steps: int = 4,
        thickness: float = 8.0,
    ) -> Item | None;
    def patch_grid(item: Item) -> list[float] | None;
    def patch_control(item: Item) -> list[Vec3] | None;
    def set_patch(item: Item, points: list[Vec3], label: str = "Bend") -> bool;
    def move_patch_point(item: Item, index: int, delta: Vec3) -> bool;
    def hide_selection -> int;
    def hide_others -> int;
    def show_all -> int;
    def hidden_count -> int;
    def shown_map -> list[MapItem];
    def select_field(key: str, value: str) -> int;
    def set_fields(pairs: dict[str, str | None], label: str = "Set fields") -> bool;
    def add_brushes(owner: Item, brushes: list[list[Side]], label: str = "Add brushes") -> bool;
    def flag_selection(bit: int, on: bool) -> bool;
    def bump_selection(key: str, delta: float, wrap: float = 0.0, fill: bool = False) -> bool;
    def select_named(name: str) -> int;
    def relink;
    def nested_in(item: Item) -> Item | None;
    def nested(item: Item) -> list[Item];
    def all_nested(item: Item) -> list[Item];
    def fresh_group_id -> str;
    def nest(children: list[Item], holder: Item | None) -> bool;
    def tops(items: list[Item]) -> list[Item];
    def pick_nested -> int;
    def regroup(made: list[Item]);
    def set_field_of(item: Item, key: str, value: str | None, label: str = "Set field") -> bool;
    def links;
    def fires(item: Item) -> list[Item];
    def fired_by(item: Item) -> list[Item];
    def reach(item: Item) -> list[Item];
    def fresh_name(stem: str = "t") -> str;
    def link(source: Item, dest: Item) -> bool;
    def unlink(source: Item, dest: Item | None = None) -> bool;
    def logic_nodes -> list[LogicNode];
    def loops -> list[Item];
    def selection_map -> list[MapItem];
    def insert_map(
        found: list[MapItem], offset: Vec3, label: str = "Paste", group: str = ""
    ) -> bool;
    def group_selection(name: str) -> Item | None;
    def select_solid(solid: Solid | None, add: bool = False);
    def reshape(solid: Solid, sides: list[Side], label: str = "Reshape") -> bool;
    def push_side(solid: Solid, index: int, distance: float) -> bool;
    def side_in(solid: Solid, plane: Plane3) -> int;
    def linked_sides(solid: Solid, index: int) -> list[FacePick];
    def share_linked(step: Step, change: FaceEdit | None, material: str = "");
    def link_sides(first: Solid, index: int, second: Solid, other: int) -> bool;
    def unlink_side(solid: Solid, index: int) -> int;
    def link_faces -> int;
    def link_coplanar(solids: list[Solid]) -> int;
    def link_count -> int;
    def links_words -> str;
    def restore_links(words: str, placed: list[Item]);
    def miter_selection -> bool;
    def merge_corners(solid: Solid, first: Vec3, second: Vec3) -> bool;
    def clip_selection(plane: Plane3, keep: str = "both", material: str = "") -> bool;
    def selection_middle -> Vec3 | None;
    def turn_selection(
        degrees: float,
        grid: float = 8.0,
        axis: int = 2,
        about: Vec3 | None = None,
        locked: bool = True,
    ) -> bool;
    def tie_selection(classname: str) -> Item | None;
    def hand_selection(taker: Item) -> int;
    def paint_selection(material: str, side: int = -1) -> bool;

    def find(serial: int) -> Item | None;
    def add_item(fields: dict[str, str]) -> Item;

    def is_selected(item: Item) -> bool;
    def select(item: Item | None, add: bool = False);

    def clear_selection;
    def commit(step: Step) -> bool;

    def changed;
    def refuses(key: str, value: str) -> str;
    def set_field(key: str, value: str) -> bool;

    def unset_field(key: str) -> bool;

    def remove_selection -> bool;

    def shift_selection(delta: Vec3, locked: bool = True) -> bool;
    def clone_selection(offset: Vec3) -> bool;
    def create(classname: str, at: Vec3 | None = None) -> Item;
    def undo -> str;

    def redo -> str;
    def entities -> list[MapEntity];
    def text -> str;
}

def scene_map(scene: Scene) -> list[MapItem];
def scene_from_map(game: str, name: str, found: MapFile) -> Scene;
def scene_of(game: str, name: str, entities: list[MapEntity]) -> Scene;
