import math;

glob PODIUM_OFFSETS: list[Vec3] = [
    Vec3(z=74.0),
    Vec3(x=-10.0, y=60.0, z=54.0),
    Vec3(x=-19.0, y=-60.0, z=45.0),
];

node Podium(Entity) {
    has visual: Visual = Visual(),
        shown: bool = False,
        clock: float = 0.0,
        celebrating: bool = False,
        celebrated: bool = False,
        taunts: int = 0;
}

node Figure(Entity) {
    has body: PlayerRig = PlayerRig(),
        taunt: str = "";
}

edge HasPodium: World --> Podium {}

edge Stands: Podium --> Figure {
    has place: int = 1;
}

edge Poses: Podium --> Figure {
    has name: str = "",
        human: bool = False;
}

edge Portrays: Figure --> Opponent {}

edge Wields: Figure --> WeaponKit {
    has key: str = "";
}

def podium_figure(body: PlayerRig, taunt: str) -> Figure;
def arena_intermission(world: World, bsp: Bsp) -> list[Vec3];

def podium_point(text: str) -> Vec3;
def raise_podium(
    world: World, contest: ArenaMatch, level: Level, view: Vec3, angles: Vec3, held: str
) -> Podium | None;
def dress_figure(figure: Figure, held: str);

walker PodiumTick {
    has dt: float,
        cues: list[str] = [];

    can begin with World entry;

    can celebrate with Podium entry;
}
