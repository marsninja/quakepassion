import from "@jac/runtime" { mount }
import from "@jac/wasm_host" { bind_na_host, canvas_host }
import "./site.css";

def Game -> JsxElement;
async def files_of(game: str) -> list[str];
async def file_of(path: str) -> File;

with entry {
    mount(lambda -> any { return <Game />; }, document.getElementById("root"));
    await run_game(
        document.getElementById("game"), play, bind_na_host, canvas_host, files_of, file_of, "q1"
    );
}
