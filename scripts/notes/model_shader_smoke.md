# model_shader_smoke

Q3 model shaders on the models that carry them: three pages of original
MD3s whose skins are shader scripts (lit and alpha-tested stages, specular
skins, custom blends, back-sided fluid, entity colour, deformVertexes), each
captured at two shader times (`model_shaders_<page>_<n>.png`). The two
captures of a page must differ: its scrolls, waves and deforms move.

    jac build scripts/model_shader_smoke.jac --native -o .jac/model-shader-smoke
    DYLD_LIBRARY_PATH=vendor .jac/model-shader-smoke

## GalleryModel

One gallery entry: a model, the frame it shows and how far it stands from
the next.

## draw_gallery

Draw `row` side by side in front of the eye at shader time `seconds`.
