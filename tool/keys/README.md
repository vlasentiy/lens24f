# Lens24 license signing keys (maintainers only)

This directory holds the **seller** Ed25519 seed used by `dart run tool/issue_license.dart`.
Integrators never receive these files—only printed `L24.1…` license strings.

## Default layout

| File | Purpose |
|------|---------|
| `ed25519_private.hex` | 32-byte seed (gitignored). Generate with `--generate-keys`. |
| `license_public_key.dart` | Embedded public key copied into native verifiers at release time. |

## Keeping the seed out of the repo tree

Prefer storing the seed outside the clone:

```bash
export LENS24_LICENSE_SEED_FILE="$HOME/secure/lens24/ed25519_private.hex"
dart run tool/issue_license.dart --ios com.buyer.app --android com.buyer.app
```

Back up the seed encrypted offline. Anyone with the seed can mint valid licenses.

## Rotation (manual until `L24.2`)

1. Generate a new key pair (`--generate-keys` into a fresh path).
2. Update `license_public_key.dart`, `Lens24/CardRecognizer/License/WOLicensePublicKey.h`
   in **lens24i**, and rebuild `Lens24.xcframework` + lens24f-ios before releasing
   the plugin so native verifiers embed the new public key.
3. Re-issue licenses to customers. Old tokens stop verifying after they upgrade
   to a build with the new key (no per-token revocation).

Document customer communication and SLA in commercial terms (Phase 21).
