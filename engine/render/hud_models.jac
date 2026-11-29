import math;

glob ICON_RESOLUTION: int = 256;
def icon_projection -> Matrix;
def head_view(renderer: ModelRenderer, offset: Vec3 = Vec3()) -> Vec3;

obj HudModels {
    has ammo: dict[str, ModelRenderer] = {},
        armor: ModelRenderer | None = None,
        head: ModelRenderer | None = None,
        head_origin: Vec3 = Vec3(),
        target: PortalTarget = PortalTarget(),
        status_head: StatusHead = StatusHead();

    def ready -> bool;
    def set_head(renderer: ModelRenderer, offset: Vec3 = Vec3());
    def draw(hud: HudRenderer, status: HudStatus, width: int, height: int);

    def draw_head(
        hud: HudRenderer, status: HudStatus, x: float, scale: float, width: int, height: int
    );
    def icon(
        hud: HudRenderer,
        model: ModelRenderer,
        origin: Vec3,
        yaw: float,
        pitch: float,
        x: float,
        y: float,
        size: float,
        width: int,
        height: int,
        seconds: float = 0.0,
    );

    def close;
}
