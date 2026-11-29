import zipfile;

with entry {
    with zipfile.ZipFile("pak0.pk3") as archive {
        data = archive.read("maps/q3dm1.bsp");
        print(len(data));
    }
}
