use crate::atlas::{Atlas, Layer};
use eframe::egui::*;
use std::collections::HashSet;

const INK: Color32 = Color32::from_rgb(21, 22, 24);
const SLAB: Color32 = Color32::from_rgb(31, 34, 38);
const PAPER: Color32 = Color32::from_rgb(251, 248, 240);
pub const FIRE: Color32 = Color32::from_rgb(255, 155, 82);
pub const MINT: Color32 = Color32::from_rgb(107, 220, 190);
pub const LILAC: Color32 = Color32::from_rgb(184, 159, 237);
const GRAY: Color32 = Color32::from_rgb(163, 172, 182);

fn tint(state: &str) -> Color32 {
    match state {
        "active" | "TODO" | "OPEN" => MINT,
        "CLOSED" | "paused" | "blocked" | "SUPERSEDED" | "known" => Color32::from_rgb(212, 111, 99),
        "proposed" => Color32::from_rgb(122, 156, 195),
        "BOARD" => FIRE,
        "STRATEGY" => Color32::from_rgb(253, 219, 106),
        "TOPIC" => LILAC,
        _ => Color32::from_rgb(218, 199, 151),
    }
}

// Port of Brooklyn's seeded edge texture, with view-fire's dynamic rail.
fn card(ui: &mut Ui, id: &str, contents: impl FnOnce(&mut Ui)) {
    let response = Frame::new()
        .fill(SLAB)
        .corner_radius(10)
        .stroke(Stroke::new(1.0_f32, Color32::from_gray(62)))
        .inner_margin(15)
        .show(ui, contents);
    let rect = response.response.rect.shrink(9.);
    let mut state = id.bytes().fold(17u32, |a, b| a.wrapping_mul(31) + b as u32);
    for i in 0..(rect.width() / 2.) as usize {
        state = state.wrapping_mul(1664525).wrapping_add(1013904223);
        let p = rect.left_top() + vec2(i as f32 * 2., -8.);
        ui.painter().line_segment(
            [p, p + vec2(0., (state % 6) as f32)],
            Stroke::new(1.0_f32, Color32::from_white_alpha(25)),
        );
    }
}

fn rail(ui: &mut Ui, label: &str, val: &mut f32, min: f32, max: f32) -> bool {
    let (rect, r) =
        ui.allocate_exact_size(vec2(ui.available_width(), 32.), Sense::click_and_drag());
    let a = rect.left() + 5.;
    let b = rect.right() - 5.;
    let old = *val;
    if let Some(p) = r.interact_pointer_pos() {
        *val = min + (max - min) * ((p.x - a) / (b - a)).clamp(0., 1.);
    }
    let p = ui.painter();
    let y = rect.bottom() - 7.;
    let x = lerp(a..=b, (*val - min) / (max - min));
    let active = r.hovered() || r.dragged();
    p.text(
        pos2(a, rect.top()),
        Align2::LEFT_TOP,
        label,
        FontId::proportional(13.),
        if active { FIRE } else { PAPER },
    );
    p.text(
        pos2(b, rect.top()),
        Align2::RIGHT_TOP,
        format!("{val:.2}"),
        FontId::monospace(12.),
        FIRE,
    );
    p.line_segment([pos2(a, y), pos2(b, y)], Stroke::new(2.0_f32, Color32::from_gray(67)));
    p.line_segment([pos2(a, y), pos2(x, y)], Stroke::new(2.0_f32, Color32::from_rgb(205, 79, 34)));
    let knob = Rect::from_center_size(pos2(x, y), Vec2::splat(if active { 9. } else { 7. }));
    p.rect_filled(knob.expand(3.), 3., Color32::from_rgba_unmultiplied(255, 84, 18, 68));
    p.rect_filled(knob, 1., FIRE);
    *val != old
}

pub struct Viewer {
    show_fold: bool,
    chart: crate::fold::Fold,
    beats: Option<crate::beats::Wheel>,
    last_wheel: crate::beats::Wheel,
    g: Atlas,
    selected: usize,
    search: String,
    filter: String,
    pos: Vec<Vec2>,
    target: Vec<Vec2>,
    pan: Vec2,
    zoom: f32,
    focus: Option<usize>,
    sizes: Vec<usize>,
    folded: HashSet<usize>,
    mix: f32,
    steps: usize,
    lift: f32,
    pause: bool,
    results: Vec<usize>,
    lookup: Vec<String>,
    dirty: bool,
    bookmark: Option<([f32; 4], usize, f32, f32)>,
}

