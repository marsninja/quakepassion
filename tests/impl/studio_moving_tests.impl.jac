impl numbered -> bytes {
    made = bytearray(8 * 8 * 4);
    for at in range(64) {
        made[at * 4] = u8(at);
        made[at * 4 + 3] = u8(255);
    }
    return bytes(made);
}
