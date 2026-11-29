glob Q1_FLASH: Vec3 = Vec3(x=1.0, y=0.65, z=0.25),
     Q2_GUN_FLASH: Vec3 = Vec3(x=1.0, y=1.0, z=0.0),
     Q2_ROCKET_FLASH: Vec3 = Vec3(x=1.0, y=0.5, z=0.2),
     Q2_GRENADE_FLASH: Vec3 = Vec3(x=1.0, y=0.5, z=0.0),
     Q2_RAIL_FLASH: Vec3 = Vec3(x=0.5, y=0.5, z=1.0),
     Q2_BFG_FLASH: Vec3 = Vec3(x=0.5, y=1.0, z=0.5);
def two(number: int) -> str;
def span(family: str, first: int, last: int) -> list[str];
def on_frame(frame: int, sound: str) -> FrameEvent;
def span2(family: str, first: int, last: int) -> list[str];
def soldier_shot(
    kind: str, name: str, frames: list[str], fire: float, muzzle: Vec3
) -> AttackProfile;
def soldier_attacks(kind: str) -> list[AttackProfile];
def infantry_dying_shots -> list[FrameEvent];
def insane_pains(name: str, frames: list[str], events: list[FrameEvent]) -> list[Reaction];
def insane_deaths(name: str, frames: list[str]) -> list[Reaction];

def enemy_rule(game: str, kind: str, flags: int = 0) -> OpponentRule | None;
def:priv q1_monster_boss_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_hell_knight_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_army_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_dog_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_knight_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_enforcer_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_ogre_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_oldone_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_wizard_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_demon1_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_shambler_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_zombie_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_shalrath_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_tarbaby_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q1_monster_fish_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_gunner_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_flyer_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_floater_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_hover_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_mutant_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_parasite_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_brain_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_medic_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_flipper_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_tank_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_supertank_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_boss2_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_jorg_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_makron_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_misc_insane_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_commander_body_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_boss3_stand_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_chick_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_berserk_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_gladiator_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_infantry_rule(kind: str, flags: int) -> OpponentRule | None;
def:priv q2_monster_soldier_light_rule(kind: str, flags: int) -> OpponentRule | None;
