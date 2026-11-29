impl door_shut(world: World, model: int) -> bool {
    for leader in [world ->:HasDoor:->][?:Door] {
        parts = [leader];
        parts.extend([leader ->:DoorMember:->][?:Door]);
        if model in [part.model for part in parts] {
            return leader.position == 0.0 and leader.state == "closed";
        }
    }
    return True;
}
