import math;

import from vendor.raylib {
    obj Matrix {
        has m0: f32,
            m4: f32,
            m8: f32,
            m12: f32,
            m1: f32,
            m5: f32,
            m9: f32,
            m13: f32,
            m2: f32,
            m6: f32,
            m10: f32,
            m14: f32,
            m3: f32,
            m7: f32,
            m11: f32,
            m15: f32;
    }

    def rlGetMatrixProjection -> Matrix;
    def rlSetMatrixProjection(matrix: Matrix) -> None;
}

glob RAILGUN_REFIRE: float = 1.5;

obj ViewAsset {
    has rule: ViewWeaponRule,
        drawing: ModelRenderer,
        barrel: ModelRenderer = ModelRenderer(),
        flash: ModelRenderer = ModelRenderer(),
        hand: AnimatedModel = AnimatedModel();
}

obj ViewWeapon {
    has assets: dict[int, ViewAsset] = {},
        light: ModelLight = ModelLight(),
        selected: int = -1,
        shots: int = -1,
        fired_at: float = -100.0,
        switched_at: float = -100.0,
        switches: int = 0,
        holstered: int = -1,
        lowering: float = 0.0,
        raising: float = 0.0,
        shells: dict[str, ModelRenderer] = {},
        barrel_angle: float = 0.0,
        barrel_time: float = 0.0,
        barrel_spinning: bool = False,
        flash_roll: float = 0.0,
        animation: GunAnimation = GunAnimation();

    def upload(game: str, directory: str, rules: list[ViewWeaponRule]);
    def draw(
        player: Player,
        state: CombatState,
        seconds: float,
        lighting: Lighting,
        view: ViewPlacement,
        lift: float = 0.0,
    );
    def rule_for(slot: int) -> ViewWeaponRule | None;

    def close;
}
