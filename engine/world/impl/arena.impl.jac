impl ArenaMatch.say(speaker: Actor | None, name: str, text: str) {
    self.chat_serial += 1;
    self.chats.append(ChatLine(speaker=speaker, name=name, text=text, serial=self.chat_serial));
    if len(self.chats) > 64 {
        self.chats.pop(0);
    }
}

impl ArenaMatch.announce_death(victim: Actor, killer: Actor | None, means: str) {
    self.obituary_serial += 1;
    self.obituaries.append(
        Obituary(victim=victim, killer=killer, means=means, serial=self.obituary_serial)
    );
    if len(self.obituaries) > 64 {
        self.obituaries.pop(0);
    }
}

impl show_award(score: Competes, kind: str, now: float) {
    score.award = kind;
    score.award_until = now + REWARD_SPRITE_TIME;
}

impl RankScores.rank with ArenaMatch entry {
    entries = [edge here ->:Competes:->];
    actors = [here ->:Competes:->];
    for i in range(min(len(entries), len(actors))) {
        score = entries[i];
        row = ScoreRow(
            actor=actors[i],
            name=score.name,
            frags=score.frags,
            deaths=score.deaths,
            human=score.human,
            excellent=score.excellent,
            impressive=score.impressive,
            humiliation=score.humiliation,
        );
        index = 0;
        while index < len(self.rows) and self.rows[index].frags >= row.frags {
            index += 1;
        }
        self.rows.insert(index, row);
    }
    for row in self.rows {
        row.rank = len([other for other in self.rows if other.frags > row.frags]);
        row.tied = len([other for other in self.rows if other.frags == row.frags]) > 1;
    }
}

impl score_rows(contest: ArenaMatch) -> list[ScoreRow] {
    return (contest spawn RankScores()).rows;
}

impl place_string(rank: int, tied: bool) -> str {
    return ("Tied for " if tied else "") + ordinal(rank + 1);
}

impl match_of(world: World) -> ArenaMatch | None {
    matches = [world ->:HasMatch:->][?:ArenaMatch];
    return matches[0] if matches else None;
}

impl standings(contest: ArenaMatch) -> list[Standing] {
    rows = [
        Standing(name=score.name, frags=score.frags, deaths=score.deaths, human=score.human)
        for score in [edge contest ->:Competes:->]
    ];
    ordered: list[Standing] = [];
    for row in rows {
        index = 0;
        while index < len(ordered) and ordered[index].frags >= row.frags {
            index += 1;
        }
        ordered.insert(index, row);
    }
    return ordered;
}

impl credit_impressive(contest: ArenaMatch, actor: Actor) {
    entries = [edge contest ->:Competes:->];
    actors = [contest ->:Competes:->];
    for i in range(len(actors)) {
        if actors[i] is actor {
            entries[i].impressive += 1;
            show_award(entries[i], "impressive", contest.elapsed);
        }
    }
}

impl competitor_name(contest: ArenaMatch, actor: Actor) -> str {
    entries = [edge contest ->:Competes:->];
    actors = [contest ->:Competes:->];
    for i in range(len(actors)) {
        if actors[i] is actor {
            return entries[i].name;
        }
    }
    return "";
}

impl ordinal(place: int) -> str {
    if place == 1 {
        return "1st";
    }
    if place == 2 {
        return "2nd";
    }
    return "3rd" if place == 3 else str(place) + "th";
}

impl obituary(victim: str, killer: str, means: str) -> str {
    lines: dict[str, tuple[str, str]] = {
        "gauntlet": ("was pummeled by ", ""),
        "machinegun": ("was machinegunned by ", ""),
        "shotgun": ("was gunned down by ", ""),
        "grenadelauncher": ("ate ", "'s grenade"),
        "rocketlauncher": ("ate ", "'s rocket"),
        "splash": ("almost dodged ", "'s rocket"),
        "plasmagun": ("was melted by ", "'s plasmagun"),
        "railgun": ("was railed by ", ""),
        "lightning": ("was electrocuted by ", ""),
        "bfg": ("was blasted by ", "'s BFG"),
        "telefrag": ("tried to invade ", "'s personal space"),
    };
    words = lines.get(means, ("was killed by ", ""));
    return victim + " " + words[0] + killer + words[1];
}

