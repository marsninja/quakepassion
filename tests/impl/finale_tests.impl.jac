impl circuit(world: World) -> TeleportTrain {
    a = TrackPoint(entity=1, name="a", origin=Vec3());
    b = TrackPoint(entity=2, name="b", origin=Vec3(x=100.0));
    c = TrackPoint(entity=3, name="c", origin=Vec3(x=100.0, y=100.0));
    a +>:TrackNext:+> b;
    b +>:TrackNext:+> c;
    c +>:TrackNext:+> a;
    for point in [a, b, c] {
        world +>:HasTrack:+> point;
    }
    train = TeleportTrain(entity=9, current=a, speed=200.0, pos=Vec3());
    world +>:HasTeleportTrain:+> train;
    return train;
}
