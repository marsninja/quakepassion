import os;
import struct;
import zlib;
def two_symbol_rows -> bytes;
def tiny_film(frames: int) -> bytes;

test "Huff1TableInit pairs the lowest counts, earliest first" {
    row = bytearray(256);
    row[5] = 2;
    row[6] = 1;
    row[7] = 1;
    tree = huff1_tree(bytes(row));
    assert tree[0] == 257;
    assert tree[1:5] == [6, 7, 5, 256];
    empty = huff1_tree(bytes(256));
    assert empty[0] == 255;
}

test "Huff1Decompress reads low bits first and switches trees per value" {
    nodes: list[int] = [];
    roots: list[int] = [];
    rows = two_symbol_rows();
    for previous in range(256) {
        tree = huff1_tree(rows[previous * 256:previous * 256 + 256]);
        roots.append(tree[0]);
        nodes.extend(tree[1:]);
    }
    assert roots[0] == 256;
    assert huff1_decompress(nodes, roots, struct.pack("<i", 4) + bytes([6])) == bytes([1, 2, 2, 1]);
    assert huff1_decompress(nodes, roots, struct.pack("<i", 8) + bytes([0])) == bytes([1] * 8);
}

test "a film yields its frames, palette and sound slices, then ends" {
    decoder = open_cin(tiny_film(3));
    assert decoder.header.width == 2 and decoder.header.height == 2;
    assert decoder.header.sound_rate == 14 and decoder.header.sound_width == 1;
    first = decoder.next_frame();
    assert first is not None and first.pixels == bytes([1, 2, 2, 1]);
    assert first.palette[3] == 10 and first.samples == bytes([128]);
    second = decoder.next_frame();
    third = decoder.next_frame();
    assert second is not None and third is not None;
    assert third.index == 2 and third.samples == bytes([130]) and third.palette[6] == 20;
    assert decoder.next_frame() is None and decoder.finished;
    rgba = cinematic_rgba(bytes([1, 2]), first.palette);
    assert rgba == bytes([10, 0, 0, 255, 20, 0, 0, 255]);
}

test "SCR_RunCinematic shows each frame a frame late and runs out" {
    player = CinematicPlayer();
    audio = Feedback();
    player.play("tiny.cin", tiny_film(3), audio);
    assert player.active and player.frame == 1 and player.pic == bytes([1, 2, 2, 1]);
    assert not player.advance(1.01 / 14.0, False, audio);
    assert player.frame == 1;
    assert not player.advance(1.01 / 14.0, False, audio);
    assert player.frame == 2 and player.pending;
    assert not player.advance(5.0, True, audio);
    assert abs(player.elapsed - 2.0 / 14.0) < 0.000001;
    assert not player.advance(1.0, False, audio);
    assert player.frame == 3 and abs(player.elapsed - 2.0 / 14.0) < 0.000001;
    assert not player.advance(1.01 / 14.0, False, audio);
    assert player.advance(1.01 / 14.0, False, audio);
    player.elapsed = 1.5;
    assert not player.wants_skip(True);
    assert not player.wants_skip(False);
    assert player.wants_skip(True);
    player.stop(audio);
    assert not player.active;
}

test "Quake II's films decode to their original frames" {
    video = os.getenv("HOME", "") + "/quake-assets/baseq2/video";
    if not os.path.exists(video + "/eou1_.cin") {
        return;
    }
    library = AssetLibrary(game="q2");
    library.directory = video[:-6];
    assert library.exists("video/eou1_.cin");
    decoder = open_cin(library.read("video/eou1_.cin"));
    assert decoder.header.width == 320 and decoder.header.height == 240;
    assert decoder.header.sound_rate == 11025;
    assert decoder.header.sound_width == 1 and decoder.header.sound_channels == 1;
    assert decoder.roots[0:4] == [276, 277, 295, 283];
    first = decoder.next_frame();
    second = decoder.next_frame();
    assert first is not None and second is not None;
    assert sum(first.pixels) == 7985299 and first.pixels[40000] == 104;
    assert len(first.samples) == 787 and sum(first.samples) == 98889;
    assert sum(second.pixels) == 7967593 and len(second.samples) == 788;
    assert sum(first.palette) == 17547;
    with open(video + "/ntro.cin", "rb") as handle {
        header = handle.read(20);
    }
    assert struct.unpack("<5i", header) == (320, 240, 22050, 2, 2);
}

def roq_chunk(kind: int, argument: int, payload: bytes) -> bytes;
def tiny_roq -> bytes;
def roq_white(pixels: bytes, x: int, y: int) -> bool;

