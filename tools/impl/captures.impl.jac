impl capture_path(name: str) -> str {
    folder = os.getenv("QP_CAPTURES", ".jac/screenshots/tools");
    os.makedirs(folder, exist_ok=True);
    return folder + "/" + name;
}
