impl recipe_steps(words: str) -> list[str] {
    steps: list[str] = [];
    for part in words.split(";") {
        step = part.strip();
        if step {
            steps.append(step);
        }
    }
    return steps;
}

impl step_line(template: str, map_path: str) -> str {
    cut = map_path.rfind("/");
    folder = map_path[:cut] if cut > 0 else ".";
    name = map_path[cut + 1:];
    dot = name.rfind(".");
    if dot > 0 {
        name = name[:dot];
    }
    whole = "\"" + map_path + "\"" if " " in map_path else map_path;
    return template.replace("%map%", whole).replace("%dir%", folder).replace("%name%", name);
}

impl number_after(line: str, word: str) -> int {
    at = line.find(word);
    while at >= 0 {
        index = at + len(word);
        while index < len(line) and line[index] in " #:=(\t" {
            index += 1;
        }
        digits = "";
        while index < len(line) and line[index].isdigit() {
            digits += line[index];
            index += 1;
        }
        if digits {
            return int(digits);
        }
        at = line.find(word, at + len(word));
    }
    return -1;
}

impl place_of_line(map_text: str, number: int) -> Place | None {
    entity = -1;
    brush = -1;
    count = 0;
    for line in map_text.split("\n") {
        count += 1;
        if count > number {
            break;
        }
        if line.startswith("// entity ") {
            entity = number_after(line, "entity");
            brush = -1;
        } elif line.startswith("// brush ") {
            brush = number_after(line, "brush");
        }
    }
    if entity < 0 or number > count {
        return None;
    }
    return Place(entity=entity, brush=brush);
}

impl places_named(text: str, map_text: str = "") -> list[Place] {
    found: list[Place] = [];
    for raw in text.split("\n") {
        said = raw.strip();
        if not said {
            continue;
        }
        lower = said.lower();
        entity = number_after(lower, "entity");
        if entity >= 0 {
            found.append(Place(entity=entity, brush=number_after(lower, "brush"), words=said));
            continue;
        }
        line = number_after(lower, "line");
        if line < 0 {
            line = number_after(lower, ".map");
        }
        if line > 0 and map_text {
            spot = place_of_line(map_text, line);
            if spot is not None {
                spot.words = said;
                found.append(spot);
            }
        }
    }
    return found;
}

impl text_mark(text: str) -> str {
    first = 7;
    second = 11;
    for letter in text {
        code = ord(letter);
        first = (first * 31 + code) % 2147483647;
        second = (second * 131 + code) % 2147483629;
    }
    return str(first) + "-" + str(second) + "-" + str(len(text));
}
