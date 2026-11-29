impl capture(
    renderer: Renderer, model: AnimatedModel, skins: list[Texture], name: str, seconds: float = 0.0
) {
    drawing = ModelRenderer();
    drawing.upload(model, skins);
    for i in range(3) {
        renderer.begin_frame(Vec3(x=100.0, z=24.0), 3.14159265359, -0.1);
        drawing.draw(Vec3(), 0.4, eye=Vec3(x=100.0, z=24.0), seconds=seconds);
        renderer.end_scene();
        renderer.end_frame();
    }
    renderer.screenshot("qp_model_" + name + ".png");
    drawing.close();
    print("MODEL RENDER PASS", name);
}
