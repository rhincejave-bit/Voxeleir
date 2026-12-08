// THE PEAK OF ETERNITY — REALISTIC MOUNTAIN SCULPT
// Voxelier Rhai scripting API
// Creates a broad alpine massif with multiple peaks, shoulders, ridges,
// drainage gullies and foothills. Blends with the current terrain.
//
// IMPORTANT: Save a backup of your .voxelier project before running.
// Run once first with Blend = 0.70 to preview the redesign.

fn clamp01(v) {
    if v < 0.0 { return 0.0; }
    if v > 1.0 { return 1.0; }
    v
}

fn smooth01(a, b, x) {
    let t = clamp01((x - a) / (b - a));
    t * t * (3.0 - 2.0 * t)
}

fn peak(u, v, px, pz, radius, amplitude) {
    let dx = u - px;
    let dz = v - pz;
    let d = (dx * dx + dz * dz).sqrt();
    let t = clamp01(1.0 - d / radius);
    // Rounded lower shoulder with a tighter, irregular summit.
    let shaped = t * t * (0.75 + 0.25 * t);
    shaped * amplitude
}

fn max2(a, b) {
    if a > b { a } else { b }
}

fn meta() {
    #{
        name: "Peak of Eternity — Realistic Mountain Sculpt",
        description: "Builds a broad, multi-peak alpine mountain over the current heightmap. Back up the project first.",
        undo: true,
        iterative: false
    }
}

fn params() {
    [
        #{ id: "blend", label: "Blend with existing terrain", type: "float", min: 0.0, max: 1.0, value: 0.78 },
        #{ id: "base", label: "Valley base elevation", type: "float", min: -64.0, max: 300.0, value: 78.0 },
        #{ id: "mountain_lift", label: "Mountain shoulder height", type: "float", min: 50.0, max: 500.0, value: 235.0 },
        #{ id: "summit_lift", label: "Main summit height", type: "float", min: 40.0, max: 400.0, value: 185.0 },
        #{ id: "roughness", label: "Natural rock roughness", type: "float", min: 0.0, max: 2.0, value: 0.85 },
        #{ id: "radius", label: "Mountain footprint", type: "float", min: 0.45, max: 1.15, value: 0.96 },
        #{ id: "seed", label: "Noise seed", type: "int", min: 1, max: 99999, value: 7319 }
    ]
}

fn apply(map, p) {
    let w = map.width();
    let h = map.height();
    if w <= 1 || h <= 1 { return; }

    let cx = (w - 1) / 2;
    let cz = (h - 1) / 2;
    // Voxelier terrain maps are square; use width for normalized coordinates.
    let half = w.to_float() * 0.5;

    let blend = clamp01(p.blend);
    let base = p.base;
    let shoulder = p.mountain_lift;
    let summit = p.summit_lift;
    let rough = p.roughness;
    let footprint = p.radius;
    let seed = p.seed;

    for z in 0..h {
        if map.is_cancelled() { return; }
        map.report_progress(z, h, "Sculpting Peak of Eternity...");

        for x in 0..w {
            let u = (x - cx).to_float() / half;
            let v = (z - cz).to_float() / half;

            // Low-frequency warping breaks the artificial circular outline.
            let warp_x = (noise(x.to_float(), z.to_float(), 230.0, seed, 3) - 0.5) * 0.10;
            let warp_z = (noise(x.to_float(), z.to_float(), 205.0, seed + 17, 3) - 0.5) * 0.10;
            let wx = u + warp_x;
            let wz = v + warp_z;

            // Elliptical massif with a broad shoulder and lowland fade.
            let radial = ((wx * 0.92) * (wx * 0.92) + (wz * 1.06) * (wz * 1.06)).sqrt();
            let mass = 1.0 - smooth01(footprint * 0.34, footprint, radial);
            let broad = mass * mass * (0.72 + 0.28 * mass);

            // Main summit and five supporting peaks. Offsets are normalized
            // map coordinates, so the script adapts to different map sizes.
            let peaks = max2(
                peak(wx, wz, -0.08, -0.25, 0.31, summit),
                peak(wx, wz,  0.32, -0.12, 0.25, summit * 0.76)
            );
            let peaks = max2(peaks, peak(wx, wz, -0.39, -0.03, 0.25, summit * 0.72));
            let peaks = max2(peaks, peak(wx, wz,  0.12,  0.30, 0.27, summit * 0.68));
            let peaks = max2(peaks, peak(wx, wz, -0.30,  0.39, 0.20, summit * 0.56));
            let peaks = max2(peaks, peak(wx, wz,  0.56,  0.29, 0.17, summit * 0.48));

            // Multi-scale terrain noise. Ridged component creates broken crests.
            let n_large = noise(x.to_float(), z.to_float(), 190.0, seed + 31, 4);
            let n_mid = noise(x.to_float(), z.to_float(), 72.0, seed + 53, 3);
            let n_fine = noise(x.to_float(), z.to_float(), 25.0, seed + 79, 2);
            let ridge = 1.0 - (n_mid * 2.0 - 1.0).abs();
            let detail = ((n_large - 0.5) * 42.0 + (n_mid - 0.5) * 23.0 + (n_fine - 0.5) * 9.0 + (ridge - 0.5) * 24.0) * rough * mass;

            // Four winding drainage cuts. These are shallow channels, not
            // straight trenches; erosion nodes can deepen them afterwards.
            let t1 = clamp01((wx + 0.10) / 0.95);
            let c1 = -0.23 + t1 * 0.78 + 0.045 * (t1 * 10.0).sin();
            let g1 = clamp01(1.0 - (wz - c1).abs() / 0.025);

            let t2 = clamp01((wx + 0.40) / 0.95);
            let c2 = -0.02 + t2 * 0.88 + 0.055 * (t2 * 8.0 + 1.0).sin();
            let g2 = clamp01(1.0 - (wz - c2).abs() / 0.030);

            let t3 = clamp01((wx + 0.12) / 0.75);
            let c3 = 0.30 - t3 * 0.68 + 0.045 * (t3 * 9.0 + 2.0).sin();
            let g3 = clamp01(1.0 - (wz - c3).abs() / 0.024);

            let gullies = max2(g1, max2(g2, g3)) * mass;
            let foothill_noise = (noise(x.to_float(), z.to_float(), 115.0, seed + 101, 3) - 0.5) * 18.0;

            let generated = base
                + broad * shoulder
                + peaks * mass
                + detail
                + foothill_noise * (1.0 - mass * 0.65)
                - gullies * 34.0;

            let old = map.get_height(x, z);
            let target = old * (1.0 - blend) + generated * blend;
            let bounded = if target < map.min_height() { map.min_height() } else if target > map.max_height() { map.max_height() } else { target };
            map.set_height(x, z, bounded);
        }
    }
    map.report_progress(h, h, "Mountain sculpt complete.");
}
