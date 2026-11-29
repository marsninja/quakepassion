impl script_shown(shaders: list[ShaderText]) -> str {
    return write_shaders(shaders).replace("\t", "    ").rstrip();
}

impl script_faults(text: str) -> list[ShaderFault] {
    read = read_shaders(text);
    found: list[ShaderFault] = list(read[1]);
    depth = 0;
    number = 0;
    named = "";
    waiting = "";
    for raw in text.split("\n") {
        number += 1;
        cut = raw.find("//");
        line = (raw[:cut] if cut >= 0 else raw).strip();
        if not line {
            continue;
        }
        for word in line.replace("{", "\n{\n").replace("}", "\n}\n").split("\n") {
            piece = word.strip();
            if not piece {
                continue;
            }
            if piece == "{" {
                if depth == 0 {
                    named = waiting or "(unnamed)";
                    waiting = "";
                }
                depth += 1;
            } elif piece == "}" {
                depth = max(0, depth - 1);
            } elif depth == 0 {
                waiting = piece;
            } elif depth <= 2 {
                wrong = line_fault(piece, depth == 2);
                if wrong {
                    found.append(
                        ShaderFault(line=number, words=named + ": " + wrong, shader=named)
                    );
                }
            }
        }
    }
    for shader in read[0] {
        for fault in shader_faults(shader) {
            if fault.words.endswith("has no picture (map, clampMap, animMap or videoMap)") {
                found.append(fault);
            }
        }
    }
    ordered: list[ShaderFault] = [];
    for fault in found {
        at = len(ordered);
        while at > 0 and ordered[at - 1].line > fault.line {
            at -= 1;
        }
        ordered.insert(at, fault);
    }
    return ordered;
}

impl script_sound(text: str) -> bool {
    return len(read_shaders(text)[1]) == 0;
}

impl shader_brief(shader: ShaderText) -> list[str] {
    said: list[str] = [shader.name];
    said.append(
        str(len(shader.lines)) + (" line" if len(shader.lines) == 1 else " lines") + " of its own"
    );
    for (number, stage) in enumerate(shader.stages) {
        picture = "no picture";
        blend = "";
        for line in stage.lines {
            words = line.split();
            key = words[0].lower() if len(words) > 0 else "";
            if key in ["map", "clampmap", "animmap", "videomap"] and len(words) > 1 {
                picture = words[-1] if key != "animmap" else " ".join(words[2:3]) + " ...";
            } elif key == "blendfunc" {
                blend = " ".join(words[1:]);
            }
        }
        said.append(
            "stage " + str(number) + ": " + picture + (" (" + blend + ")" if blend else "")
        );
    }
    return said;
}
