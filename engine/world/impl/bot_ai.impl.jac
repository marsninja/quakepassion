impl build_bot_brain -> BotBrain {
    brain = BotBrain();
    made: list[AINode] = [
        SeekLongTermGoal(name="seek_ltg"),
        SeekNearbyGoal(name="seek_nbg"),
        SeekActivateEntity(name="seek_activate"),
        BattleFight(name="battle_fight"),
        BattleChase(name="battle_chase"),
        BattleRetreat(name="battle_retreat"),
        BattleNearbyGoal(name="battle_nbg"),
        Stand(name="stand"),
        Respawn(name="respawn"),
        Intermission(name="intermission"),
    ];
    for state in made {
        brain.nodes[state.name] = state;
        brain +>:HasAINode:+> state;
    }
    links: dict[str, list[str]] = {
        "seek_ltg": ["stand", "battle_retreat", "battle_fight", "seek_nbg", "seek_activate"],
        "seek_nbg": ["seek_ltg", "battle_nbg", "battle_fight", "seek_activate"],
        "seek_activate": ["seek_activate", "seek_nbg", "battle_nbg", "battle_fight"],
        "battle_fight": ["seek_ltg", "stand", "battle_chase", "battle_retreat"],
        "battle_chase": ["seek_ltg", "battle_fight", "battle_nbg", "battle_retreat"],
        "battle_retreat": ["seek_ltg", "battle_chase", "battle_fight", "battle_nbg"],
        "battle_nbg": ["seek_nbg", "battle_retreat", "battle_fight"],
        "stand": ["battle_fight", "seek_ltg"],
        "respawn": ["seek_ltg"],
        "intermission": ["stand"],
    };
    for (name, targets) in links.items() {
        if name not in ["respawn", "intermission"] {
            targets.append("respawn");
        }
        if name.startswith("seek_") or name.startswith("battle_") {
            targets.append("intermission");
        }
        for target in targets {
            brain.nodes[name] +>:Leads:+> brain.nodes[target];
        }
    }
    return brain;
}

impl bot_brain(world: World) -> BotBrain {
    found = [world ->:HasBotBrain:->][?:BotBrain];
    if found {
        return found[0];
    }
    brain = build_bot_brain();
    world +>:HasBotBrain:+> brain;
    return brain;
}

impl BotThink.start with BotBrain entry {
    visit [here.nodes.get(self.memory.ainode, here.nodes["seek_ltg"])];
}

impl BotThink.enter(current: AINode, name: str, run: bool = True) -> list[AINode] {
    memory = self.memory;
    memory.ainode = name;
    memory.battle = name[len("battle_"):] if name.startswith("battle_") else "";
    if name == "stand" {
        memory.stand_find_enemy_time = self.now + 1.0;
    } elif name == "battle_chase" {
        memory.chase_time = self.now;
    } elif name == "respawn" {
        self.enter_respawn();
    } elif name == "intermission" {
        self.enter_intermission();
    }
    if name != "battle_fight" {
        memory.suicidal = False;
    } else {
        memory.avoid_reach.reset_last();
    }
    mesh = self.mesh;
    if name in ["respawn", "intermission"] and mesh is not None {
        memory.obstacles.clear(mesh, self.now);
    }
    self.switches += 1;
    if not run or self.switches >= MAX_NODESWITCHES {
        return [];
    }
    return [target for target in [current ->:Leads:->][?:AINode] if target.name == name];
}

impl BotThink.enter_respawn {
    memory = self.memory;
    memory.goals.empty();
    memory.goals.reset_avoid();
    memory.move_goal = None;
    if self.chat_death() {
        memory.respawn_time = self.now + chat_time();
        memory.respawn_chat_time = self.now;
    } else {
        memory.respawn_time = self.now + 1.0 + self.random();
        memory.respawn_chat_time = 0.0;
    }
    memory.respawn_waiting = False;
    memory.respawn_minimum = self.now + self.bot.respawn_wait;
    self.bot.respawn_wait = 1000.0;
}

impl BotThink.enter_intermission {
    memory = self.memory;
    memory.goals.empty();
    memory.goals.reset_avoid();
    memory.move_goal = None;
    memory.enemy = None;
    if self.chat_end_level() {
        self.enter_chat();
    }
}

impl BotThink.random -> float {
    return self.memory.dice.random();
}

impl BotThink.dead -> bool {
    return self.bot.health <= 0;
}

impl BotThink.sees(other: Player) -> bool {
    return entity_visible(
        self.collision, self.bot.pos, other.pos.sub(Vec3(z=foe_height(other, self.collision)))
    );
}

impl BotThink.enemy_visible -> bool {
    enemy = self.memory.enemy;
    if enemy is None or enemy.health <= 0 {
        self.memory.sight = False;
        return False;
    }
    self.memory.sight = self.sees(enemy);
    self.memory.sight_target = enemy;
    return self.memory.sight;
}

impl BotThink.find_enemy(current: Player | None) -> bool {
    foe = self.bot.foe;
    if foe is None or foe.health <= 0 or foe is current or not self.sees(foe) {
        return False;
    }
    memory = self.memory;
    memory.enemy = foe;
    memory.sight = True;
    memory.sight_target = foe;
    self.bot.enemy_sight = 2.0 if current is not None else 0.0;
    memory.enemy_suicide = False;
    memory.enemy_death_time = 0.0;
    memory.enemy_visible_time = self.now;
    return True;
}

impl BotThink.note_enemy_spot {
    enemy = self.memory.enemy;
    mesh = self.mesh;
    if enemy is None or mesh is None {
        return;
    }
    origin = enemy.pos.sub(Vec3(z=foe_height(enemy, self.collision)));
    area = mesh.locate(origin);
    if area > 0 and mesh.aas.areas[area].reach_count > 0 {
        self.memory.last_enemy_origin = origin;
        self.memory.last_enemy_area = area;
    }
}

impl BotThink.battle_inventory {
    enemy = self.memory.enemy;
    if enemy is not None {
        battle_inventory(
            self.memory.inventory,
            self.bot,
            self.bot.eye_height,
            enemy,
            foe_height(enemy, self.collision),
        );
    }
}

