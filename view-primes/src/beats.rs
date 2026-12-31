//! The address of an upper flank uses a one-based beat and a zero-based cycle.
//! A forward display rotation adds d to BOTH flanks' address, including carry.
use eframe::egui::*;

pub const PRIMES: [i64; 16] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53];

#[derive(Clone, Copy)]
pub struct Wheel {
    pub stage: usize,
    pub turn: i64,
    turns: [i64; PRIMES.len() - 1],
    pub q: i64,
}

impl Default for Wheel {
    fn default() -> Self {
        Self { stage: 2, turn: 0, turns: [0; PRIMES.len() - 1], q: 31 }
    }
}

impl Wheel {
    pub(crate) fn through(stage: usize) -> Self {
        Self { stage, ..Default::default() }
    }
    pub fn period(&self) -> i64 {
        PRIMES[..=self.stage].iter().product()
    }
    fn address(&self, q: i64) -> (i64, i64) {
        let x = q - 1 + self.turn;
        let period = self.period();
        (x.div_euclid(period), 1 + x.rem_euclid(period))
    }
    /// Periodic residue-class mask mod p# (strikes 0 and 2 mod p, defining wheel columns).
    pub(crate) fn survives(&self, q: i64) -> bool {
        PRIMES[..=self.stage].iter().all(|p| q % p != 0 && (q - 2) % p != 0)
    }
    /// Proper-multiple sieve matching PrimePowerSubdivision: each prime p starts
    /// casting its shadow at 2p, never at p itself.
    pub(crate) fn shadow_survives(&self, q: i64) -> bool {
        PRIMES[..=self.stage]
            .iter()
            .all(|&p| (q % p != 0 || q == p) && ((q - 2) % p != 0 || q - 2 == p))
    }
    fn head(&self) -> std::ops::Range<i64> {
        PRIMES[self.stage] + 3..PRIMES[self.stage + 1].pow(2)
    }
    fn band(&self) -> std::ops::Range<i64> {
        PRIMES[self.stage].pow(2).max(self.head().start)..self.head().end
    }

