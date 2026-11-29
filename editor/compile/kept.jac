obj KeptBake {
    has mark: str = "",
        face_count: int = 0,
        plane_base: int = 0,
        lit_samples: int = 0,
        lighting: bytes = b"",
        light_places: list[int] = [],
        light_uvs: list[list[float]] = [],
        colors: list[list[int]] = [],
        light_styles: list[list[int]] = [],
        light_grid: bytes = b"",
        light_notes: str = "",
        warnings: list[str] = [],
        vis: VisReport = VisReport(),
        cut_planes: list[float] = [],
        cut_branches: list[int] = [],
        cell_boxes: list[float] = [],
        cell_faces: list[list[int]] = [],
        clusters: int = 0,
        cluster_bytes: int = 0,
        visibility: bytes = b"",
        head: int = -1,
        vis_leaf_count: int = 0,
        leaf_marks: list[int] = [],
        areas: list[list[AreaLink]] = [],
        shapes: list[list[list[Vec3]]] = [],
        portals: list[list[Vec3]] = [],
        portal_ends: list[int] = [];
}

def keep_bake(
    made: LiveLevel, mark: str, plane_base: int, warned: int, lit_samples: int, vis: VisReport
) -> KeptBake;
def give_bake(made: LiveLevel, kept: KeptBake) -> bool;
