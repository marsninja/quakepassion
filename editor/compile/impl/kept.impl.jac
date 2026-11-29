impl keep_bake(
    made: LiveLevel, mark: str, plane_base: int, warned: int, lit_samples: int, vis: VisReport
) -> KeptBake {
    bsp = made.bsp;
    kept = KeptBake(
        mark=mark,
        face_count=len(bsp.faces),
        plane_base=plane_base,
        lit_samples=lit_samples,
        vis=vis,
    );
    kept.warnings = list(made.warnings[warned:]);
    if lit_samples > 0 {
        kept.lighting = bsp.lighting;
        kept.light_grid = bsp.light_grid;
        kept.light_notes = made.light_notes;
        for face in bsp.faces {
            kept.light_styles.append(list(face.styles));
            kept.light_places.extend([face.light_width, face.light_height, face.light_offset]);
            kept.light_uvs.append(list(face.light_uv));
            kept.colors.append(list(face.colors));
        }
    }
    if len(bsp.models) > 0 and bsp.models[0].head >= 0 {
        for plane in bsp.planes[plane_base:] {
            kept.cut_planes.extend([
                plane.normal.x,
                plane.normal.y,
                plane.normal.z,
                plane.distance,
            ]);
        }
        for branch in bsp.branches {
            kept.cut_branches.extend([branch.plane, branch.front, branch.back]);
        }
        for leaf in bsp.leaves {
            kept.cell_boxes.extend([
                leaf.mins.x,
                leaf.mins.y,
                leaf.mins.z,
                leaf.maxs.x,
                leaf.maxs.y,
                leaf.maxs.z,
            ]);
            kept.cell_faces.append(list(leaf.faces));
            kept.leaf_marks.extend([leaf.contents, leaf.cluster, leaf.area]);
        }
        kept.areas = bsp.areas;
        kept.shapes = made.shapes;
        kept.portals = made.portals;
        kept.portal_ends = made.portal_ends;
        kept.clusters = bsp.clusters;
        kept.cluster_bytes = bsp.cluster_bytes;
        kept.visibility = bsp.visibility;
        kept.head = bsp.models[0].head;
        kept.vis_leaf_count = bsp.models[0].vis_leaf_count;
    }
    return kept;
}

impl give_bake(made: LiveLevel, kept: KeptBake) -> bool {
    bsp = made.bsp;
    if len(bsp.faces) != kept.face_count
        or len(bsp.planes) != kept.plane_base
        or len(bsp.models) == 0
    {
        return False;
    }
    for warning in kept.warnings {
        made.warnings.append(warning);
    }
    if kept.lit_samples > 0 {
        world = bsp.models[0];
        last = world.first_face + world.face_count;
        for (index, face) in enumerate(bsp.faces) {
            if index >= world.first_face and index < last {
                face.light_width = kept.light_places[index * 3];
                face.light_height = kept.light_places[index * 3 + 1];
                face.light_offset = kept.light_places[index * 3 + 2];
                face.styles = list(kept.light_styles[index])
                    if index < len(kept.light_styles)
                    else [0];
                face.light_uv = list(kept.light_uvs[index]);
            }
            face.colors = list(kept.colors[index]);
        }
        bsp.lighting = kept.lighting;
        bsp.light_channels = 3;
        bsp.light_grid = kept.light_grid;
        made.light_notes = kept.light_notes;
    }
    if kept.head >= 0 {
        for index in range(len(kept.cut_planes) // 4) {
            bsp.planes.append(
                Plane(
                    normal=Vec3(
                        x=kept.cut_planes[index * 4],
                        y=kept.cut_planes[index * 4 + 1],
                        z=kept.cut_planes[index * 4 + 2],
                    ),
                    distance=kept.cut_planes[index * 4 + 3],
                ),
            );
        }
        bsp.branches = [];
        for index in range(len(kept.cut_branches) // 3) {
            bsp.branches.append(
                Branch(
                    plane=kept.cut_branches[index * 3],
                    front=kept.cut_branches[index * 3 + 1],
                    back=kept.cut_branches[index * 3 + 2],
                ),
            );
        }
        bsp.leaves = [];
        for index in range(len(kept.cell_faces)) {
            at = index * 6;
            bsp.leaves.append(
                Leaf(
                    contents=kept.leaf_marks[index * 3],
                    vis_offset=0,
                    mins=Vec3(
                        x=kept.cell_boxes[at], y=kept.cell_boxes[at + 1], z=kept.cell_boxes[at + 2]
                    ),
                    maxs=Vec3(
                        x=kept.cell_boxes[at + 3],
                        y=kept.cell_boxes[at + 4],
                        z=kept.cell_boxes[at + 5],
                    ),
                    cluster=kept.leaf_marks[index * 3 + 1],
                    area=kept.leaf_marks[index * 3 + 2],
                    faces=list(kept.cell_faces[index]),
                ),
            );
        }
        bsp.areas = [list(links) for links in kept.areas];
        if kept.areas {
            number = 0;
            for entity in bsp.entities {
                if entity.fields.get("classname", "") == "func_areaportal" {
                    number += 1;
                    entity.fields["style"] = str(number);
                }
            }
        }
        made.shapes = kept.shapes;
        made.portals = kept.portals;
        made.portal_ends = kept.portal_ends;
        bsp.clusters = kept.clusters;
        bsp.cluster_bytes = kept.cluster_bytes;
        bsp.visibility = kept.visibility;
        bsp.models[0].head = kept.head;
        bsp.models[0].vis_leaf_count = kept.vis_leaf_count;
    }
    return True;
}
