import 'package:checks/checks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zulip/widgets/katex.dart';

import '../model/binding.dart';
import '../model/katex_test.dart';
import 'content_test.dart';

void main() {
  TestZulipBinding.ensureInitialized();

  group('snapshot per-character rects', () {
    // Load fonts once, outside any test. Fonts persist across tests anyway,
    // and loading one inside a testWidgets body leaves a frame callback
    // pending at the end of the test, which fails the test.
    setUpAll(_loadKatexFonts);

    final testCases = <(KatexExample, List<(String, Offset, Size)>, {bool? skip})>[
      (KatexExample.sizing, skip: false, [
        ('1', Offset(0.00, 2.31), Size(24.08, 58.00)),
        ('2', Offset(24.08, 9.65), Size(20.08, 48.00)),
        ('3', Offset(44.16, 15.78), Size(16.73, 40.00)),
        ('4', Offset(60.89, 20.89), Size(13.94, 33.00)),
        ('5', Offset(74.83, 25.14), Size(11.62, 28.00)),
        ('6', Offset(86.44, 28.69), Size(9.68, 23.00)),
        ('7', Offset(96.12, 30.46), Size(8.71, 21.00)),
        ('8', Offset(104.83, 32.23), Size(7.74, 19.00)),
        ('9', Offset(112.58, 34.00), Size(6.78, 16.00)),
        ('0', Offset(119.35, 37.55), Size(4.84, 12.00)),
      ]),
      (KatexExample.nestedSizing, skip: false, [
        ('1', Offset(0.00, 38.13), Size(4.84, 12.00)),
        ('2', Offset(4.84, 2.89), Size(24.08, 58.00)),
      ]),
      (KatexExample.delimsizing, skip: false, [
        ('(', Offset(7.53, 19.50), Size(8.87, 23.00)),
        ('[', Offset(16.40, 19.50), Size(9.14, 23.00)),
        ('⌈', Offset(25.54, 19.50), Size(11.29, 23.00)),
        ('⌊', Offset(36.82, 19.50), Size(12.37, 23.00)),
      ]),
      (KatexExample.spacing, skip: false, [
        ('1', Offset(0.00, 2.31), Size(9.68, 23.00)),
        (':', Offset(15.06, 2.31), Size(5.38, 23.00)),
        ('2', Offset(25.82, 2.31), Size(9.68, 23.00)),
      ]),
      (KatexExample.vlistSuperscript, skip: false, [
        ('a', Offset(0.00, 5.63), Size(10.24, 23.00)),
        ('′', Offset(10.24, 1.95), Size(3.73, 16.00)),
      ]),
      (KatexExample.vlistSubscript, skip: false, [
        ('x', Offset(0.00, 5.63), Size(11.07, 23.00)),
        ('n', Offset(11.07, 13.72), Size(8.13, 16.00)),
      ]),
      (KatexExample.vlistSubAndSuperscript, skip: false, [
        ('u', Offset(0.00, 15.59), Size(7.75, 16.00)),
        ('o', Offset(0.00, 2.82), Size(6.57, 16.00)),
      ]),
      (KatexExample.vlistRaisebox, skip: false, [
        ('a', Offset(0.00, 4.48), Size(10.24, 23.00)),
        ('b', Offset(10.24, -0.21), Size(8.31, 23.00)),
        ('c', Offset(18.55, 4.48), Size(8.38, 23.00)),
      ]),
      (KatexExample.negativeMargin, skip: false, [
        ('1', Offset(0.00, 3.16), Size(9.68, 23.00)),
        ('2', Offset(6.45, 3.47), Size(9.68, 23.00)),
      ]),
      (KatexExample.katexLogo, skip: false, [
        ('K', Offset(0.00, 8.53), Size(15.06, 23.00)),
        ('A', Offset(11.77, 10.80), Size(10.16, 16.00)),
        ('T', Offset(19.03, 9.47), Size(13.98, 23.00)),
        ('E', Offset(29.78, 14.58), Size(13.18, 23.00)),
        ('X', Offset(40.55, 10.10), Size(14.52, 23.00)),
      ]),
      (KatexExample.vlistNegativeMargin, skip: false, [
        ('X', Offset(0.00, 7.32), Size(16.03, 23.00)),
        ('n', Offset(16.03, 16.03), Size(8.13, 16.00)),
      ]),
      (KatexExample.colonEquals, skip: false, [
        (':', Offset(0.00, 4.00), Size(5.38, 23.00)),
        ('=', Offset(5.38, 4.36), Size(15.06, 23.00)),
      ]),
      (KatexExample.nulldelimiter, skip: false, [
        ('a', Offset(2.32, 3.47), Size(10.24, 23.00)),
        ('b', Offset(14.89, 3.47), Size(8.31, 23.00)),
      ]),
    ];

    for (final testCase in testCases) {
      testWidgets(testCase.$1.description, (tester) async {
        await prepareContent(tester, plainContent(testCase.$1.html));

        final baseRect = tester.getRect(find.byType(KatexWidget));

        for (final characterData in testCase.$2) {
          final character = characterData.$1;
          final expectedTopLeftOffset = characterData.$2;
          final expectedSize = characterData.$3;

          final rect = tester.getRect(find.text(character));
          final topLeftOffset = rect.topLeft - baseRect.topLeft;
          final size = rect.size;

          check(topLeftOffset)
            .within(distance: 0.05, from: expectedTopLeftOffset);
          check(size)
            .within(distance: 0.05, from: expectedSize);
        }
      }, skip: testCase.skip);
    }
  });

  group('characters are rendered in specific color', () {
    final testCases = <(KatexExample, List<(String, Color)>)>[
      (KatexExample.color, [
        ('0', Color.fromARGB(255, 255, 0, 0))
      ]),
      (KatexExample.textColor, [
        ('1', Color.fromARGB(255, 255, 0, 0))
      ]),
      (KatexExample.customColorMacro, [
        ('2', Color.fromARGB(255, 223, 0, 48))
      ]),
      (KatexExample.phantom, [
        ('∗', Color.fromARGB(0, 0, 0, 0))
      ])
    ];

    for (final testCase in testCases) {
      testWidgets(testCase.$1.description, (tester) async {
        await prepareContent(tester, plainContent(testCase.$1.html));

        for (final characterData in testCase.$2) {
          final character = characterData.$1;
          final expectedColor = characterData.$2;

          final renderParagraph =
            tester.renderObject<RenderParagraph>(find.text(character));
          final color = renderParagraph.text.style?.color;
          check(color).equals(expectedColor);
        }
      });
    }
  });
}

