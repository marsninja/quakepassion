import from "@jac/runtime" { mount }
import from "@jac/wasm_host" { canvas_host, run_program }
import "./site.css";

def Game -> JsxElement;
def say(words: str);
def titled(title: str);
async def play(game: str);

with entry {
    mount(lambda -> any { return <Game />; }, document.getElementById("root"));
    await play("q1");
}
