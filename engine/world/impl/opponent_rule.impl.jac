impl rule_profiles(rule: OpponentRule) -> list[AttackProfile] {
    if rule.attacks {
        return rule.attacks;
    }
    profiles: list[AttackProfile] = [];
    if rule.decoration or rule.passive or rule.inert {
        return profiles;
    }
    has_melee = rule.melee > 0 or rule.melee_random_scale > 0.0;
    if has_melee and rule.melee_times {
        profiles.append(
            AttackProfile(
                name="melee",
                kind="melee",
                max_range=rule.melee_range,
                reach=rule.melee_range,
                times=rule.melee_times,
                duration=rule.melee_duration,
                frames=rule.melee_frames,
                steps=rule.melee_steps,
                sound=rule.melee_sound,
                sound_times=rule.melee_sound_times,
                hit_sound=rule.melee_hit_sound,
                damage=rule.melee,
                damage_max=rule.melee_max,
                random_scale=rule.melee_random_scale,
                knockback=rule.melee_knockback,
                repeat_start=rule.melee_repeat_start,
                repeat_end=rule.melee_repeat_end,
                repeat_chance=rule.melee_repeat_chance,
            ),
        );
        if rule.alternate_melee_times {
            profiles.append(
                AttackProfile(
                    name="alternate",
                    kind="melee",
                    max_range=rule.melee_range,
                    reach=rule.melee_range,
                    times=rule.alternate_melee_times,
                    duration=rule.alternate_melee_duration,
                    frames=rule.alternate_melee_frames,
                    steps=rule.alternate_melee_steps,
                    sound=rule.melee_sound,
                    sound_times=rule.alternate_melee_sound_times,
                    damage=rule.alternate_melee_damage
                        if rule.alternate_melee_damage >= 0
                        else rule.melee,
                    damage_max=rule.alternate_melee_max
                        if rule.alternate_melee_max >= 0
                        else rule.melee_max,
                    random_scale=rule.melee_random_scale,
                    knockback=rule.melee_knockback,
                ),
            );
        }
    } elif has_melee {
        profiles.append(
            AttackProfile(
                name="melee",
                kind="melee",
                max_range=rule.melee_range,
                reach=rule.melee_range,
                times=rule.attack_times,
                duration=rule.attack_duration,
                frames=rule.attack_frames,
                steps=rule.attack_steps,
                sound=rule.melee_sound,
                sound_times=rule.melee_sound_times,
                damage=rule.melee,
                damage_max=rule.melee_max,
                random_scale=rule.melee_random_scale,
                knockback=rule.melee_knockback,
            ),
        );
    }
    if not has_melee or (rule.melee_times and rule.attack_range > rule.melee_range) {
        profiles.append(
            AttackProfile(
                name="ranged",
                kind="ranged",
                min_range=rule.ranged_min,
                max_range=rule.attack_range,
                times=rule.attack_times,
                duration=rule.attack_duration,
                frames=rule.attack_frames,
                steps=rule.attack_steps,
                hold_frame=rule.hold_frame,
                burst_min=rule.burst_min,
                burst_max=rule.burst_max,
                repeat_start=rule.repeat_start,
                repeat_end=rule.repeat_end,
                repeat_chance=rule.repeat_chance,
                sound=rule.attack_sound,
                sound_times=rule.attack_sound_times,
                extra_sound=rule.extra_sound,
                extra_sound_times=rule.extra_sound_times,
                damage=rule.damage,
                pellets=rule.pellets,
                spread=rule.spread,
                vertical_spread=rule.vertical_spread,
                aim_spread=rule.aim_spread,
                aim_vertical=rule.aim_vertical,
                aim_lag=rule.aim_lag,
                lock_aim=rule.lock_aim,
                rail=rule.rail,
                missile_speed=rule.missile_speed,
                missile_effect=rule.missile_effect,
                missile_yaw=rule.missile_yaw,
                gravity=rule.gravity,
                splash=rule.splash,
                radius=rule.radius,
                muzzles=rule.muzzles,
                flash=rule.flash,
            ),
        );
        if rule.crouch_frames {
            profiles.append(
                AttackProfile(
                    name="crouch",
                    kind="ranged",
                    weight=0.0,
                    dodge_only=True,
                    min_range=rule.ranged_min,
                    max_range=rule.attack_range,
                    times=rule.crouch_times,
                    duration=rule.crouch_duration,
                    frames=rule.crouch_frames,
                    sound=rule.attack_sound,
                    sound_times=rule.crouch_times,
                    damage=rule.damage,
                    pellets=rule.pellets,
                    spread=rule.spread,
                    vertical_spread=rule.vertical_spread,
                    aim_spread=rule.aim_spread,
                    aim_vertical=rule.aim_vertical,
                    aim_lag=rule.aim_lag,
                    missile_speed=rule.missile_speed,
                    missile_effect=rule.missile_effect,
                    crouch_start=rule.crouch_start,
                    crouch_end=rule.crouch_end,
                    muzzles=rule.crouch_muzzles,
                    flash=rule.flash,
                ),
            );
        }
    }
    return profiles;
}
