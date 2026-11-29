impl Run.shared_materials -> Materials {
    materials = self.materials;
    if materials is None {
        opened = ArchiveMaterials(directory=self.directory);
        opened.open_all();
        self.materials = opened;
        return opened;
    }
    return materials;
}

impl Run.forge_for(name: str) -> Forge {
    ahead = self.ahead;
    if ahead is not None and ahead.name == name {
        return ahead;
    }
    current = self.present;
    if current is not None and current.name == name and current.finished and not current.failure {
        return current;
    }
    return Forge(
        name=name,
        directory=self.directory,
        materials=self.shared_materials() if self.directory else None,
    );
}

impl Run.entered(forge: Forge, now: float) {
    self.depth = run_of(forge.name)[1];
    self.present = forge;
    self.leaving = False;
    self.began = now;
    following = next_level(forge.name);
    ahead = self.ahead;
    if ahead is None or ahead.name != following {
        self.ahead = Forge(
            name=following,
            directory=self.directory,
            materials=self.shared_materials() if self.directory else None,
        );
    }
}

impl Run.plays(name: str) -> bool {
    current = self.present;
    return current is not None and current.name == name;
}

impl Run.opened(now: float) {
    forge = self.opening;
    if forge is not None {
        self.opening = None;
        self.entered(forge, now);
    }
}

impl Run.forge_ahead(budget: float) -> bool {
    ahead = self.ahead;
    if ahead is None {
        return True;
    }
    if budget <= 0.0 {
        return ahead.finished;
    }
    return ahead.advance(budget);
}

impl Run.ahead_share -> float {
    ahead = self.ahead;
    return ahead.share() if ahead is not None else 0.0;
}

impl Run.cleared(kills: int, monsters: int, now: float) {
    current = self.present;
    if current is None {
        return;
    }
    self +>:Went:+> Cleared(
        name=current.name,
        depth=self.depth,
        kills=kills,
        monsters=monsters,
        seconds=max(0.0, now - self.began),
    );
}

impl Run.cleared_levels -> list[Cleared] {
    return [self ->:Went:->][?:Cleared];
}

impl Run.tally -> str {
    done = self.cleared_levels();
    line = "Run " + str(self.seed) + " | level " + str(self.depth) + " cleared";
    if done {
        last = done[-1];
        line += " | "
            + str(last.kills)
            + "/"
            + str(last.monsters)
            + " kills | "
            + clock_text(last.seconds);
    }
    ahead = self.ahead;
    if ahead is not None and ahead.failure {
        return line + " | the next level could not be made";
    }
    if ahead is not None and ahead.finished {
        return line + " | Enter: level " + str(self.depth + 1);
    }
    return line
        + " | making level "
        + str(self.depth + 1)
        + ": "
        + str(int(self.ahead_share() * 100.0))
        + "%"
        + (" (going on when ready)" if self.leaving else " | Enter: go on when ready");
}

impl clock_text(seconds: float) -> str {
    whole = int(seconds);
    rest = whole % 60;
    return str(whole // 60) + ":" + ("0" if rest < 10 else "") + str(rest);
}

impl run_of_level(run: Run | None, name: str, directory: str) -> Run {
    found = run_of(name);
    engine = level_engine(name);
    if run is not None and run.seed == found[0] and run.engine == engine {
        current = run.present;
        if found[1] > 1 or (current is not None and current.name == name) {
            return run;
        }
    }
    return Run(seed=found[0], engine=engine, directory=directory);
}

impl run_title(name: str) -> str {
    try {
        traced = traced_essence(name);
        if traced {
            return "The essence of " + traced.split(":")[1];
        }
        found = run_of(name);
        kind = "Run " if level_engine(name) == VERSION else "Prefab run ";
        return kind + str(found[0]) + ", level " + str(found[1]);
    } except ValueError {
        return name;
    }
}
