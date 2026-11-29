node Area {}

walker Flood {
    has visited: int = 0;
    can flood with Area entry;
}

with entry {
    a = Area();
    a ++> Area();
    for i in range(10000) {
        result = a spawn Flood();
        assert result.visited == 2;
    }
}