impl BotThink.choose_weapon {
    chosen = choose_weapon(self.bot, self.mind, self.memory.inventory);
    if chosen != self.bot.weapon_slot {
        self.bot.weapon_slot = chosen;
        self.bot.weapon_change = 0.0;
    }
}

impl BotThink.aim {
    enemy = self.memory.enemy;
    rule = rule_for(self.rules, self.bot.weapon_slot);
    if enemy is None or rule is None {
        return;
    }
    if self.bot.enemy_sample <= 0.0 {
        self.bot.enemy_sample = 0.5;
        self.bot.enemy_velocity = enemy.velocity.add(Vec3());
        self.bot.enemy_origin = enemy.pos.sub(Vec3(z=foe_height(enemy, self.collision)));
    }
    self.bot.aim_target = aim_point(self.bot, self.mind, rule, enemy, self.collision);
    self.memory.view_mode = "enemy";
}

impl BotThink.travel_flags(rocket_jumps: bool) {
    self.memory.travel_flags = bot_travel_flags(
        self.bot, self.mind, self.bot.liquid_kind, rocket_jumps
    );
}

impl BotThink.origin -> Vec3 {
    return self.bot.pos.sub(Vec3(z=self.bot.eye_height));
}

impl BotThink.area -> int {
    mesh = self.mesh;
    return mesh.locate(self.origin()) if mesh is not None else 0;
}

impl BotThink.reached(goal: BotGoal) -> bool {
    swimming = self.bot.water_depth >= 2;
    return reached_goal(
        goal,
        self.memory.goals,
        self.origin(),
        self.bot.pos,
        self.area(),
        swimming,
        self.collision,
        self.now,
        self.memory.last_air_time,
    );
}

impl BotThink.liquid_at(point: Vec3) -> int {
    level = self.level;
    return level.sample_liquid(point).kind if level is not None else 0;
}

impl BotThink.choose_item(max_time: float, ltg: BotGoal | None) -> bool {
    items = self.items;
    mesh = self.mesh;
    if items is None or mesh is None {
        return False;
    }
    return choose_item_goal(
        items,
        self.mind.item_weights,
        self.mind.item_numbers,
        self.memory.inventory,
        self.memory.dice,
        self.memory.goals,
        mesh,
        self.origin(),
        self.memory.travel_flags,
        max_time,
        ltg,
    );
}

impl BotThink.wants_to_camp -> bool {
    mind = self.mind;
    camp = mind.camp;
    items = self.items;
    mesh = self.mesh;
    if mind.camper < 0.1 or camp.camping {
        return False;
    }
    if camp.camp_time > self.now - 60.0 + 300.0 * (1.0 - mind.camper) {
        return False;
    }
    if self.random() > mind.camper {
        camp.camp_time = self.now;
        return False;
    }
    inventory = self.memory.inventory;
    if bot_aggression(inventory, self.bot.weapon_slot) < 50.0 {
        return False;
    }
    if inventory[INVENTORY_ROCKETLAUNCHER] <= 0
        and (inventory[INVENTORY_RAILGUN] <= 0 or inventory[INVENTORY_SLUGS] < 10)
        and (inventory[INVENTORY_BFG10K] <= 0 or inventory[INVENTORY_BFGAMMO] < 10)
    {
        return False;
    }
    if items is None or mesh is None {
        return False;
    }
    search = items spawn NearestCampSpot(mesh=mesh, area=self.area(), origin=self.origin());
    spot = search.best;
    if spot is None or search.best_time > 150 {
        return False;
    }
    camp.camping = True;
    camp.goal = BotGoal(origin=spot.origin, area=spot.area);
    camp.until = self.now
        + (99999.0 if mind.camper > 0.99 else 120.0 + 180.0 * mind.camper + self.random() * 15.0);
    camp.camp_time = self.now;
    return True;
}

impl BotThink.roam_goal -> Vec3 {
    origin = self.origin();
    spot = origin;
    for attempt in range(10) {
        spot = origin.add(Vec3());
        rnd = self.random();
        if rnd > 0.25 {
            side = -1.0 if self.random() < 0.5 else 1.0;
            spot.x += side * (800.0 * self.random() + 100.0);
        }
        if rnd < 0.75 {
            side = -1.0 if self.random() < 0.5 else 1.0;
            spot.y += side * (800.0 * self.random() + 100.0);
        }
        spot.z += 2.0 * 48.0 * (self.random() * 2.0 - 1.0);
        sight = self.collision.trace_point(origin, spot);
        toward = origin.lerp(spot, sight.fraction).sub(origin);
        reach = toward.length();
        if reach > 200.0 {
            spot = origin.add(toward.normalized().scale(reach * sight.fraction - 40.0));
            under = spot.sub(Vec3(z=800.0));
            floor = self.collision.trace_point(spot, under);
            if not floor.start_solid
                and self.liquid_at(spot.lerp(under, floor.fraction).add(Vec3(z=1.0))) not in [2, 3]
            {
                return spot;
            }
        }
    }
    return spot;
}

impl BotThink.camp_goal -> BotGoal | None {
    camp = self.mind.camp;
    memory = self.memory;
    goal = camp.goal;
    if goal is None {
        camp.camping = False;
        return None;
    }
    if camp.until < self.now {
        camp.camping = False;
    }
    if goal.origin.sub(self.origin()).length() >= 60.0 {
        return goal;
    }
    if self.random() < BOT_THINK_TIME * 0.8 {
        memory.roam_target = self.roam_goal();
    }
    memory.view_mode = "roam";
    if camp.crouch_time < self.now - 5.0 and self.random() < BOT_THINK_TIME * self.mind.croucher {
        camp.crouch_time = self.now + 5.0 + self.mind.croucher * 15.0;
    }
    if camp.crouch_time > self.now {
        memory.crouch = True;
    }
    if self.bot.water_depth >= 2 {
        camp.crouch_time = self.now - 1.0;
    }
    if self.liquid_at(self.bot.pos) > 0 {
        camp.camping = False;
    }
    memory.avoid_reach.reset();
    return None;
}

