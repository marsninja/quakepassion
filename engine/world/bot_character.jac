obj CampState {
    has camping: bool = False,
        goal: BotGoal | None = None,
        until: float = 0.0,
        camp_time: float = 0.0,
        crouch_time: float = 0.0;
}

obj BotCharacter {
    has name: str = "",
        gender: str = "male",
        skill: float = 3.0,
        aim_skill: float = 0.5,
        aim_accuracy: float = 0.5,
        accuracy: dict[str, float] = {},
        leading: dict[str, float] = {},
        reaction: float = 0.5,
        fire_throttle: float = 1.0,
        view_factor: float = 0.8,
        view_maxchange: float = 240.0,
        attack_skill: float = 0.5,
        aggression: float = 0.5,
        self_preservation: float = 0.5,
        jumper: float = 0.0,
        croucher: float = 0.0,
        camper: float = 0.0,
        weapon_jumping: float = 0.0,
        alertness: float = 0.5,
        item_weights: WeightConfig = WeightConfig(),
        item_numbers: dict[str, int] = {},
        weapon_weights: WeightConfig = WeightConfig(),
        weapon_numbers: dict[int, int] = {},
        chats: dict[str, list[ChatMessage]] = {},
        random_strings: dict[str, list[ChatMessage]] = {},
        chat_insult: float = 0.0,
        chat_misc: float = 0.0,
        chat_start_end_level: float = 0.0,
        chat_enter_exit_game: float = 0.0,
        chat_kill: float = 0.0,
        chat_death: float = 0.0,
        chat_enemy_suicide: float = 0.0,
        chat_hit_talking: float = 0.0,
        chat_hit_no_death: float = 0.0,
        chat_hit_no_kill: float = 0.0,
        chat_random: float = 0.0,
        chat_reply: float = 0.0,
        chat_state: BotChatState = BotChatState(),
        reply_chats: list[ReplyChat] = [],
        synonyms: list[SynonymList] = [],
        match_templates: list[MatchTemplate] = [],
        camp: CampState = CampState();
    def accuracy_for(weapon: str) -> float;
    def skill_for(weapon: str) -> float;
}

glob Q3_SKILL_NAMES: list[str] = [
    "I Can Win",
    "Bring It On",
    "Hurt Me Plenty",
    "Hardcore",
    "Nightmare!",
];
def bot_skill(skill: int) -> float;
def bot_handicap(skill: float) -> int;

glob MAX_ACTIVATESTACK: int = 8,
     MAX_ACTIVATEAREAS: int = 32;

obj ActivateGoal {
    has goal: BotGoal,
        entity: int = 0,
        time: float = 0.0,
        start_time: float = 0.0,
        shoot: bool = False,
        weapon: int = 0,
        target: Vec3 = Vec3(),
        origin: Vec3 = Vec3(),
        areas: list[int] = [],
        areas_disabled: bool = False;
    def enable_areas(mesh: NavMesh, enable: bool);
}

obj ActivateState {
    has stack: list[ActivateGoal] = [],
        used: dict[int, float] = {};

    def top -> ActivateGoal | None;
    def pop(mesh: NavMesh, now: float) -> bool;
    def push(goal: ActivateGoal) -> bool;
    def clear(mesh: NavMesh, now: float);
    def going_to(entity: int, now: float) -> bool;
}

obj BotState {
    has clock: float = 0.0,
        view_ready: bool = False,
        view_wait: float = 0.0,
        ideal_yaw: float = 0.0,
        ideal_pitch: float = 0.0,
        from_yaw: float = 0.0,
        from_pitch: float = 0.0,
        yaw: float = 0.0,
        pitch: float = 0.0,
        yaw_speed: float = 0.0,
        pitch_speed: float = 0.0,
        strafe_right: bool = False,
        strafe_time: float = 0.0,
        jump_time: float = -10.0,
        crouch_time: float = -10.0,
        last_health: int = 0,
        view_target: Vec3 = Vec3(),
        sight_target: Actor | None = None,
        sight: bool = False,
        thought: bool = False,
        gesture: bool = False,
        ainode: str = "seek_ltg",
        battle: str = "",
        suicidal: bool = False,
        inventory: list[int] = [],
        goals: GoalState = GoalState(),
        dice: WeightDice = WeightDice(),
        ltg_time: float = 0.0,
        nbg_time: float = 0.0,
        check_time: float = 0.0,
        chase_time: float = 0.0,
        stand_time: float = 0.0,
        stand_find_enemy_time: float = 0.0,
        respawn_time: float = 0.0,
        respawn_chat_time: float = 0.0,
        respawn_waiting: bool = False,
        respawn_minimum: float = 0.0,
        last_frame_health: int = -1,
        last_hit_count: int = 0,
        last_air_time: float = 0.0,
        enemy: Player | None = None,
        enemy_visible_time: float = 0.0,
        enemy_death_time: float = 0.0,
        enemy_suicide: bool = False,
        last_enemy_origin: Vec3 = Vec3(),
        last_enemy_area: int = 0,
        obituary_serial: int = 0,
        last_killed_player: Player | None = None,
        last_killed_by: Player | None = None,
        bot_death_means: str = "",
        bot_suicide: bool = False,
        enemy_death_means: str = "",
        killed_enemy_time: float = -100.0,
        move_goal: BotGoal | None = None,
        goal_area: int = 0,
        move_failed: bool = False,
        view_mode: str = "movement",
        talking: bool = False,
        travel_flags: int = TFL_DEFAULT,
        route: BotRoute = BotRoute(),
        travel: TravelResult = TravelResult(),
        avoid_reach: AvoidReach = AvoidReach(),
        avoid_spots: list[AvoidSpot] = [],
        obstacles: ActivateState = ActivateState(),
        predict_area: int = 0,
        predict_time: float = -100.0,
        notblocked_time: float = 0.0,
        avoid_right: bool = False,
        detour: Vec3 | None = None,
        shoot_target: Vec3 | None = None,
        crouch: bool = False,
        roam_target: Vec3 | None = None;
}

def entity_visible(collision: CollisionMap, eye: Vec3, origin: Vec3) -> bool;
def enemy_view(distance: float, alarmed: bool) -> float;
def bot_aggression(inventory: list[int], weapon: int) -> float;
def wants_to_retreat(inventory: list[int], weapon: int) -> bool;
def wants_to_chase(inventory: list[int], weapon: int) -> bool;
def can_rocket_jump(bot: Actor, mind: BotCharacter) -> bool;
def bot_travel_flags(bot: Actor, mind: BotCharacter, liquid: int, rocket_jumps: bool = True) -> int;
