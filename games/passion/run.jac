glob PLAY_BUDGET: float = 0.0,
     WAIT_BUDGET: float = 0.03;

node Run {
    has seed: int,
        engine: str = "v4",
        depth: int = 1,
        directory: str = "",
        materials: Materials | None = None,
        present: Forge | None = None,
        ahead: Forge | None = None,
        opening: Forge | None = None,
        arrival: Player | None = None,
        arrival_weapon: int = 0,
        leaving: bool = False,
        began: float = 0.0;
    def shared_materials -> Materials;
    def forge_for(name: str) -> Forge;
    def entered(forge: Forge, now: float);
    def plays(name: str) -> bool;
    def opened(now: float);
    def forge_ahead(budget: float) -> bool;
    def ahead_share -> float;
    def cleared(kills: int, monsters: int, now: float);
    def cleared_levels -> list[Cleared];
    def tally -> str;
}

node Cleared {
    has name: str,
        depth: int = 1,
        kills: int = 0,
        monsters: int = 0,
        seconds: float = 0.0;
}

edge Went: Run --> Cleared {}

def clock_text(seconds: float) -> str;
def run_of_level(run: Run | None, name: str, directory: str) -> Run;
def run_title(name: str) -> str;
