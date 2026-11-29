# passion_blueprint

Read originals as blueprints and say how each splits: its grid, its
regions (cells, box, what they hold) and the doors between them.

    jac build scripts/passion_blueprint.jac --native -o .jac/qp-blueprint
    QP_BLUEPRINTS="q1:e1m1 q1:e1m2" DYLD_LIBRARY_PATH=vendor .jac/qp-blueprint

## with entry

The region on each side of a cell column: QP_COLUMN="spec x y".
