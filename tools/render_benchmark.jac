import os;
import math;
import time;

glob BENCH_DEFAULT: str = "q1:e1m1,q1:e4m7,q2:base1,q2:bunk1,q2:train,q3:q3dm1,q3:q3dm7,q3:q3dm11,q3:q3dm12,q3:q3tourney2";
def median_of(values: list[float]) -> float;
def combat_effects(app: App, game: str, i: int);

def run_bench(args: list[str]);
