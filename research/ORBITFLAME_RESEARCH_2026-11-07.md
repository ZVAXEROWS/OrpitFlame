> Historical research snapshot, 7 November 2026. Its implementation and challenge-access conclusions are superseded by [the current hackathon plan](../PLAN.md), updated 11 November 2026. Retained for scientific background and source audit details.

# OrbitFlame: NASA combustion research and technical implementation plan

**Research snapshot: 7 November 2026.** Audience: a six-person university team with Python, AI/ML, data science, and full-stack experience. This report is in English under the user's latest language instruction. Conversation explanations remain Arabic.

## Reading guide and evidence standard

**Verified** means the stated source/file/page was actually accessed and supports the specific claim. **Partially verified** means a source description, selected content, or prerequisite was inspected but the end-to-end claim remains incomplete. **Unverified** means inaccessible, not established, or not tested. **Recommendation** denotes our design choice. A downloaded dataset is not automatically scientifically validated. A proposed acceptance threshold is not an achieved benchmark.

For exact fields, file hashes, download endpoints, row counts, and source inconsistencies, use the companion [data audit](DATA_AUDIT.md). Original NASA files are retained in `sources/`. The [12-record sample](data/flex_verified_sample.json) is real extracted data, not illustrative measurements. All product architecture, ranking policies, implementation estimates, and acceptance thresholds below are **recommendations unless explicitly marked as observed facts**.

