import struct;
def row_level(world: World, game: str, visibility: bytes, areas: list[int]) -> Level;
def q2_vis(pvs: list[int], phs: list[int]) -> bytes;
def reach(world: World, level: Level, eye: Vec3) -> SoundReach;

def speaker_at(world: World, x: float, looping: bool = False) -> Speaker;

test "CM_ClusterPVS and CM_ClusterPHS rows answer one cluster at a time" {
    world = World();
    level = row_level(world, "q2", q2_vis([3, 7, 6], [3, 7, 6]), [1, 1, 1]);
    assert level.cluster_reaches(0, 1) and not level.cluster_reaches(0, 2);
    assert level.cluster_reaches(2, 1) and not level.cluster_reaches(2, 0);
    assert level.cluster_reaches(1, 2, True);
    assert not level.cluster_reaches(-1, 0) and not level.cluster_reaches(0, -1);
    level.bsp.clusters = 20;
    level.bsp.visibility = struct.pack("<i", 20) + struct.pack("<ii", 12, 12) + bytes([0, 2, 0x08]);
    assert level.cluster_reaches(0, 19)
        and not level.cluster_reaches(0, 18)
        and not level.cluster_reaches(0, 3);
    arena = row_level(World(), "q3", struct.pack("<ii", 3, 1) + bytes([3, 7, 6]), [0, 0, 0]);
    assert arena.cluster_reaches(0, 1)
        and not arena.cluster_reaches(0, 2)
        and arena.cluster_reaches(2, 2);
    arena.bsp.clusters = 0;
    assert arena.cluster_reaches(0, 2);
    assert level.view_clusters(Vec3(x=32.0), 8.0) == [0];
    assert sorted(level.view_clusters(Vec3(x=4.0), 8.0)) == [0, 1];
    assert level.view_clusters(Vec3(x=4.0)) == [0];
}

test "Q2 sends a started sound to its PHS and a loop with its entity's frame" {
    world = World();
    level = row_level(world, "q2", q2_vis([3, 7, 6], [7, 7, 6]), [1, 1, 1]);
    eye = Vec3(x=32.0, z=22.0);
    near = speaker_at(world, -32.0);
    far = speaker_at(world, -96.0);
    near.requests = 1;
    far.requests = 2;
    reach(world, level, eye);
    assert near.requests == 1 and far.requests == 0;
    far.requests = 1;
    far.attenuation = 0.0;
    reach(world, level, eye);
    assert far.requests == 1;
    far.attenuation = 3.0;
    far.no_phs = True;
    reach(world, level, eye);
    assert far.requests == 1;
    hum = speaker_at(world, -32.0, True);
    drone = speaker_at(world, -96.0, True);
    reach(world, level, eye);
    assert hum.audible and not drone.audible;
    reach(world, level, Vec3(x=4.0, z=22.0));
    assert drone.audible;
    blast = Explosion(pos=Vec3(x=-96.0), kind="rocket", sound="sound/boom.wav");
    heard_blast = Explosion(pos=Vec3(x=-32.0), kind="rocket", sound="sound/boom.wav");
    struck = ImpactSound(pos=Vec3(x=-96.0), sound="sound/ric.wav");
    world +>:HasExplosion:+> blast;
    world +>:HasExplosion:+> heard_blast;
    world +>:HasImpactSound:+> struck;
    rocket = Projectile(pos=Vec3(x=-96.0), velocity=Vec3(), damage=1);
    close = Projectile(pos=Vec3(x=-32.0), velocity=Vec3(), damage=1);
    world +>:HasProjectile:+> rocket;
    world +>:HasProjectile:+> close;
    judged = reach(world, level, eye);
    assert blast.heard and struck.heard and not heard_blast.heard;
    assert len(judged.silenced) == 1 and judged.silenced[0] is rocket;
}

test "SV_Multicast sends a sound only across connected areas" {
    world = World();
    level = row_level(world, "q2", q2_vis([7, 7, 7], [7, 7, 7]), [1, 1, 2]);
    level.bsp.areas = [[], [AreaLink(portal=1, area=2)], [AreaLink(portal=1, area=1)]];
    level.bsp.entities = [
        MapEntity(fields={"classname": "func_areaportal", "targetname": "gate", "style": "1"}),
    ];
    chart = chart_areas(world, level.bsp, level.areas);
    load_area_portals(world, level.bsp, chart);
    level.area_map = chart;
    eye = Vec3(x=32.0, z=22.0);
    far = speaker_at(world, -96.0);
    drone = speaker_at(world, -96.0, True);
    far.requests = 1;
    reach(world, level, eye);
    assert far.requests == 0 and not drone.audible;
    gate = [world ->:HasAreaPortal:->][?:AreaPortal][0];
    gate.activation spawn Fire(emit=False);
    world spawn AreaPortalTick();
    far.requests = 1;
    reach(world, level, eye);
    assert far.requests == 1 and drone.audible;
}

test "Q3 sends sounds with their entities: the eye's PVS, no PHS" {
    world = World();
    level = row_level(world, "q3", struct.pack("<ii", 3, 1) + bytes([3, 7, 6]), [0, 0, 0]);
    eye = Vec3(x=32.0, z=26.0);
    near = speaker_at(world, -32.0);
    far = speaker_at(world, -96.0);
    announcer = speaker_at(world, -96.0);
    announcer.global_sound = True;
    near.requests = 1;
    far.requests = 1;
    announcer.requests = 1;
    blast = Explosion(pos=Vec3(x=-96.0), kind="rocket", sound="sound/boom.wav");
    world +>:HasExplosion:+> blast;
    reach(world, level, eye);
    assert near.requests == 1 and far.requests == 0 and announcer.requests == 1;
    assert blast.heard;
    drone = speaker_at(world, -96.0, True);
    reach(world, level, Vec3(x=4.0, z=26.0));
    assert not drone.audible;
    reach(world, level, Vec3(x=-4.0, z=26.0));
    assert drone.audible;
}

test "Quake sends every sound to everyone" {
    assert hearing_rule("q1") is None and hearing_rule("passion") is None;
    q2 = hearing_rule("q2");
    q3 = hearing_rule("q3");
    assert q2 is not None and q2.started == "phs" and q2.loops == "frame" and q2.fat == 8.0;
    assert q2.blasts == "phs" and q2.impacts == "pvs";
    assert q3 is not None and q3.started == "frame" and q3.blasts == "frame" and q3.fat == 0.0;
}
