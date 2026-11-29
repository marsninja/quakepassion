impl cinematic_rgba(pixels: bytes, palette: bytes) -> bytes {
    count = len(pixels);
    rgba = bytearray(count * 4);
    for index in range(count) {
        source = int(pixels[index]) * 3;
        target = index * 4;
        rgba[target] = palette[source];
        rgba[target + 1] = palette[source + 1];
        rgba[target + 2] = palette[source + 2];
        rgba[target + 3] = 255;
    }
    return bytes(rgba);
}

impl CinDecoder.next_picture -> FilmPicture | None {
    found = self.next_frame();
    if found is None {
        return None;
    }
    header = self.header;
    return FilmPicture(
        pixels=found.pixels,
        palette=found.palette,
        samples=found.samples,
        sound_rate=header.sound_rate,
        sound_width=header.sound_width,
        sound_channels=header.sound_channels,
    );
}

impl CinDecoder.next_frame -> CinFrame | None {
    if self.finished {
        return None;
    }
    if self.cursor + 4 > len(self.data) {
        self.finished = True;
        return None;
    }
    command = cin_i32(self.data, self.cursor);
    self.cursor += 4;
    if command == 2 {
        self.finished = True;
        return None;
    }
    if command == 1 {
        cin_require(self.data, self.cursor, 768);
        self.palette = self.data[self.cursor:self.cursor + 768];
        self.cursor += 768;
    }
    size = cin_i32(self.data, self.cursor);
    self.cursor += 4;
    if size > CIN_MAX_COMPRESSED or size < 1 {
        raise ValueError("Bad compressed frame size");
    }
    cin_require(self.data, self.cursor, size);
    compressed = self.data[self.cursor:self.cursor + size];
    self.cursor += size;
    header = self.header;
    start = self.frame * header.sound_rate // CIN_FRAME_RATE;
    end = (self.frame + 1) * header.sound_rate // CIN_FRAME_RATE;
    length = (end - start) * header.sound_width * header.sound_channels;
    stop = min(len(self.data), self.cursor + length);
    samples = self.data[self.cursor:stop];
    self.cursor = stop;
    pixels = huff1_decompress(self.nodes, self.roots, compressed);
    if len(pixels) != header.width * header.height {
        raise ValueError("Cinematic frame has the wrong size");
    }
    found = CinFrame(index=self.frame, pixels=pixels, palette=self.palette, samples=samples);
    self.frame += 1;
    return found;
}

impl cin_require(data: bytes, offset: int, size: int) {
    if offset < 0 or size < 0 or offset > len(data) or size > len(data) - offset {
        raise ValueError("Truncated cinematic");
    }
}

impl cin_i32(data: bytes, offset: int) -> int {
    cin_require(data, offset, 4);
    return int(struct.unpack("<i", data[offset:offset + 4])[0]);
}

impl open_cin(data: bytes) -> CinDecoder {
    header = CinHeader(
        width=cin_i32(data, 0),
        height=cin_i32(data, 4),
        sound_rate=cin_i32(data, 8),
        sound_width=cin_i32(data, 12),
        sound_channels=cin_i32(data, 16),
    );
    if header.width < 1 or header.width > 4096 or header.height < 1 or header.height > 4096 {
        raise ValueError("Invalid cinematic size");
    }
    if header.sound_rate < 0
        or header.sound_rate > 96000
        or header.sound_width not in [1, 2]
        or header.sound_channels not in [1, 2]
    {
        raise ValueError("Invalid cinematic sound format");
    }
    cin_require(data, 20, 65536);
    nodes: list[int] = [];
    roots: list[int] = [];
    for previous in range(256) {
        row = 20 + previous * 256;
        tree = huff1_tree(data[row:row + 256]);
        roots.append(tree[0]);
        nodes.extend(tree[1:]);
    }
    return CinDecoder(
        width=header.width,
        height=header.height,
        frame_rate=CIN_FRAME_RATE,
        trails=True,
        skip_after=1.0,
        data=data,
        header=header,
        nodes=nodes,
        roots=roots,
        cursor=20 + 65536,
        palette=bytes(768),
    );
}

impl huff1_tree(counts: bytes) -> list[int] {
    count: list[int] = [0] * 512;
    used: list[bool] = [False] * 512;
    for value in range(256) {
        count[value] = int(counts[value]);
    }
    children: list[int] = [0] * 512;
    total = 256;
    while total != 511 {
        slot = (total - 256) * 2;
        first = huff1_smallest(count, used, total);
        children[slot] = first;
        if first == -1 {
            break;
        }
        second = huff1_smallest(count, used, total);
        children[slot + 1] = second;
        if second == -1 {
            break;
        }
        count[total] = count[first] + count[second];
        total += 1;
    }
    tree: list[int] = [total - 1];
    tree.extend(children);
    return tree;
}

impl huff1_smallest(count: list[int], used: list[bool], total: int) -> int {
    best = 99999999;
    chosen = -1;
    for current in range(total) {
        if used[current] or count[current] == 0 {
            continue;
        }
        if count[current] < best {
            best = count[current];
            chosen = current;
        }
    }
    if chosen != -1 {
        used[chosen] = True;
    }
    return chosen;
}

impl huff1_decompress(nodes: list[int], roots: list[int], block: bytes) -> bytes {
    if len(block) < 4 {
        raise ValueError("Truncated cinematic frame");
    }
    remaining = int(block[0])
        | (int(block[1]) << 8)
        | (int(block[2]) << 16)
        | (int(block[3]) << 24);
    if remaining > 16777216 {
        raise ValueError("Cinematic frame too large");
    }
    output = bytearray(remaining);
    written = 0;
    table = 0;
    current = roots[0];
    position = 4;
    limit = len(block);
    while remaining > 0 {
        bits = int(block[position]) if position < limit else 0;
        if position > limit {
            raise ValueError("Cinematic frame overread");
        }
        position += 1;
        for bit in range(8) {
            if current < 256 {
                output[written] = current;
                written += 1;
                remaining -= 1;
                if remaining == 0 {
                    break;
                }
                table = current * 512;
                current = roots[current];
            }
            slot = table + (current - 256) * 2 + (bits & 1);
            if current < 256 or slot >= len(nodes) {
                raise ValueError("Corrupt cinematic Huffman tree");
            }
            current = nodes[slot];
            bits = bits >> 1;
        }
    }
    return bytes(output);
}
