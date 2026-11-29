impl Illumination.at(seconds: float) -> Illumination {
    if not self.glow {
        return self;
    }
    light = glow_pulse(self.ambient, seconds);
    return Illumination(
        enabled=self.enabled,
        ambient=light,
        directed=light,
        direction=self.direction,
        rear=self.rear,
        model_space=self.model_space,
    );
}

impl Illumination.shade(normal: Vec3) -> Vec3 {
    facing = normal.dot(self.direction);
    return self.ambient.add(self.directed.scale(facing if facing >= 0.0 else facing * self.rear));
}

impl glow_pulse(light: Vec3, seconds: float) -> Vec3 {
    pulse = 0.2 * math.sin(seconds * 7.0);
    return Vec3(
        x=max(light.x * 0.8, light.x + pulse),
        y=max(light.y * 0.8, light.y + pulse),
        z=max(light.z * 0.8, light.z + pulse),
    );
}

impl LightPointSource.light(point: Vec3, styles: dict[int, float]) -> Vec3 | None {
    return self.light_at(self.trace(point), styles);
}

impl LightPointSource.light_at(found: LightSpot, styles: dict[int, float]) -> Vec3 | None {
    if found.face < 0 {
        return None;
    }
    face = self.faces[found.face];
    if face.light_offset < 0 {
        return Vec3();
    }
    layer = face.light_width * face.light_height * self.channels;
    offset = face.light_offset + found.sample * self.channels;
    total = [0.0, 0.0, 0.0];
    for style in face.styles {
        value = styles.get(style, 1.0);
        for channel in range(3) {
            total[channel] += float(self.lightmaps[offset + (channel if self.channels == 3 else 0)])
                * value;
        }
        offset += layer;
    }
    return Vec3(x=total[0], y=total[1], z=total[2]);
}

impl shift_light(overbright: bool, red: int, green: int, blue: int) -> tuple[int, int, int] {
    if not overbright {
        return (min(255, red * 2), min(255, green * 2), min(255, blue * 2));
    }
    red = red * 4;
    green = green * 4;
    blue = blue * 4;
    brightest = max(red, max(green, blue));
    if brightest > 255 {
        red = red * 255 // brightest;
        green = green * 255 // brightest;
        blue = blue * 255 // brightest;
    }
    return (red, green, blue);
}

impl LightGrid.sample(point: Vec3) -> Illumination {
    local = point.sub(self.origin);
    spots = [local.x / self.size.x, local.y / self.size.y, local.z / self.size.z];
    cell: list[int] = [];
    fraction: list[float] = [];
    for axis in range(3) {
        whole = int(math.floor(spots[axis]));
        fraction.append(spots[axis] - float(whole));
        cell.append(max(0, min(self.bounds[axis] - 1, whole)));
    }
    ambient = Vec3();
    directed = Vec3();
    direction = Vec3();
    total = 0.0;
    for corner in range(8) {
        factor = 1.0;
        index = [cell[0], cell[1], cell[2]];
        for axis in range(3) {
            if corner & (1 << axis) != 0 {
                factor *= fraction[axis];
                index[axis] += 1;
            } else {
                factor *= 1.0 - fraction[axis];
            }
        }
        if index[0] >= self.bounds[0] or index[1] >= self.bounds[1] or index[2] >= self.bounds[2] {
            continue;
        }
        spot = (index[2] * self.bounds[1] + index[1]) * self.bounds[0] + index[0];
        light = self.ambient[spot];
        if light.x + light.y + light.z <= 0.0 {
            continue;
        }
        total += factor;
        ambient = ambient.add(light.scale(factor));
        directed = directed.add(self.directed[spot].scale(factor));
        direction = direction.add(self.directions[spot].scale(factor));
    }
    if total > 0.0 and total < 0.99 {
        ambient = ambient.scale(1.0 / total);
        directed = directed.scale(1.0 / total);
    }
    ambient = ambient.scale(0.6).add(Vec3(x=32.0, y=32.0, z=32.0));
    ambient = Vec3(x=min(255.0, ambient.x), y=min(255.0, ambient.y), z=min(255.0, ambient.z));
    return Illumination(
        enabled=True,
        ambient=ambient.scale(1.0 / 255.0),
        directed=directed.scale(1.0 / 255.0),
        direction=direction.normalized() if direction.length() > 0.00001 else Vec3(z=1.0),
    );
}