impl BotThink.long_term_goal(retreat: bool = False) -> BotGoal | None {
    memory = self.memory;
    if self.mind.camp.camping and not retreat {
        return self.camp_goal();
    }
    goals = memory.goals;
    top = goals.top();
    if top is None {
        memory.ltg_time = 0.0;
    } elif self.reached(top) {
        self.choose_weapon();
        memory.ltg_time = 0.0;
    }
    if memory.ltg_time < self.now {
        goals.pop();
        if self.choose_item(0.0, None) {
            memory.ltg_time = self.now + 20.0;
        } else {
            goals.reset_avoid();
        }
        return goals.top();
    }
    return goals.top();
}

impl BotThink.nearby_goal(ltg: BotGoal | None, range: float) -> bool {
    if self.go_for_air(ltg, range) {
        return True;
    }
    return self.choose_item(range, ltg);
}

impl BotThink.go_for_air(ltg: BotGoal | None, range: float) -> bool {
    memory = self.memory;
    if memory.last_air_time >= self.now - 6.0 {
        return False;
    }
    level = self.level;
    mesh = self.mesh;
    if level is not None and mesh is not None {
        goal = air_goal(self.collision, level.liquids, mesh, self.origin());
        if goal is not None {
            memory.goals.push(goal);
            return True;
        }
    }
    while self.choose_item(range, ltg) {
        top = memory.goals.top();
        if top is not None and self.liquid_at(top.origin) == 0 {
            return True;
        }
        memory.goals.pop();
    }
    memory.goals.reset_avoid();
    return False;
}

impl BotThink.move_to(goal: BotGoal) {
    self.memory.move_goal = goal;
    self.memory.view_mode = "movement";
}

impl BotThink.movement_failed -> bool {
    failed = self.memory.move_failed;
    self.memory.move_failed = False;
    if failed {
        self.memory.avoid_reach.reset();
    }
    return failed;
}

impl BotThink.attack_move {
    enemy = self.memory.enemy;
    if enemy is not None {
        level = self.level;
        attack_move(
            self.bot,
            self.mind,
            enemy,
            self.collision,
            level.liquid_probe() if level is not None else None,
        );
    }
}

impl BotThink.activate_goal(model: int) -> ActivateGoal | None {
    world = self.world;
    bsp = self.bsp;
    mesh = self.mesh;
    if world is None or bsp is None or mesh is None {
        return None;
    }
    search = world spawn FindActivator(
        model=model,
        bsp=bsp,
        collision=self.collision,
        mesh=mesh,
        origin=self.origin(),
        eye=self.bot.pos,
        area=self.area(),
        flags=self.memory.travel_flags,
        now=self.now,
        top=self.memory.obstacles.top(),
    );
    if search.entity == 0 {
        search.found.enable_areas(mesh, True);
        return None;
    }
    return search.found;
}

impl BotThink.go_for_activate_goal(found: ActivateGoal) -> bool {
    mesh = self.mesh;
    if mesh is None {
        return False;
    }
    if found.time == 0.0 {
        found.time = self.now + 10.0;
    }
    found.start_time = self.now;
    found.origin = mover_offset(self.collision, found.entity);
    if self.memory.obstacles.push(found) {
        return True;
    }
    found.enable_areas(mesh, True);
    return False;
}

impl BotThink.predict_obstacles(goal: BotGoal) -> bool {
    memory = self.memory;
    mesh = self.mesh;
    if mesh is None or self.bsp is None {
        return False;
    }
    if memory.predict_area == goal.area and memory.predict_time > self.now - 6.0 {
        return False;
    }
    memory.predict_area = goal.area;
    memory.predict_time = self.now;
    model = predict_mover(mesh, self.area(), self.origin(), goal.area, memory.travel_flags);
    if model == 0 {
        return False;
    }
    found = self.activate_goal(model);
    if found is None {
        return False;
    }
    if not memory.obstacles.going_to(found.entity, self.now) {
        return self.go_for_activate_goal(found);
    }
    found.enable_areas(mesh, True);
    return False;
}

impl BotThink.random_move {
    angle = self.random() * 2.0 * math.pi;
    self.memory.detour = Vec3(x=math.cos(angle), y=math.sin(angle));
}

impl BotThink.ai_blocked(current: AINode, activate: bool) {
    memory = self.memory;
    travel = memory.travel;
    if not travel.blocked {
        memory.notblocked_time = self.now;
        return;
    }
    if travel.in_solid {
        self.random_move();
        return;
    }
    if activate and travel.block_model > 0 {
        found = self.activate_goal(travel.block_model);
        if found is not None {
            if not memory.obstacles.going_to(found.entity, self.now) {
                if self.go_for_activate_goal(found) {
                    self.enter(current, "seek_activate", False);
                }
            } else {
                mesh = self.mesh;
                if mesh is not None {
                    found.enable_areas(mesh, True);
                }
            }
            area = self.area();
            mesh = self.mesh;
            if not travel.on_top
                and mesh is not None
                and area > 0
                and mesh.aas.areas[area].reach_count > 0
            {
                return;
            }
        }
    }
    forward = Vec3(x=travel.direction.x, y=travel.direction.y);
    if forward.length() < 0.1 {
        angle = self.random() * 2.0 * math.pi;
        forward = Vec3(x=math.cos(angle), y=math.sin(angle));
    }
    forward = forward.normalized();
    sideward = Vec3(x=forward.y, y=-forward.x);
    if memory.avoid_right {
        sideward = sideward.scale(-1.0);
    }
    if can_step(self.bot, sideward, self.collision) {
        memory.detour = sideward;
    } else {
        memory.avoid_right = not memory.avoid_right;
        sideward = sideward.sub(forward);
        if can_step(self.bot, sideward, self.collision) {
            memory.detour = sideward.normalized();
        }
    }
    if memory.notblocked_time < self.now - 0.4 {
        if memory.ainode == "seek_nbg" {
            memory.nbg_time = 0.0;
        } elif memory.ainode == "seek_ltg" {
            memory.ltg_time = 0.0;
        }
    }
}

impl BotThink.chatter -> BotChatState {
    return self.mind.chat_state;
}

impl BotThink.rivals -> list[tuple[Player, str]] {
    found: list[tuple[Player, str]] = [];
    contest = self.contest;
    if contest is None {
        return found;
    }
    entries = [edge contest ->:Competes:->];
    actors = [contest ->:Competes:->];
    for i in range(min(len(entries), len(actors))) {
        other = actors[i];
        if other is not self.bot and isinstance(other, Player) {
            found.append((other, entries[i].name));
        }
    }
    return found;
}

