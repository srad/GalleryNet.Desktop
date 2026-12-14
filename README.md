# GalleryNet Desktop

Windows sync client for [GalleryNet](https://github.com/srad/GalleryNet). A tray app that mirrors
your server library to a local folder, so photos and videos appear in Explorer and open like
ordinary files.

**Status: early development.** The app builds and runs, pairs with nothing yet, and writes no files
to disk. See [ROADMAP.md](ROADMAP.md) for what works, what is next, and why the phases are ordered
the way they are.

## Requirements

- Flutter 3.44+ with the Windows desktop toolchain (`flutter doctor` should show Visual Studio with
  the "Desktop development with C++" workload)
- A checkout of `gallerynet_client_core` **as a sibling directory** - see below
- A running GalleryNet server to pair against

## Getting started

This app depends on the shared engine package `gallerynet_client_core`, which lives in its own
repository. `pubspec.yaml` pins it to a commit of that public repo, so this repo resolves on its
own. To develop both together, clone the package next to it and create the gitignored
`pubspec_overrides.yaml` (the exact content is in the comment on that dependency in
`pubspec.yaml`), which points pub at `../gallerynet_client_core`:

```
src/
|-- gallerynet_client_core/   <- shared sync engine, API client, local store
`-- gallerynet_desktop/       <- this repo
```

```bash
git clone git@github.com:srad/gallerynet_client_core.git
git clone git@github.com:srad/GalleryNet.Desktop.git gallerynet_desktop

cd gallerynet_desktop
flutter pub get
flutter run -d windows
```

Without `pubspec_overrides.yaml` the pinned commit is used. Bump its `ref` (after pushing the
package) when the app needs newer engine code.

## Commands

| Task | Command |
| --- | --- |
| Run | `flutter run -d windows` |
| Test | `flutter test` |
| Analyze | `flutter analyze` |
| Regenerate drift code | `dart run build_runner build --delete-conflicting-outputs` |
| Release build | `flutter build windows --release` |

`lib/mirror/mirror_database.g.dart` is generated but **committed**, so a fresh clone compiles
without running `build_runner` first.

## How it fits together

The sync engine is not in this repository. `gallerynet_client_core` owns the ordered event log,
cursor and outbox, the API client, and the local store; this app supplies the desktop shell around
it - tray icon, window lifecycle, pairing UI - plus the piece that is genuinely desktop-specific:

**The mirror index** (`lib/mirror/`) maps each server media item to the path its file will occupy on
disk. The server has no directory hierarchy, so those paths are synthesised and sanitised for
Windows here. That is the interesting code in this repo, and where the tests are.

## License

PolyForm Noncommercial 1.0.0, inherited from GalleryNet - see [LICENSE](LICENSE). Commercial use
requires a separate license.