impl Viewer {
    pub fn new(ctx: &Context) -> std::io::Result<Self> {
        ctx.set_visuals(Visuals::dark());
        ctx.style_mut(|s| {
            s.visuals.selection.bg_fill = Color32::from_rgb(117, 58, 31);
            s.visuals.widgets.active.bg_fill = SLAB;
            s.visuals.override_text_color = Some(PAPER);
            s.spacing.item_spacing = vec2(7., 6.);
        });
        let g = Atlas::load()?;
        let lookup = g
            .nodes
            .iter()
            .map(|n| {
                format!(
                    "{} {} {} {} {}",
                    n.data.key,
                    n.data.name,
                    n.data.status,
                    n.data.detail,
                    n.data.strategies.join(" ")
                )
                .to_lowercase()
            })
            .collect();
        let selected =
            g.nodes.iter().position(|n| n.data.key == "Q-prime-power-subdivision").unwrap_or(0);
        let target = layout(&g);
        let mut sizes = vec![0; g.hubs];
        for n in &g.nodes[g.hubs..] {
            if let Some(size) = sizes.get_mut(n.home) {
                *size += 1;
            }
        }
        let mut view = Self {
            focus: None,
            sizes,
            g,
            selected,
            pos: target.clone(),
            target,
            lookup,
            show_fold: false,
            chart: Default::default(),
            beats: None,
            last_wheel: Default::default(),
            filter: String::new(),
            results: vec![],
            search: String::new(),
            pan: Vec2::ZERO,
            zoom: 1.,
            folded: HashSet::new(),
            mix: 0.38,
            steps: 3,
            lift: 0.45,
            pause: false,
            dirty: true,
            bookmark: None,
        };
        view.search();
        Ok(view)
    }
    fn search(&mut self) {
        let term = self.search.to_lowercase();
        self.results = (self.g.hubs..self.g.nodes.len())
            .filter(|&i| {
                let r = &self.g.nodes[i].data;
                (self.filter.is_empty()
                    || r.status.starts_with(&self.filter)
                    || (self.filter == "retired" && r.tags.iter().any(|s| s.contains("retired"))))
                    && self.lookup[i].contains(&term)
            })
            .collect();
    }
    fn select(&mut self, i: usize) {
        self.selected = i;
        self.dirty = true;
        self.folded.remove(&self.g.nodes[i].home);
    }
    fn group(&self, i: usize) -> usize {
        let h = self.g.nodes[i].home;
        if self.folded.contains(&h) { h } else { i }
    }
    fn controls(&mut self, ui: &mut Ui) {
        card(ui, "activation", |ui| {
            ui.horizontal(|ui| {
                ui.heading("Activation");
                if ui.small_button(if self.pause { "Play" } else { "Pause" }).clicked() {
                    self.pause = !self.pause;
                }
                if ui.small_button("Reset").clicked() {
                    self.g.gains = [1., 0.36, 0.8, 1.25];
                    self.g.rebuild();
                    for n in &mut self.g.nodes {
                        n.seed = 0.;
                        n.lift = 0.;
                    }
                    self.lift = 0.45;
                    self.mix = 0.38;
                    self.steps = 3;
                    self.folded.clear();
                    self.pos.clone_from(&self.target);
                    self.zoom = 1.;
                    self.pan = Vec2::ZERO;
                    self.dirty = true;
                }
            });
            ui.horizontal_wrapped(|ui| {
                for (name, gains) in [
                    ("Board", [1., 0., 0., 0.]),
                    ("Topics", [0., 1., 0., 0.]),
                    ("Files", [0., 0., 1., 0.]),
                    ("Plan", [0., 0., 0., 1.]),
                    ("Mix", [1., 0.36, 0.8, 1.25]),
                ] {
                    if ui.selectable_label(self.g.gains == gains, name).clicked() {
                        self.g.gains = gains;
                        self.g.rebuild();
                        self.dirty = true;
                    }
                }
            });
            ui.horizontal(|ui| {
                if ui
                    .small_button("Store mix")
                    .on_hover_text(
                        "Keep this matrix, lift, step count and diffusion for this session.",
                    )
                    .clicked()
                {
                    self.bookmark = Some((self.g.gains, self.steps, self.mix, self.lift));
                }
                if ui
                    .add_enabled(self.bookmark.is_some(), Button::new("Swap mix").small())
                    .clicked()
                    && let Some((gains, steps, mix, lift)) =
                        self.bookmark.replace((self.g.gains, self.steps, self.mix, self.lift))
                {
                    self.g.gains = gains;
                    self.steps = steps;
                    self.mix = mix;
                    self.lift = lift;
                    self.g.rebuild();
                    self.dirty = true;
                }
            });
            let mut rebuild = false;
            for (i, name) in
                ["TODO membership", "Suggested topic", "Shared document", "Working strategy"]
                    .iter()
                    .enumerate()
            {
                rebuild |= rail(ui, name, &mut self.g.gains[i], 0., 2.);
            }
            if rebuild {
                self.g.rebuild();
                self.dirty = true;
            }
            self.dirty |= rail(ui, "Diffusion", &mut self.mix, 0., 1.);
            self.dirty |= ui.add(Slider::new(&mut self.steps, 0..=12).text("Steps")).changed();
            rail(ui, "Lift from signal", &mut self.lift, -1., 1.);
        });
        ui.add_space(6.);
        card(ui, "records", |ui| {
            ui.horizontal(|ui| {
                ui.heading("Records");
                if ui.small_button("Unfold all").clicked() {
                    self.folded.clear();
                }
            });
            let mut changed = ui
                .add(
                    TextEdit::singleline(&mut self.search)
                        .hint_text("Find a route, question or phrase")
                        .desired_width(f32::INFINITY),
                )
                .changed();
            ui.horizontal_wrapped(|ui| {
                let last = self.filter.clone();
                ComboBox::from_id_salt("state")
                    .selected_text(if self.filter.is_empty() { "All states" } else { &self.filter })
                    .show_ui(ui, |ui| {
                        let mut states = vec!["", "retired"];
                        for n in &self.g.nodes[self.g.hubs..] {
                            states.push(&n.data.status);
                        }
                        states.sort_unstable();
                        states.dedup();
                        for state in states {
                            ui.selectable_value(
                                &mut self.filter,
                                state.to_owned(),
                                if state.is_empty() { "All states" } else { state },
                            );
                        }
                    });
                changed |= last != self.filter;
                if changed {
                    self.search();
                }
                ui.label(format!("{} matches", self.results.len()));
            });
            ScrollArea::vertical()
                .id_salt("records")
                .max_height((ui.available_height() - 24.).max(92.))
                .show_rows(ui, 44., self.results.len(), |ui, rows| {
                    for j in rows {
                        let i = self.results[j];
                        let row = &self.g.nodes[i].data;
                        let label = format!("{}    {}", row.key, row.status);
                        let (rect, resp) =
                            ui.allocate_exact_size(vec2(ui.available_width(), 44.), Sense::click());
                        let p = ui.painter().with_clip_rect(rect.intersect(ui.clip_rect()));
                        if self.selected == i || resp.hovered() {
                            p.rect_filled(rect, 4., Color32::from_gray(52));
                        }
                        p.text(
                            rect.min + vec2(5., 3.),
                            Align2::LEFT_TOP,
                            label,
                            FontId::monospace(11.),
                            tint(&row.status),
                        );
                        p.text(
                            rect.min + vec2(5., 21.),
                            Align2::LEFT_TOP,
                            &row.name,
                            FontId::proportional(13.),
                            PAPER,
                        );
                        if resp.on_hover_text(&row.name).clicked() {
                            self.select(i);
                            self.focus = Some(i);
                        }
                    }
                });
        });
    }

