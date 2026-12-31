#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod atlas;
mod beats;
mod fold;
mod viewer;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut args = std::env::args_os().skip(1);
    if args.next().is_some_and(|opt| opt == "--fold-svg") {
        let path = args.next().ok_or("Expected an SVG path after --fold-svg")?;
        let prime = args.next().unwrap_or_else(|| "11".into());
        let phase = args.next().unwrap_or_else(|| "after".into());
        let svg = fold::Fold::export(&prime.to_string_lossy(), &phase.to_string_lossy())?;
        std::fs::write(path, svg)?;
        return Ok(());
    }
    let options = eframe::NativeOptions {
        viewport: eframe::egui::ViewportBuilder::default()
            .with_inner_size([1440., 900.])
            .with_min_inner_size([1060., 690.])
            .with_decorations(false),
        ..Default::default()
    };
    eframe::run_native(
        "view-primes",
        options,
        Box::new(|cc| Ok(Box::new(viewer::Viewer::new(&cc.egui_ctx)?))),
    )?;
    Ok(())
}
