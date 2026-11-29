impl bare(line: str) -> str {
    cut = line.find("//");
    return (line[:cut] if cut >= 0 else line).strip();
}

impl read_shaders(text: str) -> tuple[list[ShaderText], list[ShaderFault]] {
    shaders: list[ShaderText] = [];
    faults: list[ShaderFault] = [];
    depth = 0;
    waiting = "";
    waiting_line = 0;
    number = 0;
    for raw in text.split("\n") {
        number += 1;
        line = bare(raw);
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
                    if not waiting {
                        faults.append(
                            ShaderFault(
                                line=number, words="A brace opens with no shader's name before it"
                            ),
                        );
                        waiting = "(unnamed)";
                    }
                    shaders.append(
                        ShaderText(name=waiting, line=waiting_line if waiting_line > 0 else number)
                    );
                    waiting = "";
                    waiting_line = 0;
                } elif depth == 1 {
                    shaders[-1].stages.append(ShaderStage(line=number));
                } else {
                    faults.append(
                        ShaderFault(
                            line=number,
                            words="A brace opens inside a stage",
                            shader=shaders[-1].name,
                        ),
                    );
                }
                depth += 1;
            } elif piece == "}" {
                if depth == 0 {
                    faults.append(
                        ShaderFault(line=number, words="A brace closes that nothing opened")
                    );
                } else {
                    depth -= 1;
                }
            } elif depth == 0 {
                if waiting {
                    faults.append(
                        ShaderFault(
                            line=waiting_line,
                            words="The name " + waiting + " has no braces after it",
                            shader=waiting,
                        ),
                    );
                }
                waiting = piece;
                waiting_line = number;
            } elif depth == 1 {
                shaders[-1].lines.append(piece);
            } elif depth == 2 {
                shaders[-1].stages[-1].lines.append(piece);
            }
        }
    }
    if waiting {
        faults.append(
            ShaderFault(
                line=waiting_line,
                words="The name " + waiting + " has no braces after it",
                shader=waiting,
            ),
        );
    }
    if depth > 0 and len(shaders) > 0 {
        faults.append(
            ShaderFault(
                line=shaders[-1].line,
                words="The shader "
                    + shaders[-1].name
                    + " is not closed: "
                    + str(depth)
                    + " braces are still open at the end",
                shader=shaders[-1].name,
            ),
        );
    }
    return (shaders, faults);
}

impl write_shaders(shaders: list[ShaderText]) -> str {
    lines: list[str] = [];
    for shader in shaders {
        lines.append(shader.name);
        lines.append("{");
        for line in shader.lines {
            lines.append("\t" + line);
        }
        for stage in shader.stages {
            lines.append("\t{");
            for line in stage.lines {
                lines.append("\t\t" + line);
            }
            lines.append("\t}");
        }
        lines.append("}");
        lines.append("");
    }
    return "\n".join(lines);
}

impl directive(lines: list[str], key: str) -> str {
    for line in lines {
        words = line.split();
        if len(words) > 0 and words[0].lower() == key.lower() {
            return " ".join(words[1:]);
        }
    }
    return "";
}

impl with_directive(lines: list[str], key: str, value: str, also: str = "") -> list[str] {
    made: list[str] = [];
    placed = False;
    for line in lines {
        words = line.split();
        same = len(words) > 0
            and words[0].lower() == key.lower()
            and (not also or (len(words) > 1 and words[1].lower() == also.lower()));
        if not same {
            made.append(line);
        } elif value and not placed {
            made.append(key + " " + value);
            placed = True;
        }
    }
    if value and not placed {
        made.append(key + " " + value);
    }
    return made;
}

impl shader_named(shaders: list[ShaderText], name: str) -> ShaderText | None {
    for shader in shaders {
        if shader.name.lower() == name.lower() {
            return shader;
        }
    }
    return None;
}

impl line_fault(line: str, staged: bool) -> str {
    words = line.split();
    key = words[0].lower();
    rest = [word.lower() for word in words[1:]];
    if staged {
        if key not in STAGE_WORDS {
            return "A stage has no "
                + words[0]
                + (" (that is a line of the shader itself)" if key in SHADER_WORDS else "");
        }
    } elif key not in SHADER_WORDS and not key.startswith("qer_") and not key.startswith("q3map_") {
        return "A shader has no "
            + words[0]
            + (" (that is a line of a stage)" if key in STAGE_WORDS else "");
    }
    if key in ["map", "clampmap", "videomap"] and len(rest) != 1 {
        return words[0] + " takes one picture";
    }
    if key == "animmap" and (len(rest) < 2 or len(rest) > 9) {
        return "animMap takes how many frames a second and from one to eight pictures";
    }
    if key == "blendfunc" {
        if len(rest) == 1 and rest[0] in BLEND_NAMES {
            return "";
        }
        if len(rest) != 2 or rest[0] not in BLEND_FACTORS or rest[1] not in BLEND_FACTORS {
            return "blendFunc takes add, filter or blend, or two of the GL_ factors";
        }
    }
    if key in CHOICES and (len(rest) == 0 or rest[0] not in CHOICES[key]) {
        return words[0] + " takes one of: " + ", ".join(CHOICES[key]);
    }
    if key == "surfaceparm" and len(rest) != 1 {
        return "surfaceparm takes one word";
    }
    return "";
}

impl shader_faults(shader: ShaderText) -> list[ShaderFault] {
    found: list[ShaderFault] = [];
    for line in shader.lines {
        wrong = line_fault(line, False);
        if wrong {
            found.append(
                ShaderFault(line=shader.line, words=shader.name + ": " + wrong, shader=shader.name)
            );
        }
    }
    for (number, stage) in enumerate(shader.stages) {
        pictured = False;
        for line in stage.lines {
            wrong = line_fault(line, True);
            if wrong {
                found.append(
                    ShaderFault(
                        line=stage.line if stage.line > 0 else shader.line,
                        words=shader.name + " stage " + str(number) + ": " + wrong,
                        shader=shader.name,
                    ),
                );
            }
            if line.split()[0].lower() in ["map", "clampmap", "animmap", "videomap"] {
                pictured = True;
            }
        }
        if not pictured {
            found.append(
                ShaderFault(
                    line=stage.line if stage.line > 0 else shader.line,
                    words=shader.name
                        + " stage "
                        + str(number)
                        + " has no picture (map, clampMap, animMap or videoMap)",
                    shader=shader.name,
                ),
            );
        }
    }
    return found;
}
