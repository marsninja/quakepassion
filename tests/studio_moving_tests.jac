test "Quake's liquids are known by the star their names begin with" {
    assert warps_name("q1:e1m1/*water0") and warps_name("*lava1") and warps_name("q1:*slime");
    assert not warps_name("q1:e1m1/+0slip")
        and not warps_name("q2:e1u1/water1")
        and not warps_name("star*");
}

test "a row of frames goes round at its game's pace, each frame beginning from itself" {
    assert frames_rate("q1:e1m1/+0slip") == 5.0 and frames_rate("q2:e1u1/comp1_1") == 2.0;
    assert frame_now(4, 0.0, 5.0) == 0
        and frame_now(4, 0.21, 5.0) == 1
        and frame_now(4, 0.81, 5.0) == 0;
    assert frame_now(4, 0.0, 5.0, 2) == 2
        and frame_now(4, 0.21, 5.0, 2) == 3
        and frame_now(4, 0.41, 5.0, 2) == 0;
    assert frame_now(1, 9.0, 5.0) == 0 and frame_now(0, 9.0, 5.0) == 0;
}

def numbered -> bytes;

test "a warped picture has every texel pushed along its row and its column by a wave" {
    still = numbered();
    moved = warped(still, 8, 8, 0.0);
    assert len(moved) == len(still) and moved != still;
    assert int(moved[0]) == 0;
    assert int(moved[(2 * 8 + 0) * 4]) == 2 * 8 + 1 and int(moved[(0 * 8 + 2) * 4]) == 1 * 8 + 2;
    assert sorted([int(moved[at * 4]) for at in range(64)])[0] >= 0 and int(moved[3]) == 255;
    assert warped(still, 8, 8, 1.5) != moved;
    assert warped(b"abc", 8, 8, 0.0) == b"abc";
}
