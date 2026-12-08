// Example: finds the palette material closest to a colour and paints it on
// a map2d zone. Shows the "color" and "map2d" inputs (the latter comes from
// the tool constraints, or from a scalar field wired into the Script node of
// the node editor).

fn meta() {
    #{
        name: "Paint color zone",
        description: "Paints the material closest to a colour over a zone.",
    }
}

fn params() {
    [
        #{ id: "col", label: "Color", type: "color", value: "#4caf50" },
        #{ id: "zone", label: "Zone", type: "map2d" },
        // Checked: searches through ALL vanilla blocks (like the "Nearest
        // block" node) and creates the material if needed; otherwise the
        // search is limited to materials already set up in the project.
        #{ id: "all_blocks", label: "All blocks", type: "bool", value: false },
    ]
}

fn apply(map, p) {
    // Index of the material closest to the chosen colour.
    let mat = if p.all_blocks {
        map.nearest_block_material(p.col.r, p.col.g, p.col.b)
    } else {
        map.nearest_material(p.col.r, p.col.g, p.col.b)
    };
    if mat < 0 { return; }

    let zone = p.zone;
    // Empty zone (no map supplied): the whole map.
    let everywhere = zone.width() == 0;

    let total = map.width() * map.height();
    for z in 0..map.height() {
        for x in 0..map.width() {
            if everywhere || zone.get(x, z) >= 0.5 {
                map.set_surface(x, z, mat);
            }
        }
        map.report_progress(z * map.width(), total, "painting...");
        if map.is_cancelled() { return; }
    }
}
