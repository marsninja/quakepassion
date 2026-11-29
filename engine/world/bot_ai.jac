import math;

glob BOT_THINK_TIME: float = 0.1,
     MAX_NODESWITCHES: int = 50;

node AINode {
    has name: str = "";
}

node SeekLongTermGoal(AINode) {}

node SeekNearbyGoal(AINode) {}

node SeekActivateEntity(AINode) {}

node BattleFight(AINode) {}

node BattleChase(AINode) {}

node BattleRetreat(AINode) {}

node BattleNearbyGoal(AINode) {}

node Stand(AINode) {}

node Respawn(AINode) {}

node Intermission(AINode) {}

edge Leads: AINode --> AINode {}

node BotBrain {
    has nodes: dict[str, AINode] = {};
}

edge HasBotBrain: World --> BotBrain {}

edge HasAINode: BotBrain --> AINode {}

def build_bot_brain -> BotBrain;

def bot_brain(world: World) -> BotBrain;

walker BotThink {
    has bot: Opponent,
        mind: BotCharacter,
        memory: BotState,
        collision: CollisionMap,
        rules: list[WeaponRule],
        now: float,
        human: Player,
        state: CombatState,
        mesh: NavMesh | None = None,
        items: BotItems | None = None,
        contest: ArenaMatch | None = None,
        map_name: str = "",
        level: Level | None = None,
        at_intermission: bool = False,
        world: World | None = None,
        bsp: Bsp | None = None,
        switches: int = 0;

    can start with BotBrain entry;
    def enter(current: AINode, name: str, run: bool = True) -> list[AINode];
    def enter_respawn;
    def enter_intermission;

    def random -> float;

    def dead -> bool;
    def sees(other: Player) -> bool;
    def enemy_visible -> bool;
    def find_enemy(current: Player | None) -> bool;
    def note_enemy_spot;
    def battle_inventory;
    def choose_weapon;
    def aim;
    def travel_flags(rocket_jumps: bool);
    def origin -> Vec3;

    def area -> int;
    def reached(goal: BotGoal) -> bool;
    def liquid_at(point: Vec3) -> int;
    def choose_item(max_time: float, ltg: BotGoal | None) -> bool;
    def wants_to_camp -> bool;
    def roam_goal -> Vec3;
    def camp_goal -> BotGoal | None;
    def long_term_goal(retreat: bool = False) -> BotGoal | None;
    def nearby_goal(ltg: BotGoal | None, range: float) -> bool;
    def go_for_air(ltg: BotGoal | None, range: float) -> bool;
    def move_to(goal: BotGoal);
    def movement_failed -> bool;
    def attack_move;
    def activate_goal(model: int) -> ActivateGoal | None;
    def go_for_activate_goal(found: ActivateGoal) -> bool;
    def predict_obstacles(goal: BotGoal) -> bool;
    def random_move;
    def ai_blocked(current: AINode, activate: bool);

    def chatter -> BotChatState;
    def rivals -> list[tuple[Player, str]];
    def name_of(actor: Actor | None) -> str;
    def others_playing -> bool;
    def random_opponent_name -> str;
    def visible_enemies -> bool;
    def valid_chat_position -> bool;
    def may_chat(tendency: float, scale: float = 1.0) -> bool;
    def say(kind: str, variables: list[str]) -> bool;
    def enter_chat;
    def hear_chats;
    def bot_count -> int;
    def check_console_messages -> bool;
    def chat_enter_game -> bool;
    def rankings -> list[tuple[Player, str, int]];
    def score -> int;
    def ranked_name(best: bool) -> str;
    def chat_start_level -> bool;
    def chat_end_level -> bool;
    def chat_random -> bool;
    def chat_kill -> bool;
    def chat_enemy_suicide -> bool;
    def chat_death -> bool;
    def chat_hit_talking -> bool;
    def chat_hit_no_death -> bool;
    def chat_hit_no_kill -> bool;
    can seek_long_term_goal with SeekLongTermGoal entry;
    can seek_nearby_goal with SeekNearbyGoal entry;
    can seek_activate_entity with SeekActivateEntity entry;
    can battle_fight with BattleFight entry;
    can battle_chase with BattleChase entry;
    can battle_retreat with BattleRetreat entry;
    can battle_nearby_goal with BattleNearbyGoal entry;
    can stand with Stand entry;
    can respawn with Respawn entry;
    can intermission with Intermission entry;
}

def read_obituaries(bot: Opponent, memory: BotState, contest: ArenaMatch, now: float);

walker BotTactics {
    has player: Player,
        collision: CollisionMap,
        state: CombatState,
        rules: list[WeaponRule],
        dt: float,
        map_name: str = "",
        level: Level | None = None,
        intermission: bool = False,
        world: World | None = None,
        brain: BotBrain | None = None,
        mesh: NavMesh | None = None,
        items: BotItems | None = None,
        contest: ArenaMatch | None = None,
        grenades: list[Vec3] = [];

    can begin with World entry;

    can think with Opponent entry;

    can act with Opponent entry;
    def apply(bot: Opponent, memory: BotState);
}
