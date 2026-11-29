import os;

obj TextureWriter(StudioTool) {
    def commands -> list[tuple[str, str, str]];

    def as_wal(host: dyn ToolHost, args: list[str]);

    def as_wad(host: dyn ToolHost, scene: Scene, args: list[str]);

    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool;

    def tick(host: dyn ToolHost, dt: float);

    def draw_through(host: dyn ToolHost, scene: Scene);

    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str];

    def settings_lines(host: dyn ToolHost) -> list[str];
}