impl load_light_grid(
    data: bytes, mins: Vec3, maxs: Vec3, size: Vec3 = Vec3(x=64.0, y=64.0, z=128.0)
) -> LightGrid | None {
    grid = LightGrid(size=size);
    low = [mins.x, mins.y, mins.z];
    high = [maxs.x, maxs.y, maxs.z];
    steps = [size.x, size.y, size.z];
    origin: list[float] = [];
    for axis in range(3) {
        start = steps[axis] * math.ceil(low[axis] / steps[axis]);
        end = steps[axis] * math.floor(high[axis] / steps[axis]);
        origin.append(start);
        grid.bounds[axis] = int((end - start) / steps[axis]) + 1;
    }
    grid.origin = Vec3(x=origin[0], y=origin[1], z=origin[2]);
    count = grid.bounds[0] * grid.bounds[1] * grid.bounds[2];
    if count <= 0 or len(data) != count * 8 {
        return None;
    }
    for spot in range(count) {
        p = spot * 8;
        shade = shift_light(True, data[p], data[p + 1], data[p + 2]);
        grid.ambient.append(Vec3(x=float(shade[0]), y=float(shade[1]), z=float(shade[2])));
        shade = shift_light(True, data[p + 3], data[p + 4], data[p + 5]);
        grid.directed.append(Vec3(x=float(shade[0]), y=float(shade[1]), z=float(shade[2])));
        lat = float(data[p + 7]) * math.pi * 2.0 / 256.0;
        lng = float(data[p + 6]) * math.pi * 2.0 / 256.0;
        grid.directions.append(
            Vec3(x=math.cos(lat) * math.sin(lng), y=math.sin(lat) * math.sin(lng), z=math.cos(lng))
        );
    }
    return grid;
}

impl GatherLamps.start with LightRig entry {
    visit [-->];
}

impl GatherLamps.gather with Lamp entry {
    self.lamps.append(here);
}

impl ProbeRegion.sample(point: Vec3) -> Illumination {
    delta = point.sub(self.origin);
    coordinates = [delta.x / self.spacing.x, delta.y / self.spacing.y, delta.z / self.spacing.z];
    low: list[int] = [];
    fraction: list[float] = [];
    for axis in range(3) {
        last = self.counts[axis] - 1;
        value = max(0.0, min(float(last), coordinates[axis]));
        index = max(0, min(last - 1, int(math.floor(value))));
        low.append(index);
        fraction.append(max(0.0, min(1.0, value - float(index))) if last > 0 else 0.0);
    }
    result = Illumination(enabled=True, ambient=Vec3(), direction=Vec3());
    total = 0.0;
    for z in range(2) {
        for y in range(2) {
            for x in range(2) {
                px = min(self.counts[0] - 1, low[0] + x);
                py = min(self.counts[1] - 1, low[1] + y);
                pz = min(self.counts[2] - 1, low[2] + z);
                index = (pz * self.counts[1] + py) * self.counts[0] + px;
                if not self.valid[index] {
                    continue;
                }
                weight = (fraction[0] if x else 1.0 - fraction[0])
                    * (fraction[1] if y else 1.0 - fraction[1])
                    * (fraction[2] if z else 1.0 - fraction[2]);
                sample = self.samples[index];
                total += weight;
                result.ambient = result.ambient.add(sample.ambient.scale(weight));
                result.directed = result.directed.add(sample.directed.scale(weight));
                result.direction = result.direction.add(
                    sample.direction.scale(weight * sample.directed.length())
                );
            }
        }
    }
    if total < 0.00001 {
        return Illumination(enabled=True, ambient=Vec3(x=0.12, y=0.12, z=0.12));
    }
    result.ambient = result.ambient.scale(1.0 / total);
    result.directed = result.directed.scale(1.0 / total);
    result.direction = result.direction.normalized();
    return result;
}

impl Lighting.set_dynamic(lights: list[FlashLight]) {
    self.dynamic = lights;
    self.dynamic_version += 1;
}

