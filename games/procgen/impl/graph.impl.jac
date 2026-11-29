impl Op.number(name: str, fallback: float) -> float {
    return self.numbers.get(name, fallback);
}

impl Op.words -> str {
    parts = [self.kind, str(self.w) + "x" + str(self.h), str(self.seed), self.text];
    for name in sorted(self.numbers.keys()) {
        parts.append(name + "=" + str(round(self.numbers[name], 5)));
    }
    return "|".join(parts);
}

impl Evaluate.enter with Op entry {
    if here.made is None {
        visit :0: [here <-:Feeds:<-];
    }
}

impl Evaluate.leave with Op exit {
    if here.made is None {
        inputs: list[Made] = [];
        for wanted in range(here.arity) {
            for source in [here <-:Feeds:slot == wanted:<-] {
                if source.made is not None {
                    inputs.append(source.made);
                }
            }
        }
        here.made = make(here, inputs);
        self.made_count += 1;
    }
}

impl Sign.enter with Op entry {
    if here in self.seen {
        return;
    }
    self.seen.append(here);
    visit :0: [here <-:Feeds:<-];
}

impl Sign.leave with Op exit {
    self.parts.append(here.words());
}

impl Recipe.release {
    for made_op in self.ops {
        for source in [made_op <-:Feeds:<-] {
            source del --> made_op;
        }
        made_op.made = None;
    }
    self.ops = [];
}

impl Recipe.op(
    kind: str, numbers: dict[str, float] = {}, inputs: list[Op] = [], text: str = ""
) -> Op {
    self.count += 1;
    seed = mix32(self.seed ^ mix32(self.count * 40503));
    if "seed" in numbers {
        seed = mix32(self.seed ^ int(numbers["seed"]));
    }
    made = Op(
        kind=kind,
        numbers=dict(numbers),
        text=text,
        arity=len(inputs),
        w=self.w,
        h=self.h,
        seed=seed,
    );
    self.ops.append(made);
    for slot in range(len(inputs)) {
        inputs[slot] +>:Feeds:slot=slot:+> made;
    }
    return made;
}

impl Recipe.evaluate(out: Op) -> Made {
    out spawn Evaluate();
    if out.made is None {
        raise ValueError("A recipe made nothing for " + out.kind);
    }
    return out.made;
}

impl Recipe.field(out: Op) -> Field {
    made = self.evaluate(out);
    if made.field is not None {
        return made.field;
    }
    raise ValueError("A recipe's " + out.kind + " is not a field");
}

impl Recipe.picture(out: Op) -> Picture {
    made = self.evaluate(out);
    if made.picture is not None {
        return made.picture;
    }
    if made.field is not None {
        return ramped(made.field, [Rgb(), Rgb(r=1.0, g=1.0, b=1.0)]);
    }
    raise ValueError("A recipe's " + out.kind + " is not a picture");
}

impl signature(out: Op) -> str {
    signed = out spawn Sign();
    return "\n".join(signed.parts);
}

impl field_in(inputs: list[Made], slot: int, w: int, h: int) -> Field {
    if slot < len(inputs) {
        found = inputs[slot].field;
        if found is not None {
            return found;
        }
    }
    return flat(w, h, 0.5);
}

impl picture_in(inputs: list[Made], slot: int, w: int, h: int) -> Picture {
    if slot < len(inputs) {
        found = inputs[slot].picture;
        if found is not None {
            return found;
        }
        shades = inputs[slot].field;
        if shades is not None {
            return ramped(shades, [Rgb(), Rgb(r=1.0, g=1.0, b=1.0)]);
        }
    }
    return filled(w, h, Rgb(r=0.5, g=0.5, b=0.5));
}

impl ramp_of(text: str) -> list[Rgb] {
    made: list[Rgb] = [];
    for word in text.split(",") {
        word = word.strip();
        if len(word) == 6 {
            made.append(hex_rgb(word));
        }
    }
    if not made {
        made = [Rgb(), Rgb(r=1.0, g=1.0, b=1.0)];
    }
    return made;
}

