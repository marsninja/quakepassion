impl greys -> bytes {
    made = bytearray();
    for index in range(256) {
        made.append(index);
        made.append(index);
        made.append(index);
    }
    return bytes(made);
}

impl flat(width: int, height: int, red: int, green: int, blue: int) -> bytes {
    made = bytearray();
    for texel in range(width * height) {
        made.append(red);
        made.append(green);
        made.append(blue);
        made.append(255);
    }
    return bytes(made);
}
