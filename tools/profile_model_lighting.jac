import os;

import from vendor.raylib {
    def GetTime -> f64;
}

obj StageTotals {
    has frames: int = 0,
        total: float = 0.0,
        visible: float = 0.0,
        portal: float = 0.0,
        world: float = 0.0,
        models: float = 0.0,
        effects: float = 0.0,
        weapon: float = 0.0,
        present: float = 0.0;

    def add(times: RenderTimes, frame: float);

    def print_summary(label: str);
}

def render_block(app: App, frames: int) -> StageTotals;

def run_profile_lighting(args: list[str]);
