// Standalone fixture harness: rustc --edition=2021 --test differential.rs -o /tmp/dialytika-fixtures
// Integer reference for the fixture only; it is not the proposed Rust wheel implementation.

use std::{collections::BTreeSet, fmt::Write};

#[derive(Clone, Copy)]
struct Case {
    id: &'static str,
    centre: u64,
    folds: &'static [u64],
}

const CASES: &[Case] = &[
    Case { id: "model-seed-1", centre: 1, folds: &[2] },
    Case { id: "model-seed-2", centre: 2, folds: &[2] },
    Case { id: "ordinary-twin-rest-4", centre: 4, folds: &[2] },
    Case { id: "ordinary-twin-node-4", centre: 4, folds: &[2, 3] },
    Case { id: "strict-square-edge-8", centre: 8, folds: &[2] },
    Case { id: "composite-after-factor-3", centre: 8, folds: &[2, 3] },
    Case { id: "strict-square-edge-24", centre: 24, folds: &[2, 3, 4] },
    Case { id: "composite-after-factor-5", centre: 24, folds: &[2, 3, 4, 5] },
    Case { id: "ordinary-twin-rest-30", centre: 30, folds: &[2, 3, 4, 5] },
    Case { id: "later-self-hit-twin-node-30", centre: 30, folds: &[2, 3, 4, 5, 29] },
    Case { id: "wrong-largest-fold-watermark-would-certify-48", centre: 48, folds: &[2, 3, 4, 5, 10] },
    Case { id: "periodic-seam-open-not-certificate-210", centre: 210, folds: &[2, 3, 4, 5, 6, 7] },
    Case { id: "early-self-hit-does-not-block-first-certificate-30", centre: 30, folds: &[2, 3, 4, 29, 5] },
    Case { id: "future-6-is-not-implicitly-committed-42", centre: 42, folds: &[2, 3, 4, 6, 5] },
    Case { id: "explicit-next-6-commits-and-admits-42", centre: 42, folds: &[2, 3, 4, 6, 5, 6] },
];

fn is_prime(n: u64) -> bool {
    if n < 2 {
        return false;
    }
    let mut trial = 2;
    while trial <= n / trial {
        if n % trial == 0 {
            return false;
        }
        trial += 1;
    }
    true
}

fn raw_periodic_open(centre: u64, ranks: impl IntoIterator<Item = u64>) -> bool {
    if centre == 0 {
        return false;
    }
    let t = u128::from(centre);
    ranks.into_iter().all(|rank| {
        assert!(rank > 1);
        let q = u128::from(rank);
        (t - 1) % q != 0 && (t + 1) % q != 0
    })
}

fn effective(watermark: u64, centre: u64) -> bool {
    let edge = (u128::from(watermark) + 1).saturating_pow(2);
    centre >= 1 && u128::from(centre) + 1 < edge
}

#[derive(Debug, PartialEq, Eq)]
struct Observer {
    actuate_index: u64,
    pre_state_t: u64,
    left_prime: bool,
    right_prime: bool,
    observed_prime_twin: bool,
    raw_open_at_observer: bool,
}

fn observer(centre: u64) -> Option<Observer> {
    let actuate_index = centre.checked_sub(2)?;
    let pre_state_t = actuate_index + 1;
    let left_prime = is_prime(pre_state_t);
    let right_prime = is_prime(centre + 1);
    Some(Observer {
        actuate_index,
        pre_state_t,
        left_prime,
        right_prime,
        observed_prime_twin: left_prime && right_prime,
        raw_open_at_observer: raw_periodic_open(centre, (2..=pre_state_t).filter(|&p| is_prime(p))),
    })
}

#[derive(Debug, PartialEq, Eq)]
struct Outcome {
    watermark: u64,
    largest_folded_rank: u64,
    raw_periodic_open: bool,
    committed_periodic_open: bool,
    in_range: bool,
    latched_model_twin: bool,
    cert_state: &'static str,
    covered_proper_factor: Option<u64>,
    dipole_code: u8,
    declarative_dipole_code: u8,
    observer: Option<Observer>,
}

fn inspect(case: Case) -> Outcome {
    let mut watermark = 1;
    let mut folded = Vec::new();
    let mut latched = BTreeSet::new();
    for &rank in case.folds {
        folded.push(rank);
        if rank == watermark + 1 {
            watermark = rank;
            // Only the committed prefix drives first admission. Future arrivals are
            // advisory and are not implicitly drained when the missing rank arrives.
            // Small fixtures only: a real port need not enumerate a whole horizon.
            for centre in 1..(watermark + 1).pow(2) - 1 {
                if raw_periodic_open(centre, 2..=watermark) {
                    latched.insert(centre);
                }
            }
        }
    }

    let centre = case.centre;
    let rest = raw_periodic_open(centre, folded.iter().copied());
    let in_range = effective(watermark, centre);
    let latched = latched.contains(&centre);
    folded.sort_unstable();
    let proper = [centre - 1, centre + 1]
        .into_iter()
        .find_map(|flank| folded.iter().copied().find(|&q| q <= watermark && q < flank && flank % q == 0));
    let declarative = in_range && (rest || centre <= 2 || (is_prime(centre - 1) && is_prime(centre + 1)));
    let cert_state = if !in_range {
        "outside_range"
    } else if centre <= 2 {
        "model_seed"
    } else if latched {
        "certified_twin"
    } else if proper.is_some() {
        "certified_composite"
    } else {
        "unlatched"
    };
    Outcome {
        watermark,
        largest_folded_rank: *folded.last().expect("nonempty fixture folds"),
        raw_periodic_open: rest,
        committed_periodic_open: raw_periodic_open(centre, 2..=watermark),
        in_range,
        latched_model_twin: latched,
        cert_state,
        covered_proper_factor: proper,
        dipole_code: 2 * u8::from(latched) + u8::from(rest),
        declarative_dipole_code: 2 * u8::from(declarative) + u8::from(rest),
        observer: observer(centre),
    }
}

