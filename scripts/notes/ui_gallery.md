# ui_gallery

The studio's interface toolkit on its own: every widget in one window.

Builds in seconds (it needs none of the engine), so the toolkit can be
looked at and driven without loading a level:

    jac build scripts/ui_gallery.jac --native -o .jac/ui_gallery
    DYLD_LIBRARY_PATH=vendor .jac/ui_gallery

QP_UI_SCRIPT plays scripted input, one step a frame, then saves the window to
QP_UI_SHOT and exits. Steps are separated by ";": `move X Y`, `click X Y`,
`rclick X Y`, `double X Y`, `drag X0 Y0 X1 Y1`, `wheel N`, `key NAME`,
`type TEXT`, `idle N`.

## GALLERY_KEYS

The keys the gallery's fields understand, by raylib code.
