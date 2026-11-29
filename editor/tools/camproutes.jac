def:priv is_camp_spot(item: Item) -> bool;

obj CampRoutes(StudioTool) {
    has shown: bool = False,
        legs: list[Leg] = [],
        found: int = 0,
        lost: int = 0,
        mark: int = -1;

    def commands -> list[tuple[str, str, str]];
    def pairs(scene: Scene) -> list[tuple[Item, Item]];
    def walk(host: dyn ToolHost, scene: Scene) -> list[str];

    def words -> str;

    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool;

    def tick(host: dyn ToolHost, dt: float);

    def draw_through(host: dyn ToolHost, scene: Scene);

    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str];

    def settings_lines(host: dyn ToolHost) -> list[str];
}
