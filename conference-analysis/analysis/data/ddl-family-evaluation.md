# Evaluation — dulce-de-leche Tool Family vs. Industry Signals (AIEWF 2026)

**Scope:** ddl + its 10 managed tools (wai, dont, ah/espectacular, pretender,
testaruda, vampiro, fotos-mcp, turu/whisper, fabbro, incitaciones), evaluated
against the themes, evidence norms, and traction data of the AI Engineer World's
Fair corpus (n=343 coded talks — the "construction" conference).

**TL;DR:** The set is neither a coherent suite nor worthless experiments. Two
tools (wai, testaruda) carry real daily value; four are init-and-forget shells;
two are dead weight. The tools form a pipeline on paper but nothing in runtime
consumes another tool's workflow state. Highest-leverage fix: wire the spine
together and give every tool a falsifiable metric.

**Evidentiary standard applied:** B's corpus argues from company metrics (39%
CUST evidence, 210 numeric claims), not war stories. This evaluation holds the
tool family to that same standard: a claim counts only if something measures it
today. This is deliberately the opposite of the family's current evaluation
style — two prose pre-mortems (`docs/adversarial-evaluation*.md`), zero numbers.

---

## 1. Alignment matrix (family vs. B-corpus topic weights)

| Cluster | B salience (any) | Family coverage | Verdict |
|---|---:|---|---|
| REL — evals | 23% (22.7) | Verification tools *for code* (pretender, testaruda, espectacular); zero evals *of the family itself* | **Inverted gap** |
| CODE — review pipelines | 29% | fabbro (annotation), espectacular (spec↔test), rule-of-5 practice | Aligned, unmeasured |
| CTX — context/harness | 18% | wai handoffs; but managed blocks *add* injected context | **Contradicted** |
| SEC — agent security/supply chain | 16% | ddl IS a supply chain; no checksums, no sandbox story | **Gap** |
| RUNTIME — sandbox infra | 12% | none | Gap |
| COST — routing/economics | 12% | none (54 rate-limit checks, 0 tooling) | Gap |
| LEARN — memory/persistence | 7% | wai handoffs + turu workspaces + dont claim DB | Aligned, fragmented |
| SKILL — skills & protocols | 7% | incitaciones (29 skills, npm); install-only under ddl | Step 1 of 3 |
| FV — formal verification | 2% | dont, vampiro boundary laws, testaruda provenance | Contrarian bet |

## 2. Findings

### F1 — The family verifies code but not itself (REL, ~23% of corpus)
The corpus's loudest message is "evals, evals, evals" (Schmid: don't ship
skills without evals). The family's tools impose verification on user code —
yet no tool in the family has an eval of its own behavior, and incitaciones'
eval scaffolding (`eval.stages`, labeled queues) exists but is unexercised
against its 29 skills. The family preaches the discipline it doesn't practice
on itself. This is the single highest-leverage gap: it's also cheap, because
the family already owns the verification primitives (pretender mutation, 
testaruda selection) and could point them inward.

### F2 — The family expands context; industry says context is the scarce resource (CTX, 18%)
The installers inject context into every session: ddl's own AGENTS.md carries
7 managed blocks (wai, openspec, and beads installers each add theirs), and
sibling tools' AGENTS.md files repeat the pattern. Every session pays this injection cost. The
Towards AI finding — doing *nothing* to context beat every compaction
technique (97% cache hits) — implies the family should minimize and stabilize
injected context, and measure tokens-per-session. No tool in the family
measures context budget. wai's handoff design is the right instinct
(persistence over re-learning) but there is no metric showing it works: the
operator's own numbers (307 `/clear`, 48% sessions <10 turns) haven't moved.

