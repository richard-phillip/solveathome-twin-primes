# Euclid Primorial & Moiré Action-Register Diagram

## What the Diagram Looks Like

The master diagram (`lean/logic graph.svg`) sits on a neutral light-gray canvas (`#d1d3d4`) and overlays three translucent functional zones onto dark-navy register boxes (`rx = 10px`), stacked-deck data collections, rounded verb pills, and a single boolean branch diamond:

1. **Blue Zone — Euclid Witness Machine (Left & Top):**
   Holds the primorial modulus `P` (`M05`, framed in amber as the top anchor with *the* `primorial P`), the fold multiplier `Multiply` (`W15`), the prime set `{p}` (`P04`, drawn as a stacked deck), the `Enumerate` (`Z16`) → `coprimes` (`G09`, stacked deck) → `min` (`K09`) → `r` (`R10`) residue finder, and a darker dashed inset titled **the winning search** enclosing `Factor` (`D11`) → `factors` (`V12`, stacked deck) → `min` (`K13`) → `q` (`F07`). Dotted back-reference arrows from `P` (`M05`) feed `Enumerate`, `coprimes`, `r`, and `Factor`.

2. **Warm Yellow Zone — `single-twin primoire` (Center):**
   Bridges the generator and the Euclid machine across `Shade` (`S08`: `Sol *= 1 - 1/t`) and `Sol: Prime Signal` (`E06`: `phi(P) / P` with the lightning-sol glyph).

3. **Pink Zone — Generator and Analysis on the Dual (Bottom-Right):**
   Contains the closed sequential `+1` Markov cycle: position register `t` (`T00`) queried by `Harmonic Factory` (`H17`) into the single branch diamond `composite?` (`C01`), splitting to `Advance` (`A02`: `t -> t + 1`) when composite or `Append` (`N03`: `t`) when prime. From `Append`, edges feed `{p}` (`P04`) and `Shade` (`S08`). Notice the blue Euclid path terminates cleanly at `q` (`F07`) — there is no feedback leap from `q` back into `t`.

4. **Perimeter Cards & Callouts:**
   - **Top-left (`Decompose`):** Clarifies that `object`'s period in Dialytika's sequential fold is `P` (`∏p`), while `r` is an open coprime residue (`gcd = 1`, dual to `decompose`), and `Factor` (`D11`) runs the divisor search on `n = r + 2P`.
   - **Top-center (amber):** *"The whole of Euclid's proof keys to the input set's primorial group."*
   - **Upper-left & middle-left (amber):** Explains `coprimes` (numbers sharing no prime factor with `P`), `min` (`K09`, lowest number coprime to `P`), and `r` (`R10`, smallest "locally irregular" number within the primorial's span).
   - **Top-right (pink, pointing to `{p}`):** *"Euclid needed only 3 arbitrary primes; this generator is exhaustive through t. That restriction is what buys N < q and moiré crystallization below p_next² for twin bounds."*
   - **Bottom-left (`the winning search`):** Documents building `n = r + 2P` from `r`, testing divisors `d` from `2` up to `n` (just past `2P`) for zero remainder, and taking the lowest divisor `q`.
   - **Bottom-center (blue, pointing to `q`):** *"this is Euclid's infinite prime."*

---

## Narrative Spine Across Formulations

| Layer | Role in Euclid ([Infinitude.lean](../../lean/gemini/Euclid/Infinitude.lean)) | Role in Moiré / Dialytika |
|---|---|---|
| **Pink Generator (`T00, H17, C01, A02, N03`)** | `actuate N` sweeps `t = 1 .. N + 1`, feeding contiguous primes `<= N` into `{p}` and updating `Sol` and `P`. | Builds the tile $T_N$ contiguously from $2$, which is stronger than Euclid needed and locks crystallization below $p_{\text{next}}^2$. |
| **Yellow Signal (`S08, E06`)** | `Sol *= 1 - 1/t` maintains `Sol * P = phi(P)` and `0 < Sol`, proving `coprimes` is non-empty without scanning. | Spectral transmittance $\rho$ (hole fraction on $T_N$; in `PrimeDialytika`, odd primes scale twin open centers by $(p-2)/p$). |
| **Blue Witness (`W15..F07`)** | `euclid_infinitude` extracts `r < P` with `gcd(r, P) = 1`, sets `n = r + 2P`, and takes `q = n.minFac` (`N < q`). | `n` lies past the frontier $p_{\text{next}}^2$, so Scour composites can hit it; `minFac(n)` guarantees an unfolded prime $q \notin \{p\}$. |
