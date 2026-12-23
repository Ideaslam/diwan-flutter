import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'store.dart';

/// A custom [AppBar] with a loading indicator.
///
/// This should be used for most of the pages with access to [PerAccountStore].
class ZulipAppBar extends AppBar {
  /// Creates our Zulip custom app bar based on [AppBar].
  ///
  /// [buildTitle] is passed a boolean `willCenterTitle` that answers
  /// whether the underlying [AppBar] will decide to center [title]
  /// based on [centerTitle], the theme, the platform, and [actions].
  /// Useful if [title] is a container whose children should align the same way,
  /// such as a [Column] with multiple lines of text.
  // TODO(upstream) send a PR to replace our `willCenterTitle` code
  ZulipAppBar({
    super.key,
    super.titleSpacing,
    Widget? title,
    Widget Function(bool willCenterTitle)? buildTitle,
    super.centerTitle,
    super.backgroundColor,
    super.shape,
    super.actions,
  }) :
    assert((title == null) != (buildTitle == null)),
    super(
      bottom: _ZulipAppBarBottom(backgroundColor: backgroundColor),
      title: title ?? _Title(centerTitle: centerTitle, actions: actions, buildTitle: buildTitle!)
    );

  /// An app bar with white content, for use on a [DiwanCanvas].
  ZulipAppBar.onCanvas({
    super.key,
    super.titleSpacing,
    required Widget title,
    super.actions,
  }) : super(
    backgroundColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    shape: const Border(),
    iconTheme: const IconThemeData(color: Colors.white),
    actionsIconTheme: const IconThemeData(color: Colors.white),
    bottom: _ZulipAppBarBottom(
      color: Colors.white,
      backgroundColor: Colors.white.withValues(alpha: 0.25)),
    title: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.white, fontSize: 22),
      child: title));
}

class _Title extends StatelessWidget {
  const _Title({
    required this.centerTitle,
    required this.actions,
    required this.buildTitle,
  });

  final bool? centerTitle;
  final List<Widget>? actions;
  final Widget Function(bool centerTitle) buildTitle;

  // A copy of [AppBar._getEffectiveCenterTitle].
  bool _getEffectiveCenterTitle(ThemeData theme) {
    bool platformCenter() {
      switch (theme.platform) {
        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          return false;
        case TargetPlatform.iOS:
        case TargetPlatform.macOS:
          return actions == null || actions!.length < 2;
      }
    }

    return centerTitle ?? theme.appBarTheme.centerTitle ?? platformCenter();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final willCenterTitle = _getEffectiveCenterTitle(theme);
    return buildTitle(willCenterTitle);
  }
}

class _ZulipAppBarBottom extends StatelessWidget implements PreferredSizeWidget {
  const _ZulipAppBarBottom({this.color, this.backgroundColor});

  final Color? color;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(4.0);

  @override
  Widget build(BuildContext context) {
    final store = PerAccountStoreWidget.of(context);
    if (!store.isRecoveringEventStream) return const SizedBox.shrink();
    return LinearProgressIndicator(minHeight: 4.0,
      color: color, backgroundColor: backgroundColor);
  }
}
