impl LiveRoll.begin with World entry {
    visit [here ->:HasOpponent:->];
    visit [here ->:HasDoor:->];
    visit [here ->:HasPickup:->];
}

impl LiveRoll.call_opponent with Opponent entry {
    self.opponents.append(here);
}

impl LiveRoll.call_door with Door entry {
    self.doors.append(here);
}

impl LiveRoll.call_pickup with Pickup entry {
    self.pickups.append(here);
}

impl whole(value: float) -> str {
    return str(int(round(value)));
}

impl opponent_words(number: int, found: Opponent) -> str {
    model = found.rule.model.split("/")[-1] if found.rule.model else "-";
    return "opponent "
        + str(number)
        + " model="
        + model
        + " at="
        + whole(found.pos.x)
        + ","
        + whole(found.pos.y)
        + ","
        + whole(found.pos.z)
        + " health="
        + str(found.health)
        + " dormant="
        + ("1" if found.dormant else "0");
}

impl door_words(number: int, found: Door) -> str {
    return "door "
        + str(number)
        + " model=*"
        + str(found.model)
        + " kind="
        + found.kind
        + " state="
        + found.state
        + " enabled="
        + ("1" if found.enabled else "0")
        + " names="
        + (",".join(found.names) if found.names else "-");
}

impl pickup_words(number: int, found: Pickup) -> str {
    return "pickup "
        + str(number)
        + " class="
        + (found.rule.classname or found.rule.kind)
        + " at="
        + whole(found.pos.x)
        + ","
        + whole(found.pos.y)
        + ","
        + whole(found.pos.z);
}