    fn inspect(&mut self, ui: &mut Ui) {
        let i = self.selected;
        ui.set_max_width(299.);
        let mut next = None;
        card(ui, "inspect", |ui| {
            ui.set_max_width(265.);
            let node = &mut self.g.nodes[i];
            ui.colored_label(tint(&node.data.status), &node.data.status);
            ui.monospace(&node.data.key);
            if node.data.key == "Q-upper-beat-rotation" && ui.button("Explore period 30").clicked()
            {
                self.beats = Some(Default::default());
            }
            if !node.data.tags.is_empty() {
                ui.label(node.data.tags.join(", "));
            }

            ui.label(format!(
                "Signal {:.3}   {}",
                self.g.signal[i],
                if node.cut { "Articulation point" } else { "" }
            ));
            self.dirty |= rail(ui, "Seed this node", &mut node.seed, 0., 1.);
            rail(ui, "Buoyancy", &mut node.lift, -1., 1.);
            let group = node.home;
            if group != usize::MAX {
                let folded = self.folded.contains(&group);
                if ui
                    .button(if folded { "Expand group" } else { "Collapse group to point" })
                    .clicked()
                {
                    if folded {
                        self.folded.remove(&group);
                        self.focus = Some(i);
                    } else {
                        self.folded.insert(group);
                        self.focus = Some(group);
                    }
                }
                ui.small(format!("Group   {}", self.g.nodes[group].data.key));
            }
            ui.separator();
            ScrollArea::vertical()
                .id_salt(("inspect", i))
                .max_height((ui.available_height() - 12.).max(125.))
                .show(ui, |ui| {
                    let row = &self.g.nodes[i].data;
                    for label in &row.strategies {
                        let id = self.g.nodes[..self.g.hubs]
                            .iter()
                            .position(|n| n.data.key == *label && n.data.status == "STRATEGY");
                        if ui.link(format!("Strategy  /  {label}")).clicked() {
                            next = id;
                        }
                    }
                    ui.add(Label::new(RichText::new(&row.name).size(18.)).wrap());
                    if !row.source.is_empty() && ui.link("Open record source").clicked() {
                        if row.source.starts_with("https://") {
                            ui.ctx().open_url(OpenUrl::new_tab(&row.source));
                        } else if let Some((path, line)) = row.source.split_once(':') {
                            let file = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
                                .parent()
                                .unwrap()
                                .join(path);
                            ui.ctx().open_url(OpenUrl::new_tab(format!(
                                "file:///{}#L{}",
                                file.display().to_string().replace('\\', "/"),
                                line
                            )));
                        }
                    }
                    for f in &row.files {
                        let file = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
                            .parent()
                            .unwrap()
                            .join("research")
                            .join(f);
                        if file.is_file() && ui.link(f).clicked() {
                            ui.ctx().open_url(OpenUrl::new_tab(format!(
                                "file:///{}",
                                file.display().to_string().replace('\\', "/")
                            )));
                        }
                    }
                    if let Some((tag, rest)) = row.detail.split_once(". ") {
                        if tag.len() < 46 {
                            ui.strong(tag);
                            ui.label(rest);
                        } else {
                            ui.label(&row.detail);
                        }
                    } else {
                        ui.label(&row.detail);
                    }
                    ui.separator();
                    ui.colored_label(FIRE, "Connections");
                    for &(a, b, kind) in &self.g.links {
                        if a != i && b != i {
                            continue;
                        }
                        let peer = if i == a { b } else { a };
                        if kind == Layer::Strategy && i >= self.g.hubs {
                            continue;
                        }
                        let label = match kind {
                            Layer::Plan => "TODO",
                            Layer::Strategy => "Strategy",
                            Layer::Topic => "Suggested",
                            Layer::Evidence => "Source",
                        };
                        if ui
                            .link(format!("{}  /  {}", label, self.g.nodes[peer].data.key))
                            .clicked()
                        {
                            next = Some(peer);
                        }
                    }
                });
        });
        if let Some(j) = next {
            self.select(j);
            self.focus = Some(j);
        }
    }

