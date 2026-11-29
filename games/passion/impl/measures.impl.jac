impl original_measures(spec: str) -> list[float] {
    return ORIGINAL_MEASURES.get(spec.split(":")[-1], [36.0, 0.7]);
}
