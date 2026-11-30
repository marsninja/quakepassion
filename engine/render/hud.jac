import math;

import from raylib {
    Image as HudImage2,
    Texture2D as HudTexture2,
    LoadImageFromMemory,
    LoadTextureFromImage,
    UnloadImage,
    rlBegin,
    rlColor4ub,
    rlDrawRenderBatchActive,
    rlEnd,
    rlLoadTexture,
    rlSetTexture,
    rlTexCoord2f,
    rlTextureParameters,
    rlUnloadTexture,
    rlVertex2f,
}

obj HudPic {
    has id: int = 0,
        width: int = 0,
        height: int = 0;
}

obj HudStatus {
    has game: str = "q1",
        health: int = 100,
        armor: int = 0,
        armor_ratio: float = 0.0,
        ammo: int = -1,
        ammo_kind: str = "",
        weapon: str = "",
        weapons: list[str] = [],
        ammo_counts: dict[str, int] = {},
        keys: list[str] = [],
        sigils: int = 0,
        powerups: list[str] = [],
        powerup_time: float = 0.0,
        pain: float = 0.0,
        head: str = "",
        firing: bool = False,
        score: int = 0,
        leader: int = 0,
        arena: bool = False,
        clock: float = 0.0,
        notify: list[str] = [],
        center: str = "",
        pickup_icon: str = "",
        pickup_name: str = "",
        pickup_fade: float = 0.0,
        selected_icon: str = "",
        ammo_warning: int = 0,
        armor_icon: str = "",
        flashes: int = 0,
        help_unread: bool = False,
        crosshair: bool = True,
        damage_age: float = -1.0,
        damage_x: float = 0.0;
}

obj HeadPose {
    has size: float = 60.0,
        shift: float = 0.0,
        yaw: float = 180.0,
        pitch: float = 0.0;
}

obj StatusHead {
    has random_state: int = 1,
        head_start_yaw: float = 180.0,
        head_end_yaw: float = 180.0,
        head_start_pitch: float = 0.0,
        head_end_pitch: float = 0.0,
        head_start_time: float = 0.0,
        head_end_time: float = 0.0;

    def random -> float;
    def pose(status: HudStatus) -> HeadPose;
}

obj InventoryRow {
    has bind: str = "",
        count: int = 0,
        name: str = "",
        selected: bool = False;
}

def loading_plaque_place(
    game: str, pic_width: int, pic_height: int, width: int, height: int, scale: float
) -> tuple[float, float];
def layout_tokens(layout: str) -> list[str];
def pad_number(value: int, digits: int) -> str;

obj HudRenderer {
    has pics: dict[str, HudPic] = {},
        game: str = "",
        ready: bool = False,
        three_d: bool = False,
        crosshair: Cvar = Cvar(
            name="crosshair",
            reset_text="1",
            kind="int",
            low=0.0,
            high=10.0,
            flags=CVAR_ARCHIVE,
            aliases=["cg_drawCrosshair"],
            description="draw the crosshair",
        ),
        style: Cvar = Cvar(
            name="scr_hudstyle",
            reset_text="1",
            kind="int",
            low=0.0,
            high=1.0,
            flags=CVAR_ARCHIVE,
            description="Quake HUD: 0 status bar, 1 corners",
        );

    def declare(shell: Shell);
    def corners -> bool;
    def shows_crosshair(status: HudStatus) -> bool;

    def add(name: str, texture: Texture);

    def has_pic(name: str) -> bool;
    def forget(name: str);
    def draw_loading_plaque(width: int, height: int);
    def flush;

    def close;
    def blit(
        name: str,
        x: float,
        y: float,
        w: float,
        h: float,
        tint: list[int] = [255, 255, 255, 255],
        u0: float = 0.0,
        v0: float = 0.0,
        u1: float = 1.0,
        v1: float = 1.0,
    );
    def pic(name: str, x: float, y: float, scale: float, tint: list[int] = [255, 255, 255, 255]);
    def view_inset(game: str, width: int, height: int) -> float;

    def draw(status: HudStatus, width: int, height: int);
    def chars(
        message: str,
        x: float,
        y: float,
        size: float,
        tint: list[int] = [255, 255, 255, 255],
        high: int = 0,
        tall: float = 0.0,
    );
    def colored_chars(message: str, x: float, y: float, size: float);
    def draw_notify(lines: list[str], game: str, width: int, height: int);
    def draw_messages(status: HudStatus, width: int, height: int);
    def q1_number(value: int, digits: int, x: float, y: float, scale: float, alt: bool);
    def q1_char(code: int, x: float, y: float, scale: float);
    def q1_face(status: HudStatus) -> str;
    def q1_crosshair(status: HudStatus, width: int, height: int, scale: float);
    def draw_q1_corners(status: HudStatus, width: int, height: int);

    def draw_q1(status: HudStatus, width: int, height: int);
    def q1_text(text: str, x: float, y: float, scale: float);
    def draw_q1_scores(
        kills: int,
        total: int,
        secrets: int,
        total_secrets: int,
        seconds: int,
        title: str,
        width: int,
        height: int,
    );
    def draw_q1_intermission(
        seconds: int,
        secrets: int,
        total_secrets: int,
        kills: int,
        total: int,
        width: int,
        height: int,
    );
    def q2_field(value: int, digits: int, x: float, y: float, scale: float, alt: bool);
    def q2_scale(height: int) -> float;
    def draw_layout(layout: str, width: int, height: int);
    def hud_string(text: str, x: float, y: float, scale: float, high: int);
    def draw_q2_inventory(rows: list[InventoryRow], clock: float, width: int, height: int);

    def draw_q2(status: HudStatus, width: int, height: int);
    def q3_field(value: int, digits: int, x: float, y: float, scale: float, tint: list[int]);

    def draw_q3(status: HudStatus, width: int, height: int);
}
