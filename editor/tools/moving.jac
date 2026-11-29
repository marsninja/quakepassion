obj MovingPictures(StudioTool) {
    has playing: bool = False,
        clock: float = 0.0,
        since: float = 0.0,
        turns: int = 0,
        rows: dict[str, list[str]] = {},
        warping: dict[str, bool] = {},
        small: dict[str, Texture] = {},
        changed: list[str] = [],
        moving_now: int = 0,
        warping_now: int = 0;

    def commands -> list[tuple[str, str, str]];
    def little(host: dyn ToolHost, material: str) -> Texture | None;
    def still(host: dyn ToolHost);

    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool;

    def tick(host: dyn ToolHost, dt: float);

    def draw_through(host: dyn ToolHost, scene: Scene);

    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str];

    def settings_lines(host: dyn ToolHost) -> list[str];
}
