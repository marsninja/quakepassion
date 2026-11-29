import math;
def camera_for(
    collision: CollisionMap, target: Entity, eye_height: float, side: float
) -> list[Vec3] | None;

def capture(
    app: App, collision: CollisionMap, target: Entity, eye_height: float, side: float, name: str
) -> bool;

with entry {
    renderer = Renderer();
    renderer.open_window();
    for name in ["q3dm7", "q3dm1"] {
        world = World();
        level = load_level(world, game_directory("q3"), name, "q3");
        populate_pickups(world, level, game_directory("q3"));
        populate_opponents(world, level, game_directory("q3"));
        prepare_arena_links(world, level.collision);
        contest = match_of(world);
        assert contest is not None;
        contest.warmup = 0.0;
        camera = Player(health=0, pos=Vec3(z=-100000.0));
        player = Player(health=0, pos=Vec3(z=-100000.0));
        if name == "q3dm1" {
            player = spawn_player(level);
            player.health = 100;
            player.god_mode = True;
        }
        app = App(
            world=world, player=camera, level=level, renderer=renderer, clock=Clock(), smoke=True
        );
        app.renderer.cvars.novis.assign("1");
        equip_player(player, app.combat, "q3");
        app.quake.upload(level);
        app.models.upload(world);
        app.effects.upload("q3", game_directory("q3"), weapon_effects("q3"));
        bots = [bot for bot in [world ->:HasOpponent:->][?:Opponent] if bot.arena];
        for bot in bots {
            assert isinstance(bot.visual, PlayerRig);
        }
        eye = level.collision.eye_height;
        wanted = [
            "run",
            "strafe",
            "back",
            "fire",
            "aim_up",
            "aim_down",
            "death",
            "corpse",
            "quad",
            "drop",
            "award",
            "spawn",
        ]
            if name == "q3dm7"
            else ["run", "strafe", "back", "fire"];
        if name == "q3dm7" {
            bots[0] spawn GrantPowerup(kind="quad", duration=60.0);
        }
        taken: list[str] = [];
        contacts = ArenaContactIndex();
        dt = 1.0 / 120.0;
        tick = 0;
        while tick < 120 * 90 and len(taken) < len(wanted) {
            tick += 1;
            world spawn PickupTick(player=player, start=player.pos, finish=player.pos, dt=dt);
            world spawn ArenaNavigationTick(collision=level.collision, index=contacts, dt=dt);
            world spawn ImmerseBots(level=level, dt=dt);
            world spawn CombatTick(
                player=player, collision=level.collision, state=app.combat, dt=dt, arena_live=True
            );
            world spawn BotTactics(
                player=player,
                collision=level.collision,
                state=app.combat,
                rules=app.combat.rules,
                dt=dt,
                level=level,
            );
            world spawn ProjectileTick(
                player=player, collision=level.collision, state=app.combat, dt=dt
            );
            world spawn ArenaNavigationTick(
                collision=level.collision, index=contacts, dt=dt, contacts=True
            );
            contest spawn MatchTick(dt=dt);
            app.simulation_time += dt;
            if "fire" not in taken and "fire" in wanted {
                for bot in bots {
                    rig = bot.visual;
                    if isinstance(rig, PlayerRig)
                        and rig.alive
                        and rig.clock - rig.flash_time < 0.005
                    {
                        if capture(
                            app,
                            level.collision,
                            bot,
                            eye,
                            math.pi / 4.0,
                            "qp_bot_" + name + "_fire.png",
                        ) {
                            taken.append("fire");
                            print(
                                "  tick", tick, "fire", rig.weapon, "battle", bot.bot_state.battle
                            );
                            break;
                        }
                    }
                }
            }
            if tick % 6 != 0 {
                continue;
            }
            for bot in bots {
                rig = bot.visual;
                if not isinstance(rig, PlayerRig) {
                    continue;
                }
                state = "";
                if rig.alive and rig.legs_anim == ANIM_LEGS_BACK {
                    state = "back";
                } elif rig.alive
                    and rig.legs_anim == ANIM_LEGS_RUN
                    and rig.move_dir in [1, 2, 6, 7]
                {
                    state = "strafe";
                } elif rig.alive and rig.legs_anim == ANIM_LEGS_RUN {
                    state = "run";
                }
                if rig.alive and bot.fighting and bot.pitch > 0.3 and "aim_up" not in taken {
                    state = "aim_up";
                }
                if rig.alive and bot.fighting and bot.pitch < -0.3 and "aim_down" not in taken {
                    state = "aim_down";
                }
                if not rig.alive
                    and rig.visible
                    and rig.legs_anim in [
                        ANIM_BOTH_DEATH1,
                        ANIM_BOTH_DEATH1 + 2,
                        ANIM_BOTH_DEATH1 + 4,
                    ]
                    and bot.respawn_wait < 1.35
                    and bot.respawn_wait > 0.7
                {
                    state = "death";
                }
                if rig.alive and bot is bots[0] and "quad" not in taken and tick > 240 {
                    state = "quad";
                }
                if state and state in wanted and state not in taken {
                    side = math.pi / 2.0
                        if state in ["strafe", "aim_up", "aim_down", "death"]
                        else math.pi / 4.0;
                    if capture(
                        app,
                        level.collision,
                        bot,
                        eye,
                        side,
                        "qp_bot_" + name + "_" + state + ".png",
                    ) {
                        taken.append(state);
                        print(
                            "  tick",
                            tick,
                            "bot",
                            bot.kind,
                            "legs",
                            rig.legs_anim,
                            "torso",
                            rig.torso_anim,
                            "dir",
                            rig.move_dir,
                            "pitch",
                            round(math.degrees(bot.pitch), 1),
                            "weapon",
                            rig.weapon,
                            "battle",
                            bot.bot_state.battle,
                        );
                    }
                }
            }
            if "drop" not in taken and "drop" in wanted {
                for item in [world ->:HasPickup:->][?:Pickup] {
                    if item.dropped
                        and item.lifetime < 29.0
                        and capture(
                            app,
                            level.collision,
                            item,
                            15.0,
                            math.pi / 3.0,
                            "qp_bot_" + name + "_drop.png",
                        )
                    {
                        taken.append("drop");
                        print("  dropped", item.rule.kind);
                        break;
                    }
                }
            }
            if "award" not in taken and "award" in wanted {
                scores = [edge contest ->:Competes:->];
                winners = [contest ->:Competes:->];
                if tick >= 360 and tick % 240 == 0 {
                    for i in range(min(len(scores), len(winners))) {
                        winner = winners[i];
                        if isinstance(winner, Opponent)
                            and winner.health > 0
                            and not scores[i].award
                        {
                            show_award(scores[i], "excellent", contest.elapsed);
                            print("  tick", tick, "award given to", scores[i].name);
                            break;
                        }
                    }
                }
                for i in range(min(len(scores), len(winners))) {
                    winner = winners[i];
                    if scores[i].award
                        and isinstance(winner, Opponent)
                        and winner.health > 0
                        and capture(
                            app,
                            level.collision,
                            winner,
                            eye,
                            math.pi / 4.0,
                            "qp_bot_" + name + "_award.png",
                        )
                    {
                        taken.append("award");
                        print("  award", scores[i].award, "for", scores[i].name);
                        break;
                    }
                }
            }
            if "spawn" not in taken and "spawn" in wanted {
                for blast in [world ->:HasExplosion:->][?:Explosion] {
                    if blast.kind == SPAWN_EFFECT_KIND and blast.age < 0.3 {
                        marker = Entity(pos=blast.pos.add(Vec3(z=24.0 + eye)));
                        if capture(
                            app,
                            level.collision,
                            marker,
                            eye,
                            math.pi / 3.0,
                            "qp_bot_" + name + "_spawn.png",
                        ) {
                            taken.append("spawn");
                            break;
                        }
                    }
                }
            }
            if "corpse" not in taken {
                for corpse in [world ->:HasCorpse:->][?:Corpse] {
                    if corpse.age > 1.0
                        and corpse.age < 4.0
                        and capture(
                            app,
                            level.collision,
                            corpse,
                            eye,
                            math.pi / 3.0,
                            "qp_bot_" + name + "_corpse.png",
                        )
                    {
                        taken.append("corpse");
                        break;
                    }
                }
            }
        }
        print("BOT BODIES", name, "captured", taken, "after", round(float(tick) / 120.0, 1), "s");
        assert "award" not in wanted or "award" in taken, "no medal was captured";
        app.models.close();
        app.effects.close();
        app.quake.close();
    }
    renderer.close();
    print("BOT BODIES PASS");
}