### F3 — ddl is an unverified supply chain (SEC, 16%)
Confirmed in `src/installer.rs`: binary downloads go
`reqwest::get → tar → unpack` with no checksum, signature, or pin verification.
Combined with the known placeholder Homebrew formulas (fake SHA256, flagged in
the project's own adversarial evaluation), the tool whose entire value
proposition is *reliable installation across platforms* has the weakest
integrity story in the ecosystem. Industry underweights security (1.8k median
views, lowest traction tier) — the family mirrors the industry's blind spot
rather than correcting it. Cheap fixes: checksum manifests per release,
`ddl.lock` pinning (already proposed in the addendum).

### F4 — Skills are at build-stage; governance is the missing gradient (SKILL, MF2 frame)
"Skills are the new SDKs" (B240) implies versioned, distributed, eval-gated
artifacts. incitaciones distributes via npm (good) but has no version/eval gate
per skill; ddl treats skills as install-only with no pinning. The
build→share→**govern** gradient stops at step 1.

### F5 — Memory is the family's best-aligned structural bet, split across three stores (LEARN)
wai (org files), dont (Cozo DB), turu (`.whisper/`) are three memory systems
with three formats solving one problem ("genius with amnesia"). Aligned with a
24-talk cluster, but fragmentation means none of them compounds. Industry
pattern would be one persistence layer with projections.

### F6 — The contrarian bet: verification is the industry's shared blind spot (FV, 2%/4%)
dont (epistemic claims), vampiro (boundary laws), testaruda (provenance
semiring) sit where *neither* conference goes. This is genuine differentiation
— and, per B's traction data, research-heavy content is punished. Expectation
to set: this bet wins only if it eventually produces the *metrics* the
CUST-evidence style demands (defect rates at boundaries, mutation scores),
not if it stays conceptual.

### F7 — Uncovered clusters: cost/routing (12%) and runtime/sandboxing (12%)
No family tool addresses model routing (the operator's 54 rate-limit checks and
6-model rotation are handled by nothing) or sandboxed agent runtimes. The
routing talk's finding (small models thrash outside their training
distribution) is directly relevant to the family's multi-tool agent loops and
is currently unaddressed.

## 3. Scorecard

| Dimension | Score (0–5) | Why |
|---|---:|---|
| Coverage of high-salience clusters | 3 | Strong on CODE/LEARN; absent on COST/RUNTIME/SEC |
| Practicing its own discipline (evals) | 1 | Verifies user code, not itself |
| Evidentiary posture | 1 | Prose pre-mortems; zero numeric self-claims (A-style, not B-style) |
| Context stewardship | 1 | Net context *producer*, unmeasured |
| Supply-chain integrity | 1 | No checksums; placeholder formulas |
| Contrarian differentiation (FV) | 4 | Genuinely ahead of both conferences |
| Memory architecture | 3 | Right bet, three fragmented stores |

| Adoption | 2 | 2 of 10 tools in daily use (§5 census) |

**Overall: 2.0/5 against the industry's construction-conference standard —
strong ideas, A-conference evidentiary habits. (Design-only dimensions §3;
adoption scored against §5.)**

## 4. Highest-leverage moves (ranked)

1. **Ship evals for the family** (F1): 3 skill evals in incitaciones + a
   `ddl self-test` that runs pretender/testaruda against ddl's own install
   flow. Converts the family's thesis into B-style evidence.
2. **Checksum + pin the supply chain** (F3): release checksum manifests,
   verify in `installer.rs`, ship `ddl.lock`. Smallest diff, largest trust gain.
3. **Measure context** (F2): one number — injected tokens per session per tool
   — surfaced by `ddl status`. Makes the managed-block economy falsifiable.
4. **Define adoption metrics** (meta): time-to-first-successful-`ddl init` per
   platform. The primary objective ("easier to adopt") is currently unmeasured
   with zero external users — exactly the A-corpus failure mode.
5. **Unify memory projections** (F5) — later; only after 1–4, since it's the
   most expensive and least verifiable today.

## 5. Usage-grounded verdict: does the set make sense?

Repo-state census across the 34 charly-vibes git repos (of the operator's 48
projects — non-charly PARA areas not counted) + PATH installs. "State dir =
usage" is approximate: it breaks if configs are migrated under `.ddl/`
symlinks, and init-day mass-creation reads as usage on creation day only.