    fn canvas(&mut self, ui: &mut Ui) {
        let (rect, r) = ui.allocate_exact_size(ui.available_size(), Sense::click_and_drag());
        let cursor = r.hover_pos();
        if r.dragged() {
            self.pan += r.drag_delta();
        }
        if r.hovered() {
            let old = self.zoom;
            self.zoom =
                (self.zoom * (ui.input(|i| i.smooth_scroll_delta.y) * 0.002).exp()).clamp(0.3, 18.);
            let pivot = cursor.unwrap_or(rect.center()) - rect.center();
            self.pan = pivot + (self.pan - pivot) * (self.zoom / old);
        }
        let painter = ui.painter_at(rect);
        let scale = (rect.width() / 820.).min(rect.height() / 760.) * self.zoom;
        if let Some(i) = self.focus.take() {
            self.pan = -self.pos[i] * scale;
        }
        let mut points = Vec::with_capacity(self.pos.len());
        let mut hit = None;
        let mut dist = 100.;
        let selected = self.group(self.selected);
        let mut show = vec![false; self.pos.len()];

        for &i in &self.results {
            show[self.group(i)] = true;
        }
        show[selected] = true;
        for &(a, b, _) in &self.g.links {
            if a < self.g.hubs && show[self.group(b)] {
                show[a] = true;
            }
        }
        for (i, n) in self.g.nodes.iter().enumerate() {
            let to = self.target[i] - vec2(0., 145. * (n.lift + self.lift * self.g.signal[i]));
            if !self.pause {
                self.pos[i] = self.pos[i] * 0.91 + to * 0.09;
            }
            let p = rect.center() + self.pan + scale * self.pos[i];
            points.push(p);
            if show[i]
                && let Some(mouse) = cursor
            {
                let d = p.distance_sq(mouse);
                if d < dist {
                    dist = d;
                    hit = Some(i);
                }
            }
        }
        let mut close = vec![false; points.len()];
        let mut collapsed = HashSet::new();
        for &(a, b, kind) in &self.g.links {
            if self.g.gains[kind as usize] == 0. {
                continue;
            }
            let (a, b) = (self.group(a), self.group(b));
            if !self.folded.is_empty() && !collapsed.insert((a.min(b), a.max(b), kind as usize)) {
                continue;
            }
            if a == b || !show[a] || !show[b] {
                continue;
            }
            let hot = a == selected || b == selected;
            if hot {
                close[a] = true;
                close[b] = true;
            }
            let col = match kind {
                Layer::Plan => FIRE,
                Layer::Strategy => tint("STRATEGY"),
                Layer::Topic => LILAC,
                Layer::Evidence => MINT,
            };
            painter.line_segment(
                [points[a], points[b]],
                Stroke::new(
                    if hot { 1.2_f32 } else { 0.6_f32 },
                    col.gamma_multiply(if hot { 0.68 } else { 0.085 }),
                ),
            );
        }
        let mut labels = Vec::new();
        for i in (0..points.len()).rev() {
            if !show[i] {
                continue;
            }
            let p = points[i];
            let n = &self.g.nodes[i];
            let hub = i < self.g.hubs;
            let active = i == selected || hit == Some(i);
            let radius = if hub { 6. } else { 2.2 + self.g.signal[i].clamp(0., 1.).sqrt() * 3. };
            let color = if active { PAPER } else { tint(&n.data.status) };
            if active || hub {
                painter.circle_filled(p, radius + 6., color.gamma_multiply(0.13));
            }
            painter.circle_filled(
                p,
                radius,
                if active || hub || close[i] || self.zoom > 1.6 {
                    color
                } else {
                    color.gamma_multiply(0.58)
                },
            );
            if active {
                painter.circle_stroke(p, radius + 3., Stroke::new(1.0_f32, FIRE));
            }
            if hub
                && (n.data.status == "STRATEGY"
                    || self.zoom > 1.55
                    || self.sizes[i] >= 25
                    || i == selected
                    || close[i])
            {
                let label = if self.folded.contains(&i) {
                    format!("{}  +", n.data.key)
                } else {
                    n.data.key.clone()
                };
                let f = FontId::monospace(12.);
                let at = p + vec2(0., 13.);
                let galley = painter.layout_no_wrap(label.clone(), f.clone(), color);
                let box_rect = Align2::CENTER_TOP.anchor_size(at, galley.size());
                if i != selected && labels.iter().any(|other: &Rect| other.intersects(box_rect)) {
                    continue;
                }
                labels.push(box_rect.expand(4.));
                painter.rect_filled(box_rect.expand(2.), 3., INK.gamma_multiply(0.92));
                painter.text(at, Align2::CENTER_TOP, label, f, color);
            }
        }
        if let Some(i) = hit {
            if r.clicked() {
                self.select(i);
            }
            r.on_hover_text(format!(
                "{}  ·  {}\n{}",
                self.g.nodes[i].data.key, self.g.nodes[i].data.status, self.g.nodes[i].data.name
            ));
        }
    }
}

