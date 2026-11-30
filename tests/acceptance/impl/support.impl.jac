impl wanted -> bool {
    return os.getenv("QP_ACCEPTANCE", "") not in ["", "0"];
}

impl game_binary -> Path {
    binary = Path(os.getenv("QP_BINARY", "qp/qp")).resolve();
    assert binary.exists(), f"Build the game first (neojac build qp -o qp): {binary} is missing";
    return binary;
}
