impl NoWorkbench.declare(shell: Shell) {}

impl NoWorkbench.command(args: list[str]) {}

impl NoWorkbench.frame(dt: float, keys: list[str], text: str, shift: bool, ctrl: bool, alt: bool) {}

impl NoWorkbench.played(dt: float) {}

impl NoWorkbench.views -> list[SceneView] {
    return [];
}

impl NoWorkbench.draw_scene(view: SceneView) {}

impl NoWorkbench.draw(width: int, height: int) {}

impl NoWorkbench.draw_over_game(width: int, height: int) {}

impl NoWorkbench.build_level(game: str, name: str) -> Bsp | None {
    return None;
}
