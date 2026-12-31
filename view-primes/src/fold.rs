//! Upper beats of the incoming wheel, in the same slots before and after a fold.
use crate::beats::{PRIMES, Wheel};
use eframe::egui::*;
use std::fmt::Write;

const WIDTH: f32 = 1680.;
const HEIGHT: f32 = 992.;
const MARGIN: f32 = 54.;
const LEFT: f32 = 172.;
const TOP: f32 = 265.;

const INK: Color32 = Color32::from_rgb(27, 44, 49);
const QUIET: Color32 = Color32::from_rgb(72, 92, 98);
const BLUE: Color32 = Color32::from_rgb(211, 236, 241);
const HIT: Color32 = Color32::from_rgb(164, 55, 80);
const GOLD: Color32 = Color32::from_rgb(251, 220, 141);
const GOLD_LIGHT: Color32 = Color32::from_rgb(253, 243, 212);
const GOLD_DOT: Color32 = Color32::from_rgb(235, 192, 88);
const MINT: Color32 = Color32::from_rgb(159, 235, 200);
const PURPLE: Color32 = Color32::from_rgb(218, 199, 245);

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Fate {
    Hit,
    PriorCertified,
    Certified,
    Open,
    Twin,
    Miss,
}

impl Fate {
    fn color(self) -> Color32 {
        match self {
            Self::Hit => HIT,
            Self::PriorCertified => GOLD_LIGHT,
            Self::Certified => GOLD,
            Self::Open => BLUE,
            Self::Twin => MINT,
            Self::Miss => PURPLE,
        }
    }
}

// The first divisor above one is prime. Stop once its square passes n.
fn factor(n: i64) -> Option<i64> {
    (2..).take_while(|d| d * d <= n).find(|d| n % d == 0)
}

fn explain(q: i64) -> String {
    let flank = |n| match factor(n) {
        Some(d) => format!("{n} = {d} x {}", n / d),
        None => format!("{n} is prime"),
    };
    format!("Upper beat {q}      {}      {}", flank(q - 2), flank(q))
}

// One drawing in page coordinates for the viewer and the standalone print.
enum Sheet<'a> {
    Screen { pen: Painter, origin: Pos2, scale: f32 },
    Svg(&'a mut String),
}

fn hex(c: Color32) -> String {
    format!("#{:02x}{:02x}{:02x}", c.r(), c.g(), c.b())
}

