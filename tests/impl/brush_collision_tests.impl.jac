impl brush_map(game: str, contents: int) -> Bsp {
    return Bsp(
        game=game,
        planes=[
            Plane(normal=Vec3(x=1.0), distance=10.0),
            Plane(normal=Vec3(x=-1.0), distance=10.0),
            Plane(normal=Vec3(y=1.0), distance=10.0),
            Plane(normal=Vec3(y=-1.0), distance=10.0),
            Plane(normal=Vec3(z=1.0), distance=0.0),
            Plane(normal=Vec3(z=-1.0), distance=10.0),
        ],
        brushes=[Brush(planes=[0, 1, 2, 3, 4, 5], contents=contents)],
        models=[Model(head=0, first_face=0, face_count=0, brushes=[0])],
    );
}
