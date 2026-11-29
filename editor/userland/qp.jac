import json;

glob ASKED: list[str] = [];
def word(text: str) -> str;

node Thing {
    has number: int = 0,
        classname: str = "",
        fields: dict[str, str] = {};
    def put(key: str, value: str);
    def fire;
    def pick;
}

node Level {
    has name: str = "",
        game: str = "",
        event: str = "run",
        words: list[str] = [];
    def say(text: str);
    def add(classname: str, origin: str, fields: dict[str, str] = {});
}

edge Holds: Level --> Thing {}

edge Fires: Thing --> Thing {}

def read_level(source: str) -> Level;
def attached(level: Level) -> Thing | None;
def write_asked(result: str);
