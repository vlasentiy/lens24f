# Lens24 — What to do after the audit

This file turns [AUDIT_LOG.md](AUDIT_LOG.md) Phase 20 into an **ordered action list**.  
Each step includes a **prompt** you can paste into Cursor (Agent or Plan mode) so you know what that step is trying to accomplish.

**Current verdict (from audit):** **NO-SHIP** until RC1 gates pass.  
**Open P0:** [P04-001](AUDIT_LOG.md) (iOS license gate in public Swift).  
**RC1 also needs:** [P07-001](AUDIT_LOG.md) (Maven customer path compiles), [P06-001](AUDIT_LOG.md) (fresh lens24f-ios binaries), Phase 19 block **A** on devices.

**Gate policy you chose:** RC1 = P0 = 0. GA = P0 = 0 and every **customer-path** P1 fixed or formally accepted (see accepted-risk register in Phase 20).

**Workflow policy:** **Local-first.** Build, test, and commit on your machine. **Do not** `git push`, open PRs, trigger remote CI, publish to Maven Central, push `lens24f-ios` tags, or create GitHub Releases as part of this plan—the agent should not push or publish for you. When a step is green locally, **you** decide when to push or release.

---

## How to use this file

| Symbol | Meaning |
|--------|---------|
| **Mode** | **Plan** = research + plan only, no code until you approve. **Agent** = implement and run commands. **Manual** = you on device; use Agent only for checklists/docs. |
| **Model** | From [AUDIT_PLAN.md](AUDIT_PLAN.md) tiers — pick in Cursor model picker before sending the prompt. |
| **Repo** | Which git project to have in the workspace |
| **Verify** | Commands or manual checks before you move on |
| **Prompt** | Copy into Cursor; edit bracketed parts |

### Model tiers (quick pick)

| Tier | Best for | Suggested models in Cursor |
|------|----------|----------------------------|
| **A — Deep** | Security, native/C++ parity, cross-repo Maven/iOS, commercial/legal | Claude Opus (thinking/high), Claude Sonnet (thinking/high) |
| **B — Balanced** | CI, Gradle/Pod, docs, bridge Swift/Kotlin, integration | Composer 2.5, GPT-5.x medium / “Terra” or “Sol” class |
| **C — Fast** | Lint, format, git hygiene, grep, release checklist formatting | Composer 2.5 Fast |

**Rule of thumb:** Use **Plan + Tier A** once before any **P04-001** or **P07-001** implementation; use **Agent + Tier C** for Steps 1–2; use **Agent + Tier A** for Steps 3–5 after the plan is approved.

### At-a-glance (mode + model)

| Step | Title | Mode | Model |
|------|--------|------|-------|
| 0 | Housekeeping | Agent | C |
| 1 | Lint / format | Agent | C |
| 2 | CI | Plan → Agent | B |
| 3 | lens24a recognition | Plan → Agent | A |
| 4 | Maven + plugin pin | Plan → Agent | A, then B |
| 5 | iOS gate in binary | Plan → Agent | A |
| 6 | Rebuild XCFrameworks (local) | Manual + Agent | B |
| 7 | Docs + bridge | Agent | B (A if P03 wire change) |
| 8 | Device QA → RC1 | Manual (+ Agent checklist) | C |
| 9 | GA legal / risks | Plan (+ Agent docs) | A |
| 10 | O1 handbook (optional) | Plan | B |

Optional: run [Phase O1](AUDIT_PLAN.md) later for a maintainer handbook (not required for RC1).

---

## Step 0 — Housekeeping (one time)

| | |
|--|--|
| **Mode** | **Agent** |
| **Model** | **Tier C** — Composer 2.5 Fast |

**What:** Clean local git state, protect secrets, discard bad local changes. **No remote push.**

**Do:**

1. Review local history: `git log -5 --oneline` per repo; stay on your working branches (`main` / `dev`)—sync with `origin` only when **you** choose (`git fetch` / `pull` / `push`).
2. **Do not commit** lens24a CrossPlatform files that only removed copyright headers (**P10-007**). Run `git restore sdk/src/main/cpp/crossplatform/` in lens24a if needed.
3. **Never commit** `lens24a/my-public-key.asc` (**P14-006**). Add to `.gitignore` locally (commit that ignore change when you next commit lens24a).
4. Keep `.vscode/`, `Podfile.lock`, `pubspec.lock` out of commits unless you intentionally refresh locks.

