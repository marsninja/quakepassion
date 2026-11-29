edge InventorySlot: Inventory --> ItemStack {}

node Inventory {}

node ItemStack {
    has kind: str,
        quantity: int = 0,
        capacity: int = 1;
}

walker AdjustInventory {
    has kind: str,
        amount: int,
        capacity: int = 1,
        accepted: int = 0;

    can begin with Inventory entry;

    can adjust with ItemStack entry;
}

def quantity(inventory: Inventory, kind: str) -> int;

walker CopyInventory {
    has result: Inventory = Inventory(),
        skip_keys: bool = False,
        skip_flags: bool = False;
    can start with Inventory entry;
    can copy with ItemStack entry;
}

def key_summary(inventory: Inventory) -> str;
