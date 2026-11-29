def floor_aas -> Aas;

test "an origin on the floor plane is in the grounded area" {
    mesh = NavMesh(aas=floor_aas());
    assert mesh.aas.area_at(Vec3(z=24.0)) == 0;
    assert mesh.locate(Vec3(z=24.0)) == 1;
    assert mesh.locate(Vec3(z=25.0)) == 1;
}