**Verify:** `git status` clean or only intentional WIP per repo; no accidental staged secrets.

**Prompt:**

```text
In lens24a, show me git diff for sdk/src/main/cpp/crossplatform/ and confirm whether changes are only copyright header removals. If so, help me restore those files to HEAD and add my-public-key.asc to .gitignore without committing the key. Do not touch lens24f audit docs.
```

---

## Step 1 — lens24f: lint, format, analyze (Agent session 1)

| | |
|--|--|
| **Mode** | **Agent** |
| **Model** | **Tier C** — Composer 2.5 Fast (same class as audit Phase 13) |

**What:** Fix small plugin hygiene so CI can run (**P13-001**, **P13-003**, **P13-004**). No behavior change.

**Repo:** `lens24f`

**Verify:**

- `dart analyze lib test`
- `cd example/android && ./gradlew :lens24f:lintDebug` (should pass or only known warnings)
- `flutter test`

**Prompt:**

```text
Implement Phase 20 change batch #1 in lens24f only (local commits only):
- Fix P13-001 RestrictApi on IntentUtils.getParcelableExtra in Lens24fPlugin.kt onActivityResult (suppress or supported API).
- Fix P13-003 analyzer infos in test/lens24f_method_channel_test.dart.
- Run dart format on lib, test, tool, example/lib, example/test.
Do not add CI yet. Run dart analyze lib test and :lens24f:lintDebug and flutter test; summarize results.
```

---

## Step 2 — lens24f: minimal CI (Agent session 2)

| | |
|--|--|
| **Mode** | **Plan** first (workflow shape), then **Agent** to add the file |
| **Model** | **Tier B** — Composer 2.5 or GPT medium |

**What:** Add GitHub Actions from Phase 12 outline (**P12-001**): analyze, `flutter test`, Gradle unit tests.

**Repo:** `lens24f`

**Verify (local only):** Run the same commands the workflow will use—no need to push to GitHub until you want remote CI.

```bash
dart analyze lib test
flutter test
cd example/android && ./gradlew :lens24f:testDebugUnitTest
```

**Prompt:**

```text
Add lens24f/.github/workflows/ci.yml per AUDIT_LOG Phase 12 proposed outline:
- dart analyze lib test
- flutter test
- cd example/android && ./gradlew :lens24f:testDebugUnitTest
Optional job comment: Maven-only compile with useLocal=false (P07-001) once that works.
Minimal diff; no secrets. Do not git push. Run the workflow steps locally and report results. Document in commit message P12-001.
```

---

## Step 3 — lens24a: recognition parity for customers (Agent session 3)

| | |
|--|--|
| **Mode** | **Plan** (diff iOS vs Android CheckSum), then **Agent** to implement |
| **Model** | **Tier A** — Opus or Sonnet thinking-high for C++ recognizer logic |

**What:** Fix customer-visible card recognition before Maven republish (**P08-001** first-digit whitelist, **P08-006** BIN/checksum). Optional: **P10-002** deploy failure, **P10-004** JNI frame validation.

**Repo:** `lens24a` (lens24f workspace optional for later pin)

**Verify:** lens24a `demo` scan on device; no regression on test cards you use.

**Prompt:**

```text
In lens24a, fix P08-001 and P08-006 (NumberRecognizer CheckSum / BIN parity with iOS per AUDIT_LOG Phase 8).
Keep changes minimal and testable. Do not remove copyright headers.
After changes, tell me how to run the demo module and what card types to try.
```

---

## Step 4 — lens24a: Maven release + plugin compiles (Agent session 4)

| | |
|--|--|
| **Mode** | **Plan** (API diff lens24f Kotlin vs Maven AAR), then **Agent** per repo |
| **Model** | **Tier A** for analysis; **Tier B** for pin bumps and Gradle-only edits |

**What:** Align lens24a SDK API with lens24f plugin; prove the **customer path** compiles (**P07-001**, **P10-009**, **P17-002**, **P17-005**). **Locally:** `publishToMavenLocal` and/or `useLocal=true` first; bump `lens24MavenVersion` only when **you** publish to Maven Central later.

**Repo:** `lens24a` then `lens24f`

**Verify (local):**

```bash
# lens24a: install AAR to local Maven repo
./gradlew publishToMavenLocal   # or your sdk publish task

# lens24f example/android: Maven-only mindset (useLocal=false + local repo), or sibling :lens24-sdk
./gradlew :lens24f:compileDebugKotlin
```

**Prompt:**

