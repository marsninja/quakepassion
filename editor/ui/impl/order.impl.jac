impl moved_before(names: list[str], name: str, before: str = "") -> list[str] {
    if name == before {
        return list(names) if name in names else list(names) + [name];
    }
    rest = [other for other in names if other != name];
    if before in rest {
        place = rest.index(before);
        return rest[:place] + [name] + rest[place:];
    }
    return rest + [name];
}
