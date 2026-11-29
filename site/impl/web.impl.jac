impl Game -> JsxElement {
    return <main><canvas id="game" tabindex="0"></canvas><p id="said"></p></main>;
}

impl files_of(game: str) -> list[str] {
    return await game_files(game);
}

impl file_of(path: str) -> File {
    return await game_file(path);
}
