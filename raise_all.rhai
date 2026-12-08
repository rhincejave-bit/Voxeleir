// Example: raises (or lowers) the whole map by a constant height.
//
// Three functions recognised by the application:
//   meta()        -> #{ name, description }   (optional)
//   params()      -> list of inputs           (optional)
//   apply(map, p) -> actions on the map       (required)

fn meta() {
    #{
        name: "Raise / lower all",
        description: "Adds a constant height to every cell.",
    }
}

fn params() {
    [
        // NB: `default` is reserved in Rhai -> use `value` for the initial value.
        #{ id: "amount", label: "Height (blocks)", type: "float", min: -64.0, max: 64.0, value: 8.0 },
    ]
}

fn apply(map, p) {
    let w = map.width();
    let h = map.height();
    let total = w * h;
    for z in 0..h {
        for x in 0..w {
            map.add_height(x, z, p.amount);
        }
        map.report_progress(z * w, total, "raising blocks...");
        if map.is_cancelled() { return; }
    }
}
