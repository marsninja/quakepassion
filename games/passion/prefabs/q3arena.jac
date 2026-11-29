glob Q3_HEALTH: str = "item_health_large",
     Q3_ARMOR: str = "item_armor_combat";
def arena_foe(
    dice: Stream, danger: float, light: list[str], heavy: list[str], strong: bool = False
) -> str;

node ArenaEntry(Prefab) {
    has label: str = "Arena entry",
        light: list[str] = ["monster_knight"],
        heavy: list[str] = ["monster_ogre"],
        sky: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}

node PadTower(Prefab) {
    has label: str = "Pad tower",
        light: list[str] = ["monster_knight"],
        heavy: list[str] = ["monster_ogre"],
        sky: bool = False,
        ledge: int = 10,
        tall: int = 20;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ArenaAtrium(Prefab) {
    has label: str = "Arena atrium",
        light: list[str] = ["monster_knight"],
        heavy: list[str] = ["monster_ogre"],
        sky: bool = False,
        liquid: int = 0,
        balcony: int = 8,
        tall: int = 22;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ArenaVault(Prefab) {
    has label: str = "Arena vault",
        key: str = "key_silver",
        light: list[str] = ["monster_knight"],
        heavy: list[str] = ["monster_ogre"],
        hall_wide: int = 16,
        ledge: int = 8,
        tall: int = 17;

    can choose with Lay entry;

    can rise with Raise entry;
}

node ArenaPortal(Prefab) {
    has label: str = "Arena portal",
        key: str = "",
        light: list[str] = ["monster_knight"],
        heavy: list[str] = ["monster_ogre"],
        sky: bool = False,
        tall: int = 16;

    can choose with Lay entry;

    can rise with Raise entry;
}
