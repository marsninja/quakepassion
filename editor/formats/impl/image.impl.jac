impl image_size(data: bytes, extension: str) -> tuple[int, int] {
    kind = extension.lower();
    if kind == ".png" {
        if len(data) < 24 or data[1] != 80 or data[2] != 78 or data[3] != 71 {
            return (0, 0);
        }
        return (
            (data[16] << 24) | (data[17] << 16) | (data[18] << 8) | data[19],
            (data[20] << 24) | (data[21] << 16) | (data[22] << 8) | data[23],
        );
    }
    if kind == ".tga" {
        if len(data) < 18 {
            return (0, 0);
        }
        return (data[12] | (data[13] << 8), data[14] | (data[15] << 8));
    }
    if kind == ".jpg" or kind == ".jpeg" {
        if len(data) < 4 or data[0] != 255 or data[1] != 216 {
            return (0, 0);
        }
        at = 2;
        while at + 9 < len(data) {
            if data[at] != 255 {
                at += 1;
                continue;
            }
            code = data[at + 1];
            if code == 255 {
                at += 1;
                continue;
            }
            if code >= 192 and code <= 207 and code != 196 and code != 200 and code != 204 {
                return ((data[at + 7] << 8) | data[at + 8], (data[at + 5] << 8) | data[at + 6]);
            }
            if code >= 208 and code <= 217 {
                at += 2;
                continue;
            }
            at += 2 + ((data[at + 2] << 8) | data[at + 3]);
        }
        return (0, 0);
    }
    if kind == ".bmp" {
        if len(data) < 26 or data[0] != 66 or data[1] != 77 {
            return (0, 0);
        }
        wide = data[18] | (data[19] << 8) | (data[20] << 16) | (data[21] << 24);
        tall = data[22] | (data[23] << 8) | (data[24] << 16) | (data[25] << 24);
        if tall >= 2147483648 {
            tall = 4294967296 - tall;
        }
        return (wide, tall) if wide < 65536 and tall < 65536 else (0, 0);
    }
    if kind == ".pcx" {
        if len(data) < 12 or data[0] != 10 {
            return (0, 0);
        }
        return (
            (data[8] | (data[9] << 8)) - (data[4] | (data[5] << 8)) + 1,
            (data[10] | (data[11] << 8)) - (data[6] | (data[7] << 8)) + 1,
        );
    }
    return (0, 0);
}

impl image_kind(name: str) -> str {
    low = name.lower();
    if low.endswith(".png") {
        return ".png";
    }
    if low.endswith(".tga") {
        return ".tga";
    }
    if low.endswith(".jpg") or low.endswith(".jpeg") {
        return ".jpg";
    }
    if low.endswith(".bmp") {
        return ".bmp";
    }
    if low.endswith(".pcx") {
        return ".pcx";
    }
    return "";
}