impl make(op: Op, inputs: list[Made]) -> Made {
    w = op.w;
    h = op.h;
    kind = op.kind;
    if kind == "flat" {
        return Made(field=flat(w, h, op.number("value", 0.5)));
    } elif kind == "noise" {
        return Made(
            field=fbm(
                w,
                h,
                int(op.number("cells", 4.0)),
                int(op.number("octaves", 4.0)),
                op.number("keep", 0.5),
                op.seed,
            ),
        );
    } elif kind == "smooth_noise" {
        cells = int(op.number("cells", 4.0));
        return Made(field=value_noise(w, h, cells, max(1, cells * h // max(1, w)), op.seed));
    } elif kind == "streaks" {
        return Made(
            field=streaks(
                w, h, int(op.number("cells", 16.0)), int(op.number("stretch", 8.0)), op.seed
            ),
        );
    } elif kind == "cells" or kind == "cell_rims" or kind == "cell_tones" {
        found = worley(w, h, int(op.number("count", 16.0)), op.seed);
        if kind == "cells" {
            return Made(field=normalized(found.near));
        }
        if kind == "cell_tones" {
            tones = Field(w=w, h=h);
            for i in range(w * h) {
                tones.v[i] = lattice(op.seed, found.cell[i], 7);
            }
            return Made(field=tones);
        }
        rims = Field(w=w, h=h);
        width = op.number("width", 2.0);
        for i in range(w * h) {
            rims.v[i] = min(1.0, (found.next.v[i] - found.near.v[i]) / max(0.25, width));
        }
        return Made(field=rims);
    } elif kind == "bricks" or kind == "brick_tones" or kind == "panels" or kind == "panel_tones" {
        laid = bricks(
            w,
            h,
            int(op.number("rows", 4.0)),
            int(op.number("cols", 2.0)),
            op.number("mortar", 2.0),
            op.number("bevel", 2.0),
            op.number("shift", 0.0 if kind.startswith("panel") else 0.5),
        );
        if kind == "bricks" or kind == "panels" {
            return Made(field=laid.height);
        }
        tones = Field(w=w, h=h);
        for i in range(w * h) {
            tones.v[i] = 0.5 if laid.brick[i] < 0 else lattice(op.seed, laid.brick[i], 3);
        }
        return Made(field=tones);
    } elif kind == "rivets" {
        return Made(
            field=rivets(
                w,
                h,
                int(op.number("nx", 4.0)),
                int(op.number("ny", 4.0)),
                op.number("radius", 2.0),
                op.number("inset", 0.5),
            ),
        );
    } elif kind == "stripes" {
        return Made(
            field=stripes(w, h, int(op.number("count", 4.0)), op.number("across", 1.0) > 0.5)
        );
    } elif kind == "warp" {
        return Made(
            field=warp(
                field_in(inputs, 0, w, h),
                field_in(inputs, 1, w, h),
                field_in(inputs, 2, w, h),
                op.number("amount", 4.0),
            ),
        );
    } elif kind == "blur" {
        return Made(field=blur(field_in(inputs, 0, w, h), int(op.number("radius", 1.0))));
    } elif kind == "shade" {
        return Made(field=shade(field_in(inputs, 0, w, h), op.number("depth", 2.0)));
    } elif kind == "creases" {
        return Made(field=creases(field_in(inputs, 0, w, h), int(op.number("radius", 2.0))));
    } elif kind == "normalize" {
        return Made(field=normalized(field_in(inputs, 0, w, h)));
    } elif kind == "levels" {
        return Made(
            field=levels(field_in(inputs, 0, w, h), op.number("low", 0.0), op.number("high", 1.0))
        );
    } elif kind == "invert" {
        source = field_in(inputs, 0, w, h);
        return Made(field=Field(w=w, h=h, v=[1.0 - value for value in source.v]));
    } elif kind == "combine" {
        return Made(
            field=combine(
                field_in(inputs, 0, w, h),
                field_in(inputs, 1, w, h),
                op.text,
                op.number("amount", 0.5),
            ),
        );
    } elif kind == "ramp" {
        return Made(picture=ramped(field_in(inputs, 0, w, h), ramp_of(op.text)));
    } elif kind == "over" {
        return Made(
            picture=masked(
                picture_in(inputs, 0, w, h), picture_in(inputs, 1, w, h), field_in(inputs, 2, w, h)
            ),
        );
    } elif kind == "lit" {
        return Made(
            picture=lit(
                picture_in(inputs, 0, w, h), field_in(inputs, 1, w, h), op.number("strength", 1.0)
            ),
        );
    } elif kind == "stain" {
        tint = ramp_of(op.text)[0];
        return Made(
            picture=stained(
                picture_in(inputs, 0, w, h),
                field_in(inputs, 1, w, h),
                tint,
                op.number("strength", 1.0),
            ),
        );
    }
    raise ValueError("No op called " + kind);
}
