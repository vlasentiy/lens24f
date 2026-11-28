# Lens24 license renewals (seller playbook)

Operational guide for **you** (the seller) when buyers have time-limited licenses (`exp` in the token). Complements [LICENSE_WORKFLOW.md](LICENSE_WORKFLOW.md) (minting and verify).

Buyer-facing integration details: [doc/INTEGRATION.md](../doc/INTEGRATION.md) §2.

---

## How renewal works (no license server)

- There is **no “extend current key”** operation. Renewal = run `issue_license.dart` again with the **same** `--ios` / `--android` IDs and a new `--days` or `--exp`.
- You send a **new** full `L24.1…` line (new `iat`, new `exp`, new signature). The buyer **replaces** the old string in CI secrets, `--dart-define`, or runtime config — they do not patch the old token.
- Unless you rotate Ed25519 keys (`--generate-keys --force`), all tokens verify with the **same public key** in the SDK. Buyers do **not** need a new **plugin/SDK** version for renewal — only a new license string (and often a new **app** build; see below).

| Situation | What to do |
|-----------|------------|
| **Normal renewal** | New `L24.1…`, same bundle IDs, later `exp` |
| **Perpetual license** | Mint without `--days` / `--exp` (no renewal cliff) |
| **Key rotation (rare)** | New key pair → every buyer needs a new token **and** an app build that ships the new public key |

---

## What breaks for the buyer when `exp` passes

Native / Dart behavior (see INTEGRATION.md):

- `Lens24f.init(license: …)` with an expired or wrong-app string → `PlatformException` code **`invalid_license`**.
- `scan` without a valid license → **`CardScanFailure`** with code **`license_required`**.

Users on a build that still embeds an expired token lose card scan (or fail at startup if the app always `init`s with that string on launch). There is **no automatic grace period** in the offline model unless you design one into token dates or contract.

**Re-init:** A later successful `Lens24f.init` **replaces** license state. Runtime-loaded keys can be updated without a store release if the buyer implemented that pattern.

---

## Do end users need an app store update?

Depends how the **buyer** injects the license — not on whether you “prolong” vs issue a “new” token (both are a new string).

### Build-time (`String.fromEnvironment('LENS24_LICENSE')` / CI `--dart-define`)

- License is **compiled into the binary**.
- **Renewal usually means a new store build** (or new IPA/APK/AAB). Installed users keep the old binary until they update; after `exp`, scanning fails until they install a build with the new token.
- **No SDK update** required for renewal if signing keys are unchanged.

### Runtime (`Lens24f.init(license: …)` from secure config / remote config / backend)

- Buyer can deploy the new string server-side; users pick it up on next launch (if the app fetches and calls `init` again).
- Tradeoffs: secure delivery, no key in git — buyer’s responsibility.

### Who is licensed?

The token binds **iOS bundle ID + Android applicationId**, not each end-user device. One key per **app** (per platform IDs), typically shared by all users of that app.

---

## Minimize buyer discomfort (“worst case” prevention)

You cannot push a new key into compile-time builds remotely. Focus on **early notice**, **overlapping validity**, and **clear actions**.

### 1. Reminder emails

When minting with `--days` or `--exp`, **record `exp`** (stderr prints signed JSON when you issue). Set calendar/CRM reminders:

| When | Purpose |
|------|--------|
| **60 days before `exp`** | First heads-up: build-time vs runtime `init`, plan store release if needed |
| **30 days** | Renewal window; send replacement token on payment |
| **14 days** | Urgent if they have not confirmed receipt of new token |
| **7 days** | Last chance before scans fail for users on old builds |

Include in each reminder:

- Expiry date (**UTC**) and licensed **bundle IDs**
- **Build-time** → new **store build** likely required for end users
- **Runtime `init`** → update server/remote config only
- Link to INTEGRATION.md §2
- One line: reply with payment/PO; you will send a new `L24.1…` (same app IDs, new expiry)

### 2. Overlap when minting the renewal (high impact)

When they pay or renew early, avoid a gap for users still on the old binary.

**Prefer:** set the new token’s `exp` to **previous `exp` + renewal period** (or at least **previous `exp` + 30–90 days** grace).

- Old token remains valid until its original `exp`.
- New token is valid immediately.
- Buyer can ship an update anytime in the overlap.

Example: old `exp` = 2026-06-01; they renew 2026-04-01 → new `exp` = 2027-06-01 (or 2026-09-01 if you only add 90 days past old `exp`).

Use `--exp <unix>` when `--days` from “now” would shorten coverage for stragglers.

### 3. What to send on renewal

Same as first purchase, plus “renewal” wording:

1. **New** full `L24.1…` line
2. **New `exp`** in plain language
3. **Action:** replace secret in CI / `--dart-define` / remote config; release app if build-time
4. Optional: paste `--verify` output so they can check before merge

```bash
dart run tool/issue_license.dart --verify 'TOKEN' \
  --ios com.buyer.app \
  --android com.buyer.app
```

### 4. Product / contract options

| Option | Effect |
|--------|--------|
| **Perpetual** (omit `exp`) | No expiry cliff |
| **Annual + overlap policy** | Contract: new token’s `exp` extends past previous `exp` by N days |
| **Document runtime `init`** at sale | Renewals without store release for adopters |
| **Short eval bridge** | Goodwill only: separate short `--days` token if they are late (policy choice) |

### 5. What you cannot do offline

- Cannot extend an already-shipped token without a **new** signed string.
- Cannot force-update their app — only remind and overlap.
- v1 has no revocation of non-expired tokens; **`exp`** is the main time bound.

---

## Seller checklist

1. Log `iat`, `exp`, iOS/Android IDs, buyer email when minting.
2. Calendar reminders at T−60 / T−30 / T−14 / T−7.
3. On renewal: mint with **overlapping `exp`** (use `--exp` when needed).
4. Email: new token + integration path + optional verify output.
5. At first sale, ask: **build-time or runtime license?** — tailor reminders.

---

## Minting commands (quick reference)

365 days from issue time (first purchase or if overlap not needed):

```bash
dart run tool/issue_license.dart \
  --ios com.buyer.app \
  --android com.buyer.app \
  --days 365
```

Fixed expiry (renewals with overlap):

```bash
dart run tool/issue_license.dart \
  --ios com.buyer.app \
  --android com.buyer.app \
  --exp 1735689600
```

Perpetual:

```bash
dart run tool/issue_license.dart \
  --ios com.buyer.app \
  --android com.buyer.app
```

---

## Related files

| File | Role |
|------|------|
| [LICENSE_WORKFLOW.md](LICENSE_WORKFLOW.md) | Mint, verify, key setup |
| [issue_license.dart](issue_license.dart) | CLI |
| [../doc/INTEGRATION.md](../doc/INTEGRATION.md) | Buyer init, errors, checklist |