    pub fn show(&mut self, ui: &mut Ui) {
        ui.horizontal_wrapped(|ui| {
            ui.heading("Upper twin clock");
            for (i, p) in PRIMES[..PRIMES.len() - 1].iter().enumerate() {
                if ui.selectable_label(self.stage == i, format!("{p}#")).clicked() {
                    self.stage = i;
                    self.turn = self.turns[i];
                }
            }
        });
        let p = PRIMES[self.stage];
        let m = self.period();
        let head = self.head();
        let band = self.band();
        let hits: Vec<_> = head.clone().filter(|&q| self.survives(q)).collect();
        ui.label(format!("Period {m}     â€¢     Sieve through {p}     â€¢     Front {} to {}     â€¢     New band {} to {}",
            head.start,head.end-1,band.start,band.end-1));

        ui.horizontal_wrapped(|ui| {
            ui.label("Upper q");
            ui.add(DragValue::new(&mut self.q).range(5..=1_000_000_000));
            ui.label("Rotation");
            ui.add(DragValue::new(&mut self.turn).range(-m..=m));
            if ui.button("Center").clicked() {
                self.turn = -1;
            }
            if ui.button("Upper").clicked() {
                self.turn = 0;
            }
            if ui.button("To beat 1").clicked() {
                self.turn = -(self.q - 1) % m;
            }
            if ui
                .button("Align all")
                .on_hover_text(
                    "Choose a separate rotation on every wheel that sends this q to beat one.",
                )
                .clicked()
            {
                for j in 0..self.turns.len() {
                    let row = Wheel { stage: j, ..*self };
                    self.turns[j] = -(self.q - 1) % row.period();
                }
                self.turn = self.turns[self.stage];
            }
            if ui.button("Clear turns").clicked() {
                self.turns.fill(0);
                self.turn = 0;
            }
        });
        self.turns[self.stage] = self.turn;
        let (c, b) = self.address(self.q);
        let good = self.shadow_survives(self.q);
        let grade = if !good {
            "Hit by a processed factor (>= 2p)"
        } else if self.q - 2 <= p || head.contains(&self.q) {
            "Certified (shadow starts at 2p)"
        } else {
            "Open residue outside the front"
        };
        ui.colored_label(
            super::viewer::FIRE,
            format!("({}, {})    /    cycle {c}    beat {b}    /    {grade}", self.q - 2, self.q),
        );
        ui.add_space(10.);
        let start = self.address(head.start);
        let end = self.address(head.end - 1);
        ui.label(format!("Front in (cycle, beat)    {start:?} to {end:?}    /    open residue = eligible for this wheel only"));
        ui.label("Integer front    /    teal pairs     orange new band     white selected q     lilac beat 1");
        let (r, response) =
            ui.allocate_exact_size(vec2(ui.available_width(), 102.), Sense::click());
        // Plot the actual integer window. Display rotations change beat addresses
        // on the full wheel, never the modulus to the length of the front.
        let w = r.width() / (head.end - head.start) as f32;
        let slot = |q: i64| q - head.start;
        for q in head.clone() {
            let x = r.left() + w * slot(q) as f32;
            let bar = Rect::from_min_size(pos2(x, r.top() + 10.), vec2((w - 0.6).max(0.6), 56.));
            let a = ui.painter();
            a.rect_filled(
                bar,
                1.,
                if self.survives(q) { super::viewer::MINT } else { Color32::from_gray(58) },
            );
            if self.address(q).1 == 1 {
                a.rect_filled(
                    bar.translate(vec2(0., -7.)).with_max_y(bar.top() - 3.),
                    1.,
                    super::viewer::LILAC,
                );
            }
            if band.contains(&q) {
                a.rect_filled(
                    bar.translate(vec2(0., 61.)).with_max_y(r.top() + 76.),
                    0.,
                    super::viewer::FIRE,
                );
            }
            if self.q == q {
                a.rect_stroke(
                    bar.expand(2.),
                    1.,
                    Stroke::new(1.5_f32, Color32::WHITE),
                    StrokeKind::Outside,
                );
            }
            if w > 18. || (w > 8. && self.survives(q)) {
                a.text(
                    pos2(bar.center().x, r.bottom()),
                    Align2::CENTER_BOTTOM,
                    q,
                    FontId::monospace(11.),
                    Color32::WHITE,
                );
            }
        }
        if let Some(mouse) = response.hover_pos() {
            let col = ((mouse.x - r.left()) / w).floor() as i64;
            let q = (head.start + col).min(head.end - 1);
            if response.clicked() {
                self.q = q;
            }
            response.on_hover_text(format!("q = {q}    cycle, beat = {:?}", self.address(q)));
        }
        ui.add_space(10.);
        ui.label(format!(
            "{} certified pairs   /   {} in the new band",
            hits.len(),
            hits.iter().filter(|q| band.contains(q)).count()
        ));
        if m == 30 {
            ui.horizontal_wrapped(|ui| {
                ui.label("One residue, three lifts");
                for (q, text) in
                    [(31, "31   /   29 + 2"), (61, "61   /   59 + 2"), (91, "91   /   7 × 13")]
                {
                    if ui.selectable_label(self.q == q, text).clicked() {
                        self.q = q;
                    }
                }
            });
        }
        if m <= 210 {
            let mut slots: Vec<_> =
                (1..=m).filter(|&q| self.survives(q)).map(|q| self.address(q).1).collect();
            slots.sort_unstable();
            ui.label(format!("Open beats / {} per wheel   {:?}",slots.len(),slots)).on_hover_text("Residues on one wheel, repeated across cycles. The front certifies only the listed pairs.");
        }
        ui.separator();
        ui.horizontal_top(|ui| {
            let h = ui.available_height() - 15.;
            ui.allocate_ui_with_layout(vec2(407., h), Layout::top_down(Align::Min), |ui| {
                ui.heading("Certified upper beats");
                ScrollArea::vertical().id_salt("pairs").max_height((h - 38.).max(100.)).show(
                    ui,
                    |ui| {
                        Grid::new("offsets").num_columns(5).striped(true).spacing([18., 8.]).show(
                            ui,
                            |ui| {
                                for h in ["Pair", "Cycle", "Beat", "Midpoint", "Band"] {
                                    ui.strong(h);
                                }
                                ui.end_row();
                                for q in hits {
                                    let (cycle, beat) = self.address(q);
                                    if ui
                                        .selectable_label(
                                            self.q == q,
                                            format!("{} + 2 = {q}", q - 2),
                                        )
                                        .clicked()
                                    {
                                        self.q = q;
                                    }
                                    ui.monospace(cycle.to_string());
                                    ui.monospace(beat.to_string());
                                    ui.monospace((q - 1).to_string());
                                    ui.label(if band.contains(&q) { "New" } else { "Earlier" });
                                    ui.end_row();
                                }
                            },
                        );
                    },
                );
            });
            ui.separator();
            ui.vertical(|ui| {
                ui.heading(format!("Follow q = {} across wheels", self.q));
                ui.label("Each row remembers its shift. Select a wheel to edit it.");
                ScrollArea::both().id_salt("stages").max_height((h - 65.).max(100.)).show(
                    ui,
                    |ui| {
                        Grid::new("wheel-stages")
                            .num_columns(7)
                            .striped(true)
                            .spacing([14., 8.])
                            .show(ui, |ui| {
                                for text in
                                    ["Wheel", "Period", "Turn", "Cycle", "Beat", "Front", "Test"]
                                {
                                    ui.strong(text);
                                }
                                ui.end_row();
                                for (stage, p) in PRIMES[..PRIMES.len() - 1].iter().enumerate() {
                                    let row = Wheel { stage, turn: self.turns[stage], ..*self };
                                    let (cycle, beat) = row.address(self.q);
                                    let range = row.head();
                                    let (grade, col) = if !row.shadow_survives(self.q) {
                                        ("Hit", super::viewer::FIRE)
                                    } else if self.q - 2 <= *p || range.contains(&self.q) {
                                        ("Certified", super::viewer::MINT)
                                    } else {
                                        ("Open", Color32::LIGHT_GRAY)
                                    };
                                    if ui
                                        .selectable_label(stage == self.stage, format!("{p}#"))
                                        .clicked()
                                    {
                                        self.stage = stage;
                                        self.turn = self.turns[stage];
                                    }
                                    ui.monospace(row.period().to_string());
                                    ui.monospace(row.turn.to_string());
                                    ui.monospace(cycle.to_string());
                                    ui.monospace(beat.to_string());
                                    ui.monospace(format!("{} - {}", range.start, range.end - 1));
                                    ui.colored_label(col, grade);
                                    ui.end_row();
                                }
                            });
                    },
                );
            });
        });
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn carried_offsets_at_each_fold() {
        for step in 0..PRIMES.len() - 2 {
            let base = Wheel { stage: step, ..Default::default() };
            let m = base.period();
            let prime = PRIMES[step + 1];
            for turn in [-m, -30, -1, 0, 1, 30, m] {
                let parent = Wheel { turn, ..base };
                let child = Wheel { stage: step + 1, ..parent };
                for q in [5, 7, 31, 61, 91, 209, 211, 1_000_000_000] {
                    let (c, b) = parent.address(q);
                    let (k, slot) = child.address(q);
                    assert_eq!(k, c.div_euclid(prime));
                    assert_eq!(slot, b + c.rem_euclid(prime) * m);
                    assert_eq!(k * child.period() + slot - turn, q);
                    assert_eq!(
                        child.survives(q),
                        parent.survives(q) && q % prime != 0 && (q - 2) % prime != 0
                    );
                }
            }
        }
    }
    #[test]
    fn catches_relative_turn() {
        let w = Wheel::default();
        for turn in -30..=30 {
            let shifted = Wheel { turn, ..w };
            let mut from_front = vec![];
            for q in w.head() {
                let (cycle, beat) = shifted.address(q);
                let actual = cycle * w.period() + beat - turn;
                if w.survives(actual) {
                    from_front.push(actual);
                }
            }
            assert_eq!(from_front, vec![13, 19, 31, 43]);
        }
        let fake: Vec<_> = w.head().filter(|q| w.survives(q - 12)).collect();
        assert!(fake.contains(&25));
        assert!(!w.survives(25));
    }
    #[test]
    fn wheel_thirty() {
        let w = Wheel::default();
        assert_eq!(w.period(), 30);
        assert_eq!(w.head().filter(|&q| w.survives(q)).collect::<Vec<_>>(), [13, 19, 31, 43]);
        assert_eq!(w.address(31), (1, 1));
        assert!(w.survives(61));
        assert_eq!(w.address(61), (2, 1));
        assert_eq!(w.address(91), (3, 1));
        assert!(w.survives(25 - 12));
        assert!(!w.survives(25));
        assert!(w.survives(91)); // 89 and 7*13
        assert!(!w.head().contains(&91));
    }
    #[test]
    fn translated_mask_and_window_preserve_witnesses() {
        for stage in 0..PRIMES.len() - 1 {
            let mut w = Wheel { stage, ..Default::default() };
            let m = w.period();
            for d in [-m, -1, 0, 1, m - 1, m] {
                w.turn = d;
                for q in w.head() {
                    let (c, b) = w.address(q);
                    assert_eq!(c * m + b - d, q);
                    assert!((1..=m).contains(&b));
                    let prime =
                        |n: i64| n >= 2 && (2..).take_while(|v| v * v <= n).all(|v| n % v != 0);
                    assert_eq!(w.survives(q), prime(q) && prime(q - 2));
                }
            }
        }
        // The square band at natural cutoff 9 is smaller than the full
        // stage 7 band. There is no open upper beat in [81,100).
        let seven = Wheel { stage: 3, ..Default::default() };
        assert!((81..100).all(|q| !seven.survives(q)));
        let w = Wheel { stage: 7, ..Default::default() };
        assert_eq!(w.band().filter(|&q| w.survives(q)).collect::<Vec<_>>(), [421, 433, 463, 523]);
    }
}
