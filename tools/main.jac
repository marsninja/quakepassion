import sys;

obj Command {
    has name: str,
        does: str,
        run: Callable[[list[str]], None];
}

glob COMMANDS: list[Command] = [
    Command(
        name="bake",
        does="Bake a game's generated assets into an archive: <q1|q2|q3> <folder> [prefix...]",
        run=run_bake,
    ),
    Command(
        name="coverage",
        does="What the generator covers of a game and what it leaves: [q1|q2|q3]",
        run=run_coverage,
    ),
    Command(
        name="forge",
        does="Make Passion levels as the game makes them and say how each went",
        run=run_forge,
    ),
    Command(
        name="blueprint",
        does="Read originals as blueprints and say how each splits",
        run=run_blueprint,
    ),
    Command(name="look", does="Save views of a level from given places", run=run_look),
    Command(
        name="kits",
        does="Write games/passion/level_kits.jac from the originals' palettes",
        run=run_kits,
    ),
    Command(
        name="scriptlib",
        does="Write editor/document/scriptlib.jac from editor/userland/qp.jac",
        run=run_scriptlib,
    ),
    Command(name="proof", does="Read original levels' graphs and prove each", run=run_proof),
    Command(
        name="entities", does="Count the authored entities of the installed maps", run=run_entities
    ),
    Command(
        name="chains",
        does="Per Q1/Q2 map: exits, disabled movers and triggers, unactivated targets",
        run=run_chains,
    ),
    Command(
        name="bench", does="Frame time and per-stage render cost on original maps", run=run_bench
    ),
    Command(
        name="frags",
        does="A long headless arena match that says how hard the bots fight",
        run=run_frags,
    ),
    Command(
        name="ui", does="The studio's interface toolkit, every widget in one window", run=run_ui
    ),
    Command(
        name="effects",
        does="One still frame a game with every effect posed in view",
        run=run_effects,
    ),
    Command(
        name="profile-maps",
        does="Frame and per-system timing on the heavy campaign maps",
        run=run_profile_maps,
    ),
    Command(
        name="profile-gameplay",
        does="Renderer and gameplay timing from a fixed view",
        run=run_profile_gameplay,
    ),
    Command(
        name="profile-lighting",
        does="What lighting Q1/Q2 models from the lightmaps costs",
        run=run_profile_lighting,
    ),
    Command(
        name="profile-nav",
        does="Movement and routing cost with every actor of a map alerted",
        run=run_profile_nav,
    ),
    Command(
        name="profile-bot-render",
        does="What drawing Q3 bot bodies costs",
        run=run_profile_bot_render,
    ),
    Command(
        name="profile-bot-think",
        does="How long the bots' part of a frame takes",
        run=run_profile_bot_think,
    ),
];

def usage -> str;

with entry:__main__ {
    wanted = sys.argv[1] if len(sys.argv) > 1 else "";
    found = [command for command in COMMANDS if command.name == wanted];
    if not found {
        if wanted not in ["", "help", "--help", "-h"] {
            print(f"tools: no command '{wanted}'");
        }
        print(usage());
        sys.exit(0 if wanted in ["help", "--help", "-h"] else 2);
    }
    found[0].run(sys.argv[2:]);
}