// Fixed schema serializer, no third-party parser or generator dependency.
// The committed golden is independently generated; this serializes the outcomes
// of the Rust-side integer reference for byte-for-byte comparison.
fn render_reference() -> String {
    let mut out = String::from("{\"schema\":\"paired-dialytika-differential/v2\",\"cases\":[\n");
    for (i, &case) in CASES.iter().enumerate() {
        let o = inspect(case);
        if i > 0 {
            out.push_str(",\n");
        }
        write!(&mut out, "  {{\"id\":\"{}\",\"fold_ranks\":[", case.id).unwrap();
        for (f, rank) in case.folds.iter().enumerate() {
            if f > 0 {
                out.push(',');
            }
            write!(&mut out, "{}", rank).unwrap();
        }
        write!(&mut out,
            "],\"centre\":{},\"watermark\":{},\"largest_folded_rank\":{},\"raw_periodic_open\":{},\"committed_periodic_open\":{},\"in_range\":{},\"latched_model_twin\":{},\"cert_state\":\"{}\",\"covered_proper_factor\":",
            case.centre, o.watermark, o.largest_folded_rank, o.raw_periodic_open,
            o.committed_periodic_open, o.in_range, o.latched_model_twin, o.cert_state).unwrap();
        if let Some(q) = o.covered_proper_factor {
            write!(&mut out, "{}", q).unwrap();
        } else {
            out.push_str("null");
        }
        write!(&mut out, ",\"dipole_code\":{},\"declarative_dipole_code\":{},\"observer\":",
            o.dipole_code, o.declarative_dipole_code).unwrap();
        if let Some(obs) = o.observer {
            write!(&mut out, "{{\"actuate_index\":{},\"pre_state_t\":{},\"left_prime\":{},\"right_prime\":{},\"observed_prime_twin\":{},\"raw_open_at_observer\":{}}}",
                obs.actuate_index, obs.pre_state_t, obs.left_prime, obs.right_prime,
                obs.observed_prime_twin, obs.raw_open_at_observer).unwrap();
        } else {
            out.push_str("null");
        }
        out.push('}');
    }
    out.push_str("\n]}\n");
    out
}

#[test]
fn differential_reference_matches_independent_golden() {
    assert_eq!(render_reference(), include_str!("golden.json"));
}

#[test]
fn later_self_hit_is_not_a_composite_certificate() {
    let before = inspect(CASES[8]);
    let after = inspect(CASES[9]);
    assert!(before.raw_periodic_open && before.latched_model_twin);
    assert!(!after.raw_periodic_open && after.latched_model_twin);
    assert_eq!((before.dipole_code, after.dipole_code), (3, 2));
    assert_eq!(after.covered_proper_factor, None);
    let observed = after.observer.unwrap();
    assert_eq!((observed.actuate_index, observed.pre_state_t), (28, 29));
    assert!(observed.observed_prime_twin && !observed.raw_open_at_observer);
}

#[test]
fn strict_square_edge_and_stale_watermark() {
    assert!(!inspect(CASES[6]).in_range);
    let composite = inspect(CASES[7]);
    assert!(composite.in_range);
    assert_eq!(composite.covered_proper_factor, Some(5));
    let stale = inspect(CASES[10]);
    assert_eq!((stale.watermark, stale.largest_folded_rank), (5, 10));
    assert!(stale.raw_periodic_open && !stale.in_range && !stale.latched_model_twin);
}

#[test]
fn arrival_order_does_not_block_first_certificate_or_drain_future_ranks() {
    // All-seen raw already has the self-hit when rank 5 commits in the reordered case.
    let later_hit = inspect(CASES[9]);
    let earlier_hit = inspect(CASES[12]);
    assert_eq!(earlier_hit, later_hit);
    assert!(!earlier_hit.raw_periodic_open && earlier_hit.committed_periodic_open);
    assert!(earlier_hit.in_range && earlier_hit.latched_model_twin);
    assert_eq!(earlier_hit.dipole_code, 2);

    let parked = inspect(CASES[13]);
    let presented_again = inspect(CASES[14]);
    assert_eq!((parked.watermark, parked.largest_folded_rank), (5, 6));
    assert!(parked.raw_periodic_open && parked.committed_periodic_open);
    assert!(!parked.in_range && !parked.latched_model_twin);
    assert_eq!(presented_again.watermark, 6);
    assert!(presented_again.in_range && presented_again.latched_model_twin);
}
