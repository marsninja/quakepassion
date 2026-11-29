impl ChooseFamily.start with Families entry {
    visit [here ->:Kin:->];
}

impl ChooseFamily.weigh with Family entry {
    total = 0.0;
    for word in here.words {
        if word in self.name {
            total += float(len(word)) * here.weight;
        }
    }
    if total > self.score {
        self.score = total;
        self.best = here.key;
    }
}

impl families_of(table: list[tuple[str, list[str]]]) -> Families {
    made = Families();
    for (key, words) in table {
        made +>:Kin:+> Family(key=key, words=words);
    }
    return made;
}

impl choose_family(families: Families, name: str) -> str {
    chosen = families spawn ChooseFamily(name=name);
    return chosen.best;
}
