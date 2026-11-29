obj AABB {
    has mins: Vec3,
        maxs: Vec3;

    def contains(p: Vec3) -> bool;
    def center -> Vec3;
    def size -> Vec3;
    def distance(p: Vec3) -> float;
}