impl Lighting.region_at(point: Vec3) -> int {
    if not self.lookup {
        return 0;
    }
    x = min(self.lookup_columns - 1, max(0, int(math.floor(point.x / self.lookup_cell))));
    y = min(self.lookup_rows - 1, max(0, int(math.floor(point.y / self.lookup_cell))));
    return self.lookup[y * self.lookup_columns + x];
}

impl Lighting.sample(point: Vec3, include_dynamic: bool = True) -> Illumination {
    grid = self.grid;
    if not self.regions and grid is None {
        return Illumination();
    }
    result = Illumination(enabled=True, ambient=Vec3(x=0.12, y=0.12, z=0.12));
    if grid is not None {
        result = grid.sample(point);
        if include_dynamic and self.dynamic {
            steer = result.direction.scale(result.directed.length());
            for flash in self.dynamic {
                toward = flash.origin.sub(point);
                distance = toward.length();
                power = 16.0 * flash.radius * flash.radius / (max(16.0, distance) ** 2) / 255.0;
                result.directed = result.directed.add(flash.color.scale(power));
                if distance > 0.00001 {
                    steer = steer.add(toward.scale(power / distance));
                }
            }
            if steer.length() > 0.00001 {
                result.direction = steer.normalized();
            }
        }
        return result;
    }
    index = self.region_at(point);
    if 0 <= index < len(self.regions) {
        result = self.regions[index].sample(point);
    }
    for flash in (self.dynamic if include_dynamic else []) {
        delta = flash.origin.sub(point);
        factor = max(0.0, 1.0 - delta.length() / flash.radius);
        result.ambient = result.ambient.add(flash.color.scale(factor * factor));
    }
    return result;
}

impl Lighting.light_model(
    origin: Vec3, yaw: float = 0.0, flags: int = 0, held: ModelLight | None = None
) -> Illumination {
    row = int(yaw * 16.0 / 360.0) & 15 if self.point is not None and self.game != "q1" else 0;
    clock = self.style_source;
    serial = clock.serial if clock is not None else -1;
    if held is not None
        and held.serial == serial
        and held.dynamic == self.dynamic_version
        and held.styles is self.styles
        and held.row == row
        and held.flags == flags
        and held.origin.x == origin.x
        and held.origin.y == origin.y
        and held.origin.z == origin.z
    {
        return held.result;
    }
    result = self.build_model_light(origin, row, flags, held);
    if held is not None {
        held.origin = Vec3(x=origin.x, y=origin.y, z=origin.z);
        held.row = row;
        held.flags = flags;
        held.serial = serial;
        held.dynamic = self.dynamic_version;
        held.styles = self.styles;
        held.result = result;
    }
    return result;
}

impl Lighting.build_model_light(
    origin: Vec3, row: int, flags: int, held: ModelLight | None
) -> Illumination {
    source = self.point;
    if source is not None {
        return self.quake_model_light(source, origin, flags, held)
            if self.game == "q1"
            else self.quake2_model_light(source, origin, row, flags, held);
    }
    result = self.sample(origin if self.grid is not None else origin.add(Vec3(z=16.0)));
    if flags & MODEL_LIGHT_VIEW != 0 and result.enabled {
        result.ambient = Vec3(
            x=max(0.1, result.ambient.x), y=max(0.1, result.ambient.y), z=max(0.1, result.ambient.z)
        );
    }
    return result;
}

impl Lighting.point_light(source: LightPointSource, origin: Vec3, held: ModelLight | None) -> Vec3
    | None {
    if held is None {
        return source.light(origin, self.styles);
    }
    spot = held.spot;
    if spot is None
        or held.spot_origin.x != origin.x
        or held.spot_origin.y != origin.y
        or held.spot_origin.z != origin.z
    {
        spot = source.trace(origin);
        held.spot = spot;
        held.spot_origin = Vec3(x=origin.x, y=origin.y, z=origin.z);
    }
    return source.light_at(spot, self.styles);
}

