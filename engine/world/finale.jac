import math;

edge HasTeleportTrain: World --> TeleportTrain {}

node TeleportTrain(Entity) {
    has entity: int,
        current: TrackPoint,
        destination: TrackPoint | None = None,
        speed: float = 100.0,
        visual: Visual = Visual(),
        running: bool = True,
        activation: Signal = Signal();
}

edge HasFinale: World --> Finale {}

node Finale {
    has camera: bool = False,
        origin: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0,
        text: str = "";
}

edge LeftStanding: Opponent --> Fixture {}

glob SHUB_SPLASH_AT: float = 1.0,
     SHUB_THRASH_AT: float = 3.0;

glob SHUB_THRASH_LIGHT: str = "mkkigecacegikmmgcba";
def shub_thrash(frame: int) -> int;

obj IntermissionView {
    has found: bool = False,
        origin: Vec3 = Vec3(),
        yaw: float = 0.0,
        pitch: float = 0.0;
}

def entity_point(entity: MapEntity) -> Vec3;
def intermission_camera(bsp: Bsp, pick: int = 0) -> IntermissionView;

glob EPISODE_TEXTS: dict[str, str] = {
    "e1m7": "As the corpse of the monstrous entity\n"
        "Chthon sinks back into the lava whence\n"
        "it rose, you grip the Rune of Earth\n"
        "Magic tightly. Now that you have\n"
        "conquered the Dimension of the Doomed,\n"
        "realm of Earth Magic, you are ready to\n"
        "complete your task. A Rune of magic\n"
        "power lies at the end of each haunted\n"
        "land of Quake. Go forth, seek the\n"
        "totality of the four Runes!",
    "e2m6": "The Rune of Black Magic throbs evilly in\n"
        "your hand and whispers dark thoughts\n"
        "into your brain. You learn the inmost\n"
        "lore of the Hell-Mother; Shub-Niggurath!\n"
        "You now know that she is behind all the\n"
        "terrible plotting which has led to so\n"
        "much death and horror. But she is not\n"
        "inviolate! Armed with this Rune, you\n"
        "realize that once all four Runes are\n"
        "combined, the gate to Shub-Niggurath's\n"
        "Pit will open, and you can face the\n"
        "Witch-Goddess herself in her frightful\n"
        "otherworld cathedral.",
    "e3m6": "The charred viscera of diabolic horrors\n"
        "bubble viscously as you seize the Rune\n"
        "of Hell Magic. Its heat scorches your\n"
        "hand, and its terrible secrets blight\n"
        "your mind. Gathering the shreds of your\n"
        "courage, you shake the devil's shackles\n"
        "from your soul, and become ever more\n"
        "hard and determined to destroy the\n"
        "hideous creatures whose mere existence\n"
        "threatens the souls and psyches of all\n"
        "the population of Earth.",
    "e4m7": "Despite the awful might of the Elder\n"
        "World, you have achieved the Rune of\n"
        "Elder Magic, capstone of all types of\n"
        "arcane wisdom. Beyond good and evil,\n"
        "beyond life and death, the Rune\n"
        "pulsates, heavy with import. Patient and\n"
        "potent, the Elder Being Shub-Niggurath\n"
        "weaves her dire plans to clear off all\n"
        "life from the Earth, and bring her own\n"
        "foul offspring to our world! For all the\n"
        "dwellers in these nightmare dimensions\n"
        "are her descendants! Once all Runes of\n"
        "magic power are united, the energy\n"
        "behind them will blast open the Gateway\n"
        "to Shub-Niggurath, and you can travel\n"
        "there to foil the Hell-Mother's plots\n"
        "in person.",
};

glob RUNES_TEXT: str = "Now, you have all four Runes. You sense\n"
    "tremendous invisible forces moving to\n"
    "unseal ancient barriers. Shub-Niggurath\n"
    "had hoped to use the Runes Herself to\n"
    "clear off the Earth, but now instead,\n"
    "you will use them to enter her home and\n"
    "confront her as an avatar of avenging\n"
    "Earth-life. If you defeat her, you will\n"
    "be remembered forever as the savior of\n"
    "the planet. If she conquers, it will be\n"
    "as if you had never been born.";

glob SHUB_TEXT: str = "Congratulations and well done! You have\n"
    "beaten the hideous Shub-Niggurath, and\n"
    "her hundreds of ugly changelings and\n"
    "monsters. You have proven that your\n"
    "skill and your cunning are greater than\n"
    "all the powers of Quake. You are the\n"
    "master now. Id Software salutes you.";

def episode_text(game: str, map_name: str, destination: str) -> str;
def load_finale(world: World, bsp: Bsp);

def teleport_train_at(world: World, entity: int) -> TeleportTrain | None;
def inside_boss(boss: Opponent, point: Vec3) -> bool;

walker TeleportTrainTick {
    has dt: float;

    can begin with World entry;

    can advance with TeleportTrain entry;
}

def shub_light(world: World, letter: str);
def settle_finale(world: World, boss: Opponent);

walker FinaleTick {
    has player: Player,
        state: CombatState,
        dt: float,
        world: World | None = None,
        completed: bool = False;

    can begin with World entry;
    def idle(boss: Opponent);
    def burst(world: World, boss: Opponent);

    can boss with Opponent entry;
}

def telefrag(world: World, player: Player, point: Vec3, eye_height: float) -> bool;
