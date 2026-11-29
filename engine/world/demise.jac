obj BodyForm {
    has top_drop: float = 0.0,
        eye_height: float = 22.0,
        lift: float = 0.0;
}

obj DeathRule {
    has lying: BodyForm = BodyForm(eye_height=-8.0),
        tossed: bool = False,
        kick: float = 0.0,
        drag: float = 20.0,
        delay: float = 0.0,
        sequences: list[float] = [],
        weapon_sequences: dict[str, float] = {},
        release_first: bool = False,
        latches: bool = False,
        forced: float = 0.0,
        any_key: bool = False,
        looks: bool = False,
        gibs: GibRule | None = None,
        shootable: bool = False,
        whole_in_void: bool = False,
        head: BodyForm = BodyForm(eye_height=-8.0),
        head_thrown: bool = False,
        head_keeps_speed: bool = False,
        head_bounce: float = 0.0,
        head_drags: bool = True;
}

edge HasMortality: Player --> Mortality {}

node Mortality {
    has rule: DeathRule = DeathRule(),
        dead: bool = False,
        clock: float = 0.0,
        ready: float = 0.0,
        gibbed: bool = False,
        spared: int = -1,
        held: bool = True,
        released: bool = False,
        latched: bool = False,
        roll: int = 1;
    def random -> float;
    def struck -> bool;
    def wants_back(held: bool) -> bool;
}

def in_touch(player: Player, walking: bool, away: bool = False) -> bool;
def mortality_of(player: Player) -> Mortality;
def body_struck(player: Player) -> bool;
def death_pending(player: Player) -> bool;
def body_gibbed(player: Player) -> bool;
def take_form(body: Player, collision: CollisionMap, form: BodyForm);
def stand_again(player: Player, collision: CollisionMap, profile: MovementProfile);
def head_velocity(style: str, overkill: int, dice: GibDice) -> Vec3;

walker LieDead {
    has collision: CollisionMap,
        profile: MovementProfile,
        dt: float,
        world: World | None = None,
        weapon: str = "",
        water_depth: int = 0,
        current: Vec3 = Vec3(),
        died: bool = False,
        burst: bool = False,
        thrown: int = 0;

    can lie with Player entry;
    def fall(body: Player, fallen: Mortality);
    def burst_body(body: Player, fallen: Mortality);
    def drag(body: Player, amount: float);
    def toss(body: Player, fallen: Mortality);
}
