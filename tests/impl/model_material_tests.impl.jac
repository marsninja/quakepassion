impl shader_archive(images: list[str], scripts: str) -> Pk3Assets {
    buffer = io.BytesIO();
    with ZipFile(buffer, "w") as packed {
        for name in images {
            packed.writestr(name, b"image");
        }
    }
    assets = Pk3Assets(archives=[ZipFile(buffer)]);
    for name in images {
        assets.owners[name] = 0;
        assets.canonical_names[name.lower()] = name;
    }
    assets.parse_shaders(scripts);
    return assets;
}

impl planned_stage(stage: ModelStage) -> UploadedStage {
    planned = UploadedStage(
        texture=1,
        surface=0,
        environment=stage.environment,
        blend=stage.blend,
        source=stage,
        cull=stage.cull,
    );
    planned.plan();
    return planned;
}