impl Sheet<'_> {
    fn block(&mut self, x: f32, y: f32, w: f32, h: f32, c: Color32) {
        match self {
            Self::Screen { pen, origin, scale } => {
                let r = Rect::from_min_size(*origin + vec2(x, y) * *scale, vec2(w, h) * *scale);
                pen.rect_filled(r, 0., c);
            }
            Self::Svg(out) => {
                writeln!(
                    out,
                    r#"<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{}"/>"#,
                    hex(c)
                )
                .unwrap();
            }
        }
    }

    fn halftone_block(&mut self, x: f32, y: f32, w: f32, h: f32) {
        let spacing = 10.;
        let r_dot = 1.8;
        match self {
            Self::Screen { pen, origin, scale } => {
                let r = Rect::from_min_size(*origin + vec2(x, y) * *scale, vec2(w, h) * *scale);
                pen.rect_filled(r, 0., GOLD_LIGHT);
                let radius = (r_dot * *scale).max(0.6);
                let clipped = pen.with_clip_rect(r);
                let mut row = 0_usize;
                let mut py = r_dot + 1.5;
                while py <= h - r_dot - 1.5 {
                    let offset = if row % 2 == 0 { 0. } else { spacing * 0.5 };
                    let mut px = r_dot + 1.5 + offset;
                    while px <= w - r_dot - 1.5 {
                        let c = *origin + vec2(x + px, y + py) * *scale;
                        clipped.circle_filled(c, radius, GOLD_DOT);
                        px += spacing;
                    }
                    py += spacing * 0.85;
                    row += 1;
                }
            }
            Self::Svg(out) => {
                let dot_hex = hex(GOLD_DOT);
                writeln!(
                    out,
                    r#"<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{}"/>"#,
                    hex(GOLD_LIGHT)
                )
                .unwrap();
                let mut row = 0_usize;
                let mut py = r_dot + 1.5;
                while py <= h - r_dot - 1.5 {
                    let offset = if row % 2 == 0 { 0. } else { spacing * 0.5 };
                    let mut px = r_dot + 1.5 + offset;
                    while px <= w - r_dot - 1.5 {
                        writeln!(
                            out,
                            r#"<circle cx="{}" cy="{}" r="{r_dot}" fill="{dot_hex}"/>"#,
                            x + px,
                            y + py
                        )
                        .unwrap();
                        px += spacing;
                    }
                    py += spacing * 0.85;
                    row += 1;
                }
            }
        }
    }

    fn label(&mut self, x: f32, y: f32, size: f32, s: &str, c: Color32, number: bool) {
        match self {
            Self::Screen { pen, origin, scale } => {
                let font = if number {
                    FontId::monospace(size * *scale)
                } else {
                    FontId::proportional(size * *scale)
                };
                let align = if number { Align2::CENTER_CENTER } else { Align2::LEFT_CENTER };
                pen.text(*origin + vec2(x, y) * *scale, align, s, font, c);
            }
            Self::Svg(out) => {
                let face = if number { "Consolas, monospace" } else { "Segoe UI, sans-serif" };
                let anchor = if number { "middle" } else { "start" };
                let baseline = y + size * 0.33;
                let weight = if size >= 50. { 700 } else { 600 };
                writeln!(out,r#"<text x="{x}" y="{baseline}" font-size="{size}" font-family="{face}" font-weight="{weight}" fill="{}" text-anchor="{anchor}">{s}</text>"#,hex(c)).unwrap();
            }
        }
    }
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Phase {
    Before,
    After,
    Ahead,
}

impl Phase {
    fn name(self) -> &'static str {
        match self {
            Self::Before => "Before",
            Self::After => "After",
            Self::Ahead => "Look ahead",
        }
    }
}

pub struct Fold {
    base: Wheel,
    offsets: Vec<i64>,
    phase: Phase,
}

impl Default for Fold {
    fn default() -> Self {
        Self::new(3, Phase::Before)
    }
}

impl Fold {
    fn new(stage: usize, phase: Phase) -> Self {
        let base = Wheel::through(stage - 1);
        // Read the periodic score just after the seam. The beat at residue
        // one belongs to the pair crossing the right edge of each row.
        let offsets = (3..=base.period() + 2).filter(|&q| base.survives(q)).collect();
        Self { base, offsets, phase }
    }

