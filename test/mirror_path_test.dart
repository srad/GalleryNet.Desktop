import 'package:flutter_test/flutter_test.dart';
import 'package:gallerynet_client_core/core/models/media_summary.dart';
import 'package:gallerynet_desktop/mirror/mirror_path.dart';

/// The synthesised layout is the client's on-disk contract, and phase 4 turns
/// these strings into real files — so a change here is a migration, not a
/// refactor. These tests pin the contract.
void main() {
  MediaSummary media({
    String id = '11111111-2222-3333-4444-555555555555',
    String originalFilename = 'IMG_1234.jpg',
    String filename = 'ab/cd/stored-name.jpg',
    DateTime? originalDate,
  }) {
    return MediaSummary(
      id: id,
      filename: filename,
      originalFilename: originalFilename,
      mediaType: 'image',
      uploadedAt: DateTime.utc(2026, 8, 5),
      originalDate: originalDate ?? DateTime.utc(2026, 3, 9, 12),
      sizeBytes: 1024,
      isFavorite: false,
    );
  }

  group('basePathFor', () {
    test('is Photos/<year>/<date>_<original name>', () {
      expect(
        basePathFor(media()),
        'Photos/2026/2026-03-09_IMG_1234.jpg',
      );
    });

    test('zero-pads month and day', () {
      final path = basePathFor(
        media(originalDate: DateTime.utc(2026, 1, 2, 12)),
      );

      expect(path, contains('/2026/2026-01-02_'));
    });

    test('falls back to the stored basename when there is no original name', () {
      // Mirrors MediaSummary.displayName rather than inventing a second rule.
      expect(
        basePathFor(media(originalFilename: '')),
        'Photos/2026/2026-03-09_stored-name.jpg',
      );
      expect(
        basePathFor(media(originalFilename: '   ')),
        'Photos/2026/2026-03-09_stored-name.jpg',
      );
    });

    test('is deterministic — the same input twice gives the same path', () {
      expect(basePathFor(media()), basePathFor(media()));
    });
  });

  group('Windows name sanitisation', () {
    String nameOf(MediaSummary m) => basePathFor(m).split('/').last;

    test('replaces characters Windows forbids', () {
      final name = nameOf(media(originalFilename: 'a<b>c:d"e|f?g*h.jpg'));

      expect(name, '2026-03-09_a_b_c_d_e_f_g_h.jpg');
    });

    test('replaces path separators so the name cannot escape its directory', () {
      // A server-supplied name containing a separator must not create nesting.
      final path = basePathFor(media(originalFilename: r'..\..\evil.jpg'));

      expect(path.split('/'), hasLength(3));
      expect(path, startsWith('Photos/2026/'));
      expect(path, isNot(contains('..')));
    });

    test('escapes reserved device names, extension included', () {
      // `CON.jpg` is reserved on Windows just as `CON` is.
      expect(nameOf(media(originalFilename: 'CON.jpg')), endsWith('_CON_.jpg'));
      expect(nameOf(media(originalFilename: 'nul.png')), endsWith('_nul_.png'));
      expect(nameOf(media(originalFilename: 'COM1.jpg')), endsWith('_COM1_.jpg'));
    });

    test('leaves an ordinary name that merely contains a reserved word', () {
      expect(nameOf(media(originalFilename: 'CONCERT.jpg')),
          endsWith('_CONCERT.jpg'));
    });

    test('strips trailing dots and spaces, which Windows silently drops', () {
      // If they survived, the stored path and the real path would disagree.
      expect(nameOf(media(originalFilename: 'holiday.jpg   ')),
          endsWith('_holiday.jpg'));
      expect(nameOf(media(originalFilename: 'holiday...')),
          endsWith('_holiday'));
    });

    test('truncates a very long name but keeps the extension', () {
      final long = '${'x' * 300}.jpg';

      final name = nameOf(media(originalFilename: long));

      expect(name.endsWith('.jpg'), isTrue);
      expect(name.length, lessThan(maxBaseNameLength + 24));
    });

    test('a name that sanitises away entirely still yields a usable path', () {
      expect(nameOf(media(originalFilename: '...')), endsWith('_untitled'));
    });
  });

  group('synthesisePaths collision handling', () {
    test('a unique name keeps its clean path', () {
      final paths = synthesisePaths([media(id: 'a')]);

      expect(paths['a'], 'Photos/2026/2026-03-09_IMG_1234.jpg');
    });

    test('colliding names BOTH get an id suffix, not just the later one', () {
      // Suffixing only the second arrival would make the result depend on
      // enumeration order, so two clients could disagree about the same file.
      final paths = synthesisePaths([
        media(id: 'aaaaaaaa-0000-0000-0000-000000000000'),
        media(id: 'bbbbbbbb-0000-0000-0000-000000000000'),
      ]);

      expect(paths['aaaaaaaa-0000-0000-0000-000000000000'],
          'Photos/2026/2026-03-09_IMG_1234_aaaaaaaa.jpg');
      expect(paths['bbbbbbbb-0000-0000-0000-000000000000'],
          'Photos/2026/2026-03-09_IMG_1234_bbbbbbbb.jpg');
    });

    test('the suffix goes before the extension so the file still opens', () {
      final paths = synthesisePaths([media(id: 'aaaaaaaa-1'), media(id: 'bbbbbbbb-1')]);

      for (final path in paths.values) {
        expect(path, endsWith('.jpg'));
      }
    });

    test('is order-independent', () {
      final a = media(id: 'aaaaaaaa-0000-0000-0000-000000000000');
      final b = media(id: 'bbbbbbbb-0000-0000-0000-000000000000');

      expect(synthesisePaths([a, b]), synthesisePaths([b, a]));
    });

    test('same name on different dates does not collide', () {
      final paths = synthesisePaths([
        media(id: 'a', originalDate: DateTime.utc(2026, 3, 9, 12)),
        media(id: 'b', originalDate: DateTime.utc(2026, 3, 10, 12)),
      ]);

      expect(paths['a'], isNot(contains('_a.')));
      expect(paths.values.toSet(), hasLength(2));
    });

    test('every path in a library is unique', () {
      final items = [
        for (var i = 0; i < 50; i++)
          media(id: 'id-$i', originalFilename: 'IMG_${i % 5}.jpg'),
      ];

      final paths = synthesisePaths(items);

      expect(paths, hasLength(50));
      expect(paths.values.toSet(), hasLength(50));
    });

    test('an empty library yields no paths', () {
      expect(synthesisePaths([]), isEmpty);
    });
  });
}