impl BotThink.name_of(actor: Actor | None) -> str {
    contest = self.contest;
    if actor is None or contest is None {
        return "";
    }
    return competitor_name(contest, actor);
}

impl BotThink.others_playing -> bool {
    return len(self.rivals()) > 0;
}

impl BotThink.random_opponent_name -> str {
    rivals = self.rivals();
    if not rivals {
        return "";
    }
    count = int(self.random() * float(len(rivals)));
    for rival in rivals {
        count -= 1;
        if count <= 0 {
            return easy_client_name(rival[1]);
        }
    }
    return easy_client_name(rivals[0][1]);
}

impl BotThink.visible_enemies -> bool {
    for rival in self.rivals() {
        other = rival[0];
        if other.health <= 0 {
            continue;
        }
        if empowered(other, "invisibility") {
            continue;
        }
        if self.sees(other) {
            return True;
        }
    }
    return False;
}

impl BotThink.valid_chat_position -> bool {
    bot = self.bot;
    if self.dead() {
        return True;
    }
    for kind in ["quad", "haste", "invisibility", "regen", "flight"] {
        if empowered(bot, kind) {
            return False;
        }
    }
    origin = self.origin();
    if self.liquid_at(origin.sub(Vec3(z=24.0))) in [2, 3]
        or self.liquid_at(origin.add(Vec3(z=32.0))) > 0
    {
        return False;
    }
    floor = self.collision.trace(origin.add(Vec3(z=1.0)), origin.sub(Vec3(z=10.0)));
    return not floor.start_solid and floor.fraction < 1.0 and floor.model <= 0;
}

impl BotThink.may_chat(tendency: float, scale: float = 1.0) -> bool {
    if self.chatter().last_chat > self.now - TIME_BETWEENCHATTING {
        return False;
    }
    if self.random() > tendency * scale {
        return False;
    }
    return self.others_playing();
}

impl BotThink.say(kind: str, variables: list[str]) -> bool {
    typed = initial_chat(
        self.mind.chats,
        self.mind.random_strings,
        self.chatter(),
        kind,
        variables,
        self.now,
        self.memory.dice,
        self.mind.synonyms,
    );
    self.chatter().last_chat = self.now;
    return typed;
}

impl BotThink.enter_chat {
    typed = self.chatter().message.replace("~", "");
    line = enter_chat(self.chatter(), self.name_of(self.bot));
    if line {
        self.state.messages.append(line);
        self.state.cues.append("sound/player/talk.wav");
        contest = self.contest;
        if contest is not None {
            contest.say(self.bot, self.name_of(self.bot), typed);
        }
    }
}

impl BotThink.hear_chats {
    contest = self.contest;
    chatter = self.chatter();
    if contest is None {
        return;
    }
    for said in contest.chats {
        if said.serial <= chatter.heard {
            continue;
        }
        chatter.heard = said.serial;
        chatter.console.append(
            ConsoleMessage(
                speaker=said.name,
                line=said.name + CHAT_EC + ": " + said.text,
                time=self.now,
                mine=said.speaker is self.bot,
            ),
        );
    }
}

impl BotThink.bot_count -> int {
    count = 1;
    for rival in self.rivals() {
        other = rival[0];
        if isinstance(other, Opponent) and other.character is not None {
            count += 1;
        }
    }
    return count;
}

impl BotThink.check_console_messages -> bool {
    mind = self.mind;
    chatter = self.chatter();
    self.hear_chats();
    context = CONTEXT_NORMAL | CONTEXT_NEARBYITEM | CONTEXT_NAMES;
    while chatter.console {
        heard = chatter.console[0];
        if len(chatter.console) < 10 and heard.time > self.now - (1.0 + self.random()) {
            break;
        }
        chatter.console.pop(0);
        line = heard.line;
        envelope = find_match(mind.match_templates, line, MTCONTEXT_REPLYCHAT);
        if envelope is not None {
            said = replace_synonyms(
                unify_white_spaces(envelope.variable(MATCH_MESSAGE)), mind.synonyms, context
            );
            line = line[:envelope.offsets[MATCH_MESSAGE]] + said;
        } else {
            line = replace_synonyms(unify_white_spaces(line), mind.synonyms, context);
        }
        if find_match(
            mind.match_templates, line, MTCONTEXT_MISC | MTCONTEXT_INITIALTEAMCHAT | MTCONTEXT_CTF
        )
            is not None
        {
            continue;
        }
        answered = find_match(mind.match_templates, line, MTCONTEXT_REPLYCHAT);
        if answered is None or answered.subtype & ST_TEAM or heard.mine {
            continue;
        }
        if self.memory.ainode == "stand" or self.dead() or not self.valid_chat_position() {
            continue;
        }
        if self.random() < 1.5 / float(self.bot_count() + 1) and self.random() < mind.chat_reply {
            if reply_chat(
                mind.reply_chats,
                mind.random_strings,
                mind.synonyms,
                chatter,
                unify_white_spaces(answered.variable(MATCH_MESSAGE)),
                self.name_of(self.bot),
                mind.gender,
                answered.variable(MATCH_NETNAME),
                context,
                CONTEXT_REPLY,
                self.now,
                self.memory.dice,
            ) {
                return True;
            }
        }
    }
    return False;
}

impl BotThink.chat_enter_game -> bool {
    if not self.may_chat(self.mind.chat_enter_exit_game) or not self.valid_chat_position() {
        return False;
    }
    mine = easy_client_name(self.name_of(self.bot));
    return self.say(
        "game_enter",
        [mine, self.random_opponent_name(), "[invalid var]", "[invalid var]", self.map_name],
    );
}

impl BotThink.rankings -> list[tuple[Player, str, int]] {
    found: list[tuple[Player, str, int]] = [];
    contest = self.contest;
    if contest is None {
        return found;
    }
    entries = [edge contest ->:Competes:->];
    actors = [contest ->:Competes:->];
    for i in range(min(len(entries), len(actors))) {
        actor = actors[i];
        if isinstance(actor, Player) {
            found.append((actor, entries[i].name, entries[i].frags));
        }
    }
    return found;
}

