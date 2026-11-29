def skin_rect(room_w: int, room_h: int, wide: int, tall: int) -> list[int];
def skin_place(rect: list[int], x: int, y: int) -> list[float];
def place_nearest(uvs: list[float], u: float, v: float, reach: float) -> int;
def triangle_at(corners: list[int], uvs: list[float], u: float, v: float) -> int;
def place_frame(places: list[float], wide: float, tall: float) -> list[float];
def frame_fit(frame: list[float], w: int, h: int) -> list[float];
def place_pixel(frame: list[float], fit: list[float], s: float, t: float) -> list[int];
def pixel_place(frame: list[float], fit: list[float], x: int, y: int) -> list[float];
def place_at_pixel(
    frame: list[float], fit: list[float], places: list[float], x: int, y: int, reach: int = 7
) -> int;