```text
Plan then implement the Maven customer-path fix for P07-001 (local verification only—no git push, no Maven Central publish):
1) What API does lens24f plugin Kotlin expect vs lens24 3.0.0 AAR?
2) Fix API in lens24a (@RestrictTo on internals) and prove compile via publishToMavenLocal + lens24f compileDebugKotlin, OR adjust plugin to match published API.
3) Draft lens24MavenVersion / INTEGRATION §6 updates for when I publish remotely myself.
Do not run publish to remote repositories.
```

---

## Step 5 — lens24i: move license gate into closed binary (Agent session 5)

| | |
|--|--|
| **Mode** | **Plan** (architecture + file list), then **Agent** in small local commits |
| **Model** | **Tier A** — Opus or Sonnet thinking-high (**P04-001** is open P0 security) |

**What:** Close **P04-001** (and **P04-012** watermark): enforcement inside `Lens24.xcframework`, not only public Swift in lens24f.

**Repo:** `lens24i`, then rebuild binaries

**Verify:** Lens24Example on **physical device** — eval watermark + licensed scan; source-mode `LENS24F_IOS_SOURCE=1` still maintainable if documented.

**Prompt:**

```text
Audit-only planning first, then implementation epic for P04-001:
Move Lens24LicenseGate / eval watermark enforcement into the closed Lens24 binary (lens24i), not shipped as editable Swift in lens24f pub path.
List files to change, build steps from ios/BINARY_DISTRIBUTION.md, and how lens24f-ios republish fits P06-001.
Do not commit huge accidental framework blobs without a version tag story.
```

---

## Step 6 — lens24f-ios: republish XCFrameworks (Agent session 6)

| | |
|--|--|
| **Mode** | **Manual** release runbook + **Agent** for podspec/tag/doc edits only |
| **Model** | **Tier B** — Composer 2.5 (follow [ios/BINARY_DISTRIBUTION.md](../ios/BINARY_DISTRIBUTION.md) literally) |

**What:** Build and drop updated `Lens24` + `lens24f` XCFrameworks into the tree or local pod path (**P06-001**), **P09-001** minos alignment, **P21-002** bundle ID, **P21-001** THIRD_PARTY_NOTICES. **Tag / push `lens24f-ios` only when you** are ready to share binaries.

**Repo:** `lens24f-ios`, `lens24f` podspec pin (local `pod install` / path override until you push a tag)

**Verify:**

```bash
cd lens24f/example/ios && pod install   # clean machine mindset
vtool -show build/ios/iphoneos/Runner.app/Frameworks/Lens24.framework/Lens24  # minos
```

**Prompt:**

```text
Follow BINARY_DISTRIBUTION.md locally: rebuild XCFrameworks after lens24i P04-001 work.
Ship THIRD_PARTY_NOTICES (P21-001). Align iOS deployment target docs with vtool minos (P09-001, P17-001).
Update lens24f podspec for local testing (path or prepare_command) without pushing tags unless I ask.
Give me a clean-machine pod install checklist I can run before I push lens24f-ios myself.
```

---

## Step 7 — lens24f: integration docs + bridge fixes (Agent session 7)

| | |
|--|--|
| **Mode** | **Agent** (docs + Swift/Kotlin); **Plan** first only if P03 wire change is large |
| **Model** | **Tier B** for docs; **Tier A** if changing channel error codes (**P03-002**) |

**What:** Pin versions in docs; apply INTEGRATION snippets from Phase 15/16 (**P16-004**, **P17-001/002**); fix **P03-001** stuck scan, **P03-002** camera deny code if in scope.

**Repo:** `lens24f`

**Verify:** Phase 19 **block A** (below).

**Prompt:**

```text
In lens24f:
1) Apply INTEGRATION.md updates from AUDIT_LOG Phase 15 and 16 proposed snippets (performance + CardScanLocalization/a11y).
2) Fix P03-001 Swift pendingResult if still reproducible (rotate/dismiss without finish).
3) Re-read INTEGRATION §4 iOS 15.x vs shipped binary minos.
Run flutter test and summarize remaining open P1s on customer path only.
```

---

## Step 8 — Manual QA → RC1 (Phase 19)

| | |
|--|--|
| **Mode** | **Manual** on devices; **Agent** + **Tier C** to generate/fill checklist markdown |
| **Model** | **Tier C** — Composer 2.5 Fast (or **Tier B** if you want triage of failures) |