impl BotThink.score -> int {
    for ranked in self.rankings() {
        if ranked[0] is self.bot {
            return ranked[2];
        }
    }
    return 0;
}

impl BotThink.ranked_name(best: bool) -> str {
    chosen = "";
    mark = -999999 if best else 999999;
    for ranked in self.rankings() {
        if (best and ranked[2] > mark) or (not best and ranked[2] < mark) {
            mark = ranked[2];
            chosen = ranked[1];
        }
    }
    return easy_client_name(chosen);
}

impl BotThink.chat_start_level -> bool {
    if not self.may_chat(self.mind.chat_start_end_level) {
        return False;
    }
    return self.say("level_start", [easy_client_name(self.name_of(self.bot))]);
}

impl BotThink.chat_end_level -> bool {
    if not self.may_chat(self.mind.chat_start_end_level) {
        return False;
    }
    mine = easy_client_name(self.name_of(self.bot));
    score = self.score();
    others = [ranked[2] for ranked in self.rankings() if ranked[0] is not self.bot];
    if all([other <= score for other in others]) {
        return self.say(
            "level_end_victory",
            [
                mine,
                self.random_opponent_name(),
                "[invalid var]",
                self.ranked_name(False),
                self.map_name,
            ],
        );
    }
    if all([other >= score for other in others]) {
        return self.say(
            "level_end_lose",
            [
                mine,
                self.random_opponent_name(),
                self.ranked_name(True),
                "[invalid var]",
                self.map_name,
            ],
        );
    }
    return self.say(
        "level_end",
        [
            mine,
            self.random_opponent_name(),
            self.ranked_name(True),
            self.ranked_name(False),
            self.map_name,
        ],
    );
}

impl BotThink.chat_random -> bool {
    if self.chatter().last_chat > self.now - TIME_BETWEENCHATTING {
        return False;
    }
    if self.random() > BOT_THINK_TIME * 0.1 {
        return False;
    }
    if self.random() > self.mind.chat_random or self.random() > 0.25 {
        return False;
    }
    if not self.others_playing() or not self.valid_chat_position() or self.visible_enemies() {
        return False;
    }
    last = self.memory.last_killed_player;
    name = self.random_opponent_name() if last is None else easy_client_name(self.name_of(last));
    kind = "random_misc" if self.random() < self.mind.chat_misc else "random_insult";
    return self.say(
        kind,
        [
            self.random_opponent_name(),
            name,
            "[invalid var]",
            "[invalid var]",
            self.map_name,
            random_weapon_name(self.memory.dice),
        ],
    );
}

impl BotThink.chat_kill -> bool {
    memory = self.memory;
    victim = memory.last_killed_player;
    if victim is None or victim is self.bot {
        return False;
    }
    if not self.may_chat(self.mind.chat_kill)
        or not self.valid_chat_position()
        or self.visible_enemies()
    {
        return False;
    }
    name = easy_client_name(self.name_of(victim));
    means = memory.enemy_death_means;
    if means == "gauntlet" {
        return self.say("kill_gauntlet", [name]);
    }
    if means == "railgun" {
        return self.say("kill_rail", [name]);
    }
    if means == "telefrag" {
        return self.say("kill_telefrag", [name]);
    }
    if self.random() < self.mind.chat_insult {
        return self.say("kill_insult", [name]);
    }
    return self.say("kill_praise", [name]);
}

impl BotThink.chat_enemy_suicide -> bool {
    if not self.may_chat(self.mind.chat_kill)
        or not self.valid_chat_position()
        or self.visible_enemies()
    {
        return False;
    }
    enemy = self.memory.enemy;
    name = easy_client_name(self.name_of(enemy)) if enemy is not None else "";
    return self.say("enemy_suicide", [name]);
}

impl BotThink.chat_death -> bool {
    memory = self.memory;
    if not self.may_chat(self.mind.chat_death) {
        return False;
    }
    killer = memory.last_killed_by;
    name = easy_client_name(self.name_of(killer)) if killer is not None else "[world]";
    means = memory.bot_death_means;
    weapon = weapon_name_for_means(means);
    if means == "drown" {
        return self.say("death_drown", [self.random_opponent_name()]);
    }
    if means == "environment" {
        return self.say("death_lava", [self.random_opponent_name()]);
    }
    if means == "fall" {
        return self.say("death_cratered", [self.random_opponent_name()]);
    }
    if memory.bot_suicide or means in ["crush", ""] {
        return self.say("death_suicide", [self.random_opponent_name()]);
    }
    if means == "telefrag" {
        return self.say("death_telefrag", [name]);
    }
    if means in ["gauntlet", "railgun", "bfg"] and self.random() < 0.5 {
        kind = "death_gauntlet"
            if means == "gauntlet"
            else ("death_rail" if means == "railgun" else "death_bfg");
        return self.say(kind, [name, weapon]);
    }
    if self.random() < self.mind.chat_insult {
        return self.say("death_insult", [name, weapon]);
    }
    return self.say("death_praise", [name, weapon]);
}

impl BotThink.chat_hit_talking -> bool {
    attacker = self.bot.hurt_by;
    if attacker is None or attacker is self.bot or not isinstance(attacker, Player) {
        return False;
    }
    if not self.may_chat(self.mind.chat_hit_talking, 0.5) or not self.valid_chat_position() {
        return False;
    }
    return self.say(
        "hit_talking", [self.name_of(attacker), weapon_name_for_means(self.bot.hurt_means)]
    );
}

impl BotThink.chat_hit_no_death -> bool {
    attacker = self.bot.hurt_by;
    if attacker is None or attacker is self.bot or not isinstance(attacker, Player) {
        return False;
    }
    if not self.may_chat(self.mind.chat_hit_no_death, 0.5)
        or not self.valid_chat_position()
        or self.visible_enemies()
    {
        return False;
    }
    enemy = self.memory.enemy;
    if enemy is not None and isinstance(enemy, Opponent) and enemy.attack_flash > 0.0 {
        return False;
    }
    return self.say(
        "hit_nodeath", [self.name_of(attacker), weapon_name_for_means(self.bot.hurt_means)]
    );
}

