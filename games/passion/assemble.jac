import os;

glob DERIVED_SOURCES: list[str] = ["q1:e1m1", "q1:e1m2"];

glob ASSEMBLE_TRIES: int = 24;

obj Assembly {
    has mass: Massing,
        spaces: list[Space],
        dressing: Dressing,
        casting: Casting,
        chain: list[Prefab] = [],
        briefing: str = "",
        notes: list[str] = [];
}

def pick_stretch(dice: Stream, role: str, focus: list[str], used: list[str]) -> list[str];
def solo_chain(spec: str) -> list[Prefab];
def prefab_chain(dice: Stream, depth: int, grand: bool = True) -> list[Prefab];
def derived_chain(dice: Stream, library: list[Piece]) -> list[Prefab];

glob PROVISION_RATE: float = 90.0;
def provision(casting: Casting, dice: Stream);
def settle_chain(chain: list[Prefab]) -> list[int];
def assemble_prefabs(
    seed: int, depth: int, notes: list[str], library: str = "derived", weaving: int = 2
) -> Assembly | None;