impl Lighting.quake_model_light(
    source: LightPointSource, origin: Vec3, flags: int, held: ModelLight | None = None
) -> Illumination {
    level = 255.0;
    if source.lightmaps {
        light = self.point_light(source, origin, held);
        level = 0.0 if light is None else math.floor(light.x);
    }
    if flags & MODEL_LIGHT_VIEW != 0 and level < 24.0 {
        level = 24.0;
    }
    ambient = level;
    shade = level;
    for flash in self.dynamic {
        add = flash.radius - flash.origin.sub(origin).length();
        if add > 0.0 {
            ambient += float(int(add));
        }
    }
    ambient = min(128.0, ambient);
    if ambient + shade > 192.0 {
        shade = 192.0 - ambient;
    }
    ambient = max(QUAKE_LIGHT_MIN, ambient);
    shade = max(0.0, shade);
    scale = 2.0 / 255.0;
    return Illumination(
        enabled=True,
        ambient=Vec3(x=ambient * scale, y=ambient * scale, z=ambient * scale),
        directed=Vec3(x=shade * scale, y=shade * scale, z=shade * scale),
        direction=Vec3(x=1.0),
    );
}

impl Lighting.quake2_model_light(
    source: LightPointSource, origin: Vec3, row: int, flags: int, held: ModelLight | None = None
) -> Illumination {
    color = Vec3(x=1.0, y=1.0, z=1.0);
    if flags & MODEL_LIGHT_FULLBRIGHT == 0 and source.lightmaps {
        light = self.point_light(source, origin, held);
        color = Vec3() if light is None else light.scale(1.0 / 255.0);
        for flash in self.dynamic {
            add = (flash.radius - origin.sub(flash.origin).length()) / 256.0;
            if add > 0.0 {
                color = color.add(flash.color.scale(add));
            }
        }
    }
    if flags & (MODEL_LIGHT_MINLIGHT | MODEL_LIGHT_VIEW) != 0
        and color.x <= 0.1
        and color.y <= 0.1
        and color.z <= 0.1
    {
        color = Vec3(x=0.1, y=0.1, z=0.1);
    }
    turn = float(row) / 16.0 * 2.0 * math.pi;
    light = color.scale(2.0);
    return Illumination(
        enabled=True,
        ambient=light,
        directed=light,
        direction=Vec3(x=math.cos(-turn), y=math.sin(-turn), z=1.0).normalized(),
        rear=QUAKE2_SHADE_REAR,
        model_space=True,
        glow=flags & MODEL_LIGHT_GLOW != 0,
    );
}

impl Occluder.visibility(point: Vec3, target: Vec3) -> float {
    return 1.0;
}

impl TraceOccluder.visibility(point: Vec3, target: Vec3) -> float {
    center = self.collision.trace_point(point, target, self.excluded);
    if not center.start_solid and center.fraction >= 1.0 {
        return 1.0;
    }
    result = 0.0;
    for offset in [-6.0, 6.0] {
        hit = self.collision.trace_point(point, target.add(Vec3(x=offset)), self.excluded);
        if not hit.start_solid and hit.fraction >= 1.0 {
            result += 0.5;
        }
    }
    return result;
}

impl irradiance(
    point: Vec3,
    normal: Vec3,
    lamps: list[Lamp],
    collision: CollisionMap,
    excluded: list[int],
    probe: bool = False,
) -> Illumination {
    return shade(
        point, normal, lamps, TraceOccluder(collision=collision, excluded=excluded), probe
    );
}

impl shade(
    point: Vec3, normal: Vec3, lamps: list[Lamp], occluder: Occluder, probe: bool = False
) -> Illumination {
    result = Illumination(ambient=Vec3(x=0.12, y=0.12, z=0.12), direction=Vec3());
    for lamp in lamps {
        delta = lamp.origin.sub(point);
        distance = delta.length();
        if distance >= lamp.radius {
            continue;
        }
        direction = delta.normalized();
        cosine = 1.0 if probe else max(0.0, normal.dot(direction));
        if cosine <= 0.0 {
            continue;
        }
        visibility = occluder.visibility(point, lamp.origin);
        if visibility <= 0.0 {
            continue;
        }
        factor = 1.0 - distance / lamp.radius;
        contribution = lamp.color.scale(
            lamp.strength * factor * (0.5 + 0.5 * cosine) * visibility
                if lamp.linear
                else lamp.strength * factor * factor * visibility * cosine,
        );
        result.directed = result.directed.add(contribution);
        result.direction = result.direction.add(direction.scale(contribution.length()));
    }
    result.direction = result.direction.normalized();
    if probe {
        result.ambient = result.ambient.add(result.directed.scale(0.25));
        result.directed = result.directed.scale(0.75);
    }
    return result;
}