impl BotThink.chat_hit_no_kill -> bool {
    enemy = self.memory.enemy;
    if enemy is None {
        return False;
    }
    if not self.may_chat(self.mind.chat_hit_no_kill, 0.5)
        or not self.valid_chat_position()
        or self.visible_enemies()
    {
        return False;
    }
    if isinstance(enemy, Opponent) and enemy.attack_flash > 0.0 {
        return False;
    }
    return self.say("hit_nokill", [self.name_of(enemy), weapon_name_for_means(enemy.hurt_means)]);
}

impl BotThink.seek_long_term_goal with SeekLongTermGoal entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    if self.chat_random() {
        memory.stand_time = self.now + chat_time();
        visit self.enter(here, "stand");
        return;
    }
    self.travel_flags(True);
    memory.enemy = None;
    if memory.killed_enemy_time > self.now - 2.0 and self.random() < BOT_THINK_TIME {
        memory.gesture = True;
    }
    if self.find_enemy(None) {
        if wants_to_retreat(memory.inventory, self.bot.weapon_slot) {
            visit self.enter(here, "battle_retreat");
        } else {
            memory.goals.empty();
            visit self.enter(here, "battle_fight");
        }
        return;
    }
    goal = self.long_term_goal();
    if goal is None {
        return;
    }
    if self.movement_failed() {
        memory.ltg_time = 0.0;
    }
    if memory.check_time < self.now {
        memory.check_time = self.now + 0.5;
        self.wants_to_camp();
        if self.nearby_goal(goal, 150.0) {
            memory.avoid_reach.reset_last();
            memory.nbg_time = self.now + 4.0 + 150.0 * 0.01;
            visit self.enter(here, "seek_nbg");
            return;
        }
    }
    if self.predict_obstacles(goal) {
        visit self.enter(here, "seek_activate");
        return;
    }
    self.move_to(goal);
    self.ai_blocked(here, True);
}

impl BotThink.seek_nearby_goal with SeekNearbyGoal entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    self.travel_flags(True);
    memory.enemy = None;
    goal = memory.goals.top();
    if goal is None {
        memory.nbg_time = 0.0;
    } elif self.reached(goal) {
        self.choose_weapon();
        memory.nbg_time = 0.0;
    }
    if memory.nbg_time < self.now {
        memory.goals.pop();
        memory.check_time = self.now + 0.05;
        visit self.enter(here, "seek_ltg");
        return;
    }
    if goal is not None {
        if self.predict_obstacles(goal) {
            visit self.enter(here, "seek_activate");
            return;
        }
        self.move_to(goal);
    }
    if self.movement_failed() {
        memory.nbg_time = 0.0;
    }
    self.ai_blocked(here, True);
    if self.find_enemy(None) {
        if wants_to_retreat(memory.inventory, self.bot.weapon_slot) {
            visit self.enter(here, "battle_nbg", False);
        } else {
            memory.goals.empty();
            visit self.enter(here, "battle_fight", False);
        }
    }
}

impl BotThink.seek_activate_entity with SeekActivateEntity entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    self.travel_flags(False);
    memory.enemy = None;
    mesh = self.mesh;
    task = memory.obstacles.top();
    if task is None or mesh is None {
        visit self.enter(here, "seek_nbg");
        return;
    }
    goal = task.goal;
    target_visible = False;
    if task.shoot {
        sight = self.collision.trace_point(self.bot.pos, task.target);
        if sight.fraction >= 1.0 or sight.model == task.entity {
            target_visible = True;
            memory.shoot_target = task.target;
        }
    }
    if target_visible {
        if mover_offset(self.collision, task.entity).sub(task.origin).length() > 0.0 {
            task.time = 0.0;
        }
    } elif not task.shoot and touching_goal(self.origin(), goal) {
        task.time = 0.0;
    }
    if task.time < self.now {
        memory.obstacles.pop(mesh, self.now);
        following = memory.obstacles.top();
        if following is not None {
            following.time = self.now + 10.0;
            visit self.enter(here, "seek_activate");
        } else {
            visit self.enter(here, "seek_nbg");
        }
        return;
    }
    if not target_visible {
        if self.predict_obstacles(goal) {
            visit self.enter(here, "seek_activate");
            return;
        }
        self.move_to(goal);
        if self.movement_failed() {
            task.time = 0.0;
        }
        self.ai_blocked(here, True);
    }
    if task.shoot {
        memory.view_mode = "activate";
        task.weapon = max(
            0, activate_weapon([rule.slot for rule in self.rules if armed_with(self.bot, rule)])
        );
        if task.weapon > 0 and task.weapon != self.bot.weapon_slot {
            self.bot.weapon_slot = task.weapon;
            self.bot.weapon_change = 0.0;
        }
    }
    if self.find_enemy(None) {
        if wants_to_retreat(memory.inventory, self.bot.weapon_slot) {
            self.enter(here, "battle_nbg", False);
        } else {
            memory.goals.empty();
            self.enter(here, "battle_fight", False);
        }
        memory.obstacles.clear(mesh, self.now);
    }
}

impl BotThink.battle_fight with BattleFight entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    self.find_enemy(memory.enemy);
    enemy = memory.enemy;
    if enemy is None {
        visit self.enter(here, "seek_ltg");
        return;
    }
    if memory.enemy_death_time > 0.0 {
        if memory.enemy_death_time < self.now - 1.0 {
            memory.enemy_death_time = 0.0;
            if memory.enemy_suicide {
                self.chat_enemy_suicide();
            }
            if memory.last_killed_player is enemy and self.chat_kill() {
                memory.stand_time = self.now + chat_time();
                visit self.enter(here, "stand");
            } else {
                memory.ltg_time = 0.0;
                visit self.enter(here, "seek_ltg");
            }
            return;
        }
    } elif enemy.health <= 0 {
        memory.enemy_death_time = self.now;
    }
    if empowered(enemy, "invisibility")
        and not (isinstance(enemy, Opponent) and enemy.attack_flash > 0.0)
        and self.random() < 0.2
    {
        visit self.enter(here, "seek_ltg");
        return;
    }
    self.note_enemy_spot();
    self.battle_inventory();
    if memory.last_frame_health > memory.inventory[INVENTORY_HEALTH] and self.chat_hit_no_death() {
        memory.stand_time = self.now + chat_time();
        visit self.enter(here, "stand");
        return;
    }
    if self.bot.hits_landed > memory.last_hit_count and self.chat_hit_no_kill() {
        memory.stand_time = self.now + chat_time();
        visit self.enter(here, "stand");
        return;
    }
    if memory.enemy_death_time <= 0.0 and not self.enemy_visible() {
        if wants_to_chase(memory.inventory, self.bot.weapon_slot) {
            visit self.enter(here, "battle_chase");
        } else {
            visit self.enter(here, "seek_ltg");
        }
        return;
    }
    self.travel_flags(True);
    self.choose_weapon();
    self.attack_move();
    memory.notblocked_time = self.now;
    self.aim();
    self.bot.fighting = True;
    if not memory.suicidal and wants_to_retreat(memory.inventory, self.bot.weapon_slot) {
        self.enter(here, "battle_retreat", False);
    }
}

