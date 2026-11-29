impl pattern_covers(pattern: str, x: int, y: int, grain: int = 4) -> bool {
    size = max(1, grain);
    if pattern == "checks" {
        return (x // size + y // size) % 2 == 0;
    }
    if pattern == "stripes" {
        return (y // size) % 2 == 0;
    }
    if pattern == "bars" {
        return (x // size) % 2 == 0;
    }
    if pattern == "dots" {
        cell = size * 2;
        across = float(x % cell) + 0.5 - float(size);
        down = float(y % cell) + 0.5 - float(size);
        reach = float(size) * 0.5;
        return across * across + down * down <= reach * reach;
    }
    return True;
}
