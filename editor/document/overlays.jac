glob UNSEEN_WORDS: dict[str, str] = {
    "clip": "clip",
    "playerclip": "clip",
    "monsterclip": "clip",
    "weapclip": "clip",
    "botclip": "clip",
    "hint": "hint",
    "skip": "hint",
    "caulk": "hint",
    "nodraw": "hint",
    "trigger": "trigger",
    "origin": "clip",
    "areaportal": "hint",
};
def brush_kind(classname: str, materials: list[str]) -> str;
def kind_tint(kind: str) -> int;
