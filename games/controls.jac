glob GAME_CONTROL_ACTIONS: dict[str, list[tuple[str, str]]] = {
    "q1": [
        ("+attack", "attack"),
        ("impulse 10", "change weapon"),
        ("+jump", "jump / swim up"),
        ("+forward", "walk forward"),
        ("+back", "backpedal"),
        ("+left", "turn left"),
        ("+right", "turn right"),
        ("+speed", "run"),
        ("+moveleft", "step left"),
        ("+moveright", "step right"),
        ("+strafe", "sidestep"),
        ("+lookup", "look up"),
        ("+lookdown", "look down"),
        ("centerview", "center view"),
        ("+mlook", "mouse look"),
        ("+klook", "keyboard look"),
        ("+moveup", "swim up"),
        ("+movedown", "swim down"),
    ],
    "q2": [
        ("+attack", "attack"),
        ("weapnext", "next weapon"),
        ("+forward", "walk forward"),
        ("+back", "backpedal"),
        ("+left", "turn left"),
        ("+right", "turn right"),
        ("+speed", "run"),
        ("+moveleft", "step left"),
        ("+moveright", "step right"),
        ("+strafe", "sidestep"),
        ("+lookup", "look up"),
        ("+lookdown", "look down"),
        ("centerview", "center view"),
        ("+mlook", "mouse look"),
        ("+klook", "keyboard look"),
        ("+moveup", "up / jump"),
        ("+movedown", "down / crouch"),
        ("inven", "inventory"),
        ("invuse", "use item"),
        ("invprev", "prev item"),
        ("invnext", "next item"),
        ("cmd help", "help computer"),
    ],
    "q3": [
        ("+scores", "show scores"),
        ("+button2", "use item"),
        ("+speed", "run / walk"),
        ("+forward", "walk forward"),
        ("+back", "backpedal"),
        ("+moveleft", "step left"),
        ("+moveright", "step right"),
        ("+moveup", "up / jump"),
        ("+movedown", "down / crouch"),
        ("+left", "turn left"),
        ("+right", "turn right"),
        ("+strafe", "sidestep / turn"),
        ("+lookup", "look up"),
        ("+lookdown", "look down"),
        ("+mlook", "mouse look"),
        ("centerview", "center view"),
        ("weapon 1", "gauntlet"),
        ("weapon 2", "machinegun"),
        ("weapon 3", "shotgun"),
        ("weapon 4", "grenade launcher"),
        ("weapon 5", "rocket launcher"),
        ("weapon 6", "lightning"),
        ("weapon 7", "railgun"),
        ("weapon 8", "plasma gun"),
        ("weapon 9", "BFG"),
        ("+attack", "attack"),
        ("weapprev", "prev weapon"),
        ("weapnext", "next weapon"),
    ],
};

glob ENGINE_CONTROL_ACTIONS: list[tuple[str, str]] = [
    ("toggleconsole", "console"),
    ("noclip", "walk / fly"),
    ("toggle qp_overlay", "diagnostic overlay"),
    ("guide", "breadcrumb trail"),
    ("save quick", "quick save"),
    ("load quick", "quick load"),
    ("screenshot", "screenshot"),
    ("edit", "studio"),
];

glob GAME_BINDING_LAYERS: dict[str, str] = {
    "q1": "bind w +forward\n"
        "bind s +back\n"
        "bind a +moveleft\n"
        "bind d +moveright\n"
        "bind MWHEELUP \"impulse 12\"\n"
        "bind MWHEELDOWN \"impulse 10\"\n"
        "bind F3 \"toggle qp_overlay\"\n"
        "bind F4 noclip\n"
        "bind F8 edit\n"
        "bind g guide\n",
    "q2": "bind w +forward\n"
        "bind s +back\n"
        "bind a +moveleft\n"
        "bind d +moveright\n"
        "bind MWHEELUP weapprev\n"
        "bind MWHEELDOWN weapnext\n"
        "bind F3 \"toggle qp_overlay\"\n"
        "bind F4 noclip\n"
        "bind F8 edit\n"
        "bind g guide\n",
    "q3": "bind F3 \"toggle qp_overlay\"\n"
        "bind F4 noclip\n"
        "bind F8 edit\n"
        "bind F6 \"echo Quick Saving...; wait; save quick\"\n"
        "bind F9 \"echo Quick Loading...; wait; load quick\"\n"
        "bind F12 screenshot\n"
        "bind g guide\n",
};

glob FALLBACK_BINDINGS: str = "unbindall\n"
    "bind w +forward\n"
    "bind s +back\n"
    "bind a +moveleft\n"
    "bind d +moveright\n"
    "bind UPARROW +forward\n"
    "bind DOWNARROW +back\n"
    "bind LEFTARROW +left\n"
    "bind RIGHTARROW +right\n"
    "bind PGDN +lookup\n"
    "bind DEL +lookdown\n"
    "bind END centerview\n"
    "bind SPACE +jump\n"
    "bind c +movedown\n"
    "bind SHIFT +speed\n"
    "bind CTRL +attack\n"
    "bind ALT +strafe\n"
    "bind MOUSE1 +attack\n"
    "bind TAB +showscores\n"
    "bind ENTER invuse\n"
    "bind 1 \"impulse 1\"\n"
    "bind 2 \"impulse 2\"\n"
    "bind 3 \"impulse 3\"\n"
    "bind 4 \"impulse 4\"\n"
    "bind 5 \"impulse 5\"\n"
    "bind 6 \"impulse 6\"\n"
    "bind 7 \"impulse 7\"\n"
    "bind 8 \"impulse 8\"\n"
    "bind 9 \"weapon 9\"\n"
    "bind / \"impulse 10\"\n"
    "bind MWHEELUP \"impulse 12\"\n"
    "bind MWHEELDOWN \"impulse 10\"\n"
    "bind ` toggleconsole\n"
    "bind ~ toggleconsole\n"
    "bind F3 \"toggle qp_overlay\"\n"
    "bind F4 noclip\n"
    "bind F8 edit\n"
    "bind F6 \"save quick\"\n"
    "bind F9 \"load quick\"\n"
    "bind F12 screenshot\n"
    "bind g guide\n";
def control_actions(game: str) -> list[tuple[str, str]];
def binding_layer(game: str, has_default: bool) -> str;
