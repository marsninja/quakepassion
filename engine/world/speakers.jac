edge HasSpeaker: World --> Speaker {}

node Speaker {
    has path: str,
        origin: Vec3,
        volume: float = 1.0,
        attenuation: float = 1.0,
        global_sound: bool = False,
        activator_sound: bool = False,
        looping: bool = False,
        playing: bool = False,
        requests: int = 0,
        no_phs: bool = False,
        audible: bool = True,
        leaf: int = -1,
        leaf_origin: Vec3 = Vec3(),
        activation: Signal = Signal(),
        repeat_wait: float = 0.0,
        repeat_spread: float = 0.0,
        repeat_clock: float = 0.0,
        random_state: int = 1;
    def crandom -> float;
}

walker SpeakerTick {
    has dt: float = 0.0;

    can begin with World entry;
    can update with Speaker entry;
}

def load_speakers(world: World, bsp: Bsp);
