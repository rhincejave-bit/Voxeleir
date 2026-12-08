// Example: paints a material on every cell whose altitude is above (or
// below) a threshold. Shows the "layer", "choice", "int" and "bool" inputs.

fn meta() {
    #{
        name: "Paint by altitude",
        description: "Applies a material based on an altitude threshold.",
    }
}

fn params() {
    [
        // `value` = initial value (`default` is a reserved word in Rhai).
        #{ id: "mat", label: "Material", type: "layer", layer_type: "material" },
        #{ id: "threshold", label: "Altitude threshold", type: "int", min: -64, max: 320, value: 96 },
        #{ id: "mode", label: "Target", type: "choice", options: ["above", "below"], value: 0 },
    ]
}

fn apply(map, p) {
    let mat = p.mat.index;          // index of the chosen material
    let above = p.mode == "above";
    let total = map.width() * map.height();
    for z in 0..map.height() {
        for x in 0..map.width() {
            let hit = if above { map.get_height(x, z) >= p.threshold }
                      else      { map.get_height(x, z) <= p.threshold };
            if hit {
                map.set_surface(x, z, mat);
            }
        }
        map.report_progress(z * map.width(), total, "painting blocks...");
        if map.is_cancelled() { return; }
    }
}