Future<void> _loadKatexFonts() async {
  const fonts = {
    'KaTeX_AMS': ['KaTeX_AMS-Regular.ttf'],
    'KaTeX_Caligraphic': [
      'KaTeX_Caligraphic-Regular.ttf',
      'KaTeX_Caligraphic-Bold.ttf',
    ],
    'KaTeX_Fraktur': [
      'KaTeX_Fraktur-Regular.ttf',
      'KaTeX_Fraktur-Bold.ttf',
    ],
    'KaTeX_Main': [
      'KaTeX_Main-Regular.ttf',
      'KaTeX_Main-Bold.ttf',
      'KaTeX_Main-Italic.ttf',
      'KaTeX_Main-BoldItalic.ttf',
    ],
    'KaTeX_Math': [
      'KaTeX_Math-Italic.ttf',
      'KaTeX_Math-BoldItalic.ttf',
    ],
    'KaTeX_SansSerif': [
      'KaTeX_SansSerif-Regular.ttf',
      'KaTeX_SansSerif-Bold.ttf',
      'KaTeX_SansSerif-Italic.ttf',
    ],
    'KaTeX_Script': ['KaTeX_Script-Regular.ttf'],
    'KaTeX_Size1': ['KaTeX_Size1-Regular.ttf'],
    'KaTeX_Size2': ['KaTeX_Size2-Regular.ttf'],
    'KaTeX_Size3': ['KaTeX_Size3-Regular.ttf'],
    'KaTeX_Size4': ['KaTeX_Size4-Regular.ttf'],
    'KaTeX_Typewriter': ['KaTeX_Typewriter-Regular.ttf'],
  };
  for (final MapEntry(key: fontFamily, value: fontFiles) in fonts.entries) {
    final fontLoader = FontLoader(fontFamily);
    for (final fontFile in fontFiles) {
      fontLoader.addFont(rootBundle.load('assets/KaTeX/$fontFile'));
    }
    await fontLoader.load();
  }
}
