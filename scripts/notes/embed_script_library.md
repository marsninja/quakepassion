# embed_script_library

Write editor/document/scriptlib.jac from editor/userland/qp.jac.

The studio is one native program: the library a project's scripts import
is kept inside it as text and written beside the scripts when they are run.
This turns the library's source into that text. Run it from the repo root
after changing editor/userland/qp.jac:

    jac run scripts/embed_script_library.jac