impl BotThink.battle_chase with BattleChase entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    enemy = memory.enemy;
    if enemy is None {
        visit self.enter(here, "seek_ltg");
        return;
    }
    if self.enemy_visible() {
        visit self.enter(here, "battle_fight");
        return;
    }
    if self.find_enemy(None) {
        visit self.enter(here, "battle_fight");
        return;
    }
    if memory.last_enemy_area == 0 {
        visit self.enter(here, "seek_ltg");
        return;
    }
    self.travel_flags(True);
    goal = BotGoal(origin=memory.last_enemy_origin, area=memory.last_enemy_area);
    if touching_goal(self.origin(), goal) {
        memory.chase_time = 0.0;
    }
    if memory.chase_time <= 0.0 or memory.chase_time < self.now - 10.0 {
        visit self.enter(here, "seek_ltg");
        return;
    }
    if memory.check_time < self.now {
        memory.check_time = self.now + 1.0;
        if self.nearby_goal(goal, 150.0) {
            memory.avoid_reach.reset_last();
            memory.nbg_time = self.now + 0.1 * 150.0 + 1.0;
            visit self.enter(here, "battle_nbg");
            return;
        }
    }
    self.battle_inventory();
    self.move_to(goal);
    self.ai_blocked(here, False);
    if memory.chase_time > self.now - 2.0 {
        memory.view_mode = "chase";
    }
    if self.area() == memory.last_enemy_area {
        memory.chase_time = 0.0;
    }
    if wants_to_retreat(memory.inventory, self.bot.weapon_slot) {
        self.enter(here, "battle_retreat", False);
    }
}

impl BotThink.battle_retreat with BattleRetreat entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    enemy = memory.enemy;
    if enemy is None or enemy.health <= 0 {
        visit self.enter(here, "seek_ltg");
        return;
    }
    self.find_enemy(enemy);
    self.travel_flags(False);
    self.battle_inventory();
    if wants_to_chase(memory.inventory, self.bot.weapon_slot) {
        memory.goals.empty();
        visit self.enter(here, "battle_chase");
        return;
    }
    if self.enemy_visible() {
        memory.enemy_visible_time = self.now;
        self.note_enemy_spot();
    }
    if memory.enemy_visible_time < self.now - 4.0 {
        visit self.enter(here, "seek_ltg");
        return;
    } elif memory.enemy_visible_time < self.now and self.find_enemy(None) {
        visit self.enter(here, "battle_fight");
        return;
    }
    goal = self.long_term_goal(True);
    if goal is None {
        visit self.enter(here, "battle_fight");
        memory.suicidal = True;
        return;
    }
    if memory.check_time < self.now {
        memory.check_time = self.now + 1.0;
        if self.nearby_goal(goal, 150.0) {
            memory.avoid_reach.reset_last();
            memory.nbg_time = self.now + 150.0 / 100.0 + 1.0;
            visit self.enter(here, "battle_nbg");
            return;
        }
    }
    self.move_to(goal);
    if self.movement_failed() {
        memory.ltg_time = 0.0;
    }
    self.ai_blocked(here, False);
    self.choose_weapon();
    if self.mind.attack_skill > 0.3 {
        self.aim();
    }
}

impl BotThink.battle_nearby_goal with BattleNearbyGoal entry {
    memory = self.memory;
    if self.at_intermission {
        visit self.enter(here, "intermission");
        return;
    }
    if self.dead() {
        visit self.enter(here, "respawn");
        return;
    }
    enemy = memory.enemy;
    if enemy is None or enemy.health <= 0 {
        visit self.enter(here, "seek_nbg");
        return;
    }
    self.travel_flags(True);
    if self.enemy_visible() {
        memory.enemy_visible_time = self.now;
        self.note_enemy_spot();
    }
    goal = memory.goals.top();
    if goal is None or self.reached(goal) {
        memory.nbg_time = 0.0;
    }
    if memory.nbg_time < self.now {
        memory.goals.pop();
        if memory.goals.top() is not None {
            visit self.enter(here, "battle_retreat");
        } else {
            visit self.enter(here, "battle_fight");
        }
        return;
    }
    if goal is not None {
        self.move_to(goal);
    }
    if self.movement_failed() {
        memory.nbg_time = 0.0;
    }
    self.ai_blocked(here, False);
    self.battle_inventory();
    self.choose_weapon();
    if self.mind.attack_skill > 0.3 {
        self.aim();
    }
}

impl BotThink.stand with Stand entry {
    memory = self.memory;
    if memory.last_frame_health > self.bot.health and self.chat_hit_talking() {
        memory.stand_find_enemy_time = self.now + chat_time() + 0.1;
        memory.stand_time = self.now + chat_time() + 0.1;
    }
    if memory.stand_find_enemy_time < self.now {
        if self.find_enemy(None) {
            visit self.enter(here, "battle_fight");
            return;
        }
        memory.stand_find_enemy_time = self.now + 1.0;
    }
    memory.talking = True;
    if memory.stand_time < self.now {
        self.enter_chat();
        memory.talking = False;
        visit self.enter(here, "seek_ltg");
    }
}

impl BotThink.respawn with Respawn entry {
    memory = self.memory;
    if memory.respawn_waiting {
        if not self.dead() or self.at_intermission {
            visit self.enter(here, "seek_ltg");
        }
    } elif memory.respawn_time < self.now {
        memory.respawn_waiting = True;
        self.bot.respawn_wait = max(0.0, memory.respawn_minimum - self.now);
        if memory.respawn_chat_time > 0.0 {
            self.enter_chat();
            memory.enemy = None;
        }
    }
    memory.talking = memory.respawn_chat_time > 0.0
        and memory.respawn_chat_time < self.now - 0.5
        and not memory.respawn_waiting;
}

