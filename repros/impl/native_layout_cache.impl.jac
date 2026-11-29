impl build_and_run(folder: Path, name: str) -> str {
    binary = folder / name;
    subprocess.run(
        ["neojac", "build", str(folder / "main.jac"), "-o", str(binary)], check=True, timeout=120
    );
    result = subprocess.run([str(binary)], capture_output=True, text=True, check=True, timeout=10);
    return result.stdout.strip();
}
