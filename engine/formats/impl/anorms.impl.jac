impl quake_vertex_normal(index: int) -> Vec3 {
    if index < 0 or index * 3 + 2 >= len(QUAKE_NORMAL_COMPONENTS) {
        return Vec3();
    }
    return Vec3(
        x=QUAKE_NORMAL_COMPONENTS[index * 3],
        y=QUAKE_NORMAL_COMPONENTS[index * 3 + 1],
        z=QUAKE_NORMAL_COMPONENTS[index * 3 + 2],
    );
}
