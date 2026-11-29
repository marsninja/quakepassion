import os;

obj ScriptRun {
    has label: str,
        done: str,
        result: str,
        heard: str,
        file_name: str;
}

obj Scripts(StudioTool) {
    has toolchain: str = "jac",
        editing: str = "",
        notes: list[str] = [],
        fired_seen: int = 0,
        was_playing: bool = False,
        waiting: list[ScriptRun] = [],
        runs: int = 0;

    def commands -> list[tuple[str, str, str]];
    def named(word: str) -> str;

    def read(path: str) -> str;

    def write(path: str, text: str) -> bool;
    def files(host: dyn ToolHost) -> list[str];
    def prepare(
        host: dyn ToolHost,
        scene: Scene,
        file_name: str,
        walker_name: str,
        event: str,
        words: list[str],
        on: int,
    ) -> list[str];
    def tidy(host: dyn ToolHost, launcher: str);
    def apply(host: dyn ToolHost, asked: list[list[str]]) -> int;
    def run_now(
        host: dyn ToolHost,
        scene: Scene,
        file_name: str,
        walker_name: str,
        words: list[str],
        on: int,
    ) -> int;
    def check(host: dyn ToolHost, file_name: str) -> list[str];
    def show(host: dyn ToolHost, file_name: str);

    def command(host: dyn ToolHost, scene: Scene, args: list[str]) -> bool;
    def tick(host: dyn ToolHost, dt: float);

    def draw_through(host: dyn ToolHost, scene: Scene);

    def dump_lines(host: dyn ToolHost, scene: Scene) -> list[str];

    def settings_lines(host: dyn ToolHost) -> list[str];
}