impl MatchTick.tally with ArenaMatch entry {
    if here.finished or self.dt <= 0.0 {
        return;
    }
    if here.warmup > 0.0 {
        if not here.prepared {
            here.prepared = True;
            self.cues.append("sound/feedback/prepare.wav");
        }
        before = here.warmup;
        here.warmup = max(0.0, here.warmup - self.dt);
        names = ["one", "two", "three"];
        for count in [3, 2, 1] {
            mark = float(count);
            if before > mark and here.warmup <= mark {
                self.cues.append("sound/feedback/" + names[count - 1] + ".wav");
            }
        }
        if here.warmup <= 0.0 {
            self.cues.append("sound/feedback/fight.wav");
            self.messages.append("FIGHT!");
        }
        return;
    }
    here.elapsed += self.dt;
    entries = [edge here ->:Competes:->];
    actors = [here ->:Competes:->];
    changed = False;
    for i in range(len(actors)) {
        actor = actors[i];
        score = entries[i];
        if score.award and here.elapsed > score.award_until {
            score.award = "";
        }
        if actor.health > 0 {
            score.down = False;
            continue;
        }
        if score.down {
            continue;
        }
        score.down = True;
        score.deaths += 1;
        changed = True;
        killer = actor.killer;
        here.announce_death(actor, killer, actor.death_means);
        credited = -1;
        for j in range(len(actors)) {
            if killer is not None and actors[j] is killer and j != i {
                credited = j;
            }
        }
        if credited < 0 {
            score.frags -= 1;
            if score.human {
                self.messages.append("You killed yourself");
            }
            continue;
        }
        entries[credited].frags += 1;
        winner = entries[credited];
        earned = "gauntlet" if actor.death_means == "gauntlet" else "";
        if here.elapsed - winner.last_frag < 3.0 {
            winner.excellent += 1;
            earned = "excellent";
            if winner.human {
                self.cues.append("sound/feedback/excellent.wav");
                self.messages.append("Excellent!");
            }
        }
        winner.last_frag = here.elapsed;
        if earned {
            show_award(winner, earned, here.elapsed);
        }
        if actor.death_means == "gauntlet" {
            winner.humiliation += 1;
            if winner.human or score.human {
                self.cues.append("sound/feedback/humiliation.wav");
            }
        }
        if entries[credited].human {
            mine = entries[credited].frags;
            ahead = len([other for other in entries if not other.human and other.frags > mine]);
            tied = any([not other.human and other.frags == mine for other in entries]);
            self.messages.append(
                "You fragged "
                    + score.name
                    + "\n"
                    + ("Tied for " if tied else "")
                    + ordinal(ahead + 1)
                    + " place with "
                    + str(mine),
            );
        } elif score.human {
            self.messages.append("You were fragged by " + entries[credited].name);
        } else {
            self.obituaries.append(obituary(score.name, entries[credited].name, actor.death_means));
        }
    }
    self.time_warnings(here);
    if changed {
        self.announce(here, entries);
    }
    self.exit_rules(here, entries);
}

impl MatchTick.score_tied(entries: list[Competes]) -> bool {
    if len(entries) < 2 {
        return False;
    }
    ordered = sorted([score.frags for score in entries], reverse=True);
    return ordered[0] == ordered[1];
}

impl MatchTick.exit_rules(contest: ArenaMatch, entries: list[Competes]) {
    if self.score_tied(entries) {
        return;
    }
    if contest.timelimit > 0 and contest.elapsed >= float(contest.timelimit) * 60.0 {
        self.prints.append("Timelimit hit.");
        self.end_match(contest, entries);
        return;
    }
    if len(entries) < 2 or contest.fraglimit <= 0 {
        return;
    }
    for score in entries {
        if score.frags >= contest.fraglimit {
            self.prints.append(score.name + " hit the fraglimit.");
            self.end_match(contest, entries);
            return;
        }
    }
}

