import os;
import time;
def mover_note(
    world: World, collision: CollisionMap, leg: Passage, origin: Vec3, grounded: bool
) -> str;
def idle_items(world: World, bot: Opponent) -> str;
def level_items(world: World) -> str;
def idle_area(world: World, origin: Vec3) -> str;
def ladder_names -> list[str];
def bot_frags(contest: ArenaMatch) -> int;

def walk_ladder -> list[str];

def next_arena_name(names: list[str], name: str) -> str;

test "every ladder arena is fought, ended and left for the next" {
    if not wanted() {
        return;
    }
    problems = walk_ladder();
    assert not problems, "\n".join(problems);
}
