import os;
import time;
def kit_face_area(face: Face) -> float;
def kit_material(game: str, map: str, name: str) -> str;
def kit_skipped(name: str) -> bool;
def kit_ranked(weights: dict[str, float]) -> list[str];
def kit_model_faces(bsp: Bsp, model: int) -> list[Face];
def kit_pick(game: str, map: str, names: list[str], index: int, fallback: str) -> str;
def kit_line(spec: str) -> str;

def run_kits(args: list[str]);
