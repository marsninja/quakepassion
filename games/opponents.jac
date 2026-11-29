import math;
def named_frame(known: list[str], name: str, result: list[int]) -> int;
def frame_indices(
    frames: list[AnimationFrame], names: list[str], path: str, label: str
) -> list[int];
def gait_indices(frames: list[AnimationFrame], gait: Gait, path: str, label: str) -> list[int];
def reaction_indices(
    frames: list[AnimationFrame], sequence: Reaction, path: str, label: str
) -> list[int];
def link_reactions(enemy: Opponent, frames: list[AnimationFrame], rule: OpponentRule, path: str);
def register_reaction_sounds(world: World, enemy: Opponent, rule: OpponentRule);
def register_speaker(world: World, enemy: Opponent, path: str) -> Speaker | None;
def populate_finale(world: World, level: Level, directory: str) -> int;
def prepare_arena(
    world: World, level: Level, library: AssetLibrary, roster: list[BotInfo], botfiles: BotFiles
) -> ArenaMatch;

def arena_entities(world: World, roster: list[BotInfo], player_start: Vec3) -> list[MapEntity];
def attach_leaving(
    world: World,
    level: Level,
    enemy: Opponent,
    frames: list[AnimationFrame],
    resource: ModelResource,
    path: str,
);
def successor_body(enemy: Opponent, follower: OpponentRule, kind: str, seed: int) -> Opponent;

def populate_opponents(world: World, level: Level, directory: str) -> int;
def prepare_podium(
    world: World,
    library: AssetLibrary,
    contest: ArenaMatch,
    resources: dict[str, ModelResource],
    rigs: dict[str, CharacterRig],
    kits: dict[str, WeaponKit],
);
def player_voice(library: AssetLibrary, model: str) -> str;
