# view-primes

Start by searching for `Q-upper-beat-rotation` or `Q-prime-power-subdivision`.
The first record opens the offset display at the wheel of length 30.
The second carries the board's geometry assignment and the local note.

## Run

The Windows build expects this checkout beside `gelly-rock` in the same parent
directory. The Rust dependency is its local `crates/gr-ir` crate. The other
viewers and the Brooklyn PDF project were design references. The viewer
ports their floating cards, seeded edge detail, in-place slider values and
borderless canvas to egui. It uses eframe with Glow. The graph state is
separate from the controls in [atlas.rs](src/atlas.rs).

From the project root with Rust, Python 3 and the sibling checkout installed:

```powershell
python view-primes/index.py --refresh
cargo test --locked --manifest-path view-primes/Cargo.toml
cargo run --release --locked --manifest-path view-primes/Cargo.toml
```

The executable reads `atlas.json` beside itself first, then in the crate
directory. The viewer reaches the network when you follow a web record.
Local document buttons use this checkout's paths from build time.
Once built, start [view-primes.exe](target/release/view-primes.exe)
directly. Drag the top strip to move the window. Fit restores the camera.
Drag the field to pan. Scroll over a point to zoom there.

## What the points mean

[The indexer](index.py) reads the local TODO board, questions by ID, outcomes,
closed routes, observation headings and the architecture note outside the
ledger. The refresh option also reads the public [route list](https://solveathome.org/projects/twin-primes/research-routes)
in page order and saves route keys, titles, investment states and limits in
a local cache. Reindex without the flag to reuse the snapshot, or to run
offline using just the checkout if the cache is absent. Restart to see changes.

Search by key, phrase, status or subject. Use the **retired** filter for
historical TODO tags and **CLOSED** for scoped closures. Public route states
come from that separate index. A question, its outcome and a closed attempt
can represent the same idea. Counts measure records. Full discussions and
return histories live at the cited sources. The public list can change
between page requests, and the mirror excludes private history.

Gold connects hand-picked strategies. Edit [strategies.tsv](strategies.tsv)
to add or change those associations. Each row has a strategy name and a
record key separated by a vertical bar. A public route key requires the
public cache. Run the indexer again after editing and restart the
viewer. Entries can belong to several strategies. The first listed
strategy controls the default collapse group for that entry. Search for
**Window occupancy** to follow the approach from the wheel of length 30
to the advancing-band question. **Window quantifiers** compares the proof
obligations in the RH and twin arguments.

Select a dot or result to inspect it. Select a hub to see its members.
Amber connects recorded board tags, including retired tags. Violet suggests
topics by matching expressions in the title and then, if unassigned, the
opening of the record. The first match gives the default display group.
Mint connects entries that cite the same document. Suggested associations
require review. Colors on records refer to the raw source state. An
articulation point is a node whose deletion disconnects part of the
currently enabled graph. This flag comes from graphalgs on the simple
undirected petgraph projection.

## Reversible experiments

The four edge layers supply independent weighted adjacency matrices.
Board, Topics, Files, Plan and Mix set their gains. Drag the rails to change
the mix. Store mix holds a second setup including diffusion, steps and
signal lift. Swap mix alternates between the two. Session controls are
temporary.

The selected node has unit input. Seed other nodes in succession to make
a multi-source signal. Gelly Rock builds the normalized magnetic Laplacian
at zero charge on the blended graph. Each step applies
`x <- x - mix * L x`. With positive degree this uses the normalized
adjacency. Isolates keep their initial value. Changing a gain affects
relative weights. A common positive scaling cancels under normalization.
All-zero weights suppress transport. Graph signals express connectivity
only.

The node's buoyancy is a signed displacement, and signal lift applies to
the whole field. Pause freezes vertical motion. Group collapse is a
reversible drawing projection onto the primary group hub. The graph keeps
its full membership, signals and seeds. Expanding or selecting a member
restores that member. Filtering limits the displayed records. The
underlying matrix still includes hidden rows. Reset clears node inputs
and folds and restores the camera and mix.

## Folds

Each cell q tests (q-2, q). The 6-wheel repeats five times, the 30-wheel
seven times, the 210-wheel eleven times and the 2310-wheel thirteen times.
The final column includes the pair across
the seam, at q = row start + period + 1. Each row has one full period.

**Before** and **After** use the same cells. Gold marks survivors within
Dialytika's range q <= r² + 2 at processed rank r. On **After**, prior
certified twins from the previous stage are halftoned gold while newly
certified twins are solid gold, and mint marks later twin primes that
will eventually be found within this primorial. Blue is still open.
Red marks a proper-multiple hit (`2p, 3p, ...`). Each prime `p` starts
casting its shadow at `2p`, never at `p` itself, so prior certified twins
(such as `q = 7` at `5` and `q = 13` at `11`) stay halftoned gold instead
of being marked hit. Note that column offsets still use the periodic residue
mask mod the base primorial (so `13 mod 2310` is excluded as a repeating
column because later lifts like `2323` are proper multiples of `11`).
**Look ahead** additionally marks the remaining non-twin open pairs in
purple. Click q to open its wheel at the displayed cutoff.

Export one page with `view-primes.exe --fold-svg page.svg 7 before`.
Use 5, 7, 11 or 13 and `before`, `after` or `ahead`. The default is 11 after.

## Twin offsets

The pair is `(q-2, q)`. Enter an upper candidate, choose the last processed
prime and move the rotation. Click a front cell or a pair to read its address.
The first cycle is 0, the first beat is 1. Use **Center** for the midpoint
or **Upper** for the second flank. **To beat 1** takes the selected upper
flank to the seam. At 5# try 31, 61, 91 in turn. Beat 1 repeats at all
three. The front is 8 through 48. The next processed prime 7 hits 91.
The smaller orange band separates fresh square exposure from the whole
certified front. Every wheel through 47# keeps its own signed turn.
**Align all** takes the
same physical q to beat 1 independently on every wheel. Read the size
and divisibility results across the table. **Clear turns** restores all
upper addresses. The clock operates independently of graph settings.

[Six pages of Tempo pseudocode](outer.tempo) follow the RH window argument
and the conditional twin strategy. Contracts such as the arithmetic
window and late visit remain abstract in the pseudocode. The signed
address proof is in [UpperBeat.lean](../lean/UpperBeat.lean).
From the Lean directory, run `lean Diet.lean` for the standalone beat check
or `lake build UpperBeat` for the full equivalence. [The strategy](../research/upper-beat-rotation.md)
states the unresolved step.

[Formal mathematics and Lean references](outer.md) follows each page of the
Tempo reading. Each import names a mathematical interface. The return
rule at the end is open.

To print from the repository root, use a Tempo-aware build of The Fold.
The working directory supplies the fonts.

```powershell
$env:THE_FOLD_ARTIFACTS = (New-Item -ItemType Directory -Force output/pdf).FullName
$score = (Resolve-Path view-primes/outer.tempo).Path
$math = (Resolve-Path view-primes/outer.md).Path
Push-Location ../the-fold
try {
    the-fold $score
    Copy-Item "$env:THE_FOLD_ARTIFACTS/outer.pdf" "$env:THE_FOLD_ARTIFACTS/outer-proofs.pdf"
    the-fold $math
    Move-Item "$env:THE_FOLD_ARTIFACTS/outer.pdf" "$env:THE_FOLD_ARTIFACTS/outer-math.pdf"
} finally {
    Pop-Location
}

```

## Proof references

- [RH architecture](../research/zeta-mechanics.md), with its source links
  to the family, Mellin statistic, obstruction and window estimates.
- [RH verification record](https://math.mit.edu/~drew/grh/).
- [Upper pair carry](../lean/Core/DualOffset.lean) and
  [prime-equality / shadow-starts-at-2p](../lean/Core/PrimePowerSubdivision.lean).
- [Prime-power arithmetic and limits of the geometric interpretation](../research/prime-power-subdivision.md).
- [Tempo v0.1](https://github.com/richard-phillip/tempo/blob/main/specification.md)
  and [the Euclid example](https://github.com/richard-phillip/tempo/blob/main/examples/euclid-pseudocode.tempo).
