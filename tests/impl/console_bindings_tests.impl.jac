impl run_config(
    shell: Shell, keyboard: Keyboard, controls: Controls, text: str
) -> list[list[str]] {
    shell.insert_text(text);
    others: list[list[str]] = [];
    while True {
        args = shell.next_command();
        if not args {
            break;
        }
        forwarded = shell.run(args);
        if forwarded is None {
            continue;
        }
        if forwarded.owner == "keys" {
            keyboard.command(shell, args);
        } elif forwarded.owner == "input" {
            controls.command(shell, args);
        } else {
            others.append(args);
        }
    }
    return others;
}

impl fresh_input -> tuple[Shell, Keyboard, Controls] {
    shell = Shell();
    shell.boot();
    keyboard = Keyboard();
    keyboard.declare(shell);
    controls = Controls();
    controls.declare(shell);
    return (shell, keyboard, controls);
}
