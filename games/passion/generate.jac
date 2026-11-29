import os;
import time;

glob VERSION: str = "v4",
     PREFAB_VERSION: str = "pf",
     HANDMADE_VERSION: str = "pfh",
     TRACE_PREFIX: str = "trace-",
     CANDIDATES: int = 4,
     LUXEL: float = 16.0,
     BAKE_SLICE: int = 8,
     DEPTH_LIMIT: int = 9999;

node Survey {
    has seed: int = 0,
        run: int = 0,
        depth: int = 1,
        essence: str = "",
        briefing: str = "",
        candidates: int = 0,
        notes: list[str] = [],
        start: list[float] = [],
        casting: Casting | None = None,
        items: list[MapItem] = [],
        atlas: LevelGraph | None = None,
        proven: bool = False,
        lowest: float = 0.0;
}

edge Surveys: World --> Survey {}

def traced_essence(name: str) -> str;
def run_of(name: str) -> list[int];
def level_engine(name: str) -> str;
def level_name(run: int, depth: int, engine: str = VERSION) -> str;
def next_level(name: str) -> str;
def level_seed(run: int, depth: int) -> int;
def seed_from(name: str) -> int;

obj Forge {
    has name: str = "",
        directory: str = "",
        materials: Materials | None = None,
        stage: str = "",
        step: str = "",
        survey: Survey | None = None,
        sculpting: Sculpting | None = None,
        scene: Scene | None = None,
        compiling: Compiling | None = None,
        made: LiveLevel | None = None,
        job: LightJob | None = None,
        steps: Iterator[str] | None = None,
        finished: bool = False,
        failure: str = "",
        taken: int = 0,
        spent: float = 0.0,
        longest: float = 0.0,
        longest_step: str = "";
    def advance(budget: float) -> bool;
    def complete;
    def share -> float;
}

def forge_note(line: str);
def forge_steps(forge: Forge) -> Iterator[str];
def essence_steps(forge: Forge, record: Survey, atlas: LevelGraph, seed: int) -> Iterator[str];
def prefab_steps(forge: Forge, record: Survey, seed: int, library: str) -> Iterator[str];
def prove_made(
    forge: Forge,
    made: LiveLevel,
    casting: Casting,
    briefing: str,
    essence: LevelGraph | None,
    mass: Massing | None,
    sculpting: Sculpting | None,
    prune: bool = False,
) -> tuple[bool, str];
def outside_places(atlas: LevelGraph, mass: Massing | None) -> list[str];
def open_made(world: World, name: str, made: LiveLevel, casting: Casting, briefing: str) -> Level;
def generate(world: World, name: str, directory: str, forged: Forge | None = None) -> Level;
def open_forged(world: World, forge: Forge) -> Level;
def survey_of(world: World) -> Survey | None;
