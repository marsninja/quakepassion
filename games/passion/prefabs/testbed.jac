glob TESTBED: str = "testbed";

node TestStart(Prefab) {
    can choose with Lay entry;

    can rise with Raise entry;
}

node TestKey(Prefab) {
    has key: str = "key_silver";

    can choose with Lay entry;

    can rise with Raise entry;
}

node TestEnd(Prefab) {
    has key: str = "";

    can choose with Lay entry;

    can rise with Raise entry;
}
