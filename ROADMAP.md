# GalleryNet Desktop - Roadmap

The Windows sync client for [GalleryNet](https://github.com/srad/GalleryNet): a OneDrive-style tray
app where the library appears as a folder, files **hydrate on open** rather than downloading up
front, and local changes propagate back.

Status: [~] in progress | [ ] planned | [x] shipped | [-] shelved

**Current state (2026-08-07): phase 1 in progress.** The app scaffolds, builds and opens its local
database on Windows. The tray shell, pairing UI and the enumerate-and-index pass are what remain -
see *Resume here* below.

---

## Working set - three sibling repos under `C:\Users\saman\src\`

| Repo | Remote | Role |
| --- | --- | --- |
| `GalleryNet` | `srad/GalleryNet` | server, web frontend, `mobile/` |
| `gallerynet_client_core` | *none yet* | shared engine; pubspec points at `srad/gallerynet_client_core`, which does not exist |
| `gallerynet_desktop` | `srad/GalleryNet.Desktop` | this repo |
| `virtual_files` | - | not created; phase 2 |

This app depends on the package **by version with a `dependency_overrides` path entry**
(`../gallerynet_client_core`), so the sibling checkout is what actually builds; the override is
dropped for release. Run `flutter pub get` in each after cloning.

**Verification baseline (2026-08-07): 568 tests green** - desktop 18, package 331, mobile 219 - all
three `flutter analyze` clean.

## Design decisions

[!] **Windows first; Linux is stubbed and lands later** (decided 2026-08-05). Every Linux surface
ships as a dummy behind the same Dart interface, so the seam exists from day one and the real
implementation drops in without touching callers. This is deliberately the *easier* order: Windows
is the stronger platform on both axes below, so neither Linux constraint blocks v1.

[!] **Sync root defaults to `%USERPROFILE%\GalleryNet`**, user-changeable. Deliberately *not* under
`Documents`, which Windows often redirects into OneDrive - that would nest one sync engine inside
another.

[!] **Two constraints decide the design.**

*The server has no directory hierarchy* - `Folder` is a flat album list and `MediaSummary` carries
no path, so the mirrored tree is currently **synthesised** (`Photos/<yyyy>/<yyyy-MM-dd>_<name>`),
collisions disambiguated by a `media_id` suffix so two clients agree byte for byte. Local moves
therefore have no server meaning and get reconciled back; local *deletes* map to `media_trash`.

[!] **That constraint is expected to be removed rather than worked around.** The server-side fix is
the **"Media location milestone"** in `GalleryNet/ROADMAP.md`, specified in
`GalleryNet/docs/MEDIA_LOCATION.md` (2026-12-14; beads epic `GalleryNet-jl7`, this repo's slice is
S3, `GalleryNet-jl7.3`), and it **blocks phase 4**. Media get a `folder_path` and a mutable leaf
name. The server is the arbiter of names: it sanitises with these Windows rules, ported to Rust as
the single implementation, and suffixes collisions case-insensitively as `name (n).ext`. It always
reports the final location (`media.moved` event), so the client adopts the server's answer. Local
renames and folder renames become the `media_move` / `media_move_dir` commands; a move to the
current location is a no-op, which stops a rename echoing back. Once it lands, the whole synthesis
layer here is deleted and the mirror becomes a 1:1 rendering of a server-owned tree. The synthesis
stays only as the phase-1 fallback. **It is not the backfill default:** the server's default is
`<yyyy>/<yyyy-MM>/<name>` with the name unchanged, deliberately without the `<yyyy-MM-dd>_` prefix
(server suffixing provides the uniqueness the prefix was for).

*Linux is the weaker platform, twice over* - `Directory.watch(recursive: true)` is unsupported there
(inotify), so a Linux build needs `package:watcher` and an `fs.inotify.max_user_watches` budget; and
there is no desktop placeholder API, so on-demand means a FUSE mount that exists only while the
daemon runs. **Both are deferred, not solved:** Windows supports recursive watching natively and has
a real placeholder API, so v1 sidesteps both. When Linux lands, full-mirror mode is a first-class
option there rather than a degraded fallback.

## Phases

Phases were **renumbered on 2026-08-07 so that phase order == execution order.** They used to read
1,2,3,4 while actually needing to run 1,3,4,2, which is a trap for anyone picking this up cold.

- [x] **Phase 0 - extract the engine into `gallerynet_client_core` (2026-08-05).** The sync engine,
  API client (vendored generated client), models, storage and the auth/media/offline/people/shares/
  visual-search repositories now live in a sibling package, with `lib/testing.dart` exporting the
  engine fakes so both apps share one set of doubles. Extraction was decided **per file, by what
  each imports** - whole directories were not extractable, because every `application/` file is
  riverpod-coupled. Identifier-pair APIs were converted to named arguments in the same pass, which
  closed a live trap: `LocalStore.assignFace(faceId, personId)` and
  `ApiClient.assignFaceToPerson(session, personId, faceId)` took the same two ids in **opposite
  order**, both bare `String`.

- [~] **Phase 1 - Windows app shell + mirror index.** *In progress; scaffold and index foundations
  landed 2026-08-07.* **Scope was cut deliberately: phase 1 downloads no originals.** It builds the
  index and the sync root; real files arrive as placeholders in phase 3, which is the end state
  anyway - so a first pair cannot silently pull tens of GB onto a laptop.
  - [x] Scaffolded (`--platforms=windows`), builds clean. Latest dependency versions throughout,
    including a **desktop-only** `dependency_overrides` bump of `flutter_secure_storage` to 11.x
    (mobile stays on 10.x, where the v11 Android cipher migration would matter).
    `launch_at_startup` was dropped for `win32_registry` directly: it pinned `win32 ^5.x` and
    blocked that bump, and it only wraps one `HKCU\...\Run` write.
  - [x] **The `sqlite3` build hook is proven on Windows**, by running the built exe rather than
    inferring it (`DB PROBE: ok - wrote 1, read 1, deleted to 0`). Worth the step: native SQLite
    arrives through `package:sqlite3` v3 **build hooks**, not a Flutter plugin, so it is the one
    dependency that can fail at run time while `flutter analyze` stays perfectly clean.
    `sqlite3_flutter_libs` is a **no-op on every platform** since 0.6.0 and was dropped from the
    package, where its comment had wrongly claimed to be the bundled native SQLite.
  - [x] `MirrorDatabase` - a **desktop-only** drift DB. This is why the "first `onUpgrade`" blocker
    recorded earlier **does not apply**: the shared `AppDatabase` stays at `schemaVersion 1` and
    mobile gains neither an unused table nor a migration.
  - [x] Pure path synthesis + Windows sanitisation (reserved device names, illegal characters,
    trailing dots/spaces, length budget, order-independent collision suffixes), **18 tests**. Two
    real bugs were caught by them: `..` runs surviving inside a filename, and a rule-ordering error
    that turned `holiday...` into `holiday_`, inventing a character the user never typed.

- [ ] **Phase 2 - `virtual_files`, published.** ffigen bindings to `cldapi.dll` for Windows; the
  Linux/FUSE implementation is a **dummy that reports unsupported**, so the package publishes with
  an honest platform matrix rather than a broken second backend. Native-thread callbacks are where
  the subtle bugs will be. **Licence must be settled first:** GalleryNet is PolyForm Noncommercial,
  which a general-purpose package should probably not inherit, and publishing is irreversible.
  `virtual_files` was free on pub.dev as of 2026-08-05.

- [ ] **Phase 3 - mirror on placeholders**, plus pin/unpin and eviction of cold files. This is where
  files first appear on disk.

- [ ] **Phase 4 - local changes propagate back.** Uploads, outbox-backed deletes, and conflict
  copies reusing `isInternalHiddenSyncPath`. Watching can use plain
  `Directory.watch(recursive: true)` while Windows-only - the swap to `package:watcher` is part of
  the Linux work, not this phase.
  [!] **Local writes are deliberately last.** With no files on disk until placeholders land, the
  "user deletes a file -> `media_trash`" half has nothing to watch. The "user drops a *new* file in
  -> upload" half does work against an empty tree and can be pulled forward if a usable upload path
  is wanted sooner.
  [!] **Must not start before the server location model lands** (*Media location milestone* in
  `GalleryNet/ROADMAP.md`, slices S1 server and S2 client-core of
  `GalleryNet/docs/MEDIA_LOCATION.md`), or it will be built against synthesised paths that then need
  migrating. Phase 3 should wait for it too, since the path scheme is a one-way door once files
  are on disk.

- [ ] **Phase 5 - Linux.** Add the `linux` build target, swap the watcher, and replace the FUSE
  dummy with a real mount. Kept as its own phase so a Windows release never waits on it.

## Resume here

Three pieces left in phase 1, in any order:

**(a) Tray shell** - `window_manager` + `tray_manager` behind a thin `DesktopShell` interface (both
carry a migration notice to `libnativeapi/nativeapi-flutter`, so keep the seam), with
close-hides-to-tray via `setPreventClose` + `onWindowClose` + `hide()`, and autostart written
directly through `win32_registry`.

**(b) Pairing + settings UI** - `AuthRepository.joinDevice(baseUrl:code:deviceName:)` needs only a
typed code, no QR, plus a window showing connection state, sync root and index count, and surfacing
`SyncRunState.lastError` prominently. A tray app that fails silently is invisible.

**(c) Enumerate-and-index pass** - page `MediaRepository.fetchMedia` at `limit: 200`
(`MAX_PAGE_LIMIT`), feed `synthesisePaths`, write `mirror_entry`, then keep it converged from
`DeltaReplay`. `LibraryStats.totalFiles` from bootstrap gives the progress denominator.

[!] The wake trigger needs **no package change** - `SyncOrchestrator.triggerSync()` is already public
and self-deduplicating; an earlier draft wrongly assumed a new seam was required. A timer plus
window-focus events calling it is enough, because `SyncOrchestrator` drains on
`AppLifecycleState.resumed`, which a tray-only app may never see. Connectivity is already handled
inside the orchestrator.

## Risks

- **The path scheme is a one-way door** once phase 3 writes files. Cheap to change now, a migration
  later.
- **A tray app that fails to start syncing is invisible** - no window, no error. The settings window
  must surface `SyncRunState.lastError`, and the tray icon should reflect an error state.
- **`flutter_secure_storage` on Windows uses DPAPI**, which is per-user and does not roam. Copying
  the app directory to another machine loses the session; that is correct, but it should read as
  "sign in again", not as a crash.
- **The shared package has exactly one other consumer.** Its shape is proven by mobile only; this
  app is what validates it against a second, and where a wrong extraction boundary would surface.
