import os;
import math;
import time;
def volume_center(volume: CollisionMap) -> Vec3 | None;
def trigger_reaching(world: World, goal: Signal) -> TouchTrigger | None;
def settle(app: App, frames: int) -> list[float];
def follow(app: App, game: str, name: str, spot: str, which: int, frames: int) -> str;

def walk_campaigns -> list[str];

test "every campaign exit leads where it says" {
    if not wanted() {
        return;
    }
    problems = walk_campaigns();
    assert not problems, "\n".join(problems);
}
