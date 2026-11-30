import os;

import from vendor.raylib {
    def GetTime -> f64;
}

glob PROFILE_DEFAULT_MAPS: str = "q1:e4m7,q1:e1m3,q1:e2m6,q2:bunk1,q2:train,q2:ware1,q2:ware2,q2:jail4,q2:boss1,q2:base1";

def:priv percentile(values: list[float], fraction: float) -> float;
def:priv profile_frames(app: App, frames: int) -> list[float];
def:priv profile_render(app: App, frames: int) -> float;
def:priv profile_systems(app: App, ticks: int) -> list[str];

def:priv roster(world: World) -> str;

def run_profile_maps(args: list[str]);
