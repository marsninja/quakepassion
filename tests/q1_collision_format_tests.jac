import struct;

def collision_bsp(clip: bytes, head: int = 0, vis_offset: int = -1) -> bytes;

test "Q1 standing hull uses model head one and signed contents" {
    bsp = parse_bsp(collision_bsp(struct.pack("<i2h", 0, -1, -2)));
    assert bsp.models[0].player_hull == 0;
    assert len(bsp.clipnodes) == 1;
    assert bsp.clipnodes[0].front == -1 and bsp.clipnodes[0].back == -2;
}

test "Q1 invalid collision plane child and truncated records reject" {
    for clip in [struct.pack("<i2h", 1, -1, -2), struct.pack("<i2h", 0, 1, -2), b"\x00"] {
        failed = False;
        try {
            parse_bsp(collision_bsp(clip));
        } except ValueError {
            failed = True;
        }
        assert failed;
    }
}

test "Q1 out of range standing hull root rejects" {
    failed = False;
    try {
        parse_bsp(collision_bsp(struct.pack("<i2h", 0, -1, -2), 4));
    } except ValueError {
        failed = True;
    }
    assert failed;
}

test "standalone Q1 brush assets may point to zero in an absent visibility lump" {
    bsp = parse_bsp(collision_bsp(struct.pack("<i2h", 0, -1, -2), vis_offset=0));
    assert bsp.leaves[0].vis_offset == -1;
    failed = False;
    try {
        parse_bsp(collision_bsp(struct.pack("<i2h", 0, -1, -2), vis_offset=1));
    } except ValueError {
        failed = True;
    }
    assert failed;
}
