impl shelf_name(name: str) -> str {
    parts: list[str] = [];
    for part in name.replace("\\", "/").split("/") {
        word = part.strip();
        if word and word != "." and word != ".." {
            parts.append(word);
        }
    }
    return "/".join(parts);
}

impl shelf_moved(name: str, folder: str) -> str {
    last = shelf_name(name).split("/")[-1];
    into = shelf_name(folder);
    return (into + "/" + last) if into and last else last;
}

impl shelf_count(names: list[str], folder: str) -> int {
    return len([name for name in names if name.startswith(folder + "/")]);
}

impl shelf_under(
    names: list[str],
    folder: str,
    level: int,
    lead: str,
    heading: str,
    opened: dict[str, bool],
    rows: list[ShelfRow],
) {
    inside = folders_and_files(names, folder);
    for name in inside[0] {
        whole = (folder + "/" + name) if folder else name;
        shown = opened.get(heading + whole, False);
        rows.append(
            ShelfRow(
                key=heading + whole,
                text=name,
                depth=level,
                folder=True,
                opened=shown,
                count=shelf_count(names, whole),
            ),
        );
        if shown {
            shelf_under(names, whole, level + 1, lead, heading, opened, rows);
        }
    }
    for name in inside[1] {
        rows.append(
            ShelfRow(key=lead + ((folder + "/" + name) if folder else name), text=name, depth=level)
        );
    }
}

impl shelf_rows(
    names: list[str], lead: str, heading: str, opened: dict[str, bool], depth: int = 1
) -> list[ShelfRow] {
    rows: list[ShelfRow] = [];
    shelf_under(names, "", depth, lead, heading, opened, rows);
    return rows;
}

impl folders_and_files(names: list[str], folder: str) -> tuple[list[str], list[str]] {
    lead = folder + "/" if folder else "";
    folders: list[str] = [];
    files: list[str] = [];
    for name in names {
        if not name.startswith(lead) or len(name) == len(lead) {
            continue;
        }
        rest = name[len(lead):];
        cut = rest.find("/");
        if cut < 0 {
            files.append(rest);
        } elif rest[:cut] not in folders {
            folders.append(rest[:cut]);
        }
    }
    return (sorted(folders), sorted(files));
}
