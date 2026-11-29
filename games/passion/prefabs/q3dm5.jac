glob Q3DM5: str = "q3:q3dm5",
     Q3DM5_LIGHT: list[str] = ["monster_zombie", "monster_knight"],
     Q3DM5_HEAVY: list[str] = ["monster_shambler"],
     Q3DM5_HIGH: int = 9;
def q3dm5_foe(dice: Stream, danger: float, strong: bool = False) -> str;

node ForgottenEntry(Prefab) {
    has access: int = 0,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForgottenBridges(Prefab) {
    has upper: int = 6,
        low_form: int = 0,
        tall: int = 18;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForgottenHall(Prefab) {
    has ledge: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForgottenGallery(Prefab) {
    has both: bool = True,
        tall: int = 19;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForgottenVault(Prefab) {
    has key: str = "key_silver",
        hall_wide: int = 16,
        cross: int = 0,
        tall: int = 15;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ForgottenSanctum(Prefab) {
    has key: str = "",
        cross: int = 0,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

glob Q3DM5_STRETCHES: list[list[str]] = [
    ["entry", "start"],
    ["bridges", "flow"],
    ["gallery", "flow"],
    ["hall", "hub"],
    ["vault", "keyroom"],
    ["sanctum", "end"],
    ["sanctum", "gate"],
];
def make_q3dm5(name: str, key: str) -> Prefab;
