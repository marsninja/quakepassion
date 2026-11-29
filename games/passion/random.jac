glob MASK32: int = 4294967295;

def mul32(a: int, b: int) -> int;
def mix32(value: int) -> int;

def hash_label(key: int, label: str) -> int;

obj Stream {
    has key: int,
        counter: int = 0;

    def derive(label: str) -> Stream;

    def child(label: str, index: int) -> Stream;

    def word -> int;
    def below(limit: int) -> int;

    def between(low: int, high: int) -> int;

    def unit -> float;

    def uniform(low: float, high: float) -> float;

    def chance(probability: float) -> bool;

    def weighted(weights: list[float]) -> int;

    def order(count: int) -> list[int];
}

def stream_for(seed: int, label: str) -> Stream;
