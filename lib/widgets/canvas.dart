import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'logo.dart';
import 'text.dart';
import 'theme.dart';

/// The colored background behind the home screens' top bar and the login pages.
///
/// This is a gradient at 115 degrees (as in CSS) with fine horizontal lines.
/// In right-to-left layouts it's mirrored, so that text at the start
/// always has the purple end behind it.
class DiwanCanvas extends StatelessWidget {
  const DiwanCanvas({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);
    return CustomPaint(
      painter: _CanvasPainter(
        colors: [
          designVariables.canvasStart,
          designVariables.canvasMiddle,
          designVariables.canvasEnd,
        ],
        lineColor: designVariables.canvasLine,
        textDirection: Directionality.of(context)),
      child: child);
  }
}

class _CanvasPainter extends CustomPainter {
  const _CanvasPainter({
    required this.colors,
    required this.lineColor,
    required this.textDirection,
  });

  final List<Color> colors;
  final Color lineColor;
  final TextDirection textDirection;

  static const _angle = 115 * math.pi / 180;
  static const _lineSpacing = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final dx = math.sin(_angle) * (textDirection == TextDirection.rtl ? -1 : 1);
    final dy = -math.cos(_angle);
    // The CSS rule for the length of a gradient line.
    final length = size.width * dx.abs() + size.height * dy.abs();
    final center = size.center(Offset.zero);
    final halfLine = Offset(dx, dy) * (length / 2);

    canvas.drawRect(Offset.zero & size, Paint()
      ..shader = ui.Gradient.linear(
        center - halfLine, center + halfLine, colors, const [0, 0.48, 1]));

    final linePaint = Paint()..color = lineColor;
    for (double y = _lineSpacing - 1; y < size.height; y += _lineSpacing) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), linePaint);
    }
  }

  @override
  bool shouldRepaint(_CanvasPainter oldDelegate) =>
    lineColor != oldDelegate.lineColor
    || textDirection != oldDelegate.textDirection
    || !listEquals(colors, oldDelegate.colors);
}

/// The radius of the corners of windows and cards.
const kWindowRadius = 14.0;

/// A page with a logo, a title, and one card, all on the [DiwanCanvas].
///
/// This is for the pages before the user has logged in.
class CanvasCardPage extends StatelessWidget {
  const CanvasCardPage({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.inProgress = false,
    this.scrollable = true,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  /// Whether to show a progress line at the top of the page.
  final bool inProgress;

  /// Whether the whole page scrolls when it's too tall for the screen.
  ///
  /// If false, [child] should be able to shrink.
  final bool scrollable;

  /// The content of the card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);
    final onCanvas = designVariables.onCanvas;

    final card = Material(
      color: designVariables.mainBackground,
      borderRadius: BorderRadius.circular(kWindowRadius),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child));

    Widget content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const DiwanLogo(height: 44),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          namesRoute: true,
          child: Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: onCanvas,
              fontSize: 24,
              height: 30 / 24,
            ).merge(weightVariableTextStyle(context, wght: 600)))),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(subtitle!,
              textAlign: TextAlign.center,
              style: TextStyle(color: onCanvas, fontSize: 16, height: 22 / 16))),
        const SizedBox(height: 20),
        if (scrollable) card else Flexible(child: card),
      ]));

    const padding = EdgeInsets.fromLTRB(16, 8, 16, 16);
    content = Center(
      child: scrollable
        ? SingleChildScrollView(padding: padding, child: content)
        : Padding(padding: padding, child: content));

    return DiwanCanvas(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          iconTheme: IconThemeData(color: onCanvas),
          actionsIconTheme: IconThemeData(color: onCanvas),
          shape: const Border(),
          actions: actions,
          bottom: inProgress
            ? PreferredSize(preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  minHeight: 4, // 4 restates default
                  color: onCanvas,
                  backgroundColor: onCanvas.withValues(alpha: 0.25)))
            : null),
        body: SafeArea(child: content)));
  }
}

/// A card for a group of settings or details, on a `sidebar`-colored page.
class WindowCard extends StatelessWidget {
  const WindowCard({super.key, this.label, required this.child});

  /// A heading to show above the card.
  final String? label;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);
    final card = Material(
      color: designVariables.mainBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: designVariables.borderBar),
        borderRadius: BorderRadius.circular(kWindowRadius)),
      child: child);
    if (label == null) return card;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
        child: Text(label!,
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: designVariables.labelTime,
          ).merge(weightVariableTextStyle(context, wght: 600)))),
      card,
    ]);
  }
}

/// A tappable row in a list of conversations, with rounded touch feedback.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.onTap,
    this.onLongPress,
    this.minHeight = 44,
    required this.child,
  });

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double minHeight;
  final Widget child;

  /// How far the content of the row is from the edge of the list.
  static const horizontalPadding = 16.0;

  static const _margin = 8.0;

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);
    return Material(
      color: designVariables.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _margin),
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          highlightColor: designVariables.bgMenuButtonActive,
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: horizontalPadding - _margin),
              child: Center(widthFactor: 1, heightFactor: 1,
                child: child))))));
  }
}

/// The heading of a group of [ListRow]s.
class ListHeading extends StatelessWidget {
  const ListHeading({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);
    return ColoredBox(
      color: designVariables.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ListRow.horizontalPadding, 14, ListRow.horizontalPadding, 6),
        child: Align(alignment: AlignmentDirectional.centerStart,
          child: Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: designVariables.folderText,
              fontSize: 14,
              height: 20 / 14,
            ).merge(weightVariableTextStyle(context, wght: 600))))));
  }
}
