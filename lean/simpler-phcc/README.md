# Probabilistic Degree Lifting and the Communication Polynomial Hierarchy

Lean companion to the [December 15, 2026 research draft](https://shmcg.github.io/papers/simpler-phcc.pdf). The [archived revision](https://github.com/shmcg/shmcg.github.io/blob/1f56a3c0fede8c81ff6f963d53e13d0ee818d5c0/papers/simpler-phcc.pdf) identifies the exact manuscript checked.

[Download the Lean project (.zip)](https://shmcg.github.io/lean/simpler-phcc-lean.zip) · [Read the source](SimplerPHCC.lean) · [Axiom checks](axioms.txt) · [Build instructions](#reproduce-the-check)

## What the check establishes

Lean proves both directions of the qualitative circuit classifications in Sections 1–7, conditional on the tensor price properties in Section 2. It proves the sensitivity identities and the characterizations using probabilistic rank and probabilistic degree. It also checks specific finite estimates, including the depth-sensitive rank simulation for signed circuits.

The tensor price theorem is an [explicit hypothesis](SimplerPHCC.lean#L1478). The quantitative lifting bound in Theorem 1 and the results in Sections 8–14 remain outside this formalization.

The central example is [`PHCC.intersection_classification`](SimplerPHCC.lean#L6544). For symmetric functions, membership of the AND lift in the communication polynomial hierarchy is equivalent to polynomial-size ordinary AC⁰. The same theorem characterizes membership by the first moment of the squared Walsh coefficients. The theorem takes two explicit geometric premises, one in characteristic 2 and one in characteristic 3.

## Corollary 3 on page 2

Start with [`PHCC.corollary_3`](SimplerPHCC.lean#L7308) in `section PartCollapse`. The statement uses a maximum over actual single-coordinate flip counts, normalized by the size of the cube. For symmetric families it proves that the following are equivalent.

1. For some fixed natural number C and all sufficiently large n, maximum influence is at most $2^{-n+(\log_2 n)^C}$.
2. The ordinary function has polynomial-size AC⁰ circuits.
3. The AND lift belongs to both Σ₂ᶜᶜ and Π₂ᶜᶜ.
4. The AND lift belongs to PHᶜᶜ.

The full equivalence uses `Geometry 2` and `Geometry 3` through the existing classification. The direct construction `small_influence_second` uses neither assumption. The separate theorem `parallel_intersection_iff` also characterizes membership by a nonadaptive batch of NP communication tests.

### How the protocol is checked

* `threshold_queries` gives one test for each bit value and each threshold from 1 through u. Certificates list distinct positions. A zero at a selected position carries an extra bit identifying which party can certify it. The decoder in `threshold_decoder` determines the weight in either tail and uses the common value in the middle.
* `BatchNPAt.sigma2` proves a general simulation. The existential block contains witnesses for each claimed yes and a blank for each claimed no. The universal block can challenge either local verification or supply a witness contradicting any no. Changing the final decoder gives the complementary protocol.
* `threshold_protocols` proves both protocols at every length. Each block takes at most (2u+1)(u(⌊log₂ n⌋+2)+1) bits. For u ≥ 1, `levelTwoCost_le` bounds this by 9u²(⌊log₂ n⌋+1). The theorem also allows u = 0 and uses the discrete convention log₂ 0 = 0.
* `Sigma2At` uses an existential message followed by a universal choice of a forbidden rectangle. The players need just two local membership bits after the messages. `sigma2_iff_partition` verifies the family-level equivalence with a verifier specified by a bounded partition into rectangles. `Sigma2At.to_rc` embeds this model in the circuit definition of PHᶜᶜ.
* `large_influence_escapes_every_depth` proves eventual exclusion at each fixed depth and polylogarithmic log fan-in if the strict reverse inequality holds eventually for every C. Its proof sets the profile to zero at lengths where the proposed bound fails. The resulting family lies in PHᶜᶜ, so its influence bound rules out all sufficiently large lengths where the original profile was retained.

The file [`corollary-3.txt`](corollary-3.txt) records the checked statements and selected dependencies. After the main build, run `lake env lean CheckCorollary.lean` to inspect them.

## Reproduce the check

Use Lean 4.37.0-rc2 and Mathlib commit `0c200c9b54fe785fbaeea52be8f47c60245788bc`. The toolchain and Lake manifest pin the versions. From this directory with elan and Git installed, run

```sh
lake exe cache get
lake build SimplerPHCC
lake env leanchecker -v SimplerPHCC
```

To reproduce the specific list of 70 axiom reports, run

```sh
lake env lean -DwarningAsError=true SimplerPHCC.lean > actual.txt
diff -u axioms.txt actual.txt
```

The release build used the pinned dependencies from a local cache. Lean elaborated the single file with warnings treated as errors. Lean's `leanchecker` replayed the declarations of this module against the imported environment. Each listed declaration depends only on `propext`, `Classical.choice`, and `Quot.sound`. The geometric premises appear in the theorem statements. They are ordinary arguments, so the dependency report alone cannot establish them. There are no proof placeholders, custom axioms, or native evaluation shortcuts in the source.

## Reading the source

All declarations below are in namespace `PHCC`. The file has no local imports. Start at `section PartHeadline` near the end. To inspect the types in Lean, use the following commands after importing the module.

```lean
import SimplerPHCC
#print PHCC.Geometry
#print PHCC.PriceRules
#check PHCC.corollary_3
#check PHCC.threshold_verifiers
#check PHCC.large_influence_escapes_every_depth
#check PHCC.symmetric_lifts
#check PHCC.intersection_classification
#check PHCC.intersection_modular
#check PHCC.degree_rank_circuits
#check PHCC.poly_mod_classification
#check PHCC.strict_separation
#check PHCC.majority_not_ac03_parity
```

| Paper | Lean declarations | Statement checked |
|---|---|---|
| §1, Corollary 3 | `corollary_3`, `parallel_intersection_iff` | Maximum influence, the second level, nonadaptive threshold queries and the high-influence exclusion. |
| §§1, 4 | `symmetric_lifts`, `modular_classification` | Central period s for PHᶜᶜ and polynomial-size AC⁰ over rectangles. Central period s times a polylogarithmically bounded power of p for quasipolynomial-size AC⁰[p] over rectangles. |
| §2 | `price_rigidity`, `rigid_nat` | Deduction of the numerical rigidity inequality from the price rules, including the case used in the classification. |
| §3 | `gadget_padded_reduction`, `window_alternative`, `period_of_approximants` | Local substitutions, finite shift alternative, compression, and conversion of low-rank approximations into a period. |
| §4 | `signed_rectangle_rank`, `rc_pointwise_sharp` | Pointwise simulation with one fewer logarithmic factor in the degree at the output. |
| §4 | `parity_profile_iff`, `parity_profile_mod_iff` | Characterizations of symmetric functions with bottom parity gates. |
| §4 | `strict_separation`, `inner_product`, `majority`, `middle` | Proper containment in the polylogarithmic-depth rectangle model, with three explicit witnesses. |
| §5 | `Influence.sensitivity_walsh_one`, `Influence.sensitivity_walsh_two`, `sensitivity_classification` | Both exact spectral identities and the qualitative sensitivity criterion. |
| §6 | `degree_rank_circuits`, `intersection_modular`, `two_prime_criterion` | Four-way qualitative equivalence, including the even and odd parts for XOR gadgets. |
| §7 | `poly_mod_classification`, `poly_mod_necessary_minimal` | Polynomial-size normal form and the least admissible exponent for the given trim. |
| Application | `majority_not_ac03_parity` | Majority of intersections is outside quasipolynomial-size AC⁰[3] with arbitrary affine parity leaves, assuming `Geometry 3`. |

## External input and conventions

* `Geometry p` supplies an algebraically closed field of characteristic p and, for every m ≥ 64 and scalar c distinct from zero and one, prices satisfying `PriceRules` for the matrix with entries c raised to the intersection size. The rules specify the two axes, splitting, a universal upper bound, attainment by that matrix, and a bound under addition. The manuscript cites the tensor-geometry theorems for this input, with the full-support case discussed by [Cao, Qi and Wang, p. 12](https://arxiv.org/abs/2612.21418v1). This project does not construct the spectral point or the prices.
* `RC` and `QC` use fan-in and depth. Depth is fixed for the small circuit classes. Unfolding a circuit of fan-in W and depth d uses at most (W+1) to the power d+1 nodes. Thus the polynomial and quasipolynomial size conventions agree at fixed depth. Polylogarithmic depth and quasipolynomial fan-in still give quasipolynomial size. The names `PHcc` and `PSPACEcc` use these nonuniform circuit definitions directly. Equivalence to protocol definitions is background.
* In these models p = 0 disables modular gates. The ordinary constructors charge one layer for negation. `SignedQC` permits free negations for depth-sensitive estimates. OR follows by De Morgan's law.
* `PL` means bounded eventually by a fixed power of the binary integer logarithm plus two. In `AtDegree` and `AtQuery` the family keeps its ambient index n. Each residue class has its own input length, proportional to n. `PLRank` and `PLDegree` require pointwise success on at least two thirds of a finite uniform seed space. Over a finite field, the usual arbitrary-distribution convention gives the same existence question by rational feasibility and repetition of witnesses. That convention change is external to the Lean development.
* The formal lower-bound argument uses a finite list of inputs when fixing a seed. Each shifted approximation is required on the same uniform list before taking the union bound. The pointwise versions use an explicit amplification proof. The qualitative route does not require the later sharp estimates.
* The sharp rank-or-period tradeoff, the quantitative degree lifting theorem, and the correlation and coin bounds are outside the qualitative check. This also applies to their quantitative consequences mentioned earlier in the paper.
