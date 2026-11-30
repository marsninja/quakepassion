impl usage -> str {
    lines = ["usage: neojac run tools -- <command> [argument...]", ""];
    for command in COMMANDS {
        lines.append(f"  {command.name:<20}{command.does}");
    }
    return "\n".join(lines);
}
