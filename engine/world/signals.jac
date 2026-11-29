edge Targets: Signal --> Signal {}

edge Kills: Signal --> Signal {}

edge HasSignal: World --> Signal {}

edge HasProgress: World --> Progress {}

node Progress {
    has secrets: int = 0,
        total_secrets: int = 0,
        goals: int = 0,
        total_goals: int = 0;
}

def progress_for(world: World) -> Progress;

def progress_summary(world: World) -> str;

edge HasChainNote: World --> ChainNote {}

node ChainNote {
    has entity: int,
        reason: str;
}

def note_chain(world: World, entity: int, reason: str);

def chain_notes(world: World) -> list[ChainNote];

glob KEY_NAMES: dict[str, str] = {
    "key_data_cd": "Data CD",
    "key_power_cube": "Power Cube",
    "key_pyramid": "Pyramid Key",
    "key_data_spinner": "Data Spinner",
    "key_pass": "Security Pass",
    "key_blue_key": "Blue Key",
    "key_red_key": "Red Key",
    "key_commander_head": "Commander's Head",
    "key_airstrike_target": "Airstrike Marker",
};

def key_name(key: str) -> str;
def counter_text(style: str, remaining: int) -> str;

obj DelayedUse {
    has remaining: float,
        inventory: Inventory | None = None;
}

obj ReadyUse {
    has source: Signal,
        inventory: Inventory | None = None,
        scheduled: bool = True;
}

node Signal {
    has entities: list[int] = [],
        enabled: bool = True,
        name: str = "",
        target: str = "",
        relay: bool = False,
        pending: int = 0,
        key: str = "",
        remaining: int = 0,
        once: bool = False,
        objective: str = "",
        progress: Progress | None = None,
        delay: float = 0.0,
        variance: float = 0.0,
        replace_pending: bool = False,
        random_state: int = 1,
        queued: list[DelayedUse] = [],
        interval: float = 0.0,
        timer_running: bool = False,
        timer_remaining: float = 0.0,
        timer_inventory: Inventory | None = None,
        message: str = "",
        cue: str = "",
        killed: bool = False,
        armable: bool = False,
        armed: bool = True,
        counter_style: str = "",
        grant_flags: int = 0,
        require_flags: int = 0,
        pathtarget: str = "",
        routed: bool = False,
        calls: list[str] = [],
        key_wait: float = 0.0,
        fired: int = 0;

    def sample(base: float) -> float;

    def schedule(inventory: Inventory | None);
}

walker Fire {
    has emit: bool = True,
        scheduled: bool = False,
        inventory: Inventory | None = None,
        message: str = "",
        cues: list[str] = [],
        seen: list[Signal] = [];
    def announce(source: Signal);

    can deliver with Signal entry;
}

walker SignalTick {
    has dt: float,
        inventory: Inventory | None = None,
        ready: list[ReadyUse] = [],
        message: str = "",
        cues: list[str] = [];

    can start with World entry;

    can advance with Signal entry;

    can finish with World exit;
}
