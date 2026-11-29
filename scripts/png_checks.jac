import struct;
import zlib;
import from pathlib { Path }

obj PngImage {
    has width: int,
        height: int,
        channels: int,
        pixels: bytes;
}

def read_png(path: Path) -> PngImage;

glob CAPTURE_WIDTH: int = 1280,
     CAPTURE_HEIGHT: int = 720;
def capture_scale(image: PngImage) -> float;
def scaled_pixels(image: PngImage, count: int) -> int;

def check_image(path: Path, minimum_colors: int = 65) -> PngImage;

def different_pixels(left: PngImage, right: PngImage) -> int;
