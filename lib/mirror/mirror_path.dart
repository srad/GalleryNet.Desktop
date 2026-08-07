/// Synthesises the on-disk path for each media item.
///
/// The server has **no directory hierarchy** — `Folder` is a flat album list and
/// `MediaSummary` carries no path — so the mirrored tree is invented here rather
/// than mirrored from the server. That makes this file the definition of the
/// client's on-disk contract.
///
/// Two properties matter more than prettiness, because phase 4 turns these into
/// real files and any change afterwards is a migration:
///
/// 1. **Deterministic.** The same library must produce byte-identical paths on
///    every machine, so two clients never disagree about where a file lives.
/// 2. **Order-independent.** The result must not depend on the order items were
///    discovered in, which is why collisions are resolved over the whole set
///    rather than "first one wins, later ones get a suffix".
library;

import 'package:gallerynet_client_core/core/models/media_summary.dart';
import 'package:path/path.dart' as p;

/// Top-level directory for the date-organised tree.
const photosDirectory = 'Photos';

/// Characters Windows forbids in a path component, plus the control range.
final _illegalChars = RegExp(r'[<>:"/\\|?*\x00-\x1f]');

/// Names Windows reserves regardless of extension (`CON.jpg` is still invalid).
const _reservedNames = <String>{
  'CON', 'PRN', 'AUX', 'NUL',
  'COM1', 'COM2', 'COM3', 'COM4', 'COM5', 'COM6', 'COM7', 'COM8', 'COM9',
  'LPT1', 'LPT2', 'LPT3', 'LPT4', 'LPT5', 'LPT6', 'LPT7', 'LPT8', 'LPT9',
};

/// Budget for the file name itself.
///
/// Windows' classic limit is 260 characters for the *whole* path, and the sync
/// root is a user directory of unknown depth, so the base name is kept well
/// under it rather than computed against a specific root.
const maxBaseNameLength = 96;

/// Length of the disambiguating id fragment appended on collision.
const _idSuffixLength = 8;

/// The relative path for [media] ignoring collisions with anything else.
///
/// Exposed for tests; [synthesisePaths] is what callers should use, because
/// only it can see collisions.
String basePathFor(MediaSummary media) {
  final date = media.originalDate.toLocal();
  final year = date.year.toString().padLeft(4, '0');
  final stamp =
      '$year-${_two(date.month)}-${_two(date.day)}';
  final name = _sanitiseFileName(_sourceName(media));
  return p.posix.join(photosDirectory, year, '${stamp}_$name');
}

/// Relative paths for every item in [media], keyed by media id.
///
/// Items whose [basePathFor] collides **all** receive an id suffix — including
/// the first one seen. Suffixing only the later arrival would make the result
/// depend on discovery order, so two clients that enumerated the library in
/// different orders would disagree about where the same file lives.
Map<String, String> synthesisePaths(Iterable<MediaSummary> media) {
  final byBase = <String, List<MediaSummary>>{};
  for (final item in media) {
    byBase.putIfAbsent(basePathFor(item), () => []).add(item);
  }

  final result = <String, String>{};
  for (final entry in byBase.entries) {
    final items = entry.value;
    if (items.length == 1) {
      result[items.single.id] = entry.key;
      continue;
    }
    for (final item in items) {
      result[item.id] = _withIdSuffix(entry.key, item.id);
    }
  }
  return result;
}

/// The user-facing name to build the path from.
///
/// Mirrors `MediaSummary.displayName`: `original_filename` when the server has
/// one, otherwise the basename of the opaque storage path.
String _sourceName(MediaSummary media) {
  final original = media.originalFilename.trim();
  return original.isEmpty ? p.basename(media.filename) : original;
}

String _two(int value) => value.toString().padLeft(2, '0');

/// `<stem>_<id fragment><ext>` — the suffix goes before the extension so the
/// file still opens in the right application.
String _withIdSuffix(String basePath, String mediaId) {
  final dir = p.posix.dirname(basePath);
  final name = p.posix.basename(basePath);
  final extension = p.extension(name);
  final stem = extension.isEmpty
      ? name
      : name.substring(0, name.length - extension.length);
  final fragment = mediaId.replaceAll('-', '');
  final shortId = fragment.length <= _idSuffixLength
      ? fragment
      : fragment.substring(0, _idSuffixLength);
  return p.posix.join(dir, '${stem}_$shortId$extension');
}

/// Make [name] safe as a single Windows path component.
///
/// Preserves the extension while truncating, so a very long name stays openable
/// rather than losing its type.
String _sanitiseFileName(String name) {
  var cleaned = name.replaceAll(_illegalChars, '_');

  // Windows silently strips trailing dots and spaces, which would make the
  // stored path and the real path disagree. This runs BEFORE the dot-collapse
  // below: collapsing first would turn `holiday...` into `holiday_` and invent
  // a character the user never had.
  cleaned = cleaned.replaceAll(RegExp(r'[. ]+$'), '');

  // Collapse remaining runs of dots. Replacing the separators above already
  // makes it impossible for a name like `..\..\evil.jpg` to escape its
  // directory — the result is one component either way — but leaving literal
  // `..` inside a filename invites misreading by anything that later
  // normalises the path. A single dot is untouched, so extensions survive.
  cleaned = cleaned.replaceAll(RegExp(r'\.{2,}'), '_');
  if (cleaned.isEmpty) {
    cleaned = 'untitled';
  }

  var extension = p.extension(cleaned);
  // A "extension" longer than this is almost certainly a dot in the name.
  if (extension.length > 12) {
    extension = '';
  }
  var stem = extension.isEmpty
      ? cleaned
      : cleaned.substring(0, cleaned.length - extension.length);
  if (stem.isEmpty) {
    stem = 'untitled';
  }

  // `CON.jpg` is reserved too, so the check is on the stem, not the whole name.
  if (_reservedNames.contains(stem.toUpperCase())) {
    stem = '${stem}_';
  }

  final budget = maxBaseNameLength - extension.length;
  if (budget > 0 && stem.length > budget) {
    stem = stem.substring(0, budget);
    // Truncation can re-expose a trailing dot or space.
    stem = stem.replaceAll(RegExp(r'[. ]+$'), '');
    if (stem.isEmpty) {
      stem = 'untitled';
    }
  }

  return '$stem$extension';
}
