# Probabilistic Degree Lifting and the Communication Polynomial Hierarchy

Lean companion to the [December 15, 2026 research draft](https://shmcg.github.io/papers/simpler-phcc.pdf). [Download the project](https://shmcg.github.io/lean/simpler-phcc-lean.zip) or read the [checked statements and definitions](lifting.txt).

## Probabilistic degree lifting

Lean proves Theorems 1 and 2 **assuming the tensor price properties in §7**. The external hypothesis `Geometry p` is explicit in each theorem. It supplies the prices for the exponential intersection kernels. Lean checks the deduction of the rigidity inequality, the quantitative lifting argument and the small-error refinement.

For a symmetric Boolean function $f(z)=F(|z|)$, Theorem 1 gives a constant $C_p$ depending only on the prime $p$ such that

$$
\mathrm{pdeg}^{p}_{1/3}(f) \le C_p \log_2\!\left(1+\mathrm{prank}^{p}_{1/3}(f(x\wedge y))\right).
$$

For Theorem 2 let $R=\log_2(1+\mathrm{prank}^{p}_{\varepsilon}(M_{F,g}))$. The gadget $g$ is finite and depends on both players. The quantity $D$ is the probabilistic degree of $f$ for a non-XOR gadget. For an XOR gadget it is the larger of the degrees of the even and odd weight profiles. The constants are uniform in the length, profile, gadget and accuracy, with $0<\varepsilon\le 1/3$.

| Result | Lean declaration | Bound |
|---|---|---|
| Theorem 1, intersection | [`intersection_lifting`](SimplerPHCC.lean#L11294) | Degree at error $1/3$ is at most $C_p R$. |
| Theorem 2, variable error | [`quantitative_lifting`](SimplerPHCC.lean#L11237) | $D\le C_p(R+\log_2(1/\varepsilon))$ |
| Theorem 2, constant error | [`quantitative_lifting_third`](SimplerPHCC.lean#L11260) | $D\le C_p R$ at error $1/3$, including rank zero. |
| Proposition B.1, case of three distinct rows or columns | [`quantitative_lifting_three`](SimplerPHCC.lean#L11276) | Degree is at most $C_p R$ for the entire error range. |

The two numerical minima use **arbitrary real probability weights**, with the error bounded at every input and the rank or degree bounded on each outcome. Over a prime field there are only finitely many possible matrices and multilinear polynomials at each length. `rank_witness` and `degree_witness` prove attainment. `RandomRank.uniform` reduces weighted witnesses to uniform finite seeds at the same error with at most a factor of five in log rank. `deg_iff_multilinear` identifies the degree rules on the Boolean cube with multilinear expansion.

### Proof guide

1. **Count residues by rank.** `Count.counting` uses base-$p$ carries on blocks and sampling with replacement. `Joint.map₂` combines two matrix estimators on their common good set and allows arbitrary decoding of the two outputs. `modular_overlap` applies the estimate to the intersection size. This argument bounds rank directly and bypasses the general monomial-count statement in Proposition 9.1, proved in §10.
2. **Recover a period.** `PRankAt.padded` amplifies the error bound and restricts the lift. `shift_decode` fixes approximations separately on each residue class. `sharp_rigid` rules out the resulting approximation to an exponential kernel. `quantitative_period` gives a period $s p^a$ with $p^a\le C_p Z k$ after trimming $5Z^2k$ layers from each end, at precision $k$ and a sufficiently large scale $Z$.
3. **Build the polynomials.** `tail_degree` proves simultaneous low-weight indicators using a randomized test for small weights and recursive sampling. `central_degree` corrects a periodic function on both tails. `dyadic_lifting` chooses $Z$ and obtains one additional bit of output accuracy. This absorbs rounding of the original real error parameter.
4. **Remove the log-error term for three rows or columns.** With log-rank budget $r$ and $3(r+1)\le k$, `PRankAt.three_exact` proves exact degree at most $r$ without any price hypothesis. `three_rank` detects a nonzero iterated difference on a restricted submatrix. At the remaining accuracies the general lifting bound suffices.

To inspect the four results, their definitions and the price assumptions, run `lake env lean CheckLifting.lean` after building. The output is saved in [lifting.txt](lifting.txt).

## Qualitative classifications

Lean proves both directions of the qualitative circuit classifications in Sections 11–12 and Appendix A, conditional on the tensor price properties in Section 7. It proves the sensitivity identities and the characterizations using probabilistic rank and probabilistic degree. It also checks specific finite estimates, including the depth-sensitive rank simulation for signed circuits.

The central example is `PHCC.intersection_classification`. For symmetric functions, membership of the AND lift in the communication polynomial hierarchy is equivalent to polynomial-size ordinary AC⁰. The same theorem characterizes membership by the first moment of the squared Walsh coefficients. The theorem takes two explicit geometric premises, one in characteristic 2 and one in characteristic 3.

## Corollary 11 on page 19

Start with `PHCC.corollary_3` in `section PartCollapse`. The statement uses a maximum over actual single-coordinate flip counts, normalized by the size of the cube. For symmetric families it proves that the following are equivalent.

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

The file `corollary-3.txt` records the checked statements and selected dependencies. After the main build, run `lake env lean CheckCorollary.lean` to inspect them.

## Reproduce the check

Use Lean 4.37.0-rc2 and Mathlib commit `0c200c9b54fe785fbaeea52be8f47c60245788bc`. The toolchain and Lake manifest pin the versions. From this directory with elan and Git installed, run

```sh
lake exe cache get
lake build SimplerPHCC
lake env leanchecker -v SimplerPHCC
```

To reproduce the specific list of 100 axiom reports, run

```sh
lake env lean -DwarningAsError=true SimplerPHCC.lean > actual.txt
diff -u axioms.txt actual.txt
```

The release build used the pinned dependencies from a local cache. Lean elaborated the single file with warnings treated as errors. Lean's `leanchecker` replayed the declarations of this module against the imported environment. Each listed declaration depends only on `propext`, `Classical.choice`, and `Quot.sound`. The geometric premises appear in the theorem statements. They are ordinary arguments, so the dependency report alone cannot establish them. There are no proof placeholders, custom axioms, or native evaluation shortcuts in the source.

## Reading the source

All declarations below are in namespace `PHCC`. The file has no local imports. Start at `section PartQuantitative` for lifting and `section PartHeadline` for the classifications. To inspect the types in Lean, use the following commands after importing the module.

```lean
import SimplerPHCC
#print PHCC.Geometry
#print PHCC.PriceRules
#check PHCC.intersection_lifting
#check PHCC.quantitative_lifting
#check PHCC.quantitative_lifting_third
#check PHCC.quantitative_lifting_three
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
| §12, Corollary 11 | `corollary_3`, `parallel_intersection_iff` | Maximum influence, the second level, nonadaptive threshold queries and the high-influence exclusion. |
| §11, Theorem 6 | `symmetric_lifts`, `modular_classification` | Central period s for PHᶜᶜ and polynomial-size AC⁰ over rectangles. Central period s times a polylogarithmically bounded power of p for quasipolynomial-size AC⁰[p] over rectangles. |
| §7, Lemma 4 | `price_rigidity`, `rigid_nat` | Deduction of the numerical rigidity inequality from the price rules, including the case used in the classification. |
| §§8–9 | `gadget_padded_reduction`, `window_alternative`, `period_of_approximants` | Local substitutions, finite shift alternative, compression, and conversion of low-rank approximations into a period. |
| §3, Proposition 3.1 | `signed_rectangle_rank`, `rc_pointwise_sharp` | Pointwise simulation with one fewer logarithmic factor in the degree at the output. |
| §11, Corollary 8 | `parity_profile_iff`, `parity_profile_mod_iff` | Characterizations of symmetric functions with bottom parity gates. |
| §11, Corollary 9 | `strict_separation`, `inner_product`, `majority`, `middle` | Proper containment in the polylogarithmic-depth rectangle model, with three explicit witnesses. |
| §12, Theorem 12 | `Influence.sensitivity_walsh_one`, `Influence.sensitivity_walsh_two`, `sensitivity_classification` | Both exact spectral identities and the qualitative sensitivity criterion. |
| §12, Theorem 10 | `degree_rank_circuits`, `intersection_modular`, `two_prime_criterion` | Four-way qualitative equivalence, including the even and odd parts for XOR gadgets. |
| Appendix A, Theorem 16 | `poly_mod_classification`, `poly_mod_necessary_minimal` | Polynomial-size normal form and the least admissible exponent for the given trim. |
| Application | `majority_not_ac03_parity` | Majority of intersections is outside quasipolynomial-size AC⁰[3] with arbitrary affine parity leaves, assuming `Geometry 3`. |

## External input and conventions

* `Geometry p` supplies an algebraically closed field of characteristic p and, for every m ≥ 64 and scalar c distinct from zero and one, prices satisfying `PriceRules` for the matrix with entries c raised to the intersection size. The rules specify the two axes, splitting, a universal upper bound, attainment by that matrix, and a bound under addition. The manuscript cites the tensor-geometry theorems for this input, with the full-support case discussed by [Cao, Qi and Wang, p. 12](https://arxiv.org/abs/2612.21418v1). This project does not construct the spectral point or the prices.
* `RC` and `QC` use fan-in and depth. Depth is fixed for the small circuit classes. Unfolding a circuit of fan-in W and depth d uses at most (W+1) to the power d+1 nodes. Thus the polynomial and quasipolynomial size conventions agree at fixed depth. Polylogarithmic depth and quasipolynomial fan-in still give quasipolynomial size. The names `PHcc` and `PSPACEcc` use these nonuniform circuit definitions directly. Equivalence to protocol definitions is background.
* In these models p = 0 disables modular gates. The ordinary constructors charge one layer for negation. `SignedQC` permits free negations for depth-sensitive estimates. OR follows by De Morgan's law.
* `PL` means bounded eventually by a fixed power of the binary integer logarithm plus two. In `AtDegree` and `AtQuery` the family keeps its ambient index n. Each residue class has its own input length, proportional to n. `PLRank` and `PLDegree` require pointwise success on at least two thirds of a finite uniform seed space. Over a finite field, the usual arbitrary-distribution convention gives the same existence question by rational feasibility and repetition of witnesses. The numerical lifting results above handle real weights directly and do not require this convention change.
* The formal lower-bound argument uses a finite list of inputs when fixing a seed. Each shifted approximation is required on the same uniform list before taking the union bound. The pointwise versions use an explicit amplification proof. The qualitative route does not require the later sharp estimates.
* The quantitative verification covers Theorems 1 and 2 and the intermediate bounds described above. The second-level equivalence is checked for intersection. The proof of the price theorem, the standalone sparse counting estimate, the extension of the second-level result to all gadgets and the AM and coAM bounds in §13 (including Gap-Hamming) are outside this check. The project checks the three-distinct-rows-or-columns case of Proposition B.1 and the specific application listed above. It does not verify Appendices B–E in full. The project does not certify priority or novelty.
