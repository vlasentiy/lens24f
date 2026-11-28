# Later: iOS OpenCV 3.0.0 → 3.4.3

Separate from the shared-core migration. Requires:

1. Replace `Lens24/lib` OpenCV binaries with 3.4.3 arm64 device libs matching Android.
2. Re-run the B1 corpus gate (≤0.5 pp regression per field).
3. Re-run `check_exports.sh` and lens24f example on two iOS device generations.

Do not start until Stage C is shipped and baselines are recorded with OpenCV 3.0.0.