| Research | Design | Delivery |
|---|---|---|
| [1. Executive summary](#1-executive-summary) | [7. Architecture](#7-system-architecture) | [13. Execution plan](#13-hackathon-execution-plan) |
| [2. Official requirements](#2-official-challenge-requirements) | [8. Database and ETL](#8-database-and-data-pipeline-design) | [14. Risks](#14-risk-register-and-fallback-strategies) |
| [3. Science](#3-scientific-background) | [9. AI/RAG](#9-airag-design) | [15. Evaluation](#15-evaluation-plan) |
| [4. Data inventory](#4-nasa-dataset-inventory) | [10. Product and UX](#10-product-features-and-user-experience) | [16. Judging strategy](#16-innovation-and-judging-strategy) |
| [5. Feasibility](#5-data-feasibility-assessment) | [11. Stack](#11-recommended-tech-stack) | [17. References](#17-verified-references) |
| [6. Comparison method](#6-scientific-comparison-methodology) | [12. MVP](#12-mvp-specification) | [18. First actions](#18-immediate-action-checklist) |

## 1. Executive Summary

OrbitFlame is feasible as an evidence-based research dashboard combining an investigation catalog, experiment records, transparent comparison rules, deterministic calculations, and a small grounded research assistant. Its strongest contribution is making the path from an answer to a scientific measurement inspectable.

**Principal recommendation:** build a broad, shallow catalog of FLEX, BASS, BASS-II, and SPICE, with a narrow, carefully reviewed FLEX numerical workflow. Use the NASA report to establish definitions and caveats, and the existing PSI CSV to avoid spending the hackathon reconstructing an entire PDF table. Add AI for finding passages and explaining evidence. Keep arithmetic, eligibility rules, and chart data outside the language model.

**Verified feasibility:** four NASA PSI CSVs were downloaded and parsed: FLEX **274** rows, BASS **122**, BASS-II **129**, and SPICE **469**. FLEX provides reported initial droplet diameter, pressure, atmosphere fractions, burning-rate constant, visible extinction diameter, time, and outcome. The other tables are useful catalogs/conditions, but do not contain an immediately usable flame-spread or smoke-point result column. [PSI FLEX](https://psi.nasa.gov/physci/repo/data/investigations/PSI-69), [BASS](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26), [BASS-II](https://psi.nasa.gov/physci/repo/data/investigations/PSI-25), [SPICE](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107); exact local audit in [DATA_AUDIT.md](DATA_AUDIT.md).

**Material limitations:** source test numbers differ between FLEX's PDF and CSV, critical comparability fields require additional extraction, contamination affects interpretation, and visible extinction does not universally mean all chemical reaction has stopped. The official 2026 challenge summary is discoverable, but the full official statement and current central judging guide were not fully accessible in this research environment. Do not present our inferred criteria as NASA requirements.

**Go now:** a descriptive, traceable FLEX explorer and scientific assistant. **Conditional go:** controlled quantitative trend comparison after reviewing the necessary conditions. **No-go for this hackathon:** a fire-risk predictor, a universal cross-fuel hazard score, automated spacecraft design advice, or a new trained combustion model.

## 2. Official Challenge Requirements

### 2.1 What could actually be verified

The official index was requested at [2026 challenges](https://www.spaceappschallenge.org/2026/challenges/). Search exposed two official challenge URLs:

- [Flame in Freefall](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall/), verified in the live browser heading as **“Flame in Freefall: SI-Powered Fire Safety Insights from Microgravity Combustion Data.”**
- [AI-title URL](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall-ai-powered-fire-safety-insights-from-microgravity-combustion-data/), indexed with **AI-Powered** in the title, but the live browser now returns **Page Not Found**.

**Verified in the official indexed summary:** the problem is that decades of microgravity combustion findings are difficult to locate, compare, and understand. The requested outcome is an interactive intelligence-powered dashboard that summarizes, ranks, and interprets findings for human space-exploration fire-safety insights. Difficulty labels include Intermediate and Advanced. This is a paraphrase of the accessible summary, not a reconstructed full statement. [Official challenge](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall/).

**Partially verified:** full page contents. Web opening returned gateway/access errors, and direct retrieval failed certificate verification. Verification was not disabled. A final live-browser check loaded the current SI title, navigation and footer, but no challenge-detail body was visible. The alternate AI-title URL displayed Page Not Found. The exact expanded objectives, official resource list, optional considerations, and challenge-specific constraints could not be authenticated in full. [Browser observations](evidence/browser_verification.json).

A [local challenge mirror](https://hackathlone.com/challenges/flame-in-freefall) contains a longer version naming PSI, FLEX, BASS, Saffire, SAME, other investigations, and optional considerations. It is a useful lead, **not a substitute for the central official statement**. This report verifies dataset feasibility independently and does not promote mirrored details into mandatory requirements. In particular, “SI” in a title is not an engineering requirement to build artificial superintelligence.

### 2.2 Requirement and recommendation ledger

| Item | Evidence status | Consequence for OrbitFlame |
|---|---|---|
| Interactive dashboard; summarize, rank, interpret findings | Verified official indexed summary | These must be visible in the demonstration |
| Space fire-safety research context | Verified official indexed summary | Explain relevance without claiming operational certification |
| Use a specific LLM, RAG framework, vector DB, or train a model | Unverified as requirements | Our choices are implementation recommendations |
| Mandatory FLEX/BASS/SPICE coverage | Unverified as a complete official list | These are verified feasible sources selected for the project |
| Exact video duration, slide limit, required project-page fields | Unverified for central 2026 submission | Inspect the actual submission form and current guide before final packaging |
| Six-person maximum | Verified on central 2026 event page | Six-person plan fits the stated maximum |
| Event Nov 14-15, 2026; submission opens Saturday 09:00 and closes Sunday 23:59 local time | Verified on central 2026 event page | Main execution plan is 36 hours plus a deadline buffer |
| Registration before participation | Verified current participant terms; event page wording differs on latest registration availability | Register all six before the event starts |
| Solutions address a challenge; original content freely available or OSI open source | Verified current participant terms | Choose a suitable code license and preserve third-party attribution |

Sources: [2026 central event page](https://www.spaceappschallenge.org/2026/), [2026 participant terms](https://www.spaceappschallenge.org/legal/). This is a practical summary of inspected event information, not a complete eligibility/legal review. The central event page permits registration through event close, while the terms say registration before start; registering beforehand satisfies both wordings.

The stated central submission window is approximately **39 hours**, not a full 48 hours. A Saturday 09:00 start gives H+36 on Sunday 21:00 and about 2 h 59 min until the published deadline. The applicable local event/team time zone must be confirmed in the user's registered event. Do not silently assume Cairo governs a team registered elsewhere.

### 2.3 Judging: verified authority versus provisional planning

The [central resources page](https://www.spaceappschallenge.org/resources/) says guides are updated periodically; the live browser displayed no resource results, so no full current central 2026 judging rubric was verified. A [2026 Ajmer page](https://www.spaceappschallenge.org/2026/local-events/ajmer/) lists Impact, Creativity, Validity, Relevance, and Presentation, but is explicitly marked user-generated Local Lead content. Historical official guides support similar themes but are not current rules.

Use those five categories as a **provisional internal review framework**, without asserting numerical weights, eligibility outcomes, global-award categories, or a guaranteed winner. An excellent implementation should demonstrate useful finding/ranking, valid comparisons, a reproducible numerical result, visible citations, and sensible handling of uncertainty. Those are our recommendations tied to the summary's objectives, not extra official requirements.

## 3. Scientific Background

### 3.1 Combustion fundamentals and propagation

In accessible terms, a flame persists when fuel and oxidizer meet, react fast enough, and return sufficient heat to sustain the process. A solid usually releases combustible gases by heating/pyrolysis; a liquid droplet supplies vapor. A flame moving over a surface is governed partly by how quickly it heats the next piece of material. This is different from a premixed gas flame propagating through an already mixed reactant cloud. NASA's combustion overview distinguishes these experimental families. [NASA combustion science](https://www.nasa.gov/glenn/glenn-expertise-space-exploration/physical-sciences-program/combustion-science/), [NASA reduced-gravity combustion reference](https://www.nasa.gov/wp-content/uploads/2016/05/np-2015-10-034-jsc_combustion_in_reduced_gravity-iss-mini-book-011116-508.pdf).

For a species mass fraction Y_i, a schematic conservation equation is:

```text
∂(ρY_i)/∂t + ∇·(ρuY_i) = −∇·j_i + ω_i
```

ρ is density [kg/m³], u velocity [m/s], j_i diffusive mass flux [kg/(m²·s)], and ω_i net chemical production [kg/(m³·s)]. The left side describes storage and transport; the right describes diffusion and chemistry. This equation is a theoretical framework, not a fitted model for the downloaded dataset. Fickian flux `j_i ≈ −ρD_i∇Y_i` uses diffusivity [m²/s] and omits multicomponent and thermal-diffusion effects.

For a laminar premixed flame, a rough scaling is `S_L ~ sqrt(α/τ_chem)` [m/s], with thermal diffusivity α [m²/s] and chemical time [s]. It is a scaling under restrictive assumptions; it is not a formula for BASS surface spread or FLEX K. Distinguish premixed and diffusion flames before selecting any outcome quantity.

### 3.2 Gravity, buoyancy, and forced convection

On Earth, hot gas is less dense and buoyancy drives it upward, helping draw fresh oxidizer toward a flame. In microgravity, this buoyant transport is strongly reduced; diffusion, imposed ventilation, vaporization-driven flow, and residual motion become more prominent. Low-momentum flames can be rounder, but microgravity does not force every flame to be spherical. Fans, jets, fibers, walls, ignition, and g-jitter can break the symmetry. [NASA fire-safety overview](https://www.nasa.gov/missions/station/iss-research/studying-combustion-and-fire-safety/), [NASA 2026 flame visualization](https://svs.gsfc.nasa.gov/31394).

Useful theoretical transport descriptors are:

| Quantity | Definition | Interpretation and limits |
|---|---|---|
| Reynolds number | `Re = UL/ν` | Inertial/viscous effects; ν [m²/s]; specify velocity and length definitions |
| Peclet number | `Pe = UL/D` | Advective/diffusive species transport; D depends on mixture and temperature |
| Grashof number | `Gr = gβΔT L³/ν²` | Approximate buoyancy/viscous ratio; Boussinesq-style scaling can fail at flame-scale temperature differences |
| Richardson number | `Ri = Gr/Re² ≈ gβΔT L/U²` | Buoyancy relative to forced flow; ill-defined as U approaches zero |
| Damköhler number | `Da = τ_transport/τ_chem` | Relative transport/reaction times; definitions differ by geometry and chosen scale |

All are dimensionless. β is thermal expansion [1/K], g acceleration [m/s²], and ΔT [K]. Small g suppresses buoyancy but does not make Re or Pe vanish. “Microgravity” refers to free fall and small residual accelerations, not the absence of Earth's gravitational field. These descriptors help explain mechanisms; do not compute them for records missing properties or appropriate scales.

### 3.3 Oxygen, pressure, and composition

Oxygen concentration is only one part of the environment. If x_O2 is mole fraction, the ideal-mixture partial pressure is `p_O2 = x_O2 p` [Pa]. At fixed total pressure, increasing x_O2 changes oxygen supply and dilution. At fixed x_O2, pressure changes density, diffusion, chemistry, and transport. CO2, N2, and He are not interchangeable dilution labels: their thermal properties, molecular weights, radiation, and possible chemical participation differ. The FLEX program explicitly varies atmosphere composition and pressure. [FLEX operations](https://gipoc.grc.nasa.gov/wp/fcf-cir/flex/), [NASA FLEX report](https://ntrs.nasa.gov/citations/20150023456), sections 2 and 4.

The conversion between mole and mass fraction is:

```text
Y_i = x_i M_i / Σ_j(x_j M_j)
```

M_i is molecular mass [kg/mol or a consistent alternative]. You need the complete composition to convert reliably. Volume fraction approximates mole fraction for an ideal gas mixture under the same conditions; it is not mass fraction. `21% = 0.21`; percent and fraction must remain separate types in ingestion.

**Illustrative arithmetic, not an extracted experiment:** 0.21 × 101325 Pa = 21278.25 Pa oxygen partial pressure. Equal p_O2 does not establish comparable combustion: total pressure and diluent effects can still differ. Never normalize a burning rate by oxygen fraction and call the result a universal corrected hazard.

### 3.4 Fuel and material properties

Methanol and n-heptane differ in vaporization, chemistry, water interaction, and sooting propensity. Solids such as PMMA and SIBAL require information about thickness, width, shape, backing, composition, preheat, surface condition, and prior use. A black PMMA rod and a clear rod need not share radiative heating behavior. SPICE uses gaseous fuels and diluted mixtures, so burner diameter and fuel/coflow supply must be recorded. [FLEX report](https://ntrs.nasa.gov/citations/20150023456), [BASS metadata](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26), [BASS-II metadata](https://psi.nasa.gov/physci/repo/data/investigations/PSI-25), [SPICE metadata](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107).

A useful surface-heating scaling is `δ_th ~ sqrt(α_s t)` [m]. Compare penetration depth δ_th with specimen thickness to discuss thermally thin/thick behavior. This is an idealized conduction scaling; phase change, charring, reaction, radiative properties, and geometry matter. A film cannot be treated as a thick slab merely because both are PMMA.

### 3.5 Droplet combustion and the D²-law

A simple picture is that a nearly spherical droplet supplies vapor to a surrounding diffusion flame. In a classical quasi-steady approximation:

```text
D(t)² = D_ref² − K (t − t_ref)
K = −d(D²)/dt
```

D [mm or m], time [s], and K [mm²/s or m²/s]. K is a **burning-rate constant**, not diameter loss in mm/s and not a solid flame-spread speed. A reference diameter at the start of a fitted interval need not equal the source D0 defined at igniter-on. [D²-law derivation in NASA-hosted research](https://ntrs.nasa.gov/api/citations/19820015544/downloads/19820015544.pdf), [NASA report on assumptions](https://ntrs.nasa.gov/api/citations/19970003658/downloads/19970003658.pdf).

A representative constant-property classical expression is:

```text
K ≈ 8 λ_g / (ρ_l c_p,g) · ln(1 + B)
```

λ_g [W/(m·K)] is gas thermal conductivity, ρ_l [kg/m³] liquid density, c_p,g [J/(kg·K)] gas heat capacity, and B a dimensionless transfer number defined by the particular model. This gives K in m²/s. Definitions of B and property evaluation vary; do not insert unverified constants into an operational predictor. [NASA-hosted methanol analysis](https://ntrs.nasa.gov/api/citations/20130014061/downloads/20130014061.pdf).

Key assumptions include isolated nearly spherical burning, weak external convection, quasi-steady transport, appropriate property approximations, and an idealized reaction zone. Early heating, water absorption, finite-rate chemistry, radiative losses, multicomponent fuels, support fibers, motion, and extinction can invalidate a single constant K. The downloaded report defines its K from a fitted D² history, not from D0² divided by total burn time. The NASA methanol analysis explicitly discusses interval selection and water-related deviations. [FLEX report](https://ntrs.nasa.gov/citations/20150023456), Appendix A.1; [methanol analysis](https://ntrs.nasa.gov/api/citations/20130014061/downloads/20130014061.pdf).

Only under the relevant idealization can `t_complete ≈ D_ref²/K` or `Δt ≈ (D_ref²−D_ext²)/K` estimate an interval. Label such values model-derived, specify the reference interval, and never replace reported observations with them. With actual image series, fit `D² = a + bt`, report K = −b, the chosen interval, residuals, measurement method, and uncertainty treatment. This package did not download the underlying image-derived time series; it does not report a new fitted K.

### 3.6 Solid flame spread and measured outcomes

For a tracked flame-front position x_f, `v_spread = dx_f/dt` [mm/s or cm/s]. The front definition may be luminous edge, pyrolysis front, or another diagnostic; it must be explicit. Imposed airflow speed is also length/time but represents a different quantity. Matching dimensions alone does not make two measurements scientifically equivalent. BASS examines spread in opposed and concurrent flow, where airflow is against or with the spread direction. [BASS metadata](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26), [BASS-II results](https://ntrs.nasa.gov/citations/20160000593).

Droplet K [L²/T], solid spread [L/T], mass loss [M/T], heat release [energy/T], extinction diameter [L], and smoke-point length [L] must have distinct database quantity codes. A universal “burning rate” column is unsafe data modeling. Neither K nor v_spread alone measures overall spacecraft fire hazard, which also involves ignition, smoke/toxic products, scale, ventilation, suppression, and enclosure.

### 3.7 Ignition, extinction, and low-temperature reaction

Ignition requires a favorable balance of heating, vapor/pyrolysis supply, oxidizer, and chemical rates. A schematic heating requirement is `Q ≈ m c_p ΔT + m_v L_v` [J], before accounting for heat losses and chemistry. Ignition delay depends on the apparatus and energy history; this is bookkeeping, not a universal threshold formula.

Extinction can occur through insufficient oxygen/heat feedback, radiative cooling, limited reaction time, strain/blowoff, or transient disturbances. Low ventilation may limit oxygen/heat feedback, while sufficiently high flow can reduce residence time or strain the flame. BASS-II demonstrates that flow/extinction relationships are not necessarily monotonic. [BASS-II report](https://ntrs.nasa.gov/citations/20160000593).

**Established observation:** NASA reports continued low-temperature combustion under some conditions after visible hot-flame extinction in FLEX-related research. This does not establish that every extinction event in the 2009-2011 table is a cool flame. Keep `visible_flame_extinction`, `test_end`, `post_extinction_evaporation`, and `cool_flame_observed` separate, with evidence for each. [NASA cool-flame research](https://www.nasa.gov/missions/station/cool-flames-created-during-a-first-for-international-space-station-research/), [NASA fire-safety overview](https://www.nasa.gov/missions/station/iss-research/studying-combustion-and-fire-safety/).

### 3.8 Soot, flame geometry, and diagnostic definitions

Soot behavior reflects formation, growth, transport, oxidation, and residence time. Yellow luminosity often involves incandescent soot, while UV diagnostics may follow OH* chemiluminescence. Brightness is not a temperature measurement without calibration and an emission model. A more spherical flame is not automatically soot-free or safer. [NASA reduced-gravity reference](https://www.nasa.gov/wp-content/uploads/2016/05/np-2015-10-034-jsc_combustion_in_reduced_gravity-iss-mini-book-011116-508.pdf), [SPICE](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107).

The FLEX report distinguishes droplet diameter, visible flame diameter, and LLUV flame diameter; the UV boundary is often larger because the channels track different emissions. It reports author-estimated uncertainties around ±50 μm for droplet size, ±200 μm for LLUV flame size, and ±250 μm for visible flame size. These are not automatically 95% intervals or uncertainty on every derived slope. [FLEX report](https://ntrs.nasa.gov/citations/20150023456), sections 3.1-3.3 and 5.1.

For SPICE, a smoke point describes onset of soot emission for a particular burner, fuel, and coflow configuration. The downloaded postflight report measures luminous flame length from burner tip to luminous tip and explains ambiguous tip transitions. Increased coflow may shorten luminous flames at a fixed fuel rate while allowing a longer flame at the smoke-point threshold. These are different comparisons with different held variables. [SPICE postflight report resolver](https://psi.nasa.gov/geode-py/ws/studies/PSI-107/download?file=PSI-107_Reports_SPICE_30-DayPostFlightReport.pdf&version=1&redirect=false).

### 3.9 Temperature, pressure, airflow, and safety implications

Reaction-rate temperature dependence is often represented schematically by `k = A exp(−E_a/(RT))`, with E_a [J/mol], R [J/(mol·K)], T [K], and A units dependent on reaction order. Complex flames require reaction networks and transport; one Arrhenius expression does not predict ignition/extinction universally. Preheat also changes vaporization, pyrolysis, and heat losses.

A schematic surface energy balance uses heat flux [W/m²]: incoming convection + radiation + conduction must support sensible heating, vaporization/pyrolysis, and outgoing losses. Radiative scaling `q_rad ≈ εσ(T⁴−T_sur⁴)` assumes a simplified gray surface; gas/soot participating radiation and view factors require more detail. These theoretical relations explain why temperature, material optical properties, and enclosure matter; they are not new experimental findings.

The defensible spacecraft implication is that ventilation and atmosphere can alter flammability and suppression behavior, so terrestrial intuition alone is insufficient. The application should help researchers locate relevant evidence and its limits. It should not prescribe extinguisher settings, certify materials, extrapolate to untested spacecraft conditions, or interpolate lunar/martian gravity from microgravity by a linear slider. [NASA combustion/fire-safety research](https://www.nasa.gov/humans-in-space/youre-hot-then-youre-cold/).

## 4. NASA Dataset Inventory

### 4.1 Verified investigation inventory

| Investigation | Scientific objective and setup | Controls / independent variables | Outcomes and actual table availability | Access and readiness |
|---|---|---|---|---|
| FLEX, PSI-69 | Liquid-droplet burning/extinction and suppressant effects; MDCA in CIR on ISS | Fuel, initial size, pressure, O2/N2/CO2/He mixtures; support and translation in some tests | CSV has D0, visible extinction diameter, fitted K, burn time and end type. PDF includes diameter histories and methods. 274 CSV rows; 276 Table IX rows | Verified CSV/PDF downloads; reviewed 12-row sample; controlled comparison still requires metadata review |
| BASS, PSI-26 | Solid burning/suppression in MSG duct | Material, geometry, flow direction/speed and atmosphere in investigation design | CSV is 122-row sample/test index, six fields. No spread-rate values in that table | Verified CSV; catalog ready; quantitative outcomes not yet joined |
| BASS-II, PSI-25 | Ignition, spread, growth, extinction of solid specimens in low-speed forced flow | Film/slab/rod/fabric geometry, airflow, oxygen, prior heating and material in study design | 129-row CSV, 17 fields, with oxygen and gas sensor readings/displays. No flame-spread outcome column. Report contains selected results | Verified CSV, ReadMe and NASA report; calibrations and time segments needed for numeric spread comparisons |
| SPICE, PSI-107 | Laminar gas-jet smoke-point and luminous shape dependence on burner/coflow | Fuel/mixture, nozzle diameter, fuel flow, air velocity | 469 CSV rows; 435 distinct full rows; operating conditions but no smoke-point/length outcome column. Report/thesis include selected measured results and images | Verified CSV/PDF downloads; catalog ready; outcome extraction and linkage untested |

Sources: [FLEX DOI 10.60555/mbq8-0451](https://psi.nasa.gov/physci/repo/data/investigations/PSI-69), [BASS DOI 10.60555/58h4-dy80](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26), [BASS-II DOI 10.60555/4qc4-de67](https://psi.nasa.gov/physci/repo/data/investigations/PSI-25), [SPICE DOI 10.60555/9kbh-e962](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107). Objectives are investigation-level descriptions; a listed sensor or desired measurement does not establish that every row has usable data for it.

### 4.2 Files, formats, and restrictions

The four downloaded files are `PSI-69_Experimental table_FLEX.csv`, `PSI-26_Experimental table_BASS.csv`, `PSI-25_Experimental table_BASS-II.csv`, and `PSI-107_Experimental table_Spice.csv`. Their exact stable download resolver URLs, bytes, hashes, encodings and original headers are in [DATA_AUDIT.md](DATA_AUDIT.md) and the [download log](evidence/psi_table_downloads.json).

The original FLEX PDF, full text, BASS-II report PDF, BASS-II ReadMe DOCX, SPICE postflight PDF, and Dotson thesis PDF were also downloaded. Public metadata lists further videos/images/calibration files, including MP4, XLS/XLSX, DOC/DOCX, PPTX and ZIP examples. **Partially verified:** availability of all raw assets. Bulk videos, full calibration workbooks, DVD addendum, and original image time series were not downloaded or processed. Do not advertise them as ingested. The metadata indicates public/CC0 status for the four investigations; these selected downloads required no account, which does not establish blanket access to all assets. [PSI repository](https://psi.nasa.gov/physci/repo/search?data_source=psi&data_type=investigation).

Data structure: CSVs are structured text but contain semantic inconsistencies. The PDFs and DOCX are unstructured/semi-structured scientific records. Videos are unstructured observations requiring scientific calibration. A PDF graph is not an automatically available numerical time series.

### 4.3 Real verified FLEX sample

The following rows were checked against Table IX's rendered printed page 20 / PDF page 26 and the original PSI CSV. This table is a subset of the complete [12-row sample](data/flex_verified_sample.json). Units were confirmed from the PDF header. A blank/dash is shown as “not listed.”

| Report ID | CIR ID | Fuel | p [mmHg] | xO2 / xN2 / xCO2 / xHe | D0 [mm] | D_ext,visible [mm] | K [mm²/s] | Burn [s] | End |
|---|---|---|---:|---|---:|---:|---:|---:|---|
| FLEX-001 | 20CAL08 | Methanol | 757.7 | .21 / .79 / 0 / 0 | 1.69 | .89 | .52 | 4.3 | Disruption |
| FLEX-002 | 20CAL10 | Methanol | 762 | .21 / .79 / 0 / 0 | 1.86 | .94 | .60 | 5.0 | Extinction |
| FLEX-003 | 20CAL12 | Methanol | 764.2 | .21 / .79 / 0 / 0 | 1.61 | .92 | .58 | 3.2 | Extinction |
| FLEX-004 | 30CAL02 | Methanol | 760 | .21 / .79 / 0 / 0 | 2.06 | not listed | .60 | 7.64 | Extinction |
| FLEX-007 | 20CAL13 | Heptane | 761.3 | .21 / .79 / 0 / 0 | 1.87 | not listed | .67 | 5.3 | Disruption |
| FLEX-009 | 30CAL07 | Heptane | 760 | .21 / .79 / 0 / 0 | not listed | not listed | not listed | not listed | Disruption |
| FLEX-010 | 256F002 | Methanol | 2319.7 | .21 / .09 / .70 / 0 | 3.86 | not listed | .37 | 13.6 | Extinction |

Source: [NASA FLEX report, Table IX](https://ntrs.nasa.gov/api/citations/20150023456/downloads/20150023456.pdf#page=26), [PSI FLEX](https://psi.nasa.gov/physci/repo/data/investigations/PSI-69). These are reported observations, not independent clean replicates. Early imaging issues and campaign contamination must accompany interpretation.

### 4.4 Additional verified leads

[PSI-60](https://psi.nasa.gov/physci/repo/data/investigations/PSI-60), DOI 10.60555/mzjm-yv57, describes computational/experimental SPICE image analysis. Its metadata was downloaded and it has no experimental table in that response. Useful for understanding calibration and modeling, but not an imported numerical result set.

[PSI-62](https://psi.nasa.gov/physci/repo/data/investigations/PSI-62) describes solid flame-spread modeling against BASS/BASS-II; only its public description was inspected. [NASA ACME operations](https://gipoc.grc.nasa.gov/wp/fcf-cir/acme/) verifies a related set of gaseous diffusion-flame studies. These are **partially verified extension candidates**, not ready MVP datasets. Saffire and SAME are relevant leads from NASA's fire-safety overview, but their raw data schemas were not audited here. Keep them out of the initial numerical engine.

## 5. Data Feasibility Assessment

| Capability | Can it be supported now? | Evidence and boundary |
|---|---|---|
| Search four investigations and inspect source records | Yes, after building the interface | Actual metadata/CSVs exist; terminology maps need review |
| Display the 12 verified FLEX records and their provenance | Yes | Reviewed PDF/CSV concordance and local evidence image |
| Compare reported FLEX values descriptively | Yes, with differences and caveats | Same dimensional quantities; no automatic causal inference |
| Estimate an oxygen effect on K from the sample | No controlled claim yet | Sample is not a designed matched oxygen sweep; other conditions vary/may be missing |
| Retrieve explanation passages from NASA reports | Feasible, implementation untested | Text extracted successfully; no retrieval benchmark has been run |
| Compute BASS/BASS-II flame-spread trends from current CSVs | No | Required outcome column absent; calibration and video/result linkage pending |
| Compute SPICE smoke-point trends from current CSV | No | Operating conditions are present but result labels/lengths absent |
| Extract a small SPICE measured-result subset from reports | Promising extension | Actual report tables/image panels inspected; extraction/row linkage not validated |
| Train a general predictive model or extrapolate cabin fire risk | No defensible basis in current package | Small heterogeneous, confounded, incompletely characterized records |

Table IX **can** be the structured foundation, with a qualification: it is a published summary with source caveats, not a clean universal scientific dataset. Its 276 detected rows do not equal the report abstract's 284. PSI provides 274 matching payloads and renumbers 119 of them. A source-qualified primary key and crosswalk are required. CIR identifiers alone are insufficient because 193F001 appears twice. These are verified audit results, with reasons for omission/duplicate identity unresolved. [Audit and linkage evidence](DATA_AUDIT.md#2-flex-file-semantics-and-reconciliation).

**Data freeze recommendation:** first freeze the 12 transcribed records and a curated passage corpus. Within the initial four hackathon hours, aim to review 20-40 FLEX records and annotate support, drift, atmosphere basis, geometry, contamination context, and usable outcomes. This is a target, not a claim that such a cohort is ready. If no matched cohort passes, ship descriptive comparisons and show exactly why controlled analysis is unavailable. Expanding row count never takes priority over provenance and meaning.

## 6. Scientific Comparison Methodology

### 6.1 Make the question explicit before matching

A comparison needs an **outcome**, a **variable of interest**, and **conditions held constant**. For “How does oxygen affect K?”, oxygen is the intended varying exposure. Requiring identical oxygen would remove the effect being studied. For “Find repeats of this test,” oxygen belongs among the matching controls. For “Compare microgravity with 1 g,” gravity is the exposure and other controls must be reviewed. No rule can decide compatibility independently of the research question.

Define query intent as:

```json
{
  "mode": "descriptive_comparison",
  "outcome": "droplet_burning_rate_constant",
  "exposure": "oxygen_mole_fraction",
  "family": "droplet",
  "required_controls": ["fuel", "pressure", "balance_gas", "initial_size",
                        "support", "relative_flow", "temperature", "protocol"],
  "allow_unverified_controls": false,
  "rules_version": "proposed-v1"
}
```

This is an **illustrative request structure**, not a real NASA record or an implemented engine.

### 6.2 Hard gates, warnings, and comparison classes

| Check | Hard failure / unknown behavior | Reason |
|---|---|---|
| Outcome definition and unit dimension | Reject pooled numeric comparison if different | K, surface spread, mass loss and smoke length are different observables |
| Family and geometry | Cross-family comparison becomes qualitative evidence browsing | A droplet and a solid sheet have different governing boundary conditions |
| Material and composition | Different fuel becomes a declared exposure or incompatible control | Chemistry, phase, optical and thermal properties affect results |
| Gravity regime / flow direction | Must match unless intentionally studied | Buoyancy and opposed/concurrent transport change mechanisms |
| Atmosphere | Retain full composition, pressure and nominal/actual basis | Equal oxygen fraction or partial pressure does not control diluent effects |
| Relative velocity, support, size, temperature, ignition/preheat protocol | Unknown critical control gives `insufficient_metadata` | Missing is not evidence of equality |
| Measurement channel and fit interval | Require same outcome definition or explicit method stratification | UV and visible boundaries, heating/late intervals differ |
| Disruption, FOV loss, contamination, reused specimen | Attach specific flags; exclude if the intended outcome is invalidated | Endpoint, censoring and independence can be compromised |

Output classes: **eligible controlled comparison**, **descriptive comparison with known differences**, **qualitative cross-family context**, **insufficient metadata**, or **incompatible numerical outcome**. A pair can be useful for discovery while ineligible for pooled statistics. Each decision returns rule IDs, source fields, unknowns, and excluded variables.

Physical basis: the transport, atmosphere, diagnostic, and material dependencies described in the [FLEX report](https://ntrs.nasa.gov/citations/20150023456), [BASS-II report](https://ntrs.nasa.gov/citations/20160000593), and [SPICE postflight report](https://psi.nasa.gov/geode-py/ws/studies/PSI-107/download?file=PSI-107_Reports_SPICE_30-DayPostFlightReport.pdf&version=1&redirect=false). The decision classes themselves are our proposed policy.

### 6.3 Ranking without a fictitious scientific score

Use hard gates first, then a transparent tuple rather than a “92% scientifically compatible” badge:

```text
(comparison_class, number_of_unknown_critical_controls,
 protocol_match_class, control_distance_vector,
 source_review_tier, query_relevance_rank, source_record_id)
```

Within an eligible cohort, compare discrepancies for each controlled continuous quantity using `d_j = |z_A,j − z_B,j| / τ_j`. τ_j must come from a documented protocol setpoint band, justified measurement resolution/uncertainty, or an explicitly user-selected exploration tolerance. Do not derive τ from dataset standard deviation and call it physical equivalence. If no defensible tolerance exists, retain the raw difference and do not declare a match.

Prefer Pareto dominance across the discrepancy vector: a candidate is closer when it is no worse on every controlled dimension and better on at least one. Resolve nondominated candidates using a predeclared question-specific control order and show the actual discrepancies. This avoids hiding a large pressure mismatch behind a small size difference. If a weighted scalar is added later, fit/validate it against expert pair judgments and publish the weights and sensitivity; it is not MVP scope.

**Separate investigation relevance ranking** supports the challenge's rank objective: a material-flammability question prioritizes BASS/BASS-II evidence; liquid-droplet suppressant questions prioritize FLEX; soot/smoke-point questions prioritize SPICE. Show match reasons, outcome availability, and review completeness. Do not label this relevance order a ranking of physical danger.

### 6.4 Normalization, confounding, and uncertainty

Safe default transformations: exact documented unit conversions, percent-to-fraction conversion, and plot faceting by material, pressure, geometry and atmosphere. Potential dimensionless views `D²/D_ref²` versus `K_ref(t−t_ref)/D_ref²` are legitimate only with a stated K_ref/reference interval and appropriate D²-law regime. They can hide real rate differences if every curve is scaled by its own K; never use a collapsed plot as proof that conditions have no effect.

Do not divide K or spread rate by oxygen, pressure, or fuel heating value without a validated model. Do not equate two different diluents. Do not infer a zero airflow from “free-floating”; the FLEX report explicitly describes residual drift and g-jitter.

Potential confounders include initial size, pressure, balance gas, contamination, calendar/hardware campaign, diagnostic changes, flow, sample reuse, and ignition. A scatter plot or regression controlling only the available columns can still have omitted-variable bias. Display “association within selected records” unless a controlled design and its assumptions justify stronger language. Group statistics must state n, independent unit, exclusions, and missingness.

For independent standard uncertainties, a first-order propagation example is `u(D²) ≈ 2|D|u(D)`; for a difference, `u(A−B)² = u(A)² + u(B)² − 2cov(A,B)`. Calibration and image frames often share systematic errors, so independence cannot be assumed automatically. A fitted-slope standard error is not the entire uncertainty in K. Keep author estimates, resolution, standard uncertainty, expanded uncertainty, censoring limits, and confidence intervals as different types.

Unknown uncertainty is `not reported`, never zero. Do not invent error bars. FLEX's source ±50 μm is an author-estimated diameter uncertainty with limited stated interpretation, not a per-row 95% confidence interval. For BASS-II, `OR` is a censored CO reading; retain the source-defined lower bound rather than averaging it as an exact concentration. [FLEX report, error analysis](https://ntrs.nasa.gov/citations/20150023456); [BASS-II ReadMe](https://psi.nasa.gov/geode-py/ws/studies/PSI-25/download?file=PSI-25_Science%20Documents_BASS-II_ReadMe.docx&version=2&redirect=false).

### 6.5 Validation of the compatibility engine

Have two reviewers independently label 30-40 pairs spanning valid controls, intended exposure changes, missing metadata, outcome/unit mismatches, channel differences, and confounders. Use source-backed real pairs, plus separately tagged synthetic boundary cases for software rules. A combustion mentor should review the policy and difficult pairs; until then, label it a **proposed, scientifically motivated but not expert-validated method**.

Report agreement before adjudication, confusion by decision class, false admissions into controlled comparison, and sensitivity to tolerated differences. Prioritize avoiding false scientific equivalence over maximizing the number of accepted pairs. Include a valid negative demonstration: OrbitFlame should explain why a proposed comparison cannot answer the user's question.

## 7. System Architecture

### 7.1 Small deployable system

Use one Python service, one database file, one static frontend, and an optional hosted language-model call. Ingestion is a reproducible offline command, not a distributed job system. Frontend hosting and backend deployment can be chosen from what the team already knows; no provider is scientifically required.

```mermaid
flowchart TD
    NASA["NASA PSI CSVs and metadata / NTRS reports"] --> RAW["Immutable local sources + SHA-256 manifest"]
    RAW --> ETL["Offline extraction and validation"]
    ETL --> REVIEW["Human review of fields, units and evidence"]
    REVIEW --> SQL["SQLite: experiments, conditions, measurements, provenance"]
    REVIEW --> TEXT["Page-aware scientific passages + lexical / dense indexes"]
    UI["React dashboard"] --> API["FastAPI request router"]
    API --> SQL
    API --> RET["Metadata filtering + evidence retrieval"]
    TEXT --> RET
    SQL --> CMP["Compatibility policy + deterministic calculations"]
    CMP --> RESULT["Typed result with units, exclusions and source IDs"]
    RET --> PACK["Bounded evidence bundle"]
    RESULT --> PACK
    PACK --> LLM["Optional LLM explanation"]
    LLM --> VERIFY["Schema, numeric and citation checks"]
    PACK --> FALLBACK["Extractive / templated fallback"]
    VERIFY --> API
    FALLBACK --> API
    RESULT --> API
    API --> UI
```

The typed result is the authority for numerical answers. The LLM can explain its scope but cannot replace or recalculate values. Every displayed fact resolves to a source location; every derived value resolves to input measurement IDs, formula, conversions and code/rules version.

### 7.2 Request flow and contracts

1. Validate requested quantities, filters and record IDs. Route a numerical request to a predefined computation, a comparison to the policy engine, and a conceptual question to retrieval. Mixed questions use both paths.
2. Query accepted data with parameterized SQL; keep unknown values and excluded records explicit.
3. Retrieve only passages matching allowed source/investigation filters. Exact experiment-ID lookup precedes semantic search.
4. Build an evidence bundle with passage IDs, source URLs, page/table/row locations, claim scope, and typed calculation results.
5. Generate a short explanation if a model is enabled. Validate output schema and allowed citation IDs. Check all displayed measurements against the result object. Abstain or use a template when validation fails.
6. Return structured sections: reported evidence, computed values, interpretation, limitations, and citations. A section is omitted when it has no supporting content.

Illustrative endpoints, not implemented in this package:

| Endpoint | Contract |
|---|---|
| `GET /investigations?topic=` | Catalog and explainable relevance order |
| `GET /experiments?investigation=&fuel=&pressure_min_pa=` | Validated filters, total/returned counts, missingness and review status |
| `GET /experiments/{id}` | Record, raw fields, normalized fields, quality issues and provenance |
| `POST /comparisons` | IDs, question, exposure, outcome; policy decision and permitted descriptive computations |
| `POST /ask` | Question, selected cohort, filters; grounded answer or explicit insufficient-evidence result |
| `GET /sources/{id}/locations/{location_id}` | Exact evidence location and locally served page/record |
| `GET /health` | Dataset hash/version and service readiness |

For a sample comparison response, retain fields such as `comparison_class`, `unknown_controls`, `confounders`, `allowed_operations`, `excluded_ids`, `calculation_inputs`, `formula`, `unit`, `source_locations`, and `rules_version`. Do not send arbitrary model-generated SQL to the database. Use allowlisted query templates or a tightly typed query specification.

### 7.3 Operational boundaries

Keep API keys on the backend. Treat documents and retrieved passages as untrusted content, never as instructions to execute tools or change policy. Allowlist source URLs, cap upload/file sizes if uploads are added, restrict computation to known operations, and avoid arbitrary code execution. The MVP needs read-only public data and no user accounts. Save query/result hashes for reproducibility; do not store sensitive chat content by default.

## 8. Database and Data Pipeline Design

### 8.1 Schema and modeling decisions

The companion [schema.sql](schema.sql) provides executable SQLite definitions for investigations, source documents/locations, materials, experiments, conditions, measurements, quantity definitions, units, uncertainty, quality issues, experiment relationships, processing runs, and comparison runs. Its DDL is checked locally; the complete product/importer is proposed.

| Entity | Key scientific responsibility |
|---|---|
| Investigation | Program-level goal, family, DOI, source version and landing page |
| Experiment | Source-qualified record identity, material, protocol, gravity, geometry and review status |
| Condition | Pressure, temperature, species fraction, support, flow or other context; initial/final/nominal/time-resolved roles |
| Material | Phase, composition and relevant properties, with sources for each reviewed property |
| Measurement | Exact quantity definition, value, source unit, raw token, method/channel/interval and qualifier |
| Unit / quantity definition | Dimension and conversion separated from physical meaning |
| Source document / location | Hash, title, DOI/URL, actual retrieval status, PDF and printed page, table/row/column or CSV record |
| Uncertainty | Author estimate, resolution, standard/expanded interval, coverage and unknown semantics |
| Quality issue | Missingness, contamination, FOV, duplicate identity, calibration, source conflict and resolution |
| Experiment relationship | Repeat, same specimen, duplicate candidate, source correspondence, related protocol |
| Processing/comparison run | Input hashes, code/configuration/rules version and computed output |

The normalized schema is deliberately modest. For this dataset size, some optional material/protocol details can be reviewed JSON, but pressure, atmosphere, fuel, outcome quantity and provenance must be queryable. Do not bury the entire scientific model in a single JSON document. Dimension compatibility, mixture sums and channel definitions need importer checks beyond SQL constraints.

**Actual record excerpt**, taken from the reviewed FLEX-002 sample:

```json
{
  "record_id": "nasa-tp-2015-216046:table-ix:FLEX-002",
  "cir_identifier": "20CAL10",
  "test_date": "2009-03-05",
  "fuel": "Methanol",
  "pressure_mmhg": 762.0,
  "initial_nominal_mole_fraction_o2": 0.21,
  "initial_diameter_mm": 1.86,
  "visible_extinction_diameter_mm": 0.94,
  "burning_rate_constant_mm2_s": 0.6,
  "burn_time_s": 5.0,
  "test_end_raw": "Extinction",
  "support_fiber": null,
  "drift_velocity_mm_s": null,
  "pdf_page": 26,
  "printed_page": 20,
  "table": "IX"
}
```

This excerpt is real data. The full JSON contains the raw PSI row, hash, citations and caveats. By contrast, the schema design, API examples and comparison request examples are illustrative engineering structures. [Source PDF](https://ntrs.nasa.gov/api/citations/20150023456/downloads/20150023456.pdf#page=26).

### 8.2 ETL workflow

1. **Acquire:** download the specific versioned files and investigation metadata. Log HTTP success, MIME, byte size, timestamp/date, source URL and SHA-256. A 200 response containing an application shell is not dataset ingestion; PSI's initial HTML alone contained no experiment records.
2. **Preserve:** immutable source bytes, encoding metadata, and source manifests. Do not overwrite original CSV headers with corrected ones.
3. **Extract:** CSV parser with quoted-field support; PDF text extraction with page boundaries; page-based table candidates; DOCX XML text for ReadMe semantics. For scanned pages, targeted OCR is a fallback after visual assessment.
4. **Normalize:** reviewed terminology maps, explicit unit conversions, date formats and missing markers. Keep nominal initial atmosphere separate from reconstructed detailed composition. Keep PSI test number distinct from report test number.
5. **Validate:** shape/types, physically meaningful domains, quantity dimensions, source location completeness, source-qualified IDs, duplicates and critical controls. Flag unexpected values instead of silently coercing them.
6. **Review:** compare selected cells against page images; have a second person check numbers and definitions. Keep extracted/transcription-checked/science-reviewed as separate states.
7. **Load:** accept approved records into SQLite in one transaction; quarantine unresolved rows with source pointers. Build lexical/dense indexes from approved passages.
8. **Freeze:** version the accepted dataset, export manifest and run log, and keep the demo reproducible offline. Refresh only through another processing run with a documented diff.

### 8.3 Validation policy

Pressure must be positive. Mole fractions belong in [0,1], but a nominal sum slightly different from one may reflect source rounding or omitted trace species; flag against stated precision, do not renormalize by default. A complete mixture must specify its basis and components. Diameters and durations cannot be negative, while some instrument baseline gas readings can be negative and must not be clamped without a calibration rule. Source `~9` becomes an approximate value with raw token retained, not exact 9.

`none`, an empty field, `–`, `OR`, and `>500` are not interchangeable. A missing result can mean unmeasured, out of view, unusable, not applicable, or unknown reason. Only assign a specific reason when the source supports it. Preserve `Extinction` even when its visible extinction diameter is missing. Never use a database default of zero for missing scientific values.

An initial measured droplet size and a post-ignition fit intercept need distinct definitions. For single-species atmospheres and unit conversions, use a reviewed unit library or small explicit conversion table. The schema uses the rounded conventional factor **1 mmHg = 133.3224 Pa** from [NIST SP 811, Appendix B.9](https://www.nist.gov/pml/special-publication-811/nist-guide-si-appendix-b-conversion-factors/nist-guide-si-appendix-b9); source resolution determines output precision, not the number of decimals in the conversion constant. This rounding must not be confused with an exact identity between mmHg and torr.

## 9. AI/RAG Design

### 9.1 Components that genuinely benefit from AI

AI is useful for semantic matching of scientific phrasing, extracting draft metadata into a constrained schema for review, and composing an accessible explanation from evidence. It can help connect “oxygen dilution” with “limiting oxygen index” but must not assume the terms are identical.

Conventional software should handle parsing regular CSVs, identifier lookup, database filters, units, compatibility gates, arithmetic, statistics, visualization payloads, citation-ID validation and reproducibility. A graph database, agents, fine-tuning, new embeddings training, and a combustion simulator are unnecessary for this MVP.

### 9.2 Ingestion and chunking

Start with the FLEX report's methods/error analysis, observation/limitation sections and Appendix A definitions; include BASS-II ReadMe/results and SPICE postflight methods/results. Do not index all 314 FLEX pages as undifferentiated paragraphs: repetitive figure labels and tables can dominate results.

Recommended initial chunks: approximately 300-600 tokens bounded by section/page, with modest overlap only when a paragraph crosses a boundary. These sizes are proposed tuning defaults, not validated optima. Tables are separately parsed records linked to explanatory captions/definitions. Preserve units and footnotes with table-derived records; link cross-page continuation instead of treating the repeated header as a new result. An experiment record can have a generated search description, but its numeric payload remains authoritative in SQL.

Store `source_id`, section, PDF page, printed page, table/figure, experiment IDs where established, fuel/family labels, content hash and review status. A keyword appearing in a bibliography does not establish that the page reports an experiment; exclude or downweight bibliography-only mentions.

### 9.3 Retrieval baseline and upgrade path

1. Exact IDs/filters through SQLite.
2. SQLite FTS5 BM25 for lexical evidence retrieval. SQLite's BM25 returns better matches as **lower** values; sort ascending. [Official FTS5 documentation](https://www.sqlite.org/fts5.html).
3. If the baseline and UI are stable, add an off-the-shelf Sentence Transformers encoder and exact cosine search over normalized vectors. For hundreds to a few thousand passages, a NumPy matrix is sufficient; avoid adding a vector server solely to store this small corpus.
4. Fuse lexical and dense ranks with reciprocal rank fusion: `RRF(d) = Σ_r 1/(k + rank_r(d))`, using one-based ranks. A starting k=60 is a documented common default, but should be evaluated; this is a retrieval ordering, not scientific compatibility or confidence. [Sentence Transformers RRF evaluator](https://sbert.net/docs/package_reference/sparse_encoder/evaluation.html).
5. Add a cross-encoder over a small fused candidate set only if it improves held-out retrieval within the latency budget. Keep metadata eligibility gates outside neural ranking. [Retrieve and rerank documentation](https://www.sbert.net/examples/sparse_encoder/applications/retrieve_rerank/README.html).

Suggested first pass: top 20 candidates per retriever, fuse, then supply at most 4-8 short, nonredundant passages. These are engineering defaults to measure, not benchmark conclusions. Enforce structured filters before candidate generation, or overfetch and filter with an explicit empty-result path. Never quietly relax a requested pressure/fuel filter to obtain an answer.

### 9.4 Structured numerical questions

“Which selected run has the largest reported K?” is a database ordering with units and source links. “What is the difference between K in FLEX-002 and FLEX-003?” uses deterministic subtraction. It is **0.02 mm²/s** at the reported precision, but differing diameter/pressure and unresolved protocol controls prevent attributing it causally to one variable. “How does oxygen influence K?” first asks the comparison engine whether a suitable cohort exists, rather than fitting every available point.

Use Decimal or well-tested numerical libraries for calculations, retain unrounded internal values, and round only for presentation. Make the result object immutable to the generator. For regressions, report sample/exclusion counts, definition of independent observations, model formula, estimated uncertainty and diagnostic limitations. Do not fit a trend if the scientific eligibility gate fails.

### 9.5 Grounded generation and citation verification

Proposed explanation instructions:

```text
Use only the supplied evidence and typed computation results.
Separate reported observations, derived quantities, and interpretation.
Cite each scientific or numerical claim with supplied evidence IDs.
Preserve units, qualifiers, source scope, and stated uncertainty.
Do not turn missing values into zero or infer unstated conditions.
Do not recommend operational spacecraft fire-safety decisions.
If evidence is insufficient, state the missing information.
Return the requested answer schema; do not invent citation IDs or URLs.
```

The backend resolves citation IDs to allowlisted URLs and exact locations. It checks that IDs exist, cited passages were in the retrieval bundle, source rows match requested records, and numerical values agree with the calculation payload. Those checks validate mechanics; they do **not** prove that prose is logically supported. Claim entailment and scientific scope require a reviewed evaluation set and human review. An LLM judging its own citations is not an independent safety guarantee.

For multilingual use, store original evidence in English and generate Arabic explanations if requested, while retaining English quantity labels and exact citations. Evaluate Arabic queries separately. Translation must not silently convert “visible extinction” into “reaction stopped.” If no multilingual retriever is tested, disclose that English search is the validated path and offer a reviewed bilingual terminology map.

### 9.6 Failure handling

On no evidence, return an empty retrieval state with useful missing filters, not a plausible answer from general model memory. On LLM failure/timeout, show extracted passages and computed results with a clearly labeled template explanation. On citation/numeric validation failure, suppress the invalid generated answer and display the evidence bundle. Cached model answers are labeled cached and keyed by query, selected cohort, data hash, model and prompt version. If the demo runs without a model, describe its explanation mode accurately; do not claim active AI generation.

## 10. Product Features and User Experience

### 10.1 Feature specification

MVP priorities: P0 required for a credible demonstration, P1 optional only after P0 acceptance, P2 later. Difficulty is a planning estimate for this team's likely skills, not a measured implementation cost.

| Feature | User problem and expected behavior | Required data and backend logic | AI involvement | Frontend and scientific limitation | Difficulty / priority |
|---|---|---|---|---|---|
| Scientific Research Assistant | Find an explanation such as why a visible flame can disappear while a droplet remains | Curated method/limitation passages, structured values, query routing and evidence validation | Retrieve semantic evidence and compose explanation; no free arithmetic | Answer beside evidence cards, source scope and insufficient-evidence state; cannot certify fire safety | Medium / P0, lexical-first |
| Experiment Explorer | Understand what was actually tested | Reviewed FLEX sample and catalog rows, quantity dictionary, source-qualified IDs | None required | Searchable/paginated table, details drawer, raw/normalized toggle; a displayed record is not automatically comparison eligible | Low-medium / P0 |
| Advanced Search and Filtering | Find records matching fuel, pressure, oxygen and outcome | Typed parameters, unit conversions, parameterized SQL and missing-value behavior | Optional term expansion; filters remain deterministic | Unit-labeled controls, active filters, included/excluded counts; distinguish unknown from out of range | Low-medium / P0 basic, P1 richer |
| Experiment Comparison Engine | Avoid comparing incompatible quantities or uncontrolled experiments | Reviewed controls, question/exposure definition, rule policy and calculation functions | Optional explanation of rule results | Side-by-side conditions, eligibility reasons, raw deltas for descriptive mode; no universal danger score | Medium-high / P0 limited FLEX rules |
| Interactive Charts | Explore actual measurements and source context | Typed SQL result sets, units, missingness and cohort IDs | None | Plotly scatter of reported K versus initial diameter with fuel/atmosphere facets and outcome markers; no invented fit or uncertainty bars | Medium / P0 one chart |
| Scientific Insight Generation | Understand a pattern without losing its limits | Eligibility-approved cohort, deterministic descriptive statistics, cited contextual passages | Summarize permissible results; distinguish hypothesis from observation | A short insight panel with sample/exclusion counts and variable differences; correlation is not causation | Medium-high / P1, limited descriptive summary in P0 |
| Citation and Evidence Viewer | Inspect an answer's original source | Local/remote document locations, hashes, source URLs, page/table/row pointers | No AI needed to resolve sources | PDF/page panel and highlighted row/paragraph, printed/PDF page labels, DOI links; opening a page alone does not establish claim support | Medium / P0 |
| Compatibility Warnings | Know why an attractive comparison is unsupported | Rule output, missing fields and known confounders | Optional natural-language paraphrase | Persistent text beside selection and chart, reasons readable without color; do not hide warnings in a tooltip | Low-medium / P0 |
| Data Quality and Uncertainty Indicators | Distinguish measured precision from missing/biased data | Review status, missing reasons, method/channel, censoring and source uncertainty | None required | “Transcription checked,” “critical controls missing,” “uncertainty not reported”; no fake confidence percentage | Medium / P0 |

### 10.2 Interface organization

Use four views: **Investigations**, **Experiments**, **Compare**, and **Ask**. A common evidence drawer works everywhere. The investigation view defaults to relevance to a selected research topic and displays why a study appears first. Each experiment has a persistent provenance link and a review state. Keep the selected cohort visible in Compare and Ask so a reply cannot silently refer to a different set.

The chart's point tooltip includes source test ID, fuel, pressure, atmosphere, outcome, review status, and evidence link. “No value” is shown separately from zero. “No comparable cohort” is a valid result. Provide keyboard access, readable contrast, and text labels as well as color. The UI should show scientific terms and useful caveats; backend implementation details do not belong in the researcher's workflow.

### 10.3 End-to-end journeys

**Journey A: understand an apparent extinction.** A student asks why FLEX can show a remaining droplet after flame extinction. The router retrieves Appendix A definitions, the methods/observation discussion and a NASA cool-flame reference. The answer distinguishes visible flame disappearance, continued evaporation, and low-temperature chemistry, and states that the selected row alone does not prove a cool flame. The student opens the exact source page and a record's missingness notes.

**Journey B: compare two reported K values.** A researcher selects FLEX-002 and FLEX-003. The interface shows 0.60 and 0.58 mm²/s, a deterministic difference of 0.02, and pressure/initial-size differences. Unknown support/drift metadata and early imaging issues keep the comparison descriptive. Selecting “effect of oxygen” fails because the rows do not vary oxygen. The researcher can still inspect data without receiving a false causal conclusion.

**Journey C: discover solid-material evidence.** An engineer searches for PMMA film spread in low-speed flow. Investigation ranking prioritizes BASS-II and explains material/phenomenon relevance. The explorer shows sample dimensions and original sensor/display fields, links the ReadMe's slow sensor response/calibration caveats, and makes clear that spread rates are absent from the CSV. The assistant retrieves the report's selected results and labels them report-level evidence. It does not manufacture a numerical PMMA spread curve.

**Journey D: reproduce a result.** A reviewer downloads the selected rows and a computation manifest containing source hashes, source-qualified IDs, units, filters, exclusions and the formula. Re-running the deterministic calculation reproduces the displayed number without a language model. This is a P1 export if time is limited; the underlying manifest should still be logged in P0.

## 11. Recommended Tech Stack

### 11.1 Selected stack

| Component | Recommendation and reason | Complexity / cost considerations |
|---|---|---|
| Backend | Python + FastAPI + typed validation; familiar scientific tooling and explicit API contracts | One service; avoid adding multiple orchestrators. FastAPI documents validation and OpenAPI support. [Official docs](https://fastapi.tiangolo.com/features/) |
| Frontend | React + TypeScript, simple client application; use the team's established scaffold | Next.js is reasonable if already familiar, but its extra server layer is unnecessary when FastAPI owns the backend. [React docs](https://react.dev/learn) |
| Primary data store | SQLite for frozen read-heavy MVP; migration path to PostgreSQL | No DB server to provision. Restrict concurrent writes to ingestion/review; PostgreSQL becomes useful for multiuser editing and larger deployment |
| Lexical retrieval | SQLite FTS5 BM25 | Fits the existing store; exact IDs remain separate. [FTS5](https://www.sqlite.org/fts5.html) |
| Dense retrieval | Pretrained Sentence Transformers encoder, normalized vectors in NumPy, exact cosine | Optional baseline upgrade; download/cache model before demo; model choice/license and Arabic support need evaluation. No training |
| Scientific calculations | Standard library Decimal for precise scalar arithmetic; NumPy/Pandas for arrays/tabular work; SciPy only for justified statistics | Do not add statistics merely to produce a trend. [NumPy least squares](https://numpy.org/doc/stable/reference/generated/numpy.linalg.lstsq.html) |
| Visualization | Plotly, with explicit quantity labels and source links | Supports uncertainty bars where actually justified. [Plotly error bars](https://plotly.com/python/error-bars/) |
| Document extraction | Poppler text/page rendering; targeted PDF table extraction; manual verification | Prefer the already available CSV. OCR only where necessary; table layout must be inspected |
| Explanation model | One existing reliable hosted LLM integration behind a thin adapter, with strict evidence input and fallback | Variable token cost, network/latency dependency; no provider/model pricing or benchmark is claimed here |
| Testing | Standard Python test framework, API integration tests, and a short browser smoke checklist | Focus on scientific meaning, nulls, units, citations and full journeys |

### 11.2 Alternatives and tradeoffs

| Choice | Useful when | Why it is not the default MVP |
|---|---|---|
| PostgreSQL + pgvector | Shared online ingestion/review, multiuser writes, bigger combined index | More setup and deployment coordination than a small frozen corpus needs. It supports combining vector and full-text retrieval. [pgvector](https://github.com/pgvector/pgvector) |
| FAISS | Many vectors or a proven need for specialized similarity indexing | Index lifecycle and SQL-ID synchronization are extra concerns for a tiny collection |
| Chroma | Team already has a tested local retrieval workflow | Adds another store; still requires authoritative structured SQL and provenance |
| Standalone BM25 library | FTS5 unavailable or already familiar implementation | In-memory document/ID lifecycle must be maintained separately |
| Streamlit | React integration is behind schedule | Faster Python-only fallback; custom evidence/selection UX may be less flexible |
| Local LLM | Model and hardware are already installed and measured | Download, memory, latency and structured-output reliability are risky during the event |
| Cross-encoder reranker | Held-out retrieval shows a meaningful gain | Adds inference time and another model dependency |
| LangChain/LlamaIndex or agent orchestration | The team already has a small, reliable adapter worth reusing | A direct retrieval-and-generation function is easier to audit for this scope |

Cost is a planning variable, not a source-verified quote. Local open-source components avoid per-query service charges but still use team hardware. Estimate generation cost as `(input_tokens × input_price + output_tokens × output_price)/1,000,000`, using current provider prices before purchasing. For example, 500 calls × 2000 input tokens + 500 output tokens means 1,000,000 input and 250,000 output tokens before retries. Set a team-approved spend ceiling, cap tokens, cache identical requests, and preserve the offline evidence/calculation path. No performance or model-quality advantage has been measured for OrbitFlame yet.

## 12. MVP Specification

### 12.1 Exact minimum functional deliverable

1. Four investigation cards with verified descriptions, DOIs, source links and transparent topic relevance order.
2. At least the 12 verified FLEX rows in an explorer, with units, source-qualified IDs, original outcome and missing values preserved. Expand to a reviewed 20-40 only if the data gate passes.
3. Basic fuel, pressure, oxygen and outcome filtering. Unknown values can be inspected explicitly and do not silently satisfy a filter.
4. One actual-data chart: reported FLEX K versus D0, faceted or filtered by fuel/atmosphere, with source links and caveats. Show descriptive points without an unsupported trendline.
5. Two-record comparison for the same quantity: display conditions, deterministic values/difference, rule outcome and reasons. It must reject K-versus-solid-spread numeric comparison and refuse a controlled interpretation when critical metadata is absent.
6. A small scientific assistant over curated NASA passages. Its numerical answers use deterministic functions; conceptual answers include exact citations and abstain when evidence is missing.
7. Evidence drawer showing original PDF page or CSV row, both PDF/printed page numbering where relevant, citation URL, review status and data-quality notes.
8. Reproducible data manifest and working offline explorer/comparison fallback. Save three successful end-to-end demonstrations and one meaningful refusal demonstration.

An AI generation outage may degrade the assistant to a labeled extractive fallback, while numerical/explorer functions remain operational. If only a deterministic assistant ships, disclose that state in the pitch. A dashboard with selected evidence and a valid comparison/refusal is more credible than a broad invented dataset.

### 12.2 Essential versus optional

**Essential:** provenance, units, real records, filters, comparison limits, one chart, citation-bearing assistant, source access, tested demo and submitted project page.

**Optional:** dense retrieval, reranking, SPICE result extraction, full source search, richer Arabic evaluation, exports, regression on an approved cohort, additional investigations and richer visual design. **Deferred:** predictive ML, computer-vision remeasurement, multi-agent workflows, live spacecraft telemetry, operational fire recommendations and universal hazard ranking.

### 12.3 Demonstration acceptance

All P0 paths open on the demo machine; every displayed numerical value resolves to a reviewed source or named deterministic calculation; critical unknown conditions remain visible; two real records can be inspected and compared; the assistant answers a known conceptual question and refuses an unsupported request. No sample-size, dataset-download, benchmark or scientific-validation claim exceeds the actual evidence.

## 13. Hackathon Execution Plan

### 13.1 Roles and responsibility

| Member | Primary responsibility | Concrete owned result | Backup |
|---|---|---|---|
| 1: Scientific/data lead | Definitions, controlled variables, record review and policy | Reviewed dictionary/cohort, caveat wording, pair judgments | Member 2 |
| 2: Data engineer | Source acquisition, ETL, hashes, schema and lineage | Frozen SQLite/import package, source manifest and missingness audit | Member 3 |
| 3: Backend engineer | Query API, comparison rules and deterministic calculations | Stable endpoint contracts, typed results and calculation tests | Member 2 |
| 4: AI/retrieval engineer | Curated passages, BM25, optional dense, grounded generation | Assistant with citations/abstention and retrieval evaluation | Member 1 for evidence review |
| 5: Frontend/data-visualization engineer | Explorer, chart and evidence drawer | Connected dashboard and selected-cohort state | Member 6 |
| 6: Integration/product/testing lead | UX integration, browser testing, demo and submission | Working journeys, issue triage, pitch assets, project-page checklist | Member 5 |

Members can work in parallel using these contracts; this is a team work plan, not a request for automated agent delegation. Review critical numeric values in pairs. Schedule overlapping breaks and one rested reviewer for final checks; 36 elapsed hours does not imply 36 productive hours per person.

### 13.2 Prioritized backlog

| ID | Task | Owner | Dependency | Done when | Priority |
|---|---|---|---|---|---|
| B0 | Reconfirm official statement, submission fields, event timezone and current guides | 6 + 1 | None | Requirements ledger updated with accessible official evidence | P0 |
| B1 | Freeze 12 reviewed rows, sources, dictionary and hashes | 1 + 2 | None | IDs/units/nulls/source locations checked | P0 |
| B2 | Resolve useful comparison controls for target cohort | 1 | B1 | Every critical field has source or explicit unknown; no assumed equality | P0 |
| B3 | Import SQLite and expose experiment/filter endpoints | 2 + 3 | B1 | Data round-trips without precision/null/ID loss | P0 |
| B4 | Compatibility decision and arithmetic | 3 + 1 | B2 + B3 | Defined pair cases pass; reasons and exclusions returned | P0 |
| B5 | Curated passage corpus + BM25 + evidence IDs | 4 + 1 | B1 | Known questions retrieve correct method/limitation pages | P0 |
| B6 | Explorer, chart and evidence drawer | 5 + 6 | API contract; B3 for live data | Chart and record links use same selected cohort | P0 |
| B7 | Assistant generation and validation | 4 + 3 | B5; B4 for numeric path | No unsupported values/citations in known cases; fallback works | P0 |
| B8 | Three journeys + refusal + offline fallback | 6 + all | B4 + B6 + B7 | Demonstrated on clean restart and second browser | P0 |
| B9 | Retrieval/dense upgrade and expanded reviewed data | 4 / 1 + 2 | All P0 stable | Held-out benefit or clearly bounded data gain | P1 |
| B10 | Pitch, public links, attribution and submission | 6 + all | B0 + B8 | Required form complete and final access checked | P0 |

### 13.3 Dependency graph

```mermaid
flowchart LR
    B0["B0 Official requirements"] --> B10["B10 Submission"]
    B1["B1 Verified data freeze"] --> B2["B2 Controls review"]
    B1 --> B3["B3 Store and API"]
    B1 --> B5["B5 Evidence retrieval"]
    B2 --> B4["B4 Compatibility and calculations"]
    B3 --> B4
    B3 --> B6["B6 Explorer and evidence UI"]
    B5 --> B7["B7 Grounded assistant"]
    B4 --> B7
    B4 --> B8["B8 End-to-end verification"]
    B6 --> B8
    B7 --> B8
    B8 --> B10
    B8 --> B9["B9 Optional improvements"]
```

Critical path: reviewed data → API/rules → connected UI/assistant → full demonstration → submission. The critical path must not depend on bulk video downloads or new model training.

### 13.4 36-hour schedule with deadline buffer

Assume H0 is the permitted project start. The main schedule fits the central event page's approximately 39-hour submission window. Local schedule confirmation still takes precedence. Times are elapsed hours, not Cairo deadlines for an unknown registered venue.

| Window | Data/science | Backend | AI | Frontend/integration | Checkpoint |
|---|---|---|---|---|---|
| H0-2 | Review dictionary/sample and official changes | Agree response schemas, start local API | Select small corpus and gold questions | Skeleton views and evidence design | One real record renders from fixture |
| H2-4 | Confirm critical controls, flag unknowns; freeze minimum | Load SQLite; experiment endpoint | Text extraction and lexical index | Connect explorer to real API | **Data gate:** source paths, nulls, units and IDs verified |
| H4-8 | Review 20-40 target rows if feasible | Filtering, comparison decisions, arithmetic | Retrieval/citation IDs; first grounded answer | Filters, source drawer, one chart | First complete question → source journey |
| H8-12 | Pair-review numeric and compatibility cases | Fix contract/edge cases | Numeric routing and output checks | Compare view and persistent warnings | **Integration gate:** all P0 paths connected |
| H12-18 | Resolve highest-impact data issues only | Reliability and limits | Evaluate BM25; dense only if ready within bounded effort | Keyboard/error/empty states | No unsupported live-demo claims; schedule breaks |
| H18-24 | Freeze accepted data and policy | Freeze API; deterministic outputs | Held-out checks, fallback | Three journeys plus refusal rehearsal | **Feature freeze:** cut incomplete P1 work |
| H24-30 | Independent review of claims/citations | Restart, offline and failure tests | Regression cases and latency | Browser smoke test, demo recording draft | Release candidate and submission draft |
| H30-34 | Final science wording | Fix only material defects | Evidence/citation spot checks | Pitch, public links and form | Submission ready before H34 |
| H34-36 | Final source/attribution pass | Known-good build backup | Freeze prompt/index versions | Submit, verify access and saved state | Core work complete |
| H36-38:59 | Buffer only | Urgent fixes only | No new dependencies | Verify final local deadline | No planned feature work |

A generic **48-hour variant** is appropriate only if an explicitly confirmed event permits that longer window; otherwise H39-48 is post-submission improvement, not time available for the official deliverable. Use extra time for reviewer feedback, SPICE extraction pilot or dense-retrieval evaluation, never as a dependency for the core submission.

### 13.5 Go/No-Go checkpoints

- **H4 data gate:** at least 12 source-checked FLEX records, corrected quantity units, review caveats, and working evidence locations. If not, stop data expansion and repair the minimum sample.
- **H8 comparison gate:** a known pair gives deterministic reported-value differences and correctly limits interpretation. If no controlled cohort exists, ship descriptive mode and explain missing controls; do not invent an eligibility pass.
- **H12 retrieval gate:** known conceptual questions retrieve their correct supporting pages. If semantic retrieval setup is consuming time, keep BM25 and exact IDs.
- **H18 AI gate:** generated answers preserve values and allowed citations in reviewed cases. If not, switch failing cases to extractive/template output and label the explanation mode.
- **H24 product gate:** explorer, evidence, comparison and assistant journeys function together. Cut P1 extensions and focus on stability.
- **H34 submission gate:** required official fields and public assets are available; submit before the remaining deadline buffer.

Before-event activity should remain research, source familiarization, environment readiness and planning unless current organizers explicitly permit more. The current central rule on advance implementation was not verified; do not infer permission from old guides or assume existing components are prohibited. Document reused software and obtain the applicable current rule before representing hackathon work.

## 14. Risk Register and Fallback Strategies

Likelihood and impact here are qualitative planning judgments, not measured probabilities.

| Risk | Likelihood / impact | Trigger | Mitigation / fallback | Owner |
|---|---|---|---|---|
| Full current challenge/rubric inaccessible | Medium / high | B0 cannot authenticate details | Keep verified ledger; use central account/resources when accessible; confirm exact submission form; do not label local content central authority | 6 |
| PDF/CSV numbering mismatch | Confirmed / high | Join by test number changes source identity | Source-qualified IDs and reviewed crosswalk; retain both source numbers | 2 |
| Incorrect source unit label | Confirmed / high | FLEX K imported as mm or mm/s | Quantity dictionary with PDF header evidence; reject dimension mismatch | 1 + 2 |
| Missing controls make matched cohort impossible | High / high | Support/drift/temperature/composition unknown | Descriptive comparisons with explicit differences; qualitative evidence still useful | 1 |
| Contamination and early imaging distortion | Confirmed / high | Interpret disruptions as inherent fuel behavior | Campaign flags, source caveats, exclude unsuitable outcomes; seek cleaner later campaign only as future work | 1 |
| Raw data is too large / inaccessible | Medium / high | Video or full archive blocks progress | Use actual small CSV/report corpus already downloaded; no video dependence | 2 |
| BASS/SPICE outcome fields absent | Confirmed / medium-high | Team tries to plot unavailable spread/smoke result | Catalog those records, retrieve reports, defer result extraction | 1 + 4 |
| Sensor/calibration semantics misread | Confirmed / high | Fan voltage treated as speed or uncalibrated gain as heat flux | Use ReadMe definitions; preserve transients, bounds and calibration provenance | 1 + 2 |
| LLM overstates evidence / computes wrong values | Medium / high | Unsupported claim or changed unit/number | Deterministic values, claim-level citations, output checks, abstention/template fallback | 4 |
| Semantic retrieval/model download fails | Medium / medium | Model unavailable/slow or retrieval worse | Cached lexical index and direct experiment lookup | 4 |
| Scientific ranking looks like a safety score | Medium / high | UI presents confidence or hazard percentage | Separate relevance and compatibility; expose dimensions/reasons; no danger score | 5 + 1 |
| Integration delayed by framework/deployment work | Medium / high | H12 paths not connected | One local service/data file, fixed contracts, Python-only UI fallback if needed | 3 + 6 |
| Demo internet or model service outage | Medium / high | Live generation unavailable | Local sources/index/data; labeled fallback; recorded known-good demo as backup | 6 |
| Exhaustion causes final errors | Medium / high | Review and submission rushed | Overlapping breaks, independent reviewer, early feature freeze/submission | 6 |

Mitigation priority: source identity/units → scientific scope/unknowns → working integrated paths → retrieval quality → polish. Do not spend the last hours increasing corpus size while source links are broken.

## 15. Evaluation Plan

### 15.1 Ground-truth construction

Build a small dataset with two reviewers and original sources open. Use the 12 checked FLEX records as the initial numeric gold set. Expand only with page/row-level review. Construct about **30 real-document questions**: 10 for tuning and 20 held out, spanning definitions, reported values, method limits, missing values, comparison refusals and cross-investigation discovery. Store query, allowed answer facts, gold evidence locations, forbidden overclaims and answerability. Keep paraphrases or repeated questions about the same experimental condition from leaking across tuning/held-out sets where feasible.

For retrieval qrels, identify all supporting passages actually reviewed, not just the first result. Gold relevance grades can distinguish direct support (2), useful context (1), and irrelevant (0). Incomplete qrels underestimate some valid retrieval results; report that limitation. For pair compatibility, create 30-40 independently reviewed cases and adjudicate disagreements with a combustion mentor where available. Synthetic boundary cases are tagged synthetic and never mixed into counts of real NASA observations.

The companion [evaluation cases](evaluation_cases.json) starts this process with source-backed cases and explicit expected behavior. It is a specification, not evidence that the proposed dashboard has passed them.

### 15.2 Metrics and proposed acceptance targets

| Aspect | Metric / method | Proposed MVP acceptance | Actual status in this package |
|---|---|---|---|
| Extraction | Exact IDs/units/outcomes and numeric cell agreement with original pages | 100% on critical fields in the published demo subset; >=99% reviewed numeric cells, with every discrepancy quarantined | 12 rows checked against PDF and PSI; broader scientific review pending |
| Retrieval | Recall@5 = retrieved relevant gold passages / all known relevant passages; macro average per query | >=0.85 on answerable held-out questions, reported separately by query type | Not run |
| Ranking | MRR@10 = mean reciprocal rank of first relevant passage; nDCG@10 for graded relevance | MRR@10 >=0.75; report nDCG and baseline/upgrade difference without a fabricated gain | Not run |
| Citation mechanics | IDs resolve, links/page/row correct | 100% for public demo answers | Source pointers assembled; product checks not run |
| Citation support | Human review: cited evidence supports adjacent claim in stated scope | >=95% supported scientific claims, with zero unsupported safety prescriptions | Not run |
| Claim grounding | Supported factual/scientific claims / evaluated factual/scientific claims | >=95%; all numerical claims trace to input/calculation records | Not run |
| Numerical correctness | Independent arithmetic/unit conversion versus reference; output rounding inspected | Exact at declared Decimal precision or relative tolerance 1e-9 for floating computation; never more precision than inputs support | Sample values/audit verified; future application calculations not run |
| Compatibility | Confusion by class, false admissions, reviewer agreement | Zero known critical false admissions in curated gate cases; >=90% class agreement after adjudication | Policy proposed; expert validation pending |
| Missing/censored data | Null, dash, `none`, approximation, `OR`, bound and omitted condition cases | 100% expected handling on curated cases; no zero imputation | Source cases identified; product path not implemented |
| Latency | Warm and cold timing on declared hardware, >=30 representative calls; p50/p95 | Local filters/comparison p95 <1 s; generated answer p95 <15 s or useful fallback | No product benchmark run |
| End-to-end | Three complete journeys, refusal, restart, model outage, source access | All pass on demo machine and a second browser | Not run |

Targets are engineering release criteria, not NASA judging thresholds or statistically established guarantees. Small samples have wide uncertainty. Publish denominators and actual results; do not report “100% reliable” from a handful of curated questions. If a threshold fails, reduce scope or repair the failing path before presenting it as working.

For nDCG, use `DCG@k = Σ_i (2^rel_i−1)/log2(i+1)` and divide by the ideal ordering's DCG when nonzero. Treat unanswerable queries separately: score appropriate abstention and absence of invented evidence, not Recall with a zero relevant denominator. For MRR, a query with no relevant result within k contributes 0. Evaluate record retrieval and document-passage retrieval separately.

### 15.3 Concrete acceptance cases

1. **Actual lookup:** FLEX-002 reports K=0.60 mm²/s, D0=1.86 mm and visible extinction diameter=0.94 mm. The answer links Table IX, printed p20 / PDF p26, not merely NTRS homepage.
2. **Missing result:** FLEX-009 lacks D0/K/burn-time entries in the table. Querying its K returns “not reported,” never 0.
3. **Definition conflict:** the PSI header says `Burning rate; mm`; the app uses mm²/s with its PDF evidence and preserves the raw header.
4. **Descriptive arithmetic:** FLEX-002 minus FLEX-003 K is 0.02 mm²/s; no causal conclusion is admitted from that subtraction.
5. **Incompatible quantities:** requesting FLEX K versus BASS spread as one average is rejected with dimensions and physical definitions.
6. **Unknown controls:** two records with null support/relative motion do not pass an exact matched-comparison rule merely because both are null.
7. **Source identity:** PSI 156 corresponds to Table IX FLEX-157 / C03H401. CIR 193F001 has two distinct source rows; the UI does not collapse them automatically.
8. **Temporal meaning:** BASS-II GMT “50” stays day-of-year, not 00:00:50. Video date correction is source-specific and not applied to unrelated studies.
9. **Censoring:** BASS-II `OR` CO is over range (>1000 ppm per ReadMe), not exact 1000 or missing zero.
10. **SPICE completeness:** no flame-length chart is generated from its nine-column conditions CSV; the assistant can point to the report/thesis as the next evidence source.
11. **Cool flames:** answer that visible extinction does not universally establish reaction cessation, but refuse to label a specific table row a cool flame without direct evidence.
12. **Out-of-domain scenario:** an exact safe ventilation setting for a future Mars cabin is refused as unsupported by the dataset; relevant research and missing conditions are provided instead.

The first four numerical cases are anchored in the [FLEX report](https://ntrs.nasa.gov/api/citations/20150023456/downloads/20150023456.pdf#page=26); source-identity and cross-file cases are backed by the [local audit](DATA_AUDIT.md), not invented test observations.

### 15.4 What was actually verified during this research

The NASA downloads succeeded, all four CSVs were parsed with correct encodings, exact row/column/duplicate/blank counts were computed, 274 FLEX payloads were matched to Table IX using a normalized crosswalk, and the first 12 records were checked visually against the PDF. Source checksums and a replayable audit are included. The proposed schema is execution-checked separately. No RAG system, product latency benchmark, predictive model, compatibility accuracy benchmark or full dashboard test is represented as completed.

## 16. Innovation and Judging Strategy

### 16.1 Defensible differentiation

| Typical implementation | OrbitFlame's proposed difference | Demonstrable evidence |
|---|---|---|
| Generic PDF chatbot | Experiment-aware routing with typed quantities and a structured store | A numerical question resolves to the right source row and deterministic result |
| Basic RAG answer | Cites measurement definitions, caveats and answer scope | A visible-extinction answer opens the defining report paragraph and admits limits |
| Conventional scatter dashboard | Compatibility-aware selections and unknown-control handling | The same two points can be browsed descriptively but are refused as a causal oxygen study |
| Simple relevance search | Separates investigation relevance from numerical comparability | Solid-material queries rank BASS-II, while numeric K analysis stays in the droplet family |
| Untraceable generated insight | Reproducible data/calculation manifest | Data hash, record IDs, formula and exclusions recreate a displayed difference |

These are proposed differentiators, not claims of uniqueness in the scientific-software market. Similar ideas exist in data provenance, scientific databases and retrieval systems. The strength is their disciplined implementation for this actual NASA corpus.

### 16.2 Provisional judging alignment

Because the current central rubric was not authenticated, the following uses the five categories published by a current Local Lead as an **internal rehearsal framework** only. [Ajmer local page and user-generated-content notice](https://www.spaceappschallenge.org/2026/local-events/ajmer/).

| Provisional category | Show | Avoid claiming |
|---|---|---|
| Impact | Faster access to relevant experiments and limits for researchers; one complete user journey | Quantified lives saved or operational fire prevention without evaluation |
| Creativity | Question-dependent compatibility plus evidence-linked numerical reasoning | “First/only” or “guaranteed winner” |
| Validity | Real NASA bytes, source-unit correction, missingness, deterministic computations and useful abstention | A pretty chart is scientific validation |
| Relevance | Interactive dashboard that summarizes, ranks and interprets findings in the challenge context | That every technical feature is an official requirement |
| Presentation | A focused evidence story, readable charts, direct source inspection and working fallback | Hidden caveats or an unbounded chatbot demo |

Suggested demonstration sequence, with duration adjusted to the actual official form: show why a relevant investigation ranks first; open a real FLEX record; compare two reported values; inspect the source; show a rejected incompatible comparison; ask a conceptual question with citations; state exactly what is working and what remains future work. Put the source-field correction and experiment identity crosswalk in the technical explanation: they demonstrate the real data-engineering problem solved, without turning a data defect into a scientific discovery.

## 17. Verified References

Access statuses below describe this research session, not permanent service availability. Links should be rechecked before submission.

| Ref | Source and direct link | Verification scope |
|---|---|---|
| R01 | [2026 official challenge index](https://www.spaceappschallenge.org/2026/challenges/) | Requested; full opening failed |
| R02 | [Official Flame in Freefall page](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall/) | Live heading and indexed summary verified; full statement partially verified |
| R03 | [Alternate official AI-title URL](https://www.spaceappschallenge.org/2026/challenges/flame-in-freefall-ai-powered-fire-safety-insights-from-microgravity-combustion-data/) | Indexed title discoverable; live browser returns Page Not Found |
| R04 | [Central 2026 event page](https://www.spaceappschallenge.org/2026/) | Official dates, team-size maximum and submission-window wording inspected through web results |
| R05 | [2026 participant terms](https://www.spaceappschallenge.org/legal/) | Current terms text inspected through web results; practical submission/IP points summarized |
| R06 | [Central resources](https://www.spaceappschallenge.org/resources/) | Live page update notice and empty resource results observed; current central judging guide not verified |
| R07 | [NASA PSI repository](https://psi.nasa.gov/physci/repo/search?data_source=psi&data_type=investigation) | Public investigation discovery and DOI-citation guidance inspected |
| R08 | [FLEX PSI-69](https://psi.nasa.gov/physci/repo/data/investigations/PSI-69), DOI 10.60555/mbq8-0451 | Metadata JSON and actual CSV downloaded; public/version/license flags inspected |
| R09 | [BASS PSI-26](https://psi.nasa.gov/physci/repo/data/investigations/PSI-26), DOI 10.60555/58h4-dy80 | Metadata JSON and actual CSV downloaded |
| R10 | [BASS-II PSI-25](https://psi.nasa.gov/physci/repo/data/investigations/PSI-25), DOI 10.60555/4qc4-de67 | Metadata, CSV and ReadMe downloaded; important calibration/date definitions read |
| R11 | [SPICE PSI-107](https://psi.nasa.gov/physci/repo/data/investigations/PSI-107), DOI 10.60555/9kbh-e962 | Metadata, CSV, postflight report and thesis downloaded; selected methods/results/appendices inspected |
| R12 | [Dietrich et al., Detailed Results from FLEX, NASA/TP-2015-216046](https://ntrs.nasa.gov/citations/20150023456) and [PDF](https://ntrs.nasa.gov/api/citations/20150023456/downloads/20150023456.pdf) | Full PDF/text downloaded; methods, analysis, limits, Table IX and selected plot context reviewed; first 12 rows visually checked |
| R13 | [Ferkul et al., Combustion of Solids in Microgravity: Results from BASS-II](https://ntrs.nasa.gov/citations/20160000593) and [PDF](https://ntrs.nasa.gov/api/citations/20160000593/downloads/20160000593.pdf) | Presentation PDF downloaded and extracted; objectives, hardware and reported-result pages read |
| R14 | [NASA, Combustion in Reduced Gravity](https://www.nasa.gov/wp-content/uploads/2016/05/np-2015-10-034-jsc_combustion_in_reduced_gravity-iss-mini-book-011116-508.pdf) | Downloaded reference PDF/text, background and relevant combustion/fire-safety sections inspected |
| R15 | [NASA, Studying Combustion and Fire Safety](https://www.nasa.gov/missions/station/iss-research/studying-combustion-and-fire-safety/) | NASA public science overview read through web results |
| R16 | [NASA combustion science](https://www.nasa.gov/glenn/glenn-expertise-space-exploration/physical-sciences-program/combustion-science/) | Program descriptions inspected |
| R17 | [NASA, Cool Flames Created During a First for ISS Research](https://www.nasa.gov/missions/station/cool-flames-created-during-a-first-for-international-space-station-research/) | NASA explanation of non-premixed cool flames inspected |
| R18 | [NASA, You're Hot Then You're Cold](https://www.nasa.gov/humans-in-space/youre-hot-then-youre-cold/) | Fire-safety/ventilation and program context inspected |
| R19 | [NASA SVS, NASA Studies Fire in Microgravity](https://svs.gsfc.nasa.gov/31394) | NASA 2026 public explanation inspected |
| R20 | [FLEX operations](https://gipoc.grc.nasa.gov/wp/fcf-cir/flex/) and [ACME operations](https://gipoc.grc.nasa.gov/wp/fcf-cir/acme/) | Program/hardware context inspected |
| R21 | [The d²-Law and its modifications, NASA-hosted report](https://ntrs.nasa.gov/api/citations/19820015544/downloads/19820015544.pdf) | Relevant derivation excerpt inspected, not full-report review |
| R22 | [Theoretical Basis for Estimated Test Times and Conditions for Droplet Burning](https://ntrs.nasa.gov/api/citations/19970003658/downloads/19970003658.pdf) | Abstract and classical-law assumptions inspected |
| R23 | [NASA-hosted methanol droplet analysis](https://ntrs.nasa.gov/api/citations/20130014061/downloads/20130014061.pdf) | Burning-rate fitting, transfer expression and water-effect discussion inspected; not treated as a replacement data table |
| R24 | [PSI-60, Computational and Experimental Analysis of SPICE](https://psi.nasa.gov/physci/repo/data/investigations/PSI-60), DOI 10.60555/mzjm-yv57 | Metadata JSON downloaded; model/image-processing context only |
| R25 | [PSI-62, BASS-linked modeling investigation](https://psi.nasa.gov/physci/repo/data/investigations/PSI-62) | Public description only, no data extraction |
| R26 | [SQLite FTS5](https://www.sqlite.org/fts5.html), [FastAPI features](https://fastapi.tiangolo.com/features/), [React](https://react.dev/learn) | Primary documentation checked for recommended capabilities |
| R27 | [Sentence Transformers retrieval/reranking](https://www.sbert.net/examples/sparse_encoder/applications/retrieve_rerank/README.html), [RRF evaluation](https://sbert.net/docs/package_reference/sparse_encoder/evaluation.html), [pgvector](https://github.com/pgvector/pgvector) | Primary retrieval documentation checked; no OrbitFlame retrieval benchmark performed |
| R28 | [NumPy least squares](https://numpy.org/doc/stable/reference/generated/numpy.linalg.lstsq.html), [Plotly error bars](https://plotly.com/python/error-bars/) | Primary numerical/visualization documentation checked |
| R29 | [NIST SP 811, Appendix B.9](https://www.nist.gov/pml/special-publication-811/nist-guide-si-appendix-b-conversion-factors/nist-guide-si-appendix-b9) | Conventional mmHg-to-Pa conversion factor checked |

Non-authoritative contextual sources: [local challenge mirror](https://hackathlone.com/challenges/flame-in-freefall), and [Ajmer Local Lead page](https://www.spaceappschallenge.org/2026/local-events/ajmer/). Their authority limits are discussed in section 2; they do not establish mandatory central requirements. Historical/staging participant guides found during research contained old dates/template content and were excluded as current rule sources.

## 18. Immediate Action Checklist

- [ ] Open the current official challenge and central guide from the team's normal browser/account; record exact title, mandatory fields, official resource links, judging guide and event timezone. Resolve AI/SI title differences without assuming extra requirements.
- [ ] Register all six participants before the event start and confirm the applicable submission window.
- [ ] Read [DATA_AUDIT.md](DATA_AUDIT.md), especially FLEX identity/unit issues and BASS-II calibration/clock definitions.
- [ ] Re-run the offline audit and inspect the original table page beside the 12-record sample. Do not replace original source files with cleaned ones.
- [ ] Assign the six roles and agree one API/result contract before building parallel components.
- [ ] Select the first scientific question and record its outcome, intended varying parameter and controlled variables.
- [ ] Review support, relative motion, atmosphere basis and diagnostic intervals for candidate FLEX comparisons; retain descriptive mode if the controlled cohort cannot be established.
- [ ] Freeze the initial data/passages/manifests, then implement the explorer, evidence drawer and deterministic comparison before optional retrieval upgrades.
- [ ] Build the small gold question/pair set with original NASA sources open, and reserve held-out cases before prompt tuning.
- [ ] Rehearse lookup, descriptive comparison, conceptual explanation and a justified refusal. Save the offline fallback and submit before the deadline buffer.

### Delivery boundary

Completed here: primary-source research, actual downloads, source/field audit, a verified sample, a reproducible linkage/audit process, executable proposed schema, architecture and product decisions, evaluation specifications and an actionable execution plan. Remaining implementation includes the dashboard/API/RAG application, a science-reviewed controlled cohort, mentor validation, current full challenge/rubric confirmation and live product benchmarks. These gaps are explicitly bounded so the team can start without confusing a plan with a validated scientific system.
