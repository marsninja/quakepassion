edge HasGate: World --> CampaignGate {}

node CampaignGate {
    has mask: int,
        boss: bool = False,
        faces: list[int] = [],
        hidden: list[bool] = [],
        hulls: list[int] = [];
}

walker ApplyGates {
    has inventory: Inventory,
        bsp: Bsp,
        collision: CollisionMap;

    can begin with World entry;
    can apply with CampaignGate entry;
}

def load_gates(world: World, bsp: Bsp, collision: CollisionMap);

def rune_summary(inventory: Inventory) -> str;
