impl contest_with(names: list[str], fraglimit: int = 3) -> ArenaMatch {
    contest = ArenaMatch(fraglimit=fraglimit);
    for name in names {
        actor = Opponent(arena=True, health=100);
        contest +>:Competes:name=name:+> actor;
    }
    return contest;
}
