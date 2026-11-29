import math;
import struct;

glob FILM_SIGNATURE: bytes = b"QPFILM1\n",
     FILM_WIDTH: int = 320,
     FILM_HEIGHT: int = 240,
     FILM_RATE: int = 15,
     FILM_SOUND_RATE: int = 22050;
def film_title(name: str) -> str;
def film_recipe(name: str, seconds: float) -> bytes;

def is_film_recipe(data: bytes) -> bool;

obj GeneratedFilm(Film) {
    has title: str = "",
        seconds: float = 6.0,
        seed: int = 0,
        title_pixels: Picture | None = None;

    def postinit;

    def next_picture -> FilmPicture | None;
}

def open_generated_film(data: bytes) -> GeneratedFilm;
