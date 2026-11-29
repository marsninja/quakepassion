impl test_area(index: int, faces: list[int]) -> BspArea {
    return BspArea(
        name=str(index), bounds=AABB(mins=Vec3(), maxs=Vec3()), index=index, faces=faces
    );
}
