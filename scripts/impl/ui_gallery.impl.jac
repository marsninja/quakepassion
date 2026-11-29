impl gallery_script(source: UiSource, text: str) {
    for line in text.split(";") {
        words = line.split();
        if not words {
            continue;
        }
        kind = words[0];
        if kind == "move" {
            source.script(UiStep(kind="move", x=int(words[1]), y=int(words[2])));
        } elif kind == "click" or kind == "rclick" or kind == "double" {
            script_click(
                source, int(words[1]), int(words[2]), 1 if kind == "rclick" else 0, kind == "double"
            );
        } elif kind == "drag" {
            script_drag(source, int(words[1]), int(words[2]), int(words[3]), int(words[4]));
        } elif kind == "wheel" {
            source.script(UiStep(kind="wheel", amount=float(words[1])));
        } elif kind == "key" {
            source.script(UiStep(kind="key", words=words[1]));
        } elif kind == "type" {
            source.script(UiStep(kind="type", words=" ".join(words[1:])));
        } elif kind == "idle" {
            for _ in range(int(words[1])) {
                source.script(UiStep(kind="idle"));
            }
        }
    }
}

impl gallery_shot(path: str) {
    width = GetRenderWidth();
    height = GetRenderHeight();
    pixels = rlReadScreenPixels(width, height);
    if not pixels.is_null() {
        ExportImage(
            GalleryImage(data=pixels, width=width, height=height, mipmaps=i32(1), format=i32(7)),
            path,
        );
        MemFree(pixels);
    }
}
