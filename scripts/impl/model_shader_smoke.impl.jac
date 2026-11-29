impl gallery_model(
    loaded: ModelAsset, frame: int = 0, width: float = 40.0, lift: float = 0.0
) -> GalleryModel {
    drawing = ModelRenderer();
    drawing.upload(loaded.model, loaded.skins);
    return GalleryModel(
        drawing=drawing, frame=min(frame, max(0, drawing.frame_count - 1)), width=width, lift=lift
    );
}

impl draw_gallery(
    renderer: Renderer, row: list[GalleryModel], seconds: float, light: Illumination, name: str
) {
    total = 0.0;
    for shown in row {
        total += shown.width;
    }
    eye = Vec3(x=-max(90.0, total * 0.42), z=10.0);
    for frame in range(3) {
        renderer.begin_frame(eye, 0.0, 0.0);
        at = total * 0.5;
        for shown in row {
            at -= shown.width * 0.5;
            shown.drawing.draw(
                Vec3(y=at, z=shown.lift),
                2.5,
                shown.frame,
                shown.frame,
                0.0,
                eye=eye,
                seconds=seconds,
                illumination=light,
                entity_color=[1.0, 0.5, 0.0, 1.0],
            );
            at -= shown.width * 0.5;
        }
        renderer.end_scene();
        if frame == 2 {
            renderer.screenshot(name);
        }
        renderer.end_frame();
    }
}
