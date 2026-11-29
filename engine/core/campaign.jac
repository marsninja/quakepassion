edge Visited: Campaign --> MapState {}

node Campaign {
    has active: str = "";
}

node MapState {
    has name: str,
        data: str;
}

walker Remember {
    has name: str,
        data: str,
        found: bool = False;

    can update with MapState entry;

    can start with Campaign entry;
    can finish with Campaign exit;
}

walker Recall {
    has name: str,
        data: str = "";

    can start with Campaign entry;
    can read with MapState entry;
}

def pack_campaign(campaign: Campaign, active: str) -> str;

def unpack_campaign(data: str) -> Campaign;