fn layout(g: &Atlas) -> Vec<Vec2> {
    // Allocate angular sectors by group size. Every group has a reversible anchor.
    let mut groups = vec![Vec::new(); g.hubs + 1];
    for i in g.hubs..g.nodes.len() {
        groups[g.nodes[i].home.min(g.hubs)].push(i);
    }
    let mut out = vec![Vec2::ZERO; g.nodes.len()];
    let mut ids: Vec<_> = (0..groups.len()).collect();
    ids.sort_by_key(|&h| std::cmp::Reverse(groups[h].len()));
    let mut angle = 0.;
    let total: f32 = groups.iter().map(|x| (x.len() as f32 + 4.).sqrt()).sum();
    for h in ids {
        let size = groups[h].len() as f32;
        let span = std::f32::consts::TAU * (size + 4.).sqrt() / total;
        let polar = |t: f32, r: f32| vec2(t.cos() * r, t.sin() * r);
        if h < g.hubs {
            out[h] = polar(angle + span / 2., if size > 16. { 166. } else { 85. });
        }
        for (j, &id) in groups[h].iter().enumerate() {
            let u = (j as f32 + 0.5) / size;
            let v = (j as f32 * 0.618034).fract();
            out[id] = polar(angle + span * (0.03 + 0.94 * v), (3600. + u * 122000.).sqrt());
        }
        angle += span;
    }
    out
}