**What:** Execute **block A** (Flutter example) from Phase 19 on real devices (**P19-002**). Save the filled checklist locally (e.g. `doc/` or your notes); create a GitHub Release **when you** push and publish.

**Repo:** `lens24f` example

**Verify:** Checklist in [AUDIT_LOG.md Phase 19](AUDIT_LOG.md) — eval, licensed, invalid license, release APK, lifecycle, optional TalkBack/VoiceOver.

**Prompt:**

```text
Walk me through Phase 19 AUDIT_LOG block A step by step for today’s build:
- commands for eval vs --dart-define=LENS24_LICENSE
- what to record for RC1 sign-off
- which open items (P03-001, P04-001) are still acceptable vs blocking
I will run on device; you prepare a markdown checklist I can fill in.
```

**RC1 done when:** P0 = 0, P07-001 + P06-001 resolved, block A passed.

---

## Step 9 — GA: legal, CI, accepted risks

| | |
|--|--|
| **Mode** | **Plan** (legal/commercial checklist); **Agent** only for doc/LICENSE edits you approve |
| **Model** | **Tier A** — Opus/Sonnet for commercial + risk register; not a substitute for a lawyer |
| **Done** | 2026-10-19 — see [AUDIT_LOG.md Phase 20b](AUDIT_LOG.md#phase-20b--ga-readiness-step-9) (accepted-risk register, GA checklist, master-table status refresh). |

**What:** Finish customer-path P1s or accept risk with owner + date; commercial docs (**P21-003**, **P21-008**). After you push, remote CI (**P12-001** from step 2) can gate PRs—until then, keep running the same commands locally.

**Prompt:**

```text
Using AUDIT_LOG Phase 20 accepted-risk register and customer-path P1 table:
1) List which P1s must be fixed before GA vs proposed accept (P04-003, P00-007, P06-004).
2) Draft GA checklist: notices P21-001, LICENSE terms P21-003, pricing page P21-008.
3) Suggest order of remaining P2 backlog post-GA (P08-007 CrossPlatform unification).
Audit doc update only unless I ask to implement.
```

---

## Step 10 (optional) — Phase O1 maintainer handbook

| | |
|--|--|
| **Mode** | **Plan** (audit-only section in log) or **Agent** if writing `doc/` handbook files |
| **Model** | **Tier B** — Composer 2.5 |
| **Done** | 2026-10-19 — see [AUDIT_LOG.md Phase O1](AUDIT_LOG.md#phase-o1--plugin-maintainer-handbook-outline) (15-section outline). |

**What:** Document release train, support boundaries, issue templates — not blocking RC1.

**Prompt:**

```text
Phase O1 audit-only: add Phase O1 section to doc/AUDIT_LOG.md with maintainer handbook outline (10–15 sections) specific to lens24f + Maven + lens24f-ios + commercial license. Include version lockstep, publish order, and support boundaries. No code changes.
```

---

## Quick reference — canonical blockers

| ID | Theme | Step | Mode | Model |
|----|--------|------|------|-------|
| P04-001 | iOS gate in binary | 5 → 6 | Plan → Agent | **A** |
| P07-001 | Maven vs plugin | 3 → 4 | Plan → Agent | **A** / **B** |
| P06-001 | Stale iOS binaries | 6 | Manual + Agent | **B** |
| P12-001 | CI | 2 | Plan → Agent | **B** |
| P19-002 | Device QA | 8 | Manual | **C** |

---

## When you go remote (your call, not part of steps 0–10)

After local RC1 sign-off, typical order **you** run manually:

1. `git push` each repo (lens24f, lens24a, lens24i, lens24f-ios as applicable).
2. Publish Maven artifact and set `lens24MavenVersion` on the public coordinate.
3. Push `lens24f-ios` tag / release assets; refresh lens24f podspec `prepare_command` tag.
4. Open PRs if you use them; remote CI from step 2 runs on push.
5. GitHub Release + paste Phase 19 checklist.

---

## Tracking progress

Update finding **Status** in `AUDIT_LOG.md` only when you intentionally close an item (or keep a separate issue board). Phase 20 deliberately left the master table unchanged during consolidation.

*Generated from completed audit phases 0–20. Last aligned with Phase 20 consolidation in AUDIT_LOG.*

**Wave 2:** For additional audit phases (22–35) and horizon-based implementation backlog, see [AUDIT_PLAN_2.md](AUDIT_PLAN_2.md) and [AUDIT_ROADMAP.md](AUDIT_ROADMAP.md).
