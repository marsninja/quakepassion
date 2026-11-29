walker LiveRoll {
    has opponents: list[Opponent] = [],
        doors: list[Door] = [],
        pickups: list[Pickup] = [];

    can begin with World entry;

    can call_opponent with Opponent entry;

    can call_door with Door entry;

    can call_pickup with Pickup entry;
}

def:priv whole(value: float) -> str;
def opponent_words(number: int, found: Opponent) -> str;
def door_words(number: int, found: Door) -> str;
def pickup_words(number: int, found: Pickup) -> str;
