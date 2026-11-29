obj PanelSpec {
    has title: str = "",
        text: str = "",
        order: str = "",
        notes: list[str] = [],
        buttons: list[tuple[str, str]] = [],
        bars: list[tuple[str, float, str]] = [],
        wide: int = 0,
        tall: int = 0,
        right: bool = False;
}

obj ToolHost {
    def say(message: str) abst;
    def navigation -> NavMesh | None abst;
    def navigation_mark -> int abst;
    def line(start: Vec3, finish: Vec3, color: Ink) abst;
    def picture(material: str) -> Texture | None abst;
    def palette(game: str) -> bytes abst;
    def folder(kind: str) -> str abst;
    def read_file(game: str, name: str) -> bytes | None abst;
    def file_names(game: str) -> list[str] abst;
    def files_changed abst;
    def run(words: list[str]) abst;
    def scene_now -> Scene | None abst;
    def materials_shown -> list[str] abst;
    def frames_of(material: str) -> list[str] abst;
    def warps(material: str) -> bool abst;
    def show_picture(material: str, width: int, height: int, rgba: bytes) abst;
    def panel(key: str, spec: PanelSpec) abst;
    def panel_text(key: str) -> str abst;
    def panel_close(key: str) abst;
    def playing -> bool abst;
    def fired_log -> list[str] abst;
}

obj StudioTool {
    def commands -> list[tuple[str, str, str]] abst;
    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool abst;
    def draw_through(host: dyn ToolHost, scene: Scene) abst;
    def tick(host: dyn ToolHost, dt: float) abst;
    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str] abst;
    def settings_lines(host: dyn ToolHost) -> list[str] abst;
}
