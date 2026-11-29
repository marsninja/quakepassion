obj SceneView {
    has x: int = 0,
        y: int = 0,
        width: int = 0,
        height: int = 0,
        eye: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        span: float = 0.0,
        everything: bool = False,
        wire: bool = False,
        bare: bool = False,
        over: bool = False,
        near: float = 0.0,
        far: float = 0.0;
}

obj Workbench {
    has active: bool = False,
        holding: bool = False,
        steps_owed: int = 0;
    def declare(shell: Shell) abst;
    def command(args: list[str]) abst;
    def frame(dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool) abst;
    def played(dt: float) abst;
    def views -> list[SceneView] abst;
    def draw_scene(view: SceneView) abst;
    def draw(width: int, height: int) abst;
    def draw_over_game(width: int, height: int) abst;
    def build_level(game: str, name: str) -> Bsp | None abst;
}

obj NoWorkbench(Workbench) {
    def declare(shell: Shell);

    def command(args: list[str]);

    def frame(dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool);

    def played(dt: float);

    def views -> list[SceneView];

    def draw_scene(view: SceneView);

    def draw(width: int, height: int);

    def draw_over_game(width: int, height: int);

    def build_level(game: str, name: str) -> Bsp | None;
}
