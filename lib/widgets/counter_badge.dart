import 'package:flutter/widgets.dart';

import 'text.dart';
import 'theme.dart';

/// A widget to display a given number (e.g. of unread messages or of users).
///
/// See Figma's "counter-menu" component, which this is based on:
///   https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=2037-186671&m=dev
/// It looks like that component was created for the main menu,
/// then adapted for various other contexts, like the Inbox page.
/// See [CounterBadgeStyle] and [CounterBadgeKind] for the possible variants.
class CounterBadge extends StatelessWidget {
  const CounterBadge({
    super.key,
    this.style = CounterBadgeStyle.other,
    required this.kind,
    required this.count,
  });

  final CounterBadgeStyle style;
  final CounterBadgeKind kind;
  final int count;

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);

    final textColor = switch (kind) {
      CounterBadgeKind.unread => designVariables.labelCounterUnread,
      CounterBadgeKind.quantity => designVariables.labelCounterQuantity,
    };

    final padding = switch (style) {
      CounterBadgeStyle.mainMenu =>
        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      CounterBadgeStyle.other =>
        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    };

    final double wght = switch (kind) {
      CounterBadgeKind.unread   => 600,
      CounterBadgeKind.quantity => 500,
    };

    Widget result = Padding(
      padding: padding,
      child: Text(
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          height: (16 / 13),
          color: textColor,
        ).merge(weightVariableTextStyle(context, wght: wght)),
        count.toString()));

    switch (kind) {
      case CounterBadgeKind.unread:
        result = DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: designVariables.bgCounterUnread,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 20),
            child: result));
      case CounterBadgeKind.quantity:
        // no decoration
    }

    return result;
  }
}

enum CounterBadgeStyle {
  /// The style to use in the main menu.
  ///
  /// Figma:
  ///   https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=2037-185126&m=dev
  mainMenu,

  /// The style to use in other contexts besides the main menu.
  ///
  /// Other contexts include the "Channels" page and the topic-list page:
  ///   https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=6205-26001&m=dev
  ///   https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=6823-37113&m=dev
  /// (We use this for the topic-list page even though the Figma makes it a bit
  /// more compact there…the inconsistency seems worse and might be accidental.)
  other,
}

enum CounterBadgeKind {
  /// A counter specifically for unread messages.
  ///
  /// A rounded-rectangle background draws attention to the presence of unreads
  /// and distinguishes this kind of counter from any nearby [quantity] counters
  /// that do not track unread counts (e.g. a starred-messages counter).
  ///
  /// Figma:
  ///   Main-menu style: https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=2037-185125&m=dev
  ///   Other style: https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=6205-26001&m=dev
  unread,

  /// A generic counter for a quantity of something,
  /// such as starred messages or users.
  ///
  /// Figma:
  ///   Main-menu style: https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=2037-186672&m=dev
  ///   Other style: https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=6025-293468&m=dev
  quantity,
}

class MutedUnreadBadge extends StatelessWidget {
  const MutedUnreadBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final designVariables = DesignVariables.of(context);
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsetsDirectional.only(end: 3),
      decoration: BoxDecoration(
        color: designVariables.mutedUnreadBadge,
        shape: BoxShape.circle));
  }
}