impl BotThink.intermission with Intermission entry {
    memory = self.memory;
    if self.at_intermission {
        return;
    }
    if self.chat_start_level() {
        memory.stand_time = self.now + chat_time();
    } else {
        memory.stand_time = self.now + 2.0;
    }
    self.enter(here, "stand", False);
}

impl read_obituaries(bot: Opponent, memory: BotState, contest: ArenaMatch, now: float) {
    for death in contest.obituaries {
        if death.serial <= memory.obituary_serial {
            continue;
        }
        memory.obituary_serial = death.serial;
        killer = death.killer;
        if death.victim is bot {
            memory.bot_death_means = death.means;
            memory.last_killed_by = killer if isinstance(killer, Player) else None;
            memory.bot_suicide = killer is None or killer is bot;
        } elif killer is bot {
            memory.enemy_death_means = death.means;
            memory.last_killed_player = death.victim if isinstance(death.victim, Player) else None;
            memory.killed_enemy_time = now;
        } elif killer is memory.enemy and death.victim is killer {
            memory.enemy_suicide = True;
        }
    }
}

impl BotTactics.begin with World entry {
    self.world = here;
    self.brain = bot_brain(here);
    meshes = [here ->:HasNavMesh:->][?:NavMesh];
    self.mesh = meshes[0] if meshes else None;
    self.items = bot_items(here);
    self.contest = match_of(here);
    for missile in [here ->:HasProjectile:->][?:Projectile] {
        if missile.effect == "q3_grenade" {
            begun = missile.base;
            self.grenades.append(begun if begun is not None else missile.pos);
        }
    }
    items = self.items;
    mesh = self.mesh;
    if items is not None and mesh is not None and self.dt > 0.0 {
        items spawn UpdateLevelItems(mesh=mesh, collision=self.collision, dt=self.dt, world=here);
    }
    if self.dt > 0.0 and self.rules {
        visit [here ->:HasOpponent:->];
    }
}

impl BotTactics.think with Opponent entry {
    mind = here.character;
    brain = self.brain;
    if not here.arena or here.dormant or mind is None or brain is None {
        return;
    }
    memory = here.bot_state;
    if memory.clock == 0.0 {
        here.think_wait = float(here.shot_random % 12) / 120.0;
    }
    memory.clock += self.dt;
    here.think_wait -= self.dt;
    memory.thought = here.think_wait <= 0.0;
    if not memory.thought {
        return;
    }
    here.think_wait += BOT_THINK_TIME;
    items = self.items;
    now = items.clock if items is not None else memory.clock;
    contest = self.contest;
    level = self.level;
    if memory.last_frame_health < 0 {
        memory.last_frame_health = here.health;
        memory.last_hit_count = here.hits_landed;
        memory.dice.state = max(1, here.shot_random);
        if contest is not None {
            memory.obituary_serial = contest.obituary_serial;
        }
    }
    chatter = mind.chat_state;
    if chatter.entered < 0.0 {
        chatter.entered = now;
        if contest is not None {
            chatter.heard = contest.chat_serial;
        }
    }
    if not self.intermission {
        memory.inventory = bot_inventory(here);
        if contest is not None {
            read_obituaries(here, memory, contest, now);
        }
        if here.water_depth < 3 or empowered(here, "battlesuit") {
            memory.last_air_time = now;
        }
        memory.avoid_spots = [
            AvoidSpot(origin=spot, radius=160.0, kind=AVOID_ALWAYS)
            for spot in self.grenades
        ];
    }
    memory.move_goal = None;
    memory.view_mode = "movement";
    memory.talking = False;
    memory.detour = None;
    memory.shoot_target = None;
    memory.crouch = False;
    here.fighting = False;
    thinker = BotThink(
        bot=here,
        mind=mind,
        memory=memory,
        collision=self.collision,
        rules=self.rules,
        now=now,
        human=self.player,
        state=self.state,
        mesh=self.mesh,
        items=items,
        contest=contest,
        map_name=self.map_name,
        level=self.level,
        at_intermission=self.intermission,
        world=self.world,
        bsp=level.bsp if level is not None else None,
    );
    if thinker.check_console_messages() {
        memory.stand_time = now + chat_time();
        memory.ainode = "stand";
        memory.battle = "";
        memory.stand_find_enemy_time = now + 1.0;
    }
    if not chatter.entered_chat and chatter.entered > now - 8.0 and here.health > 0 {
        chatter.entered_chat = True;
        if thinker.chat_enter_game() {
            memory.stand_time = now + chat_time();
            memory.ainode = "stand";
            memory.battle = "";
            memory.stand_find_enemy_time = now + 1.0;
        }
    }
    brain spawn thinker;
    memory.last_frame_health = here.health;
    memory.last_hit_count = here.hits_landed;
    if self.intermission {
        memory.talking = False;
    }
    self.apply(here, memory);
}

impl BotTactics.act with Opponent entry {
    mind = here.character;
    world = self.world;
    if self.intermission
        or not here.arena
        or here.health <= 0
        or here.dormant
        or mind is None
        or world is None
    {
        return;
    }
    act_bot(world, here, mind, self.player, self.collision, self.state, self.rules, self.dt);
}

impl BotTactics.apply(bot: Opponent, memory: BotState) {
    goal = memory.move_goal;
    if goal is not None and not bot.fighting {
        bot.arena_goal = goal.origin.add(Vec3(z=bot.eye_height));
        memory.goal_area = goal.area;
        bot.alert = max(bot.alert, 1.0);
    } else {
        bot.arena_goal = None;
        memory.goal_area = 0;
    }
    if not bot.fighting {
        bot.crouched = memory.crouch or memory.travel.crouch;
    }
    wanted = memory.travel.weapon;
    if wanted and not bot.fighting {
        for rule in self.rules {
            if rule.key == wanted and rule.slot != bot.weapon_slot and armed_with(bot, rule) {
                bot.weapon_slot = rule.slot;
                bot.weapon_change = 0.0;
            }
        }
    }
}
