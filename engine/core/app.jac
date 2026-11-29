import math;
import time;

import os;

glob PITCH_LIMIT: float = 1.45;

glob HOST_COMMANDS: list[tuple[str, str, str]] = [
    ("map", "map <name>", "start a level of the current game"),
    ("quit", "quit", "leave QuakePassion"),
    ("god", "god", "toggle god mode"),
    ("noclip", "noclip", "toggle flying through walls"),
    (
        "setviewpos",
        "setviewpos <x> <y> <z> [yaw] [pitch]",
        "move the player there, looking that way (degrees)",
    ),
    ("viewpos", "viewpos", "say where the player stands and faces, as setviewpos takes it"),
    (
        "guide",
        "guide",
        "lay the breadcrumb trail once: motes to the next key, switch or way out (G)",
    ),
    ("give", "give <item> [count]", "give all, health, weapons, ammo, armor or an item"),
    ("say", "say <text>", "say something to everyone in the match"),
    ("kill", "kill", "suicide"),
    ("use", "use <item>", "use a weapon or item by name (Q2)"),
    ("cmd", "cmd <command>", "run a game command (Q2's forward to the server)"),
    ("exec", "exec <file>", "run a config file from the game's directory or archives"),
    ("writeconfig", "writeconfig <file>", "write the settings and bindings to a file"),
    ("save", "save [name]", "save the game (quick without a name)"),
    ("load", "load [name]", "load a saved game"),
    ("screenshot", "screenshot [name]", "save the screen as a PNG"),
    ("vid_restart", "vid_restart", "apply vid_fullscreen, vid_width and vid_height"),
    ("toggleconsole", "toggleconsole", "drop or raise the console"),
    ("togglemenu", "togglemenu", "open or close the menu"),
    ("cinematic", "cinematic <name>", "play a film from video/ (Q3's RoQ, Q2's .cin)"),
    ("levelselect", "levelselect", "open the level list (Q3's single-player menu)"),
    ("autoplay", "autoplay", "let the player bot play (again to take back control)"),
];

obj HostCvars {
    has skill: Cvar = Cvar(
            name="skill",
            reset_text="1",
            kind="int",
            low=0.0,
            high=4.0,
            flags=CVAR_ARCHIVE,
            aliases=["g_spSkill"],
            description="0 easy to 3 nightmare (4: Q3's Nightmare!), from the next level",
        ),
        god: Cvar = Cvar(
            name="qp_god",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="god mode for every level (the god command toggles it)",
        ),
        flyspeed: Cvar = Cvar(
            name="qp_flyspeed",
            reset_text="240",
            kind="float",
            low=60.0,
            high=1920.0,
            flags=CVAR_ARCHIVE,
            description="speed flying (noclip)",
        ),
        generated: Cvar = Cvar(
            name="qp_generated",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="play generated textures, sounds, models and music instead of the games' "
                "own (from the next level)",
        ),
        instagib: Cvar = Cvar(
            name="qp_instagib",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="any damage bursts a monster into gibs",
        ),
        overlay: Cvar = Cvar(
            name="qp_overlay",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="the diagnostic overlay",
        ),
        intro_played: Cvar = Cvar(
            name="com_introplayed",
            reset_text="0",
            kind="bool",
            flags=CVAR_ARCHIVE,
            description="Quake III's introduction has been shown",
        ),
        nextmap: Cvar = Cvar(name="nextmap", description="the command a film runs when it ends"),
        videos: Cvar = Cvar(
            name="g_spVideos",
            flags=CVAR_ARCHIVE,
            description="the Quake III tier films already shown",
        ),
        timelimit: Cvar = Cvar(
            name="timelimit",
            reset_text="0",
            kind="int",
            low=0.0,
            high=10000.0,
            flags=CVAR_ARCHIVE,
            description="minutes a Q3 match lasts (0: no limit); a tied score plays on",
        );
}

