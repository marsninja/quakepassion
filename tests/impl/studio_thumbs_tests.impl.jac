impl drawn(picture: bytes) -> int {
    return len([at for at in range(3, len(picture), 4) if int(picture[at]) == 255]);
}
