import os;
import subprocess;
import from pathlib { Path }

glob VIEW_MAPS: dict[str, list[str]] = {
    "q1": ["e1m1", "start", "e1m2", "e2m1", "e3m1", "e4m1"],
    "q2": ["base1", "base2", "base3"],
    "q3": ["q3dm1", "q3dm7", "q3tourney2"],
};

def check_views(game: str);

test "q1 maps draw, turn, move and cull alike" {
    if not wanted() {
        return;
    }
    check_views("q1");
}

test "q2 maps draw, turn, move and cull alike" {
    if not wanted() {
        return;
    }
    check_views("q2");
}

test "q3 maps draw, turn, move and cull alike" {
    if not wanted() {
        return;
    }
    check_views("q3");
}
