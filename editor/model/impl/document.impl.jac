impl Swing.start with Bone entry {
    if self.frame < len(here.heads) and self.frame < len(here.tails) {
        if self.turning {
            if not self.first {
                here.heads[self.frame] = point_swung(
                    here.heads[self.frame], self.pivot, self.axis, self.degrees
                );
            }
            here.tails[self.frame] = point_swung(
                here.tails[self.frame], self.pivot, self.axis, self.degrees
            );
        } else {
            here.heads[self.frame] = here.heads[self.frame].add(self.delta);
            here.tails[self.frame] = here.tails[self.frame].add(self.delta);
        }
    }
    self.first = False;
    visit [here ->:Holds:->];
    visit [here ->:Jointed:->];
}

impl Swing.gather with Grip entry {
    for part in [here ->:GripOf:->][?:Part] {
        place = -1;
        for (index, known) in enumerate(self.carried) {
            if known is part {
                place = index;
            }
        }
        if place < 0 {
            stood = [part ->:HasPose:->][?:Pose];
            self.carried.append(part);
            self.shares.append([0.0 for point in (stood[0].points if len(stood) > 0 else [])]);
            place = len(self.carried) - 1;
        }
        for (number, index) in enumerate(here.points) {
            if index >= 0 and index < len(self.shares[place]) {
                share = here.weights[number] if number < len(here.weights) else 1.0;
                self.shares[place][index] = min(1.0, self.shares[place][index] + share);
            }
        }
    }
}

impl Reshape.start with Part entry {
    self.corners = list(here.corners);
    self.uvs = list(here.uvs);
    self.made_corners = list(here.corners);
    self.made_uvs = list(here.uvs);
    visit [here ->:HasPose:->];
}

impl Reshape.shape with Pose entry {
    if self.only >= 0 and self.only != self.touched {
        self.touched += 1;
        return;
    }
    self.touched += 1;
    mesh = Mesh(points=here.points, corners=self.corners, uvs=self.uvs);
    made = mesh;
    if self.kind == "move" {
        made = mesh_moved(mesh, self.picks, self.vector);
    } elif self.kind == "turn" {
        made = mesh_turned(mesh, self.picks, self.pivot, self.axis, self.amount);
    } elif self.kind == "scale" {
        made = mesh_scaled(mesh, self.picks, self.pivot, self.vector);
    } elif self.kind == "mirror" {
        made = mesh_mirrored(mesh, self.axis, self.amount);
    } elif self.kind == "flip" {
        made = mesh_flipped(mesh, self.faces);
    } elif self.kind == "subdivide" {
        made = mesh_subdivided(mesh, self.faces, self.count, self.guide);
    } elif self.kind == "extrude" {
        made = mesh_extruded(mesh, self.faces, self.amount, self.bulk);
    } elif self.kind == "cut" {
        made = mesh_cut(mesh, self.faces, self.pivot, self.vector, self.guide);
    }
    here.points = made.points;
    self.made_corners = made.corners;
    self.made_uvs = made.uvs;
}

impl ModelDoc.parts -> list[Part] {
    return [self ->:HasPart:->][?:Part];
}

impl ModelDoc.tags -> list[Tag] {
    return [self ->:HasTag:->][?:Tag];
}

impl ModelDoc.poses(part: Part) -> list[Pose] {
    return [part ->:HasPose:->][?:Pose];
}

impl ModelDoc.frames -> int {
    held = self.parts();
    return len(self.poses(held[0])) if len(held) > 0 else 0;
}

impl ModelDoc.part -> Part | None {
    held = self.parts();
    if len(held) == 0 {
        return None;
    }
    return held[max(0, min(self.part_now, len(held) - 1))];
}

impl ModelDoc.mesh(part: Part, frame: int = -1) -> Mesh {
    stood = self.poses(part);
    if len(stood) == 0 {
        return Mesh(corners=list(part.corners), uvs=list(part.uvs));
    }
    at = self.frame if frame < 0 else frame;
    return Mesh(
        points=list(stood[max(0, min(at, len(stood) - 1))].points),
        corners=list(part.corners),
        uvs=list(part.uvs),
    );
}

impl ModelDoc.add_part(name: str, mesh: Mesh, skins: list[str] = []) -> Part {
    count = max(1, self.frames());
    names = [pose.name for pose in self.poses(self.parts()[0])]
        if len(self.parts()) > 0
        else ["frame 0"];
    part = Part(name=name, corners=list(mesh.corners), uvs=list(mesh.uvs), skins=list(skins));
    self +>:HasPart(index=len(self.parts())):+> part;
    for index in range(count) {
        part +>:HasPose(index=index):+> Pose(
            name=names[index] if index < len(names) else "frame " + str(index),
            points=list(mesh.points),
        );
    }
    self.part_now = len(self.parts()) - 1;
    self.dirty = True;
    self.revision += 1;
    return part;
}

