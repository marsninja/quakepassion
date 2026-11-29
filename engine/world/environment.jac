walker EnvironmentTick {
    has game: str,
        dt: float,
        active: bool = True;

    can expose with Player entry;
}
