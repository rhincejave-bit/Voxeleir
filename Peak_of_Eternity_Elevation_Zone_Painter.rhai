// THE PEAK OF ETERNITY — ELEVATION ZONE PAINTER
// Paints existing palette materials by elevation and slope.
// It does not add blocks or create missing palette entries.
// Uses nearest colors from the current Voxelier material palette.

fn meta() {
    #{
        name: "Peak of Eternity — Elevation Zone Painter",
        description: "Paints lowland grass, alpine stone, dark high rock and summit snow using the current material palette.",
        undo: true,
        iterative: false
    }
}

fn params() {
    [
        #{ id: "grass_top", label: "Grass zone upper elevation", type: "float", min: -64.0, max: 500.0, value: 190.0 },
        #{ id: "rock_top", label: "Rock zone upper elevation", type: "float", min: 0.0, max: 700.0, value: 350.0 },
        #{ id: "snow_start", label: "Snow line elevation", type: "float", min: 0.0, max: 900.0, value: 390.0 },
        #{ id: "steep_rock_slope", label: "Exposed rock slope (degrees)", type: "float", min: 10.0, max: 89.0, value: 48.0 }
    ]
}

fn apply(map, p) {
    let w = map.width();
    let h = map.height();
    if w <= 1 || h <= 1 { return; }

    // Find closest existing palette entries to these target colors.
    let grass = map.nearest_material(91, 119, 70);
    let alpine = map.nearest_material(116, 111, 88);
    let stone = map.nearest_material(105, 105, 103);
    let dark_rock = map.nearest_material(76, 81, 86);
    let snow = map.nearest_material(224, 233, 239);

    if grass < 0 || stone < 0 {
        print("Zone painter: palette is missing usable materials. Add Grass and Stone to the Materials palette first.");
        return;
    }

    for z in 0..h {
        if map.is_cancelled() { return; }
        map.report_progress(z, h, "Painting mountain elevation zones...");

        for x in 0..w {
            let height = map.get_height(x, z);
            let slope = map.slope(x, z);
            let material = if height < p.grass_top {
                grass
            } else if height < p.rock_top {
                if slope >= p.steep_rock_slope && dark_rock >= 0 { dark_rock } else { alpine }
            } else if height < p.snow_start {
                if dark_rock >= 0 { dark_rock } else { stone }
            } else {
                if snow >= 0 { snow } else { stone }
            };
            map.set_surface(x, z, material);
        }
    }
    map.report_progress(h, h, "Mountain zones painted.");
}
