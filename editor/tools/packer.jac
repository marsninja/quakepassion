import os;

obj PackList {
    has files: list[tuple[str, bytes]] = [],
        names: list[str] = [],
        missing: list[str] = [],
        counts: dict[str, int] = {};
    def add(kind: str, name: str, data: bytes);

    def lacks(name: str);
}

def:priv disk_file(path: str) -> bytes | None;

obj Packer(StudioTool) {
    def commands -> list[tuple[str, str, str]];
    def take_map(
        host: dyn ToolHost, home: str, items: list[MapItem], pack: PackList, depth: int = 0
    );

    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool;

    def tick(host: dyn ToolHost, dt: float);

    def draw_through(host: dyn ToolHost, scene: Scene);

    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str];

    def settings_lines(host: dyn ToolHost) -> list[str];
}
