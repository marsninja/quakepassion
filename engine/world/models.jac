import math;

edge HasVisual: Entity --> Visual {}

edge UsesModel: Visual --> ModelResource {}

edge HasModelResource: World --> ModelResource {}

node ModelResource {
    has name: str,
        model: AnimatedModel,
        skins: list[Texture];
}

node Visual {
    has light_flags: int = 0,
        light: ModelLight = ModelLight(),
        offset: Vec3 = Vec3(),
        first: int = 0,
        second: int = 0,
        blend: float = 0.0,
        visible: bool = True,
        spin: float = 0.0,
        bob: float = 0.0,
        bob_rate: float = 5.0,
        pitch: float = 0.0,
        roll: float = 0.0;
}

obj ModelDraw {
    has resource: ModelResource,
        origin: Vec3,
        yaw: float,
        first: int,
        second: int,
        blend: float,
        pitch: float = 0.0,
        roll: float = 0.0,
        basis: Basis | None = None,
        light_origin: Vec3 | None = None,
        light_flags: int = 0,
        light: ModelLight | None = None,
        shader: str = "",
        entity_color: list[float] = [];
}

glob PLAYER_COLOR1: list[float] = [1.0, 0.0, 0.0, 0.0],
     PLAYER_COLOR2: list[float] = [1.0, 0.0, 1.0, 0.0];

glob POWERUP_BODY_SHELLS: dict[str, str] = {
         "quad": "powerups/quad",
         "regen": "powerups/regen",
         "battlesuit": "powerups/battleSuit",
     },
     POWERUP_WEAPON_SHELLS: dict[str, str] = {
         "quad": "powerups/quadWeapon",
         "battlesuit": "powerups/battleWeapon",
     },
     POWERUP_INVISIBLE: str = "powerups/invisibility";
def powerup_shaders(powers: list[str], seconds: float, weapon: bool = False) -> list[str];

obj AnimationClip {
    has first: int = 0,
        count: int = 1,
        loop: int = 0,
        lerp: float = 0.05,
        reversed: bool = False;
}

obj LerpFrame {
    has animation: int = -1,
        toggle: int = 0,
        old_frame: int = 0,
        frame: int = 0,
        old_time: float = 0.0,
        frame_time: float = 0.0,
        start_time: float = 0.0,
        backlerp: float = 0.0,
        yaw: float = 0.0,
        yawing: bool = False,
        pitch: float = 0.0,
        pitching: bool = False;
}

node WeaponKit {
    has key: str = "",
        light: Vec3 = Vec3(),
        continuous: bool = False;
}

edge KitPart: WeaponKit --> ModelResource {
    has role: str = "";
}

node PlayerRig(Visual) {
    has clips: list[AnimationClip] = [],
        clock: float = 0.0,
        legs: LerpFrame = LerpFrame(),
        torso: LerpFrame = LerpFrame(),
        legs_angles: Vec3 = Vec3(),
        torso_angles: Vec3 = Vec3(),
        head_angles: Vec3 = Vec3(),
        legs_anim: int = 22,
        legs_toggle: int = 0,
        torso_anim: int = 11,
        torso_toggle: int = 0,
        legs_timer: float = 0.0,
        torso_timer: float = 0.0,
        move_dir: int = 0,
        backwards_jump: bool = False,
        grounded: bool = True,
        airborne: float = 0.0,
        fall_speed: float = 0.0,
        underwater: bool = False,
        alive: bool = True,
        deaths: int = 0,
        weapon: str = "",
        switching: str = "",
        shots: int = 0,
        seen_shots: int = 0,
        firing: bool = False,
        flash_time: float = -10.0,
        flash_roll: float = 0.0,
        barrel_angle: float = 0.0,
        barrel_time: float = 0.0,
        barrel_spinning: bool = False,
        barrel_roll: float = 0.0,
        pain_time: float = -10.0,
        pain_left: bool = False,
        step_cycle: float = 0.0,
        hurt: bool = False,
        random: int = 1,
        character: str = "",
        voice: str = "sound/player/sarge/",
        footsteps: str = "step",
        head_offset: Vec3 = Vec3(),
        fixed_legs: bool = False,
        fixed_torso: bool = False;
}

edge Wears: PlayerRig --> ModelResource {
    has role: str = "";
}

edge Holds: PlayerRig --> WeaponKit {}

glob RIG_FLASH_TIME: float = 0.03;
def lerp_tag(model: AnimatedModel, first: int, second: int, blend: float, name: str) -> ModelTag
    | None;

obj Placement {
    has origin: Vec3,
        basis: Basis;

    def on_tag(tag: ModelTag, local: Basis | None = None) -> Placement;
}

walker GatherModels {
    has draws: list[ModelDraw] = [],
        seconds: float = 0.0,
        blend: TickBlend = TickBlend();

    can begin with World entry;

    can area with Area entry;
    def add_part(draw: ModelDraw, shaders: list[str]);
    def add_rig(rig: PlayerRig, origin: Vec3, powers: list[str] = []);

    can entity with Entity entry;
}

def attach_model(entity: Entity, resource: ModelResource) -> Visual;
