impl lit(picture: bytes, width: int, x: int, y: int) -> bool {
    return picture[(y * width + x) * 4 + 3] == 255;
}
