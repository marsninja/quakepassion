impl near(a: Vec3, b: Vec3, slack: float = 0.001) -> bool {
    return a.sub(b).length() < slack;
}

impl column -> Mesh {
    made = Mesh();
    for z in [0.0, 16.0, 32.0] {
        for (x, y) in [(-4.0, -4.0), (4.0, -4.0), (4.0, 4.0), (-4.0, 4.0)] {
            made.points.append(Vec3(x=x, y=y, z=z));
            made.uvs.append((x + 4.0) / 8.0);
            made.uvs.append(z / 32.0);
        }
    }
    for ring in [0, 4] {
        for side in range(4) {
            a = ring + side;
            b = ring + (side + 1) % 4;
            made.corners += [a, b, b + 4, a, b + 4, a + 4];
        }
    }
    return made;
}

impl arm -> ModelDoc {
    doc = ModelDoc(name="arm");
    doc.add_part("column", column(), ["skins/arm"]);
    upper = doc.add_bone("upper", Vec3(), Vec3(z=16.0));
    assert upper is not None;
    fore = doc.continue_bone("upper", "fore", Vec3(z=32.0));
    assert fore is not None;
    assert doc.hold_nearest() == 12;
    return doc;
}