impl ModelDoc.state(part: Part) -> PartState {
    return PartState(
        corners=list(part.corners),
        uvs=list(part.uvs),
        tints=list(part.tints),
        poses=[list(pose.points) for pose in self.poses(part)],
        picked_points=list(part.picked_points),
        picked_faces=list(part.picked_faces),
    );
}

impl ModelDoc.restore(part: Part, kept: PartState) {
    part.corners = list(kept.corners);
    part.uvs = list(kept.uvs);
    part.tints = list(kept.tints);
    part.picked_points = list(kept.picked_points);
    part.picked_faces = list(kept.picked_faces);
    for (index, pose) in enumerate(self.poses(part)) {
        if index < len(kept.poses) {
            pose.points = list(kept.poses[index]);
        }
    }
    self.dirty = True;
    self.revision += 1;
}

impl ModelDoc.reshape(tool: Reshape, label: str) -> bool {
    part = self.part();
    if part is None {
        return False;
    }
    before = self.state(part);
    tool.guide = self.mesh(part);
    part spawn tool;
    part.corners = tool.made_corners;
    part.uvs = tool.made_uvs;
    stood = self.poses(part);
    if len(part.tints) > 0
        and len(stood) > 0
        and len(before.poses) > 0
        and len(stood[0].points) != len(before.poses[0])
    {
        part.tints = tints_carried(before.poses[0], before.tints, stood[0].points);
    }
    after = self.state(part);
    if after.corners == before.corners and after.poses == before.poses {
        return False;
    }
    if after.corners != before.corners {
        part.picked_points = [];
        part.picked_faces = [];
        after = self.state(part);
    }
    self.done.append(ModelStep(label=label, part=part, before=before, after=after));
    if len(self.done) > self.limit {
        self.done = self.done[1:];
    }
    self.undone = [];
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.tint_points(picks: list[int], tint: int, label: str) -> bool {
    part = self.part();
    if part is None {
        return False;
    }
    stood = self.poses(part);
    count = len(stood[0].points) if len(stood) > 0 else 0;
    before = self.state(part);
    held = list(part.tints) if len(part.tints) == count else [-1 for each in range(count)];
    for index in picks {
        if index >= 0 and index < count {
            held[index] = tint;
        }
    }
    made = held if len([each for each in held if each >= 0]) > 0 else [];
    if made == part.tints {
        return False;
    }
    part.tints = made;
    self.done.append(ModelStep(label=label, part=part, before=before, after=self.state(part)));
    if len(self.done) > self.limit {
        self.done = self.done[1:];
    }
    self.undone = [];
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.reskin(uvs: list[float], label: str) -> bool {
    part = self.part();
    if part is None {
        return False;
    }
    stood = self.poses(part);
    count = len(stood[0].points) if len(stood) > 0 else 0;
    if len(uvs) != count * 2 or uvs == part.uvs {
        return False;
    }
    before = self.state(part);
    part.uvs = list(uvs);
    self.done.append(ModelStep(label=label, part=part, before=before, after=self.state(part)));
    if len(self.done) > self.limit {
        self.done = self.done[1:];
    }
    self.undone = [];
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.undo -> str {
    if len(self.done) == 0 {
        return "";
    }
    step = self.done.pop();
    self.restore(step.part, step.before);
    for more in step.rest {
        self.restore(more.part, more.before);
    }
    for kept in step.bones_before {
        kept.bone.heads = list(kept.heads);
        kept.bone.tails = list(kept.tails);
    }
    self.undone.append(step);
    return step.label;
}

impl ModelDoc.redo -> str {
    if len(self.undone) == 0 {
        return "";
    }
    step = self.undone.pop();
    self.restore(step.part, step.after);
    for more in step.rest {
        self.restore(more.part, more.after);
    }
    for kept in step.bones_after {
        kept.bone.heads = list(kept.heads);
        kept.bone.tails = list(kept.tails);
    }
    self.done.append(step);
    return step.label;
}

impl ModelDoc.pick_points(picks: list[int], add: bool = False) -> int {
    part = self.part();
    if part is None {
        return 0;
    }
    count = len(self.mesh(part).points);
    chosen = list(part.picked_points) if add else [];
    for index in picks {
        if index >= 0 and index < count and index not in chosen {
            chosen.append(index);
        }
    }
    part.picked_points = sorted(chosen);
    self.revision += 1;
    return len(part.picked_points);
}

impl ModelDoc.pick_faces(faces: list[int], add: bool = False) -> int {
    part = self.part();
    if part is None {
        return 0;
    }
    count = len(part.corners) // 3;
    chosen = list(part.picked_faces) if add else [];
    for index in faces {
        if index >= 0 and index < count and index not in chosen {
            chosen.append(index);
        }
    }
    part.picked_faces = sorted(chosen);
    part.picked_points = points_of_faces(self.mesh(part), part.picked_faces);
    self.revision += 1;
    return len(part.picked_faces);
}

impl ModelDoc.pick_facing(sight: Vec3, front: bool = True) -> int {
    part = self.part();
    if part is None {
        return 0;
    }
    return self.pick_faces(faces_toward(self.mesh(part), sight, front));
}

impl ModelDoc.picked_middle -> Vec3 {
    part = self.part();
    if part is None {
        return Vec3();
    }
    mesh = self.mesh(part);
    picks = part.picked_points if len(part.picked_points) > 0 else list(range(len(mesh.points)));
    if len(picks) == 0 {
        return Vec3();
    }
    total = Vec3();
    for index in picks {
        total = total.add(mesh.points[index]);
    }
    return total.scale(1.0 / float(len(picks)));
}

impl ModelDoc.bounds(frame: int = -1) -> list[Vec3] {
    far = 1000000.0;
    low = Vec3(x=far, y=far, z=far);
    high = Vec3(x=-far, y=-far, z=-far);
    for part in self.parts() {
        for point in self.mesh(part, frame).points {
            low = Vec3(x=min(low.x, point.x), y=min(low.y, point.y), z=min(low.z, point.z));
            high = Vec3(x=max(high.x, point.x), y=max(high.y, point.y), z=max(high.z, point.z));
        }
    }
    return [low, high] if low.x <= high.x else [Vec3(), Vec3()];
}

impl ModelDoc.faults -> list[str] {
    found: list[str] = [];
    count = self.frames();
    for part in self.parts() {
        for fault in mesh_faults(self.mesh(part, 0)) {
            found.append(part.name + ": " + fault);
        }
        stood = self.poses(part);
        if len(stood) != count {
            found.append(
                part.name + " has " + str(len(stood)) + " frames, the model " + str(count)
            );
        }
        for pose in stood {
            if len(pose.points) != len(stood[0].points) {
                found.append(
                    part.name + ": frame " + pose.name + " has other points than the first"
                );
                break;
            }
        }
    }
    return found;
}

impl ModelDoc.match_frames -> int {
    count = self.frames();
    changed = 0;
    for part in self.parts() {
        stood = self.poses(part);
        if len(stood) == count or len(stood) == 0 {
            continue;
        }
        for index in range(len(stood), count) {
            part +>:HasPose(index=index):+> Pose(
                name="frame " + str(index), points=list(stood[-1].points)
            );
        }
        for pose in stood[count:] {
            part del ->:HasPose:-> pose;
        }
        changed += 1;
    }
    if changed > 0 {
        self.dirty = True;
        self.revision += 1;
    }
    return changed;
}

impl ModelDoc.copy_frame(frame: int, name: str = "") -> int {
    count = self.frames();
    if frame < 0 or frame >= count {
        return -1;
    }
    for part in self.parts() {
        stood = self.poses(part);
        fresh = Pose(name=name or stood[frame].name + " copy", points=list(stood[frame].points));
        order = stood[:frame + 1] + [fresh] + stood[frame + 1:];
        for pose in stood {
            part del ->:HasPose:-> pose;
        }
        for (index, pose) in enumerate(order) {
            part +>:HasPose(index=index):+> pose;
        }
    }
    for tag in self.tags() {
        if frame < len(tag.origins) and frame < len(tag.axes) {
            tag.origins.insert(frame + 1, tag.origins[frame]);
            tag.axes.insert(frame + 1, list(tag.axes[frame]));
        }
    }
    for bone in self.bones() {
        if frame < len(bone.heads) and frame < len(bone.tails) {
            bone.heads.insert(frame + 1, bone.heads[frame]);
            bone.tails.insert(frame + 1, bone.tails[frame]);
        }
    }
    self.frame = frame + 1;
    self.dirty = True;
    self.revision += 1;
    return frame + 1;
}

impl ModelDoc.drop_frame(frame: int) -> bool {
    count = self.frames();
    if count <= 1 or frame < 0 or frame >= count {
        return False;
    }
    for part in self.parts() {
        stood = self.poses(part);
        if frame < len(stood) {
            part del ->:HasPose:-> stood[frame];
        }
    }
    for tag in self.tags() {
        if frame < len(tag.origins) and frame < len(tag.axes) {
            tag.origins.pop(frame);
            tag.axes.pop(frame);
        }
    }
    for bone in self.bones() {
        if frame < len(bone.heads) and frame < len(bone.tails) {
            bone.heads.pop(frame);
            bone.tails.pop(frame);
        }
    }
    self.frame = max(0, min(self.frame, count - 2));
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.move_frame(frame: int, to: int) -> bool {
    count = self.frames();
    if frame < 0 or frame >= count or to < 0 or to >= count or frame == to {
        return False;
    }
    for part in self.parts() {
        stood = self.poses(part);
        if frame >= len(stood) or to >= len(stood) {
            continue;
        }
        order = [pose for pose in stood if pose is not stood[frame]];
        order = order[:to] + [stood[frame]] + order[to:];
        for pose in stood {
            part del ->:HasPose:-> pose;
        }
        for (index, pose) in enumerate(order) {
            part +>:HasPose(index=index):+> pose;
        }
    }
    for tag in self.tags() {
        if frame < len(tag.origins) and to < len(tag.origins) {
            moved_at = tag.origins.pop(frame);
            tag.origins.insert(to, moved_at);
            moved_axes = tag.axes.pop(frame);
            tag.axes.insert(to, moved_axes);
        }
    }
    for bone in self.bones() {
        if frame < len(bone.heads) and to < len(bone.heads) and len(bone.tails) == len(bone.heads) {
            moved_head = bone.heads.pop(frame);
            bone.heads.insert(to, moved_head);
            moved_tail = bone.tails.pop(frame);
            bone.tails.insert(to, moved_tail);
        }
    }
    self.frame = to;
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.tag(name: str) -> Tag | None {
    for held in self.tags() {
        if held.name == name {
            return held;
        }
    }
    return None;
}

impl ModelDoc.add_tag(name: str, at: Vec3) -> Tag | None {
    if not name or self.tag(name) is not None {
        return None;
    }
    made = Tag(name=name);
    for index in range(max(1, self.frames())) {
        made.origins.append(at);
        made.axes.append([Vec3(x=1.0), Vec3(y=1.0), Vec3(z=1.0)]);
    }
    self +>:HasTag:+> made;
    self.dirty = True;
    self.revision += 1;
    return made;
}

impl ModelDoc.drop_tag(name: str) -> bool {
    held = self.tag(name);
    if held is None {
        return False;
    }
    self del ->:HasTag:-> held;
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.move_tag(name: str, at: Vec3, every: bool = False) -> bool {
    held = self.tag(name);
    if held is None {
        return False;
    }
    while len(held.origins) < self.frames() {
        held.origins.append(held.origins[-1] if len(held.origins) > 0 else at);
        held.axes.append([Vec3(x=1.0), Vec3(y=1.0), Vec3(z=1.0)]);
    }
    for index in range(len(held.origins)) {
        if every or index == self.frame {
            held.origins[index] = at;
        }
    }
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.turn_tag(name: str, axis: int, degrees: float, every: bool = False) -> bool {
    held = self.tag(name);
    if held is None or axis < 0 or axis > 2 or degrees % 360.0 == 0.0 {
        return False;
    }
    swing = math.radians(degrees);
    first = (axis + 1) % 3;
    second = (axis + 2) % 3;
    for index in range(len(held.axes)) {
        if not (every or index == self.frame) {
            continue;
        }
        turned: list[Vec3] = [];
        for way in held.axes[index] {
            parts = [way.x, way.y, way.z];
            kept = parts[first] * math.cos(swing) - parts[second] * math.sin(swing);
            parts[second] = parts[first] * math.sin(swing) + parts[second] * math.cos(swing);
            parts[first] = kept;
            turned.append(Vec3(x=parts[0], y=parts[1], z=parts[2]));
        }
        held.axes[index] = turned;
    }
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.name_frame(frame: int, name: str) -> bool {
    if frame < 0 or frame >= self.frames() or not name {
        return False;
    }
    for part in self.parts() {
        stood = self.poses(part);
        if frame < len(stood) {
            stood[frame].name = name;
        }
    }
    self.dirty = True;
    self.revision += 1;
    return True;
}

impl ModelDoc.frame_name(frame: int) -> str {
    held = self.parts();
    if len(held) == 0 {
        return "";
    }
    stood = self.poses(held[0]);
    return stood[frame].name if frame >= 0 and frame < len(stood) else "";
}

impl ModelDoc.bones -> list[Bone] {
    return [self ->:HasBone:->][?:Bone];
}
