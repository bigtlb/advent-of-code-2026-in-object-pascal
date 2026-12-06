---
sessionId: session-261206-115050-xbyw
---

# Requirements

### Goal
Provide a step-by-step algorithm for `FindPointFrom` to map a light’s local `TGridArray` position to its correctly oriented puzzle coordinates using the three known lights.

### Scope
- Implement the planned coordinate transform in `src/days/day06.pas`.
- Treat `AGrid` as local grid coordinates and `APoints` as ID-to-known-coordinate correspondences.
- Explain why scale should not be solved separately, and calculate the final integer coordinates with exact integer/rational arithmetic rather than floating-point rounding.
- Select the Part 2 anchor coordinates and target light according to whether the runner was invoked with `--example` or `--input`.

# Technical Design

### Current Implementation
In `src/days/day06.pas`, `TGridArray` maps light IDs to local `TPoint`s created by `RealizeArray` (`X=row`, `Y=column`). `TCoordinates` is an array of `TGridArray.TDictionaryPair`; `SolvePart2` supplies the three anchor IDs and known coordinates. `FindPointFrom` currently attempts to create a dictionary pair with `TCoordinate.Create`, computes a local determinant, and still returns `(0,0)`. The pair record has no such constructor, so populate its `Key` and `Value` fields; also validate the anchor count and keys before indexing. The transform should retain integer numerators and use exact divisibility checks before returning a `TPoint`.

### Algorithm
Do not solve scale separately. Use the three known correspondences to infer the complete 2D affine mapping at once; this mapping incorporates orientation, reflection, scale, and translation.

1. For each known ID, look up its local position `L1`, `L2`, `L3` in `AGrid`; the corresponding `APoints` values are the known coordinates `P1`, `P2`, `P3`.
2. Form local basis vectors `U = L2-L1` and `V = L3-L1`; compute `Det = U.X*V.Y - U.Y*V.X`. If `Det = 0`, the anchors are collinear and do not determine a 2D mapping.
3. For target local position `T`, set `Q = T-L1`. Keep the coefficients rational with a shared denominator: `AlphaNum = cross(Q,V)`, `BetaNum = cross(U,Q)`, so `alpha = AlphaNum/Det` and `beta = BetaNum/Det`.
4. Build coordinate numerators without dividing: `XNum = P1.X*Det + AlphaNum*(P2.X-P1.X) + BetaNum*(P3.X-P1.X)`, and likewise for `YNum`.
5. Require `XNum mod Det = 0` and `YNum mod Det = 0`. If either remainder is nonzero, report an inconsistent/non-integral mapping rather than rounding. Otherwise, use exact integer division to obtain the target coordinate; check that each result fits `TPoint`'s coordinate type before narrowing.
6. Use `Int64` for determinants, numerators, and intermediate products. For these puzzle-sized coordinates the values fit; if generalizing to larger coordinate ranges, guard against intermediate overflow. The square-grid consistency check (perpendicular, equal-length transformed unit axes) can also be performed exactly with integer/rational comparisons.

### Sample Algorithm (pseudocode)
```text
for each of the three known pairs (ID, knownCoordinate):
    require ID exists in AGrid
    save (AGrid[ID], knownCoordinate)

require target ID exists in AGrid
compute U, V, and Det from the first three local anchors
require Det != 0
Q = AGrid[targetID] - firstLocalAnchor
AlphaNum = cross(Q, V)
BetaNum  = cross(U, Q)
XNum = P1.X*Det + AlphaNum*(P2.X-P1.X) + BetaNum*(P3.X-P1.X)
YNum = P1.Y*Det + AlphaNum*(P2.Y-P1.Y) + BetaNum*(P3.Y-P1.Y)
require XNum mod Det = 0 and YNum mod Det = 0
answer = (XNum div Det, YNum div Det)
require answer fits TPoint coordinate bounds
return answer
```

### Risks / Checks
- Verify the three anchor IDs and target ID are present in `AGrid` before indexing.
- Keep the local `X`/`Y` convention consistent; `RealizeArray` currently assigns row to `X` and column to `Y`.
- A nonzero determinant makes the affine mapping solvable, but exact divisibility is separately required for an integer target coordinate; do not round a failed divisibility check. Checking that transformed unit axes are perpendicular and equally scaled can detect a mapping inconsistent with the square grid.

# Delivery Steps

### ✓ Step 1: Resolve the three anchor correspondences
The three known lights are matched to non-collinear local positions in `AGrid`.

- Use each ID and known coordinate from `APoints` to retrieve its local `TPoint` from the `TGridArray` produced by `TGrid.RealizeArray` in `src/days/day06.pas`.
- Check that all anchor IDs and the requested target ID are present.
- Form two local anchor vectors and reject the case where their determinant is zero.
- Keep resolved local positions as `TPoint` values, and use a `TPoint` variable for the target returned by `FindPointFrom` in `SolvePart2`.

### ✓ Step 2: Map the target and validate the coordinate result
The target light’s final coordinate is calculated from the anchor-based transform and checked against the square-grid constraints.

- Compute integer numerators for the target’s `alpha` and `beta` coefficients in the local anchor basis, sharing the local determinant as denominator.
- Apply those numerators to the known-coordinate vectors to derive scale, rotation/reflection, and translation together without `Double` intermediates.
- Require both output-coordinate numerators to be exactly divisible by the determinant; use `div` only after that check and verify the `TPoint` range.
- Use the returned `TPoint` consistently when integrating the result into `SolvePart2`.

### ✓ Step 3: Trace how the run mode reaches the solver
Determine where `--example`/`--input` is selected and how that context can safely reach Day 6 Part 2.

- Inspect the command-line dispatcher, input loader, and `SolvePart2` call sites.
- Prefer a focused change that keeps other day solvers and their interfaces unaffected where possible.

### ✓ Step 4: Select the Part 2 calibration from the run mode
Use the example anchors and target for example runs, and the real anchors and target for input runs.

- Pass or derive the selected dataset mode at the Day 6 Part 2 boundary.
- Remove the need to manually comment/uncomment calibration blocks.

### ✓ Step 5: Verify both calibration paths
Confirm that the selected calibration matches the selected input dataset.

- Run Day 6 Part 2 with `--example` and verify the expected sample coordinate.
- Validate the real-input selection path without relying on the sample calibration.