obj RenderTimes {
    has visible: float = 0.0,
        portal: float = 0.0,
        world: float = 0.0,
        models: float = 0.0,
        effects: float = 0.0,
        weapon: float = 0.0,
        hud: float = 0.0,
        present: float = 0.0;
}

obj App {
    has world: World,
        player: Player,
        renderer: Renderer,
        clock: Clock,
        smoke: bool = False,
        capture_frame: int = 0,
        capture_path: str = "",
        frames_run: int = 0,
        frames: FrameLog = FrameLog(),
        scripted: Intent | None = None,
        autoplay: PlanPlayer | None = None,
        last_think: int = 0,
        last_drawn: int = 0,
        level: Level = Level(),
        quake: QuakeRenderer = QuakeRenderer(),
        portal_target: PortalTarget = PortalTarget(),
        hud_models: HudModels = HudModels(),
        level_clocks: bool = False,
        level_falling: bool = False,
        level_flyers: bool = False,
        level_turrets: bool = False,
        player_trail: PlayerTrail | None = None,
        models: ModelScene = ModelScene(),
        effects: EffectScene = EffectScene(),
        flares: FlareRenderer = FlareRenderer(),
        viewweapon: ViewWeapon = ViewWeapon(),
        hud: HudRenderer = HudRenderer(),
        light_styles: LightStyles | None = None,
        style_serial: int = -1,
        pain_time: float = 0.0,
        pain_health: int = 0,
        simulation_time: float = 0.0,
        combat: CombatState = CombatState(),
        campaign: Campaign = Campaign(),
        audio: Feedback = Feedback(),
        menu: LevelMenu = LevelMenu(),
        skip_time: bool = False,
        fixed_dt: float = 0.0,
        drawless: bool = False,
        walking: bool = False,
        jump_pending: bool = False,
        arena_contacts: ArenaContactIndex = ArenaContactIndex(),
        physics_clock: Clock = Clock(tick_rate=1.0 / 120.0, max_ticks_per_frame=30),
        tick_blend: TickBlend = TickBlend(),
        movement_status: str = "F4: walk / fly",
        save_path: str = "",
        notice: str = "",
        notice_wait: float = 0.0,
        selected_item: str = "blaster",
        frame_dt: float = 0.0,
        quad_sound_wait: float = 0.0,
        show_scores: bool = False,
        arena_progress: ArenaProgress = ArenaProgress(),
        render_times: RenderTimes = RenderTimes(),
        frame_ticks: int = 0,
        frame_started: float = 0.0,
        frame_before: float = 0.0,
        frame_sim: float = 0.0,
        postgame: Postgame | None = None,
        postgame_clock: float = 0.0,
        award_log: AwardLog = AwardLog(),
        head_views: dict[str, Vec3] = {},
        view: ViewFeedback = ViewFeedback(),
        notify_lines: list[str] = [],
        notify_ages: list[float] = [],
        pickup_icon: str = "",
        pickup_name: str = "",
        pickup_time: float = 0.0,
        heard_hits: int = 0,
        sounds_settled: float = -1.0,
        ammo_warning: int = 0;

    has shell: Shell = Shell(),
        console: Console = Console(),
        keyboard: Keyboard = Keyboard(),
        controls: Controls = Controls(),
        host: HostCvars = HostCvars(),
        configured: bool = False,
        configured_game: str = "",
        stuffed: str = "",
        console_restore_mouse: bool = False,
        menu_requested: bool = False,
        quitting: bool = False;

    has staged_entities: dict[str, str] = {},
        workbench: Workbench = NoWorkbench(),
        quiet_load: bool = False,
        bench_keys: list[str] = [],
        bench_text: str = "",
        bench_shift: bool = False,
        bench_ctrl: bool = False,
        bench_alt: bool = False;

    has expedition_complete: bool = False,
        passion_run: Run | None = None,
        finale_text: str = "",
        finale_active: bool = False,
        intermission_text: str = "",
        pending_map: str = "",
        pending_spawn: str = "",
        pending_unit: bool = False,
        campaign_complete: bool = False,
        runes_message: bool = False,
        stats_screen: bool = False,
        stats_wait: float = 0.0,
        completed_time: float = 0.0,
        pending_text: str = "",
        total_monsters: int = 0,
        help_open: bool = False,
        inventory_open: bool = False,
        entry_save: str = "",
        cinematic: CinematicPlayer = CinematicPlayer(),
        cinematic_next: str = "",
        cinematic_spawn: str = "",
        cinematic_unit: bool = False,
        cinematic_resume: bool = False,
        pending_cinematic: str = "",
        opening: str = "",
        loading: bool = False,
        loading_black: bool = False;

    def begin_intermission(text: str);
    def begin_stats(destination: str, spawnpoint: str, unit: bool, text: str);
    def finish_stats;
    def draw_stats;
    def tally_line -> str;
    def help_layout -> str;
    def restart_level;
    def in_touch -> bool;
    def third_person -> bool;
    def record_entry;
    def begin_cinematic(
        film: str, destination: str, spawnpoint: str = "", unit: bool = False, resume: bool = False
    );
    def finish_cinematic;
    def draw_loading(game: str, name: str);
    def prepare_generated(game: str);
    def postgame_cinematic(board: Postgame) -> bool;
    def open_level_menu(select: str = "");
    def cinematic_step(dt: float) -> bool;
    def draw_cinematic;
    def game_asset(path: str) -> bytes;
    def start_level_music;
    def begin_podium(contest: ArenaMatch);
    def render_portal(faces: list[int]);
    def survey_level;
    def adjust_setting(direction: int);
    def reset_settings;
    def refresh_settings;
    def run;
    def start;
    def frame -> bool;
    def stop;
    def step -> bool;
    def switch_level;
    def passion_forge(name: str) -> Forge;
    def keep_passion_entry;
    def restart_passion -> bool;
    def passion_cleared;
    def passion_onward(asked: bool);
    def load_destination(
        game: str,
        name: str,
        spawnpoint: str = "",
        carry: bool = False,
        saved: str = "",
        new_unit: bool = False,
        session: Campaign | None = None,
        preserve_progress: bool = False,
    );
    def configure;
    def configure_game(game: str);
    def execute_commands -> bool;
    def host_command(args: list[str]);
    def handle_keys -> bool;
    def toggle_console;
    def read_config(name: str) -> str;
    def give(args: list[str]);
    def use_named(name: str);
    def impulse(number: int);
    def prompt_key(code: int) -> bool;
    def culling -> bool;
    def refresh_controls;
    def control_action(action: str);
    def grab_key(name: str);
    def save_bindings;
    def save_preferences;
    def quicksave(slot: str = "");
    def quickload(slot: str = "");
    def save_file(slot: str) -> str;
    def fly(intent: Intent, dt: float);
    def toggle_movement;
    def use_item(kind: str = "");
    def toggle_help;
    def teleport_actor(actor: Player);
    def tick_powerups(dt: float);
    def show_notice(message: str);
    def notify(message: str);
    def age_notify(seconds: float);
    def play_at(path: str, origin: Vec3);
    def combat_feedback;
    def draw_view_blend;
    def check_ammo;
    def selected_icon -> str;
    def draw_powerup_blend;
    def respawn_arena_player;
    def arena_lines(contest: ArenaMatch) -> list[str];
    def board_lines(contest: ArenaMatch) -> list[BoardLine];
    def finish_arena(contest: ArenaMatch, advance: bool = True);
    def settle_sounds;
    def following_arena -> str;
    def postgame_input(contest: ArenaMatch);
    def powerup_lines -> list[str];
    def prepare_presentation;
    def hud_status -> HudStatus;
    def render_frame;
    def render_bench;
    def smoke_step(frame: int) -> bool;
}
