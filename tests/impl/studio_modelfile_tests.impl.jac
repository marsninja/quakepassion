impl about(a: float, b: float, slack: float = 0.01) -> bool {
    return abs(a - b) < slack;
}

impl crate -> Mesh {
    made = Mesh();
    for z in [0.0, 16.0] {
        for (x, y) in [(0.0, 0.0), (64.0, 0.0), (64.0, 32.0), (0.0, 32.0)] {
            made.points.append(Vec3(x=x, y=y, z=z));
            made.uvs.append(x / 64.0);
            made.uvs.append(y / 32.0);
        }
    }
    made.corners = [
        0, 2, 1, 0, 3, 2, 4, 5, 6, 4, 6, 7, 0, 1, 5, 0, 5, 4, 1, 2, 6, 1, 6, 5, 2, 3, 7, 2, 7, 6, 3,
        0, 4, 3, 4, 7,
    ];
    return made;
}

impl lifting -> ModelDoc {
    doc = ModelDoc(name="crate");
    doc.add_part("box", crate(), ["skins/crate"]);
    assert doc.copy_frame(0, "half") == 1 and doc.copy_frame(1, "open") == 2;
    for frame in [1, 2] {
        doc.frame = frame;
        doc.pick_faces([2, 3]);
        assert doc.reshape(
            Reshape(
                kind="move",
                picks=doc.parts()[0].picked_points,
                vector=Vec3(z=8.0 * float(frame)),
                only=frame,
            ),
            "Lift",
        );
    }
    doc.frame = 0;
    doc.pick_points([]);
    return doc;
}