| Tool | Installed on PATH | State dirs | Last write | Reading |
|---|---|---:|---|---|
| wai | ✓ | 20 | ongoing (genesis 09-15) | **Daily value — the spine** |
| testaruda | ✓ | 8 | ongoing (09-15) | **Daily value — alive in core repos** |
| turu/whisper | ✓ | global | recent | Light but real use |
| espectacular (ah) | ✓ | 16 | stale (~6 wk) | Init-burst, then decayed |
| dont | ✓ | 7 | frozen (all 07-28) | Mass-init day, never written again |
| fabbro | ✓ | 2 | stale | Marginal |
| pretender | ✓ | 0 configs | — | Run ad-hoc; no managed state ever created |
| vampiro | ✗ | 0 | — | Never crossed the chasm |
| ddl | ✓ (0.3.0) | 1 (own repo) | — | Built; orchestrates a fleet that isn't used |
| (beads, *external*) | ✓ | **25** | ongoing | Out-adopts every family tool incl. wai (25 vs 20) — with the confound that AGENTS.md files *mandate* bd, so this is partly required behavior, not organic pull |

**Verdict: neither "coherent suite" nor "worthless experiments" — a real daily
spine (wai + testaruda; turu light-use) inside an init-and-forget shell (4
tools) plus dead weight (2 tools). The set does not make sense *as a set*: no
tool consumes another tool's *workflow* state (genesis provides health/status
aggregation only), so the conceptual pipeline (context → epistemics →
boundaries → tests → spec correspondence → review) exists in the docs but not
in any running loop. Even the author runs 2 of 10 tools daily — which
falsifies ddl's bundle premise before any external user does.**

## 6. Value-improvement plan

1. **Name the spine and fund it:** wai + testaruda (daily) with turu as
   light-use satellite. They target the operator's #1 measured pain (context
   churn: 307 `/clear`, 48% sessions <10 turns) and are the only tools with
   ongoing writes.
2. **Wire the loop instead of adding tools.** One integration per quarter:
   espectacular reads testaruda's selected tests; pretender feeds testaruda's
   graph; wai handoffs can read dont claims. Integration converts three
   single-player tools into one product.
3. **Kill or freeze:** vampiro (0 installs — archive; salvage the boundary-law
   idea into dont/espectacular); dont (7 stale Cozo DBs = pure maintenance debt
   — **export all claims to a portable format first**, then reduce to a flat
   claim log inside wai); ddl (freeze features until ≥3 tools have real
   releases + checksums — it currently automates a 30-second problem while
   adding a 7th crate to maintain).
4. **Give every tool a falsifiable metric** (B-corpus evidentiary standard):
   wai = tokens/session + handoff resume rate; testaruda = % irrelevant tests
   skipped; espectacular = spec↔test drift caught pre-commit. A tool that
   can't state its metric is an experiment — demote it to `experiments/`.
5. **Reframe ddl:** from bundle manager to (a) supply-chain integrity layer
   (checksums, `ddl.lock` — see §4) and (b) metrics surface (`ddl status`
   shows each tool's metric). Orchestration of installs is the least
   valuable thing it could do.

## 7. Caveats

- B rates coded at lead-abstract depth; inside-talk themes may be missed.
- The tool family was evaluated from design docs, ecosystem map, installer
  source, and its own evaluation docs — not from runtime behavior on all
  three platforms (per AGENTS.md constraints, untestable from this machine).
- Usage census scoped to the 34 charly-vibes git repos; the operator's other
  ~14 projects (non-charly PARA areas) were not scanned, so family-tool usage
  may be modestly undercounted. Directional conclusion unaffected (the gap
  between wai/testaruda and the rest would need ~4× more usage elsewhere to
  close).
- Traction data is within-conference only; used here qualitatively, not as a
  proxy for tool adoption.