impl Viewer {
    fn render(&mut self, ctx: &Context) {
        TopBottomPanel::top("top").frame(Frame::new().fill(INK).inner_margin(12)).show(ctx, |ui| {
            ui.horizontal(|ui| {
                ui.label(RichText::new("view-primes").monospace().size(18.).color(FIRE));
                if ui.selectable_label(self.beats.is_none() && !self.show_fold, "Graph").clicked() {
                    self.show_fold = false;
                    if let Some(w) = self.beats.take() {
                        self.last_wheel = w;
                    }
                }
                if ui
                    .selectable_label(self.beats.is_some() && !self.show_fold, "Twin offsets")
                    .clicked()
                {
                    self.show_fold = false;
                    self.beats.get_or_insert(self.last_wheel);
                }
                if ui.selectable_label(self.show_fold, "Folds").clicked() {
                    self.show_fold = true;
                }
                if self.show_fold {
                    ui.separator();
                    self.chart.controls(ui);
                } else {
                    ui.label(format!(
                        "  {} records   /   {} groups",
                        self.g.nodes.len() - self.g.hubs,
                        self.g.hubs
                    ));
                }
                if !self.show_fold && ui.button("Fit").clicked() {
                    self.pan = Vec2::ZERO;
                    self.zoom = 1.;
                }
                ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
                    if ui.button("Close").clicked() {
                        ctx.send_viewport_cmd(ViewportCommand::Close);
                    }
                    if ui.button("Minimize").clicked() {
                        ctx.send_viewport_cmd(ViewportCommand::Minimized(true));
                    }
                    let drag = ui.allocate_response(ui.available_size(), Sense::drag());
                    if drag.drag_started() {
                        ctx.send_viewport_cmd(ViewportCommand::StartDrag);
                    }
                });
            });
        });
        CentralPanel::default().frame(Frame::new().fill(INK).inner_margin(16)).show(ctx, |ui| {
            if self.show_fold {
                if let Some(upper) = self.chart.show(ui) {
                    let w = self.beats.get_or_insert(self.last_wheel);
                    w.stage = self.chart.stage();
                    w.turn = 0;
                    w.q = upper;
                    self.show_fold = false;
                }
                return;
            }
            if let Some(w) = &mut self.beats {
                card(ui, "beats", |ui| w.show(ui));
                return;
            }
            if self.dirty {
                self.g.diffuse(self.selected, self.steps, self.mix);
                self.dirty = false;
            }
            ui.horizontal_top(|ui| {
                let w = ui.available_width();
                let h = ui.available_height();
                ui.allocate_ui_with_layout(vec2(285., h), Layout::top_down(Align::Min), |ui| {
                    ScrollArea::vertical()
                        .id_salt("left-rail")
                        .auto_shrink([false, false])
                        .show(ui, |ui| self.controls(ui));
                });
                ui.allocate_ui_with_layout(vec2(w - 600., h), Layout::top_down(Align::Min), |ui| {
                    ui.horizontal_wrapped(|ui| {
                        ui.colored_label(Color32::from_rgb(253, 219, 106), "Strategy");
                        ui.colored_label(FIRE, "Board");
                        ui.colored_label(LILAC, "Suggested");
                        ui.colored_label(MINT, "Shared file");
                        ui.colored_label(GRAY, "Drag to pan  /  scroll to zoom");
                        ui.colored_label(MINT, "Active / open");
                        ui.colored_label(tint("proposed"), "Proposed");
                        ui.colored_label(tint("CLOSED"), "Closed / paused");
                        ui.colored_label(tint("result"), "Other");
                    });
                    self.canvas(ui);
                });
                ui.allocate_ui_with_layout(vec2(299., h), Layout::top_down(Align::Min), |ui| {
                    self.inspect(ui)
                });
            });
        });
        if self.dirty && !self.show_fold && self.beats.is_none() {
            ctx.request_repaint();
        }
        if !self.pause
            && !self.show_fold
            && self.beats.is_none()
            && self.pos.iter().enumerate().any(|(i, p)| {
                let n = &self.g.nodes[i];
                let y = self.target[i].y - 145. * (n.lift + self.lift * self.g.signal[i]);
                (p.y - y).abs() > 0.05
            })
        {
            ctx.request_repaint_after(std::time::Duration::from_millis(16));
        }
    }
}

