glob STARTER_BOXES: list[tuple[Vec3, Vec3, bool]] = [
    (Vec3(x=-256.0, y=-256.0, z=0.0), Vec3(x=256.0, y=256.0, z=192.0), True),
    (Vec3(x=96.0, y=64.0, z=0.0), Vec3(x=160.0, y=128.0, z=40.0), False),
    (Vec3(x=-176.0, y=96.0, z=0.0), Vec3(x=-112.0, y=160.0, z=192.0), False),
];

glob STARTER_LIGHTS: list[tuple[Vec3, int]] = [
    (Vec3(x=0.0, y=0.0, z=160.0), 400),
    (Vec3(x=-160.0, y=-160.0, z=128.0), 250),
];

obj Starter(StudioTool) {
    def commands -> list[tuple[str, str, str]];

    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool;

    def tick(host: dyn ToolHost, dt: float);

    def draw_through(host: dyn ToolHost, scene: Scene);

    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str];

    def settings_lines(host: dyn ToolHost) -> list[str];
}