test "a RoQ film's codebook, quad tree, motion and sound decode as cl_cin.c's" {
    decoder = open_roq(tiny_roq());
    assert isinstance(decoder, RoqDecoder) and decoder.frame_rate == 30 and not decoder.trails;
    first = decoder.next_picture();
    assert first is not None and decoder.width == 16 and decoder.height == 16;
    assert len(decoder.quads) == 20 and decoder.quads[:6] == [0, 0, 16, 256, 272, 32];
    assert len(first.pixels) == 16 * 16 * 4;
    for y in range(16) {
        for x in range(16) {
            assert roq_white(first.pixels, x, y) == ((x // 4 + y // 4) % 2 == 0);
        }
    }
    assert first.sound_rate == 22050 and first.sound_width == 2 and first.sound_channels == 2;
    assert first.samples == bytes([0x01, 0x10, 0xFF, 0x1F, 0x05, 0x10, 0xFB, 0x1F]);
    second = decoder.next_picture();
    assert second is not None and decoder.frame == 2;
    for y in range(8) {
        for x in range(8) {
            assert roq_white(second.pixels, x, y) == roq_white(first.pixels, x, y);
            assert roq_white(second.pixels, 8 + x, y) == roq_white(first.pixels, 4 + x, y);
            assert roq_white(second.pixels, 8 + x, 8 + y) == roq_white(first.pixels, 8 + x, 8 + y);
        }
    }
    for y in range(4) {
        for x in range(4) {
            assert roq_white(second.pixels, x, 8 + y) == ((x // 2 + y // 2) % 2 == 0);
            assert not roq_white(second.pixels, 4 + x, 8 + y);
            assert roq_white(second.pixels, x, 12 + y) == roq_white(first.pixels, x, 12 + y);
            assert roq_white(second.pixels, 4 + x, 12 + y)
                == roq_white(first.pixels, 4 + x, 12 + y);
        }
    }
    assert second.sound_channels == 1 and second.samples == bytes([25, 0, 25, 0]);
    assert decoder.next_picture() is None and decoder.finished and decoder.frame == 2;
    failed = False;
    try {
        open_roq(b"not a film, whatever it says");
    } except ValueError {
        failed = True;
    }
    assert failed;
}

test "the player runs a RoQ to the clock, on any key, holding end.RoQ" {
    player = CinematicPlayer();
    audio = Feedback();
    film: Film = open_film("video/tier1.RoQ", tiny_roq());
    assert not film.holds and film.escape_skips and film.skip_after == 0.0;
    assert open_film("end.RoQ", tiny_roq()).holds and open_film("demoEnd.roq", tiny_roq()).holds;
    assert open_film("eou1_.cin", tiny_film(1)).trails
        and not open_film("eou1_.cin", tiny_film(1)).escape_skips;
    player.play("tier1.RoQ", tiny_roq(), audio);
    assert player.active and player.frame == 1 and player.width == 16 and not player.palette;
    assert abs(player.elapsed - 1.0 / 30.0) < 0.000001 and player.escape_skips();
    shown = player.pic;
    assert not player.advance(0.5 / 30.0, False, audio) and player.frame == 1;
    assert not player.advance(0.6 / 30.0, False, audio);
    assert player.frame == 2 and player.pic != shown and not player.pending;
    assert not player.wants_skip(False);
    assert player.wants_skip(True);
    assert player.advance(1.0, False, audio);
    player.play("end.RoQ", tiny_roq(), audio);
    assert not player.advance(1.0, False, audio);
    assert player.idle and player.active and player.frame == 2;
    assert not player.advance(5.0, False, audio);
    assert not player.wants_skip(False) and player.wants_skip(True);
    player.stop(audio);
    assert not player.active and not player.idle;
}

test "Quake III's films decode to their original pictures" {
    directory = os.getenv("HOME", "") + "/quake-assets/baseq3";
    if not os.path.exists(directory + "/pak0.pk3") {
        return;
    }
    library = AssetLibrary(game="q3");
    library.open(directory);
    for name in [
        "idlogo",
        "intro",
        "tier1",
        "tier2",
        "tier3",
        "tier4",
        "tier5",
        "tier6",
        "tier7",
        "end",
    ] {
        assert library.exists("video/" + name + ".RoQ"), name;
    }
    decoder = open_roq(library.read("video/idlogo.RoQ"));
    library.close();
    first = decoder.next_picture();
    second = decoder.next_picture();
    assert first is not None and second is not None;
    assert decoder.width == 512 and decoder.height == 256 and decoder.frame == 2;
    assert zlib.crc32(first.pixels) == 408929545 and zlib.crc32(second.pixels) == 1258248192;
    assert first.sound_channels == 2
        and len(first.samples) == 29824
        and len(second.samples) == 2944;
}

test "UI_TierCompleted and the postgame's films" {
    text = "";
    for name in ["dm0", "dm1", "dm2", "dm3", "dm4", "dm5", "dm6", "dm7", "dm8", "dm9", "final"] {
        text += "{\nmap " + name + "\ntype \"ffa single\"\n";
        if name == "dm0" {
            text += "special training\n";
        }
        if name == "final" {
            text += "special final\n";
        }
        text += "}\n";
    }
    arenas = parse_arenas(text + "{\nmap ctf1\ntype ctf\n}\n");
    assert last_tier(arenas) == 3;
    assert tier_completed(arenas, {"dm0": 1}, "dm0") == 0;
    assert tier_completed(arenas, {"dm1": 1, "dm2": 1, "dm3": 1}, "dm3") == -1;
    assert tier_completed(arenas, {"dm1": 1, "dm2": 1, "dm3": 1, "dm4": 2}, "dm3") == -1;
    assert tier_completed(arenas, {"dm1": 1, "dm2": 1, "dm3": 1, "dm4": 1}, "dm2") == 1;
    assert tier_completed(arenas, {"dm5": 1, "dm6": 1, "dm7": 1, "dm8": 1}, "dm8") == 2;
    assert tier_completed(arenas, {"dm9": 1}, "dm9") == -1;
    assert tier_completed(arenas, {"final": 1}, "final") == 3;
    assert tier_completed(arenas, {"ctf1": 1}, "ctf1") == -1;
    assert postgame_film(0, 3) == ("tier1.RoQ", "levelselect");
    assert postgame_film(2, 3) == ("tier3.RoQ", "levelselect");
    assert postgame_film(3, 3) == ("end.RoQ", "");
    assert tier_video_due("", 1) and not tier_video_due("", 0);
    videos = info_with("", "tier1", "1");
    assert videos == "\\tier1\\1" and info_value(videos, "TIER1") == "1";
    videos = info_with(info_with(videos, "tier3", "1"), "tier1", "1");
    assert videos == "\\tier3\\1\\tier1\\1";
    assert not tier_video_due(videos, 1)
        and tier_video_due(videos, 2)
        and not tier_video_due(videos, 3);
}

test "wav chunks give the music's sample layout" {
    body = bytes([1, 0, 2, 0, 3, 0, 4, 0]);
    data = b"RIFF"
        + struct.pack("<I", 36 + len(body))
        + b"WAVE"
        + b"LIST"
        + struct.pack("<I", 3)
        + b"abc\x00"
        + b"fmt "
        + struct.pack("<IHHIIHH", 16, 1, 2, 22050, 88200, 4, 16)
        + b"data"
        + struct.pack("<I", len(body))
        + body;
    pcm = parse_wav_pcm(data);
    assert pcm.rate == 22050 and pcm.width == 2 and pcm.channels == 2;
    assert pcm.length == 8 and data[pcm.offset:pcm.offset + 2] == bytes([1, 0]);
    failed = False;
    try {
        parse_wav_pcm(b"RIFF\x00\x00\x00\x00WAVE");
    } except ValueError {
        failed = True;
    }
    assert failed;
}

def tone(count: int, value: int) -> bytes;

test "S_StartBackgroundTrack plays the intro, then loops the loop track" {
    bsp = Bsp(
        game="q3",
        entities=[
            MapEntity(
                fields={
                    "classname": "worldspawn",
                    "music": "music/fla22k_04_intro.wav music/fla22k_04_loop.wav",
                },
            ),
        ],
    );
    music = level_music(bsp);
    assert music.intro == "music/fla22k_04_intro.wav" and music.loop == "music/fla22k_04_loop.wav";
    assert music.cd_track == 0;
    disc = level_music(Bsp(game="q2", entities=[MapEntity(fields={"sounds": "4"})]));
    assert disc.cd_track == 4 and not disc.intro;
    assert level_music(Bsp(game="q1", entities=[MapEntity(fields={})])).cd_track == 0;
    assert cd_track_names(4) == ["music/track04.ogg", "music/track04.wav"];
    assert music_path("music\\sonic5.wav") == "music/sonic5.wav";
    assert music_path("music/win") == "music/win.wav";
    intro = tone(30, 1);
    loop = tone(10, 2);
    blob = intro + loop;
    library = AssetLibrary(game="q2");
    library.paks = [
        PakArchive(
            data=blob,
            entries=[
                PakEntry(name="music/intro.wav", offset=0, size=len(intro)),
                PakEntry(name="music/loop.wav", offset=len(intro), size=len(loop)),
            ],
            index={"music/intro.wav": 0, "music/loop.wav": 1},
        ),
    ];
    track = BackgroundTrack();
    channel = RawStream();
    track.start(library, "music/intro", "music/loop");
    assert track.playing and track.name == "music/intro.wav";
    track.update(library, channel, 0.5);
    assert channel.queued_frames() == 50;
    assert channel.queue[29] == 1 and channel.queue[30] == 2 and channel.queue[49] == 2;
    assert track.name == "music/loop.wav" and track.playing;
    track.start(library, "music/intro", once=True);
    channel.queue = b"";
    track.update(library, channel, 1.0);
    assert channel.queued_frames() == 30 and not track.playing;
    track.start(library, "music/missing");
    assert not track.playing;
}
