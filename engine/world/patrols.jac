edge Patrols: Opponent --> TrackPoint {}

edge Holds: Opponent --> TrackPoint {}

def touches_corner(enemy: Opponent, corner: TrackPoint) -> bool;
def pass_corner(enemy: Opponent, corner: TrackPoint) -> TrackPoint | None;

walker PatrolTick {
    has dt: float;

    can begin with World entry;

    can walk with Opponent entry;
}
