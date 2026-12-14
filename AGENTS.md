# GalleryNet Desktop - Agent Guide

Windows tray client for GalleryNet. Read `README.md` first for setup and commands; this file covers
what an agent needs beyond that.

**Do not restate here what other files own.** `README.md` has setup and commands, `ROADMAP.md` has
the plan and the decision record. This file is only for rules and traps that apply while changing
code.

## The engine is in another repository

This app is a shell around `gallerynet_client_core`: `pubspec.yaml` pins a commit of the public
repo, and a gitignored `pubspec_overrides.yaml` points it at the sibling checkout for local work.
Sync, API, models and the local store live there, **not here**.

- A change to sync behaviour almost always belongs in the package, not in this repo.
- The package is also consumed by the GalleryNet mobile app, so a change there can break mobile.
  Run both suites - see *Verification*.
- Claude cannot read or edit the sibling repos without `--add-dir ../gallerynet_client_core`.

## What lives here

| Area | Path | Notes |
| --- | --- | --- |
| Mirror index | `lib/mirror/` | The one genuinely desktop-specific piece; carries the tests |
| Desktop shell | *not yet written* | Tray, window lifecycle, autostart - see ROADMAP "Resume here" |
| Entry point | `lib/main.dart` | Currently a **temporary** database probe, replaced by the tray shell |

## Rules that matter

- **Path synthesis is a one-way door.** `lib/mirror/mirror_path.dart` decides where every file will
  land on disk. Once files exist, changing it is a migration, not a refactor. It must stay a pure
  function of `MediaSummary`, deterministic and order-independent - two clients that enumerate the
  library in different orders must produce byte-identical paths.
- **Never write anything except mirrored media into the sync root.** Thumbnails, caches and logs go
  in app-support data. A stray file in the root looks like new user content to the future watcher
  and gets uploaded back to the server.
- **Wrap `window_manager` and `tray_manager` behind one interface.** Both carry a migration notice
  to `libnativeapi/nativeapi-flutter`; keeping the seam makes that swap one file.
- **Autostart is written directly with `win32_registry`.** `launch_at_startup` was removed on
  purpose; ROADMAP phase 1 records why.
- `*.g.dart` is committed. Regenerate with `build_runner`, never hand-edit.
- Documentation is **ASCII-only**, matching the GalleryNet repo. No em dashes, arrows, ellipses or
  box-drawing characters: use `-`, `->`, `...` and `|--`.

## Verification

`flutter analyze` and `flutter test` here, and in the package after any change that touches it:

```bash
flutter test                              # this repo
cd ../gallerynet_client_core && flutter test
cd ../GalleryNet/mobile && flutter test   # the package's other consumer
```

ROADMAP.md carries the current baseline count; do not let it drop.

[!] **`flutter analyze` alone is not a sufficient gate.** Native SQLite reaches this app through
build hooks rather than a Flutter plugin, so a dependency problem there fails at run time while
analysis stays clean. After touching dependencies, actually run it:

```bash
flutter build windows --debug
GALLERYNET_PROBE_ONLY=1 ./build/windows/x64/runner/Debug/gallerynet_desktop.exe
```

This is not hypothetical - excluding generated code from analysis once hid a missing dependency in
the sibling package that only a test compile caught.