    pub fn export(prime: &str, phase: &str) -> Result<String, &'static str> {
        let stage = match prime {
            "5" => 2,
            "7" => 3,
            "11" => 4,
            "13" => 5,
            _ => return Err("Expected fold 5, 7, 11 or 13"),
        };
        let phase = match phase {
            "before" => Phase::Before,
            "after" => Phase::After,
            "ahead" => Phase::Ahead,
            _ => return Err("Expected before, after or ahead"),
        };
        Ok(Self::new(stage, phase).svg())
    }

    pub fn controls(&mut self, ui: &mut Ui) {
        for stage in [2, 3, 4, 5] {
            let period = Wheel::through(stage - 1).period();
            if ui.selectable_label(self.base.stage + 1 == stage, period.to_string()).clicked() {
                *self = Self::new(stage, self.phase);
            }
        }
        ui.separator();
        for phase in [Phase::Before, Phase::After, Phase::Ahead] {
            ui.selectable_value(&mut self.phase, phase, phase.name());
        }
    }

    fn cutoff(&self) -> Wheel {
        match self.phase {
            Phase::Before => self.base,
            Phase::After | Phase::Ahead => Wheel::through(self.base.stage + 1),
        }
    }

    fn prime(&self) -> i64 {
        PRIMES[self.base.stage + 1]
    }

    fn grade(&self, q: i64) -> Fate {
        let wheel = self.cutoff();
        let prev_limit = PRIMES[self.base.stage].pow(2) + 2;
        if !wheel.shadow_survives(q) {
            // Each prime p starts casting its shadow at 2p, never at p itself.
            Fate::Hit
        } else if self.phase != Phase::Before && q <= prev_limit {
            // Already certified before this stage's prime folded in.
            Fate::PriorCertified
        } else if q <= PRIMES[wheel.stage].pow(2) + 2 {
            // Dialytika's rollout ends two beats past the processed square.
            Fate::Certified
        } else if self.phase == Phase::Before {
            Fate::Open
        } else if factor(q - 2).is_none() && factor(q).is_none() {
            Fate::Twin
        } else if self.phase == Phase::Ahead {
            Fate::Miss
        } else {
            Fate::Open
        }
    }

    fn width(&self) -> f32 {
        WIDTH.max(LEFT + MARGIN + self.offsets.len() as f32 * 78.)
    }

    fn step(&self) -> Vec2 {
        vec2(
            (self.width() - LEFT - MARGIN) / self.offsets.len() as f32,
            (HEIGHT - TOP - MARGIN) / self.prime() as f32,
        )
    }

    fn draw(&self, page: &mut Sheet) {
        let width = self.width();
        let period = self.base.period();
        let prime = self.prime();
        let title = format!("{period} fold left {prime}");
        page.block(0., 0., width, HEIGHT, Color32::WHITE);
        page.label(MARGIN, 76., 56., &title, INK, false);
        let status_x = if self.phase == Phase::Ahead { 1370. } else { 1450. };
        page.label(status_x, 76., 44., self.phase.name(), QUIET, false);

        let step = self.step();
        let size = (step.y * 0.42).min(36.);
        let header_size = (step.x * 0.25).min(24.);
        for (j, b) in self.offsets.iter().enumerate() {
            let x = LEFT + (j as f32 + 0.5) * step.x;
            page.label(x, 226., header_size, &format!("+{b}"), QUIET, true);
        }
        let mut totals = [0; 6];
        for i in 0..prime {
            let start = i * period;
            let y = TOP + i as f32 * step.y;
            page.label(99., y + step.y / 2., 24., &start.to_string(), QUIET, true);
            for (j, offset) in self.offsets.iter().enumerate() {
                let q = start + offset;
                let grade = self.grade(q);
                totals[grade as usize] += 1;
                let x = LEFT + j as f32 * step.x;
                if grade == Fate::PriorCertified {
                    page.halftone_block(x + 2., y + 2., step.x - 4., step.y - 4.);
                } else {
                    page.block(x + 2., y + 2., step.x - 4., step.y - 4., grade.color());
                }
                let color = if grade == Fate::Hit { Color32::WHITE } else { INK };
                page.label(x + step.x / 2., y + step.y / 2., size, &q.to_string(), color, true);
            }
        }

        let cert_label = if self.phase == Phase::Before {
            "certified twins"
        } else {
            "new certified"
        };
        let legend = if self.phase == Phase::Before {
            vec![
                (MARGIN, Fate::Certified, cert_label.to_owned()),
                (400., Fate::Open, "open".to_owned()),
            ]
        } else {
            vec![
                (MARGIN, Fate::PriorCertified, "prior certified".to_owned()),
                (365., Fate::Certified, cert_label.to_owned()),
                (670., Fate::Twin, "later twins".to_owned()),
                (975., Fate::Open, "open".to_owned()),
                (975., Fate::Miss, "later misses".to_owned()),
                (1310., Fate::Hit, format!("hits by {prime}")),
            ]
        };
        for (x, grade, label) in legend {
            let count = totals[grade as usize];
            if count > 0 {
                if grade == Fate::PriorCertified {
                    page.halftone_block(x, 138., 28., 28.);
                } else {
                    page.block(x, 138., 28., 28., grade.color());
                }
                page.label(x + 43., 152., 24., &format!("{count} {label}"), INK, false);
            }
        }
    }

    fn svg(&self) -> String {
        let width = self.width();
        let mut svg = format!(
            r#"<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{HEIGHT}" viewBox="0 0 {width} {HEIGHT}">"#
        );
        self.draw(&mut Sheet::Svg(&mut svg));
        svg.push_str("</svg>\n");
        svg
    }

    pub fn show(&self, ui: &mut Ui) -> Option<i64> {
        let width = self.width();
        let area = ui.available_rect_before_wrap();
        let scale = (area.width() / width).min(area.height() / HEIGHT);
        let r = Rect::from_center_size(area.center(), vec2(width, HEIGHT) * scale);
        let response = ui.allocate_rect(r, Sense::click());
        self.draw(&mut Sheet::Screen { pen: ui.painter_at(r), origin: r.min, scale });
        let p = (response.hover_pos()? - r.min) / scale - vec2(LEFT, TOP);
        if p.x < 0. || p.y < 0. {
            return None;
        }
        let step = self.step();
        let i = (p.y / step.y) as i64;
        let j = (p.x / step.x) as usize;
        if i >= self.prime() {
            return None;
        }
        let q = i * self.base.period() + *self.offsets.get(j)?;
        let cell = Rect::from_min_size(
            r.min + vec2(LEFT + j as f32 * step.x, TOP + i as f32 * step.y) * scale,
            step * scale,
        );
        ui.painter().rect_stroke(cell, 0., Stroke::new(2_f32, INK), StrokeKind::Inside);
        let detail = if self.phase == Phase::Ahead {
            explain(q)
        } else {
            format!("({}, {})", q - 2, q)
        };
        response.on_hover_text(detail).clicked().then_some(q)
    }

    pub fn stage(&self) -> usize {
        self.cutoff().stage
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_period_keeps_its_order_and_only_uses_the_current_cutoff() {
        for (stage, period, previous, p, columns) in [
            (2, 6, 3, 5, 1),
            (3, 30, 5, 7, 3),
            (4, 210, 7, 11, 15),
            (5, 2310, 11, 13, 135),
        ] {
            let before = Fold::new(stage, Phase::Before);
            let after = Fold::new(stage, Phase::After);
            assert_eq!(before.offsets, after.offsets);
            assert_eq!(before.offsets.len(), columns);
            for row in 0..p {
                let start = row * period;
                let upper: Vec<_> = (start + 3..=start + period + 2)
                    .filter(|&q| (2..p).all(|t| q % t != 0 && (q - 2) % t != 0))
                    .collect();
                assert_eq!(upper, before.offsets.iter().map(|b| start + b).collect::<Vec<_>>());
                for q in upper {
                    let old = if q - 2 <= previous * previous { Fate::Certified } else { Fate::Open };
                    let hit = (q % p == 0 && q > p) || ((q - 2) % p == 0 && q - 2 > p);
                    let new = if hit {
                        Fate::Hit
                    } else if q - 2 <= previous * previous {
                        Fate::PriorCertified
                    } else if q - 2 <= p * p {
                        Fate::Certified
                    } else if factor(q - 2).is_none() && factor(q).is_none() {
                        Fate::Twin
                    } else {
                        Fate::Open
                    };
                    assert_eq!(before.grade(q), old, "before {p}, q={q}");
                    assert_eq!(after.grade(q), new, "after {p}, q={q}");
                }
            }
        }
    }

    #[test]
    fn look_ahead_is_opt_in() {
        let five = Fold::new(2, Phase::After);
        assert_eq!(five.grade(7), Fate::PriorCertified);
        assert_eq!(five.grade(25), Fate::Hit);
        let mut fold = Fold::new(4, Phase::Before);
        assert_eq!(fold.grade(13), Fate::Certified);
        assert_eq!(fold.grade(139), Fate::Open);
        fold.phase = Phase::After;
        assert_eq!(fold.grade(13), Fate::PriorCertified);
        assert_eq!(fold.grade(19), Fate::PriorCertified);
        assert_eq!(fold.grade(61), Fate::Certified);
        assert_eq!(fold.grade(139), Fate::Twin);
        assert_eq!(fold.grade(169), Fate::Open);
        let mut after_totals = [0; 6];
        for i in 0..11 {
            for &b in &fold.offsets {
                after_totals[fold.grade(i * 210 + b) as usize] += 1;
            }
        }
        assert_eq!(after_totals, [29, 4, 4, 68, 60, 0]);
        fold.phase = Phase::Ahead;
        let mut totals = [0; 6];
        for i in 0..11 {
            for &b in &fold.offsets {
                totals[fold.grade(i * 210 + b) as usize] += 1;
            }
        }
        assert_eq!(totals, [29, 4, 4, 0, 60, 68]);
        assert_eq!(fold.grade(169), Fate::Miss);
        assert_eq!(fold.grade(2311), Fate::Twin);
    }
}
