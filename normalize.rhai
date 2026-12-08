fn meta() {
    #{
        name: "Normalize",
        description: "Stretches the relief between the map's min and max heights.",
        // Touches the whole map: no undo (faster, not undoable).
        undo: false,
    }
}

fn params() {
    []
}

fn apply(map, p) {
    let w = map.width();
    let h = map.height();
    let actual_lo = 999999;
    let actual_hi = -999999;
    for z in 0..h {
        for x in 0..w {
            let v = map.get_height(x, z);
            if v < actual_lo { actual_lo = v; }
            if v > actual_hi { actual_hi = v; }
        }
    }
    if actual_hi == actual_lo { return; }
    let target_lo = map.min_height();
    let target_hi = map.max_height();
    if target_hi == target_lo { return; }
    let a_range = actual_hi - actual_lo;
    let t_range = target_hi - target_lo;
    let total = w * h;
    for z in 0..h {
        for x in 0..w {
            let v = map.get_height(x, z);
            let new_v = target_lo + (v - actual_lo) * t_range / a_range;
            map.set_height(x, z, new_v);
        }
        map.report_progress(z * w, total, "normalizing...");
        if map.is_cancelled() { return; }
    }
}