impl eframe::App for Viewer {
    fn update(&mut self, ctx: &Context, _: &mut eframe::Frame) {
        self.render(ctx);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn render_all_views() {
        let ctx = Context::default();
        let mut app = Viewer::new(&ctx).unwrap();
        assert!(app.results.len() > 700);
        app.filter = "retired".to_owned();
        app.search();
        assert!(!app.results.is_empty());
        app.filter.clear();
        app.search = "Q-upper-beat-rotation".to_owned();
        app.search();
        assert!(app.results.iter().any(|&i| app.g.nodes[i].data.key == "Q-upper-beat-rotation"));
        app.search.clear();
        app.search();
        app.g.gains = [0.; 4];
        app.g.rebuild();
        app.g.diffuse(app.selected, 3, 0.4);
        assert_eq!(app.g.signal[app.selected], 1.);
        assert_eq!(app.g.signal.iter().filter(|&&a| a != 0.).count(), 1);
        app.g.gains = [1., 0.36, 0.8, 1.25];
        app.g.rebuild();
        assert!(app.g.nodes.iter().all(|n| n.home < app.g.hubs));
        let n = app.g.nodes.len();
        let first = app.selected;
        let home = app.g.nodes[first].home;
        app.folded.insert(home);
        assert_eq!(app.group(first), home);
        app.select(first);
        assert_eq!(app.group(first), first);
        for (wheel, chart) in [(false, false), (true, false), (false, true)] {
            app.show_fold = chart;
            app.beats = wheel.then(Default::default);
            for _ in 0..2 {
                let raw = RawInput {
                    screen_rect: Some(Rect::from_min_size(Pos2::ZERO, vec2(1440., 900.))),
                    ..Default::default()
                };
                let frame = ctx.run(raw, |ctx| app.render(ctx));
                assert!(!frame.shapes.is_empty());
            }
        }
        assert_eq!(app.g.signal.len(), n);
        assert!(app.g.signal.iter().all(|v| v.is_finite()));
    }
}
