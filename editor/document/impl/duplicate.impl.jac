impl Regenerate.start with Scene entry {
    visit [here ->:Holds:->];
}

impl Regenerate.regenerate with Item entry {
    state = self.state;
    if here.serial in state.whole or not here.held {
        return;
    }
    state.whole[here.serial] = [];
    source = [solid.sides for solid in state.scene.solids_of(here)];
    for inner in [here <-:Within:<-] {
        inner spawn Regenerate(state=state);
        for sides in state.whole.get(inner.serial, []) {
            source.append(sides);
        }
    }
    yielded = list(source);
    if duplicates(here.fields) and len(source) > 0 {
        mark = write_map([MapItem(fields=dict(here.fields), brushes=source)]);
        kept_images: Images | None = None;
        for held in [here ->:Copies:->] {
            kept_images = held;
        }
        if kept_images is None {
            kept_images = Images();
            here +>:Copies:+> kept_images;
        }
        if kept_images.mark == mark {
            state.kept += 1;
        } else {
            kept_images.sets = image_sets(here.fields, source, state.others);
            kept_images.mark = mark;
            state.made += 1;
        }
        state.sets[here.serial] = kept_images.sets;
        for image_set in kept_images.sets {
            for sides in image_set {
                yielded.append(sides);
            }
        }
    }
    state.whole[here.serial] = yielded;
}

impl regenerate(scene: Scene, others: list[MapItem]) -> Regeneration {
    state = Regeneration(scene=scene, others=others);
    scene.links();
    scene spawn Regenerate(state=state);
    return state;
}

impl with_regenerated(scene: Scene, items: list[MapItem]) -> list[MapItem] {
    state = regenerate(scene, items);
    found: dict[int, list[list[list[Side]]]] = {};
    for (index, item) in enumerate(scene.items()) {
        if index < len(items) and item.serial in state.sets {
            found[index] = state.sets[item.serial];
        }
    }
    return with_images(items, found);
}