impl MatchTick.end_match(contest: ArenaMatch, entries: list[Competes]) {
    best = max([score.frags for score in entries]) if entries else 0;
    contest.finished = True;
    self.ended = True;
    for score in entries {
        if score.frags == best {
            contest.winner = score.name;
            if score.human {
                break;
            }
        }
    }
    human_won = any([score.human and score.frags == best for score in entries]);
    self.cues.append(
        "sound/player/announce/youwin.wav"
            if human_won
            else "sound/player/announce/" + contest.winner.lower() + "_wins.wav",
    );
    if any([score.human and score.frags == best and score.deaths == 0 for score in entries]) {
        self.cues.append("sound/feedback/perfect.wav");
        self.messages.append("Perfect!");
    }
    self.messages.append("You win!" if human_won else contest.winner + " wins the match");
}

impl MatchTick.time_warnings(contest: ArenaMatch) {
    if contest.timelimit <= 0 {
        return;
    }
    limit = float(contest.timelimit) * 60.0;
    if contest.time_called & 4 == 0 and contest.elapsed > limit + 2.0 {
        contest.time_called |= 7;
        self.cues.append("sound/feedback/sudden_death.wav");
    } elif contest.time_called & 2 == 0 and contest.elapsed > limit - 60.0 {
        contest.time_called |= 3;
        self.cues.append("sound/feedback/1_minute.wav");
    } elif contest.timelimit > 5
        and contest.time_called & 1 == 0
        and contest.elapsed > limit - 300.0
    {
        contest.time_called |= 1;
        self.cues.append("sound/feedback/5_minute.wav");
    }
}

impl MatchTick.announce(contest: ArenaMatch, entries: list[Competes]) {
    humans = [score for score in entries if score.human];
    if humans {
        mine = humans[0].frags;
        others = [score.frags for score in entries if not score.human];
        top = max(others) if others else -100000;
        lead = 1 if mine > top else (0 if mine == top else -1);
        if lead != contest.lead and contest.elapsed > 0.0 {
            if lead == 1 {
                self.cues.append("sound/feedback/takenlead.wav");
            } elif lead == 0 {
                self.cues.append("sound/feedback/tiedlead.wav");
            } elif contest.lead >= 0 {
                self.cues.append("sound/feedback/lostlead.wav");
            }
        }
        contest.lead = lead;
    }
    best = max([score.frags for score in entries]) if entries else 0;
    left = contest.fraglimit - best;
    if contest.fraglimit > 0 and left in [1, 2, 3] and contest.frags_called != left {
        contest.frags_called = left;
        self.cues.append(
            "sound/feedback/1_frag.wav"
                if left == 1
                else "sound/feedback/" + str(left) + "_frags.wav",
        );
    }
}

impl ChooseSpawn.begin with World entry {
    visit [here ->:HasSpawn:->];
}

impl ChooseSpawn.rank with SpawnPoint entry {
    for body in self.occupied {
        if abs(body.x - here.pos.x) < 32.0
            and abs(body.y - here.pos.y) < 32.0
            and abs(body.z - here.pos.z) < 56.0
        {
            return;
        }
    }
    nearest = 100000.0;
    for other in self.avoid {
        nearest = min(nearest, other.sub(here.pos).length());
    }
    index = 0;
    while index < len(self.ranks) and self.ranks[index] >= nearest {
        index += 1;
    }
    self.ranks.insert(index, nearest);
    self.spots.insert(index, here);
}

impl ChooseSpawn.pick -> SpawnPoint | None {
    if not self.spots {
        return None;
    }
    pool = max(1, (len(self.spots) + 1) // 2);
    clear = [i for i in range(pool) if self.ranks[i] > 64.0];
    options = clear or list(range(pool));
    self.chosen = self.spots[options[abs(self.seed) % len(options)]];
    return self.chosen;
}

impl join_match(world: World, player: Actor, name: str = "You") -> ArenaMatch | None {
    contest = match_of(world);
    if contest is None {
        return None;
    }
    for competitor in [contest ->:Competes:->] {
        if competitor is player {
            return contest;
        }
    }
    contest +>:Competes:name=name, human=True:+> player;
    player.health = player.max_health + 25;
    return contest;
}
