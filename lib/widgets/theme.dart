import 'package:material_ui/material_ui.dart';

import '../api/model/model.dart';
import '../model/settings.dart';
import 'compose_box.dart';
import 'content.dart';
import 'emoji_reaction.dart';
import 'message_list.dart';
import 'channel_colors.dart';
import 'store.dart';
import 'text.dart';

ThemeData zulipThemeData(BuildContext context) {
  final DesignVariables designVariables;
  final List<ThemeExtension> themeExtensions;
  final globalSettings = GlobalStoreWidget.settingsOf(context);
  Brightness brightness = switch (globalSettings.themeSetting) {
    null => MediaQuery.platformBrightnessOf(context),
    ThemeSetting.light => Brightness.light,
    ThemeSetting.dark => Brightness.dark,
  };

  switch (brightness) {
    case Brightness.light: {
      designVariables = DesignVariables.light;
      themeExtensions = [
        ContentTheme.light(context),
        designVariables,
        EmojiReactionTheme.light,
        MessageListTheme.light,
        ComposeBoxTheme.light,
      ];
    }
    case Brightness.dark: {
      designVariables = DesignVariables.dark;
      themeExtensions = [
        ContentTheme.dark(context),
        designVariables,
        EmojiReactionTheme.dark,
        MessageListTheme.dark,
        ComposeBoxTheme.dark,
      ];
    }
  }

  // This applies Material 3's color system to produce a palette of
  // appropriately matching and contrasting colors for use in a UI.
  // We override the roles Material widgets use most, to match the Diwan design.
  // See docs:
  //   https://api.flutter.dev/flutter/material/ColorScheme/ColorScheme.fromSeed.html
  // Or try this tool to see the whole palette:
  //   https://m3.material.io/theme-builder#/custom
  final colorScheme = ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: kZulipBrandColor,
    dynamicSchemeVariant: DynamicSchemeVariant.neutral,
  ).copyWith(
    primary: designVariables.ink,
    onPrimary: designVariables.onInk,
    secondary: designVariables.ink,
    onSecondary: designVariables.onInk,
    secondaryContainer: designVariables.soft,
    onSecondaryContainer: designVariables.ink,
    surface: designVariables.mainBackground,
    onSurface: designVariables.textMessage,
    onSurfaceVariant: designVariables.icon,
    outline: designVariables.inputBorder,
    outlineVariant: designVariables.borderBar,
  );

  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  final buttonTextStyle = TextStyle(
    inherit: false,
    fontSize: 16,
    height: 20 / 16,
    letterSpacing: 0,
    fontFamily: kDefaultFontFamily,
    fontFamilyFallback: defaultFontFamilyFallback,
  ).merge(weightVariableTextStyle(context, wght: 600));
  const buttonMinimumSize = Size(64, 44);

  return ThemeData(
    brightness: brightness,
    typography: zulipTypography(context),
    extensions: themeExtensions,

    // Use "standard" visual density (the default for mobile platforms)
    // on all platforms.  That helps the desktop builds of the app be faithful
    // previews of how the app behaves on mobile -- which is the only purpose
    // we use the desktop builds for.
    visualDensity: VisualDensity.standard,

    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(
      foregroundColor: designVariables.icon,
    )),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
      backgroundColor: designVariables.ink,
      foregroundColor: designVariables.onInk,
      disabledBackgroundColor: designVariables.inkDisabled,
      disabledForegroundColor: designVariables.onInkDisabled,
      elevation: 0,
      shape: buttonShape,
      minimumSize: buttonMinimumSize,
      textStyle: buttonTextStyle,
    )),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      shape: buttonShape,
      minimumSize: buttonMinimumSize,
      textStyle: buttonTextStyle,
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      foregroundColor: designVariables.ink,
      side: BorderSide(color: designVariables.borderBar),
      shape: buttonShape,
      minimumSize: buttonMinimumSize,
      textStyle: buttonTextStyle,
    )),
    appBarTheme: AppBarTheme(
      // Set these two fields to prevent a color change in [AppBar]s when
      // there is something scrolled under it. If an app bar hasn't been
      // given a backgroundColor directly or by theme, it uses
      // ColorScheme.surfaceContainer for the scrolled-under state and
      // ColorScheme.surface otherwise, and those are different colors.
      scrolledUnderElevation: 0,
      backgroundColor: designVariables.bgTopBar,

      // TODO match actions layout to Figma

      titleTextStyle: TextStyle(
        inherit: false,
        color: designVariables.title,
        fontSize: 18,
        letterSpacing: 0.0,
        height: (28 / 18),
        textBaseline: localizedTextBaseline(context),
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
        fontFamily: kDefaultFontFamily,
        fontFamilyFallback: defaultFontFamilyFallback,
      )
        .merge(weightVariableTextStyle(context, wght: 600)),
      titleSpacing: 4,

      // TODO Figma has height 42; we should try `toolbarHeight: 42` and test
      //   that it looks reasonable with different system text-size settings.
      //   Also the back button will look too big and need adjusting.

      shape: Border(bottom: BorderSide(
        color: designVariables.borderBar,
        strokeAlign: BorderSide.strokeAlignInside, // (default restated for explicitness)
      )),
    ),
    colorScheme: colorScheme,
    scaffoldBackgroundColor: designVariables.mainBackground,
    textSelectionTheme: TextSelectionThemeData(
      // As in Figma:
      //   https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=11011-18859&m=dev
      cursorColor: designVariables.textInput,
      selectionColor: designVariables.focus.withValues(alpha: 0.25),
      selectionHandleColor: designVariables.focus,
    ),
    tooltipTheme: TooltipThemeData(
      preferBelow: false,
      decoration: BoxDecoration(
        color: designVariables.ink,
        borderRadius: BorderRadius.circular(8)),
      textStyle: TextStyle(
        fontSize: 13,
        color: designVariables.onInk,
        fontFamily: kDefaultFontFamily,
        fontFamilyFallback: defaultFontFamilyFallback,
      ).merge(weightVariableTextStyle(context))),
    dialogTheme: DialogThemeData(
      backgroundColor: designVariables.bgContextMenu,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: TextStyle(
        fontSize: 19,
        height: 26 / 19,
        color: designVariables.title,
        fontFamily: kDefaultFontFamily,
        fontFamilyFallback: defaultFontFamilyFallback,
      ).merge(weightVariableTextStyle(context, wght: 600)),
      contentTextStyle: TextStyle(
        fontSize: 16,
        height: 22 / 16,
        color: designVariables.textMessage,
        fontFamily: kDefaultFontFamily,
        fontFamilyFallback: defaultFontFamilyFallback,
      ).merge(weightVariableTextStyle(context))),
    dividerTheme: DividerThemeData(color: designVariables.borderBar, thickness: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    menuTheme: MenuThemeData(style: MenuStyle(
      backgroundColor: WidgetStatePropertyAll(designVariables.contextMenuBg),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
        side: BorderSide(color: designVariables.contextMenuBorder),
        borderRadius: BorderRadius.circular(12))))),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: designVariables.ink,
      linearTrackColor: designVariables.soft),
    listTileTheme: ListTileThemeData(
      iconColor: designVariables.icon,
      titleTextStyle: TextStyle(
        fontSize: 16,
        height: 22 / 16,
        color: designVariables.textMessage,
        fontFamily: kDefaultFontFamily,
        fontFamilyFallback: defaultFontFamilyFallback,
      ).merge(weightVariableTextStyle(context)),
      subtitleTextStyle: TextStyle(
        fontSize: 14,
        height: 20 / 14,
        color: designVariables.labelTime,
        fontFamily: kDefaultFontFamily,
        fontFamilyFallback: defaultFontFamilyFallback,
      ).merge(weightVariableTextStyle(context))),
    radioTheme: RadioThemeData(fillColor: WidgetStateColor.fromMap({
      WidgetState.selected: designVariables.ink,
      WidgetState.any: designVariables.radioBorder,
    })),
    bottomSheetTheme: BottomSheetThemeData(
      clipBehavior: Clip.antiAlias,
      backgroundColor: designVariables.bgContextMenu,
      modalBarrierColor: designVariables.modalBarrierColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0))),
    ),
  );
}

/// The Diwan "brand color", a deep purple.
const kZulipBrandColor = Color(0xff672fa7);

/// Design variables, mainly from the Figma design.
///
/// For how to export these from the Figma, see:
///   https://github.com/zulip/zulip-flutter/pull/762#discussion_r1664748114
/// or
///   https://www.figma.com/design/1JTNtYo9memgW7vV6d0ygq/Zulip-Mobile?node-id=2945-49492&t=MEb4vtp7S26nntxm-0
class DesignVariables extends ThemeExtension<DesignVariables> {
  static final light = DesignVariables._(
    background: const Color(0xffffffff),
    bannerBgIntDanger: const Color(0xfffbeae7),
    bannerBgIntInfo: const Color(0xfff3f4f7),
    bannerBgIntWarning: const Color(0xfffaf5dc),
    bannerTextIntInfo: const Color(0xff1e1f24),
    bgBotBar: const Color(0xffffffff),
    bgContextMenu: const Color(0xffffffff),
    bgCounterUnread: const Color(0xffce3922),
    bgMenuButtonActive: const Color(0xff14151a).withValues(alpha: 0.05),
    bgMenuButtonSelected: const Color(0xfff3f4f7),
    bgMessageRegular: const Color(0xffffffff),
    bgSearchInput: const Color(0xfff3f4f7),
    bgTopBar: const Color(0xffffffff),
    borderBar: const Color(0xffe5e7eb),
    borderMenuButtonSelected: const Color(0xffe5e7eb),
    btnBgAttHighIntInfoActive: const Color(0xff34363f),
    btnBgAttHighIntInfoNormal: const Color(0xff14151a),
    btnBgAttHighIntWarningActive: const Color(0xffeba002),
    btnBgAttHighIntWarningNormal: const Color(0xfffebe3d),
    btnBgAttLowIntDangerActive: const Color(0xffc0070a).withValues(alpha: 0.13),
    btnBgAttLowIntInfoActive: const Color(0xff14151a).withValues(alpha: 0.08),
    btnBgAttLowIntNeutralActive: const Color(0xff60626c).withValues(alpha: 0.11),
    btnBgAttMediumIntDangerActive: const Color(0xffe1392e).withValues(alpha: 0.23),
    btnBgAttMediumIntDangerNormal: const Color(0xffe1392e).withValues(alpha: 0.13),
    btnBgAttMediumIntInfoActive: const Color(0xff14151a).withValues(alpha: 0.15),
    btnBgAttMediumIntInfoNormal: const Color(0xff14151a).withValues(alpha: 0.07),
    btnBgAttMediumIntWarningActive: const Color(0xffeba001).withValues(alpha: 0.28),
    btnBgAttMediumIntWarningNormal: const Color(0xffeba002).withValues(alpha: 0.18),
    btnLabelAttHigh: const Color(0xffffffff),
    btnLabelAttHighIntWarning: const Color(0xff000000).withValues(alpha: 0.88),
    btnLabelAttLowIntDanger: const Color(0xffc0070a),
    btnLabelAttLowIntInfo: const Color(0xff14151a),
    btnLabelAttLowIntNeutral: const Color(0xff60626c),
    btnLabelAttMediumIntDanger: const Color(0xffac0508),
    btnLabelAttMediumIntInfo: const Color(0xff14151a),
    btnLabelAttMediumIntWarning: const Color(0xff764607),
    btnShadowAttMed: const Color(0xff000000).withValues(alpha: 0.20),
    composeBoxBg: const Color(0xffffffff),
    contextMenuBg: const Color(0xffffffff),
    contextMenuBorder: const Color(0xffe5e7eb),
    contextMenuCancelText: const Color(0xff14151a),
    contextMenuItemBg: const Color(0xff60626c),
    contextMenuItemBgDanger: const Color(0xffc0070a), // TODO(#831) red/550
    contextMenuItemIcon: const Color(0xff60626c),
    contextMenuItemIconDanger: const Color(0xffac0508), // TODO(#831) red/600
    contextMenuItemLabel: const Color(0xff1e1f24),
    contextMenuItemMeta: const Color(0xff666870),
    contextMenuItemText: const Color(0xff14151a),
    contextMenuItemTextDanger: const Color(0xffac0508), // TODO(#831) red/600
    editorButtonPressedBg: Colors.black.withValues(alpha: 0.06),
    fabBg: const Color(0xff14151a),
    fabBgPressed: const Color(0xff34363f),
    fabLabel: const Color(0xffffffff),
    fabLabelPressed: const Color(0xffffffff),
    fabShadow: const Color(0xff14151a).withValues(alpha: 0.28),
    folderText: const Color(0xff666870),
    foreground: const Color(0xff14151a),
    groupIcon: const Color(0xff60626c),
    icon: const Color(0xff60626c),
    iconSelected: const Color(0xff14151a),
    labelCounterQuantity: const Color(0xff666870),
    labelCounterUnread: const Color(0xffffffff),
    labelEdited: const Color(0xff666870),
    labelMenuButton: const Color(0xff1e1f24),
    labelSearchPrompt: const Color(0xff666870),
    labelTime: const Color(0xff666870),
    link: const Color(0xff672fa7),
    listMenuItemBg: const Color(0xffffffff),
    listMenuItemIcon: const Color(0xff60626c),
    listMenuItemText: const Color(0xff1e1f24),

    // Keep the color here and the corresponding non-dark mode entry in
    // ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json
    // in sync.
    mainBackground: const Color(0xffffffff),

    neutralButtonBg: const Color(0xff60626c),
    neutralButtonLabel: const Color(0xff60626c),
    radioBorder: const Color(0xff8b8d97),
    radioFillSelected: const Color(0xff14151a),
    statusAway: Color(0xff73788c).withValues(alpha: 0.25),

    // Following Web because it uses a gradient, to distinguish it by shape from
    // the "active" dot, and the Figma doesn't; Figma just has solid #d5bb6c.
    statusIdle: Color(0xfff5b266),

    statusOnline: const Color(0xff218c57),
    textInput: const Color(0xff1e1f24),
    textMessage: const Color(0xff1e1f24),
    textMessageMuted: const Color(0xff666870),
    title: const Color(0xff14151a),
    channelColorSwatches: ChannelColorSwatches.light,
    avatarPlaceholderBg: const Color(0xffe5e7eb),
    avatarPlaceholderIcon: const Color(0xff666870),
    contextMenuCancelBg: const Color(0xfff3f4f7),
    contextMenuCancelPressedBg: const Color(0xffe5e7eb),
    dmHeaderBg: const Color(0xfff3f4f7),
    inboxItemIconMarker: const Color(0xff666870),
    loginOrDivider: const Color(0xffe5e7eb),
    loginOrDividerText: const Color(0xff666870),
    modalBarrierColor: const Color(0xff000000).withValues(alpha: 0.3),
    mutedUnreadBadge: const Color(0xff666870).withValues(alpha: 0.5),
    navigationButtonBg: const Color(0xfff3f4f7),
    sectionCollapseIcon: const Color(0xff666870),
    star: const Color(0xffc98a00),
    subscriptionListHeaderLine: const Color(0xffe5e7eb),
    subscriptionListHeaderText: const Color(0xff666870),
    userStatusText: const Color(0xff666870),

    // From the Diwan design tokens.
    accent: const Color(0xff672fa7),
    bubble: const Color(0xfff3f4f7),
    bubbleMention: const Color(0xfff0e8f9),
    canvasEnd: const Color(0xff328f7a),
    canvasLine: const Color(0xffffffff).withValues(alpha: 0.07),
    canvasMiddle: const Color(0xff503e98),
    canvasStart: const Color(0xff6b2f93),
    codeBackground: const Color(0xffe6e8ed),
    focus: const Color(0xff8041c8),
    ink: const Color(0xff14151a),
    inkDisabled: const Color(0xffd5d7dd),
    inputBorder: const Color(0xff454854),
    onCanvas: const Color(0xffffffff),
    onInk: const Color(0xffffffff),
    onInkDisabled: const Color(0xff7a7c86),
    sidebar: const Color(0xfff7f8fa),
    soft: const Color(0xfff3f4f7),
  );

  static final dark = DesignVariables._(
    background: const Color(0xff1c1d21),
    bannerBgIntDanger: const Color(0xff46201b),
    bannerBgIntInfo: const Color(0xff282a2e),
    bannerBgIntWarning: const Color(0xff332b00),
    bannerTextIntInfo: const Color(0xffe1e2e5),
    bgBotBar: const Color(0xff1c1d21),
    bgContextMenu: const Color(0xff1c1d21),
    bgCounterUnread: const Color(0xffce3922),
    bgMenuButtonActive: const Color(0xffececef).withValues(alpha: 0.08),
    bgMenuButtonSelected: const Color(0xff282a2e),
    bgMessageRegular: const Color(0xff1c1d21),
    bgSearchInput: const Color(0xff282a2e),
    bgTopBar: const Color(0xff1c1d21),
    borderBar: const Color(0xff2d2e34),
    borderMenuButtonSelected: const Color(0xff2d2e34),
    btnBgAttHighIntInfoActive: const Color(0xffcfd0d6),
    btnBgAttHighIntInfoNormal: const Color(0xffececef),
    btnBgAttHighIntWarningActive: const Color(0xffdb920d),
    btnBgAttHighIntWarningNormal: const Color(0xffdb920d),
    btnBgAttLowIntDangerActive: const Color(0xfff34c3e).withValues(alpha: 0.17),
    btnBgAttLowIntInfoActive: const Color(0xffececef).withValues(alpha: 0.12),
    btnBgAttLowIntNeutralActive: const Color(0xffaeb0b7).withValues(alpha: 0.18),
    btnBgAttMediumIntDangerActive: const Color(0xfffd5f50).withValues(alpha: 0.12),
    btnBgAttMediumIntDangerNormal: const Color(0xfffd5f50).withValues(alpha: 0.12),
    btnBgAttMediumIntInfoActive: const Color(0xffececef).withValues(alpha: 0.20),
    btnBgAttMediumIntInfoNormal: const Color(0xffececef).withValues(alpha: 0.12),
    btnBgAttMediumIntWarningActive: const Color(0xffdb920d).withValues(alpha: 0.12),
    btnBgAttMediumIntWarningNormal: const Color(0xffdb920d).withValues(alpha: 0.12),
    btnLabelAttHigh: const Color(0xff14151a),
    btnLabelAttHighIntWarning: const Color(0xff000000).withValues(alpha: 0.90),
    btnLabelAttLowIntDanger: const Color(0xffff8b7c),
    btnLabelAttLowIntInfo: const Color(0xffececef),
    btnLabelAttLowIntNeutral: const Color(0xffaeb0b7),
    btnLabelAttMediumIntDanger: const Color(0xffff8b7c),
    btnLabelAttMediumIntInfo: const Color(0xffececef),
    btnLabelAttMediumIntWarning: const Color(0xfff8b325),
    btnShadowAttMed: const Color(0xffffffff).withValues(alpha: 0.21),
    composeBoxBg: const Color(0xff1c1d21),
    contextMenuBg: const Color(0xff1c1d21),
    contextMenuBorder: const Color(0xff2d2e34),
    contextMenuCancelText: const Color(0xffececef),
    contextMenuItemBg: const Color(0xffaeb0b7),
    contextMenuItemBgDanger: const Color(0xffe1392e), // TODO(#831) red/450
    contextMenuItemIcon: const Color(0xffaeb0b7),
    contextMenuItemIconDanger: const Color(0xfffd7465), // TODO(#831) red/300
    contextMenuItemLabel: const Color(0xffe1e2e5),
    contextMenuItemMeta: const Color(0xff9ea0a9),
    contextMenuItemText: const Color(0xffececef),
    contextMenuItemTextDanger: const Color(0xfffd7465), // TODO(#831) red/300
    editorButtonPressedBg: Colors.white.withValues(alpha: 0.06),
    fabBg: const Color(0xffececef),
    fabBgPressed: const Color(0xffcfd0d6),
    fabLabel: const Color(0xff14151a),
    fabLabelPressed: const Color(0xff14151a),
    fabShadow: const Color(0xff000000).withValues(alpha: 0.5),
    folderText: const Color(0xff9ea0a9),
    foreground: const Color(0xffececef),
    groupIcon: const Color(0xffaeb0b7),
    icon: const Color(0xffaeb0b7),
    iconSelected: const Color(0xffececef),
    labelCounterQuantity: const Color(0xff9ea0a9),
    labelCounterUnread: const Color(0xffffffff),
    labelEdited: const Color(0xff9ea0a9),
    labelMenuButton: const Color(0xffe1e2e5),
    labelSearchPrompt: const Color(0xff9ea0a9),
    labelTime: const Color(0xff9ea0a9),
    link: const Color(0xffba98e2),
    listMenuItemBg: const Color(0xff1c1d21),
    listMenuItemIcon: const Color(0xffaeb0b7),
    listMenuItemText: const Color(0xffe1e2e5),

    // Keep the color here and the corresponding dark mode entries in
    // ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json
    // and android/app/src/main/res/values-night/styles.xml in sync.
    mainBackground: const Color(0xff1c1d21),

    neutralButtonBg: const Color(0xffaeb0b7),
    neutralButtonLabel: const Color(0xffaeb0b7),
    radioBorder: const Color(0xff8b8d97),
    radioFillSelected: const Color(0xffececef),
    statusAway: Color(0xffabaeba).withValues(alpha: 0.30),

    // Following Web because it uses a gradient, to distinguish it by shape from
    // the "active" dot, and the Figma doesn't; Figma just has solid #8c853b.
    statusIdle: Color(0xffae640a),

    statusOnline: const Color(0xff41c885),
    textInput: const Color(0xffe1e2e5),
    textMessage: const Color(0xffe1e2e5),
    textMessageMuted: const Color(0xff9ea0a9),
    title: const Color(0xffececef),
    channelColorSwatches: ChannelColorSwatches.dark,
    avatarPlaceholderBg: const Color(0xff2d2e34),
    avatarPlaceholderIcon: const Color(0xff9ea0a9),
    contextMenuCancelBg: const Color(0xff282a2e),
    contextMenuCancelPressedBg: const Color(0xff2d2e34),
    dmHeaderBg: const Color(0xff282a2e),
    inboxItemIconMarker: const Color(0xff9ea0a9),
    loginOrDivider: const Color(0xff2d2e34),
    loginOrDividerText: const Color(0xff9ea0a9),
    modalBarrierColor: const Color(0xff000000).withValues(alpha: 0.5),
    mutedUnreadBadge: const Color(0xff9ea0a9).withValues(alpha: 0.5),
    navigationButtonBg: const Color(0xff282a2e),
    sectionCollapseIcon: const Color(0xff9ea0a9),
    star: const Color(0xffe0ab33),
    subscriptionListHeaderLine: const Color(0xff2d2e34),
    subscriptionListHeaderText: const Color(0xff9ea0a9),
    userStatusText: const Color(0xff9ea0a9),

    // From the Diwan design tokens.
    accent: const Color(0xffba98e2),
    bubble: const Color(0xff282a2e),
    bubbleMention: const Color(0xff382c4a),
    canvasEnd: const Color(0xff265e53),
    canvasLine: const Color(0xffffffff).withValues(alpha: 0.07),
    canvasMiddle: const Color(0xff40346f),
    canvasStart: const Color(0xff532b6e),
    codeBackground: const Color(0xff1c1d21),
    focus: const Color(0xffba92e8),
    ink: const Color(0xffececef),
    inkDisabled: const Color(0xff3a3c43),
    inputBorder: const Color(0xff656772),
    onCanvas: const Color(0xffffffff),
    onInk: const Color(0xff14151a),
    onInkDisabled: const Color(0xff8b8d97),
    sidebar: const Color(0xff16171a),
    soft: const Color(0xff282a2e),
  );

  DesignVariables._({
    required this.background,
    required this.bannerBgIntDanger,
    required this.bannerBgIntInfo,
    required this.bannerBgIntWarning,
    required this.bannerTextIntInfo,
    required this.bgBotBar,
    required this.bgContextMenu,
    required this.bgCounterUnread,
    required this.bgMenuButtonActive,
    required this.bgMenuButtonSelected,
    required this.bgMessageRegular,
    required this.bgSearchInput,
    required this.bgTopBar,
    required this.borderBar,
    required this.borderMenuButtonSelected,
    required this.btnBgAttHighIntInfoActive,
    required this.btnBgAttHighIntInfoNormal,
    required this.btnBgAttHighIntWarningActive,
    required this.btnBgAttHighIntWarningNormal,
    required this.btnBgAttLowIntDangerActive,
    required this.btnBgAttLowIntInfoActive,
    required this.btnBgAttLowIntNeutralActive,
    required this.btnBgAttMediumIntDangerActive,
    required this.btnBgAttMediumIntDangerNormal,
    required this.btnBgAttMediumIntInfoActive,
    required this.btnBgAttMediumIntInfoNormal,
    required this.btnBgAttMediumIntWarningActive,
    required this.btnBgAttMediumIntWarningNormal,
    required this.btnLabelAttHigh,
    required this.btnLabelAttHighIntWarning,
    required this.btnLabelAttLowIntDanger,
    required this.btnLabelAttLowIntInfo,
    required this.btnLabelAttLowIntNeutral,
    required this.btnLabelAttMediumIntDanger,
    required this.btnLabelAttMediumIntInfo,
    required this.btnLabelAttMediumIntWarning,
    required this.btnShadowAttMed,
    required this.composeBoxBg,
    required this.contextMenuBg,
    required this.contextMenuBorder,
    required this.contextMenuCancelText,
    required this.contextMenuItemBg,
    required this.contextMenuItemBgDanger,
    required this.contextMenuItemIcon,
    required this.contextMenuItemIconDanger,
    required this.contextMenuItemLabel,
    required this.contextMenuItemMeta,
    required this.contextMenuItemText,
    required this.contextMenuItemTextDanger,
    required this.editorButtonPressedBg,
    required this.fabBg,
    required this.fabBgPressed,
    required this.fabLabel,
    required this.fabLabelPressed,
    required this.fabShadow,
    required this.folderText,
    required this.foreground,
    required this.groupIcon,
    required this.icon,
    required this.iconSelected,
    required this.labelCounterQuantity,
    required this.labelCounterUnread,
    required this.labelEdited,
    required this.labelMenuButton,
    required this.labelSearchPrompt,
    required this.labelTime,
    required this.link,
    required this.listMenuItemBg,
    required this.listMenuItemIcon,
    required this.listMenuItemText,
    required this.mainBackground,
    required this.neutralButtonBg,
    required this.neutralButtonLabel,
    required this.radioBorder,
    required this.radioFillSelected,
    required this.statusAway,
    required this.statusIdle,
    required this.statusOnline,
    required this.textInput,
    required this.textMessage,
    required this.textMessageMuted,
    required this.title,
    required this.channelColorSwatches,
    required this.avatarPlaceholderBg,
    required this.avatarPlaceholderIcon,
    required this.contextMenuCancelBg,
    required this.contextMenuCancelPressedBg,
    required this.dmHeaderBg,
    required this.inboxItemIconMarker,
    required this.loginOrDivider,
    required this.loginOrDividerText,
    required this.modalBarrierColor,
    required this.mutedUnreadBadge,
    required this.navigationButtonBg,
    required this.sectionCollapseIcon,
    required this.star,
    required this.subscriptionListHeaderLine,
    required this.subscriptionListHeaderText,
    required this.userStatusText,
    required this.accent,
    required this.bubble,
    required this.bubbleMention,
    required this.canvasEnd,
    required this.canvasLine,
    required this.canvasMiddle,
    required this.canvasStart,
    required this.codeBackground,
    required this.focus,
    required this.ink,
    required this.inkDisabled,
    required this.inputBorder,
    required this.onCanvas,
    required this.onInk,
    required this.onInkDisabled,
    required this.sidebar,
    required this.soft,
  });

  /// The [DesignVariables] from the context's active theme.
  ///
  /// The [ThemeData] must include [DesignVariables] in [ThemeData.extensions].
  static DesignVariables of(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<DesignVariables>();
    assert(extension != null);
    return extension!;
  }

  // Named variables from the Figma, but in camelCase.
  final Color background;
  final Color bannerBgIntDanger;
  final Color bannerBgIntInfo;
  final Color bannerBgIntWarning;
  final Color bannerTextIntInfo;
  final Color bgBotBar;
  final Color bgContextMenu;
  final Color bgCounterUnread;
  final Color bgMenuButtonActive;
  final Color bgMenuButtonSelected;
  final Color bgMessageRegular;
  final Color bgSearchInput;
  final Color bgTopBar;
  final Color borderBar;
  final Color borderMenuButtonSelected;
  final Color btnBgAttHighIntInfoActive;
  final Color btnBgAttHighIntInfoNormal;
  final Color btnBgAttHighIntWarningActive;
  final Color btnBgAttHighIntWarningNormal;
  final Color btnBgAttLowIntDangerActive;
  final Color btnBgAttLowIntInfoActive;
  final Color btnBgAttLowIntNeutralActive;
  final Color btnBgAttMediumIntDangerActive;
  final Color btnBgAttMediumIntDangerNormal;
  final Color btnBgAttMediumIntInfoActive;
  final Color btnBgAttMediumIntInfoNormal;
  final Color btnBgAttMediumIntWarningActive;
  final Color btnBgAttMediumIntWarningNormal;
  final Color btnLabelAttHigh;
  final Color btnLabelAttHighIntWarning;
  final Color btnLabelAttLowIntDanger;
  final Color btnLabelAttLowIntInfo;
  final Color btnLabelAttLowIntNeutral;
  final Color btnLabelAttMediumIntDanger;
  final Color btnLabelAttMediumIntInfo;
  final Color btnLabelAttMediumIntWarning;
  final Color btnShadowAttMed;
  final Color composeBoxBg;
  final Color contextMenuBg;
  final Color contextMenuBorder;
  final Color contextMenuCancelText;
  final Color contextMenuItemBg;
  final Color contextMenuItemBgDanger;
  final Color contextMenuItemIcon;
  final Color contextMenuItemIconDanger;
  final Color contextMenuItemLabel;
  final Color contextMenuItemMeta;
  final Color contextMenuItemText;
  final Color contextMenuItemTextDanger;
  final Color editorButtonPressedBg;
  final Color fabBg;
  final Color fabBgPressed;
  final Color fabLabel;
  final Color fabLabelPressed;
  final Color fabShadow;
  final Color folderText;
  final Color foreground;
  final Color groupIcon;
  final Color icon;
  final Color iconSelected;
  final Color labelCounterQuantity;
  final Color labelCounterUnread;
  final Color labelEdited;
  final Color labelMenuButton;
  final Color labelSearchPrompt;
  final Color labelTime;
  final Color link;
  final Color listMenuItemBg;
  final Color listMenuItemIcon;
  final Color listMenuItemText;
  final Color mainBackground;
  final Color neutralButtonBg;
  final Color neutralButtonLabel;
  final Color radioBorder;
  final Color radioFillSelected;
  final Color statusAway;
  final Color statusIdle;
  final Color statusOnline;
  final Color textInput;
  final Color textMessage;
  final Color textMessageMuted;
  final Color title;

  // Not exactly from the Figma design, but from Vlad anyway.
  final ChannelColorSwatches channelColorSwatches;

  // Not named variables in Figma; taken from older Figma drafts, or elsewhere.
  final Color avatarPlaceholderBg;
  final Color avatarPlaceholderIcon;
  final Color contextMenuCancelBg; // In Figma, but unnamed.
  final Color contextMenuCancelPressedBg; // In Figma, but unnamed.
  final Color dmHeaderBg;
  final Color inboxItemIconMarker;
  final Color loginOrDivider; // TODO(design-dark) need proper dark-theme color (this is ad hoc)
  final Color loginOrDividerText; // TODO(design-dark) need proper dark-theme color (this is ad hoc)
  final Color modalBarrierColor;
  final Color mutedUnreadBadge;
  final Color navigationButtonBg;
  final Color sectionCollapseIcon;
  final Color star;
  final Color subscriptionListHeaderLine;
  final Color subscriptionListHeaderText;
  final Color userStatusText; // In Figma, but unnamed.

  // From the Diwan design, shared by the web, desktop, and mobile apps.
  // The older variables above take their values from the same tokens.
  final Color accent;
  final Color bubble;
  final Color bubbleMention;
  final Color canvasEnd;
  final Color canvasLine;
  final Color canvasMiddle;
  final Color canvasStart;
  final Color codeBackground;
  final Color focus;
  final Color ink;
  final Color inkDisabled;
  final Color inputBorder;
  final Color onCanvas;
  final Color onInk;
  final Color onInkDisabled;
  final Color sidebar;
  final Color soft;

  @override
  DesignVariables copyWith({
    Color? background,
    Color? bannerBgIntDanger,
    Color? bannerBgIntInfo,
    Color? bannerBgIntWarning,
    Color? bannerTextIntInfo,
    Color? bgBotBar,
    Color? bgContextMenu,
    Color? bgCounterUnread,
    Color? bgMenuButtonActive,
    Color? bgMenuButtonSelected,
    Color? bgMessageRegular,
    Color? bgSearchInput,
    Color? bgTopBar,
    Color? borderBar,
    Color? borderMenuButtonSelected,
    Color? btnBgAttHighIntInfoActive,
    Color? btnBgAttHighIntInfoNormal,
    Color? btnBgAttHighIntWarningActive,
    Color? btnBgAttHighIntWarningNormal,
    Color? btnBgAttLowIntDangerActive,
    Color? btnBgAttLowIntInfoActive,
    Color? btnBgAttLowIntNeutralActive,
    Color? btnBgAttMediumIntDangerActive,
    Color? btnBgAttMediumIntDangerNormal,
    Color? btnBgAttMediumIntInfoActive,
    Color? btnBgAttMediumIntInfoNormal,
    Color? btnBgAttMediumIntWarningActive,
    Color? btnBgAttMediumIntWarningNormal,
    Color? btnLabelAttHigh,
    Color? btnLabelAttHighIntWarning,
    Color? btnLabelAttLowIntDanger,
    Color? btnLabelAttLowIntInfo,
    Color? btnLabelAttLowIntNeutral,
    Color? btnLabelAttMediumIntDanger,
    Color? btnLabelAttMediumIntInfo,
    Color? btnLabelAttMediumIntWarning,
    Color? btnShadowAttMed,
    Color? composeBoxBg,
    Color? contextMenuBg,
    Color? contextMenuBorder,
    Color? contextMenuCancelText,
    Color? contextMenuItemBg,
    Color? contextMenuItemBgDanger,
    Color? contextMenuItemIcon,
    Color? contextMenuItemIconDanger,
    Color? contextMenuItemLabel,
    Color? contextMenuItemMeta,
    Color? contextMenuItemText,
    Color? contextMenuItemTextDanger,
    Color? editorButtonPressedBg,
    Color? fabBg,
    Color? fabBgPressed,
    Color? fabLabel,
    Color? fabLabelPressed,
    Color? fabShadow,
    Color? folderText,
    Color? foreground,
    Color? groupIcon,
    Color? icon,
    Color? iconSelected,
    Color? labelCounterQuantity,
    Color? labelCounterUnread,
    Color? labelEdited,
    Color? labelMenuButton,
    Color? labelSearchPrompt,
    Color? labelTime,
    Color? link,
    Color? listMenuItemBg,
    Color? listMenuItemIcon,
    Color? listMenuItemText,
    Color? mainBackground,
    Color? neutralButtonBg,
    Color? neutralButtonLabel,
    Color? radioBorder,
    Color? radioFillSelected,
    Color? statusAway,
    Color? statusIdle,
    Color? statusOnline,
    Color? textInput,
    Color? textMessage,
    Color? textMessageMuted,
    Color? title,
    ChannelColorSwatches? channelColorSwatches,
    Color? avatarPlaceholderBg,
    Color? avatarPlaceholderIcon,
    Color? contextMenuCancelBg,
    Color? contextMenuCancelPressedBg,
    Color? dmHeaderBg,
    Color? inboxItemIconMarker,
    Color? loginOrDivider,
    Color? loginOrDividerText,
    Color? modalBarrierColor,
    Color? mutedUnreadBadge,
    Color? navigationButtonBg,
    Color? sectionCollapseIcon,
    Color? star,
    Color? subscriptionListHeaderLine,
    Color? subscriptionListHeaderText,
    Color? userStatusText,
    Color? accent,
    Color? bubble,
    Color? bubbleMention,
    Color? canvasEnd,
    Color? canvasLine,
    Color? canvasMiddle,
    Color? canvasStart,
    Color? codeBackground,
    Color? focus,
    Color? ink,
    Color? inkDisabled,
    Color? inputBorder,
    Color? onCanvas,
    Color? onInk,
    Color? onInkDisabled,
    Color? sidebar,
    Color? soft,
  }) {
    return DesignVariables._(
      background: background ?? this.background,
      bannerBgIntDanger: bannerBgIntDanger ?? this.bannerBgIntDanger,
      bannerBgIntInfo: bannerBgIntInfo ?? this.bannerBgIntInfo,
      bannerBgIntWarning: bannerBgIntWarning ?? this.bannerBgIntWarning,
      bannerTextIntInfo: bannerTextIntInfo ?? this.bannerTextIntInfo,
      bgBotBar: bgBotBar ?? this.bgBotBar,
      bgContextMenu: bgContextMenu ?? this.bgContextMenu,
      bgCounterUnread: bgCounterUnread ?? this.bgCounterUnread,
      bgMenuButtonActive: bgMenuButtonActive ?? this.bgMenuButtonActive,
      bgMenuButtonSelected: bgMenuButtonSelected ?? this.bgMenuButtonSelected,
      bgMessageRegular: bgMessageRegular ?? this.bgMessageRegular,
      bgSearchInput: bgSearchInput ?? this.bgSearchInput,
      bgTopBar: bgTopBar ?? this.bgTopBar,
      borderBar: borderBar ?? this.borderBar,
      borderMenuButtonSelected: borderMenuButtonSelected ?? this.borderMenuButtonSelected,
      btnBgAttHighIntInfoActive: btnBgAttHighIntInfoActive ?? this.btnBgAttHighIntInfoActive,
      btnBgAttHighIntInfoNormal: btnBgAttHighIntInfoNormal ?? this.btnBgAttHighIntInfoNormal,
      btnBgAttHighIntWarningActive: btnBgAttHighIntWarningActive ?? this.btnBgAttHighIntWarningActive,
      btnBgAttHighIntWarningNormal: btnBgAttHighIntWarningNormal ?? this.btnBgAttHighIntWarningNormal,
      btnBgAttLowIntDangerActive: btnBgAttLowIntDangerActive ?? this.btnBgAttLowIntDangerActive,
      btnBgAttLowIntInfoActive: btnBgAttLowIntInfoActive ?? this.btnBgAttLowIntInfoActive,
      btnBgAttLowIntNeutralActive: btnBgAttLowIntNeutralActive ?? this.btnBgAttLowIntNeutralActive,
      btnBgAttMediumIntDangerActive: btnBgAttMediumIntDangerActive ?? this.btnBgAttMediumIntDangerActive,
      btnBgAttMediumIntDangerNormal: btnBgAttMediumIntDangerNormal ?? this.btnBgAttMediumIntDangerNormal,
      btnBgAttMediumIntInfoActive: btnBgAttMediumIntInfoActive ?? this.btnBgAttMediumIntInfoActive,
      btnBgAttMediumIntInfoNormal: btnBgAttMediumIntInfoNormal ?? this.btnBgAttMediumIntInfoNormal,
      btnBgAttMediumIntWarningActive: btnBgAttMediumIntWarningActive ?? this.btnBgAttMediumIntWarningActive,
      btnBgAttMediumIntWarningNormal: btnBgAttMediumIntWarningNormal ?? this.btnBgAttMediumIntWarningNormal,
      btnLabelAttHigh: btnLabelAttHigh ?? this.btnLabelAttHigh,
      btnLabelAttHighIntWarning: btnLabelAttHighIntWarning ?? this.btnLabelAttHighIntWarning,
      btnLabelAttLowIntDanger: btnLabelAttLowIntDanger ?? this.btnLabelAttLowIntDanger,
      btnLabelAttLowIntInfo: btnLabelAttLowIntInfo ?? this.btnLabelAttLowIntInfo,
      btnLabelAttLowIntNeutral: btnLabelAttLowIntNeutral ?? this.btnLabelAttLowIntNeutral,
      btnLabelAttMediumIntDanger: btnLabelAttMediumIntDanger ?? this.btnLabelAttMediumIntDanger,
      btnLabelAttMediumIntInfo: btnLabelAttMediumIntInfo ?? this.btnLabelAttMediumIntInfo,
      btnLabelAttMediumIntWarning: btnLabelAttMediumIntWarning ?? this.btnLabelAttMediumIntWarning,
      btnShadowAttMed: btnShadowAttMed ?? this.btnShadowAttMed,
      composeBoxBg: composeBoxBg ?? this.composeBoxBg,
      contextMenuBg: contextMenuBg ?? this.contextMenuBg,
      contextMenuBorder: contextMenuBorder ?? this.contextMenuBorder,
      contextMenuCancelText: contextMenuCancelText ?? this.contextMenuCancelText,
      contextMenuItemBg: contextMenuItemBg ?? this.contextMenuItemBg,
      contextMenuItemBgDanger: contextMenuItemBgDanger ?? this.contextMenuItemBgDanger,
      contextMenuItemIcon: contextMenuItemIcon ?? this.contextMenuItemIcon,
      contextMenuItemIconDanger: contextMenuItemIconDanger ?? this.contextMenuItemIconDanger,
      contextMenuItemLabel: contextMenuItemLabel ?? this.contextMenuItemLabel,
      contextMenuItemMeta: contextMenuItemMeta ?? this.contextMenuItemMeta,
      contextMenuItemText: contextMenuItemText ?? this.contextMenuItemText,
      contextMenuItemTextDanger: contextMenuItemTextDanger ?? this.contextMenuItemTextDanger,
      editorButtonPressedBg: editorButtonPressedBg ?? this.editorButtonPressedBg,
      fabBg: fabBg ?? this.fabBg,
      fabBgPressed: fabBgPressed ?? this.fabBgPressed,
      fabLabel: fabLabel ?? this.fabLabel,
      fabLabelPressed: fabLabelPressed ?? this.fabLabelPressed,
      fabShadow: fabShadow ?? this.fabShadow,
      folderText: folderText ?? this.folderText,
      foreground: foreground ?? this.foreground,
      groupIcon: groupIcon ?? this.groupIcon,
      icon: icon ?? this.icon,
      iconSelected: iconSelected ?? this.iconSelected,
      labelCounterQuantity: labelCounterQuantity ?? this.labelCounterQuantity,
      labelCounterUnread: labelCounterUnread ?? this.labelCounterUnread,
      labelEdited: labelEdited ?? this.labelEdited,
      labelMenuButton: labelMenuButton ?? this.labelMenuButton,
      labelSearchPrompt: labelSearchPrompt ?? this.labelSearchPrompt,
      labelTime: labelTime ?? this.labelTime,
      link: link ?? this.link,
      listMenuItemBg: listMenuItemBg ?? this.listMenuItemBg,
      listMenuItemIcon: listMenuItemIcon ?? this.listMenuItemIcon,
      listMenuItemText: listMenuItemText ?? this.listMenuItemText,
      mainBackground: mainBackground ?? this.mainBackground,
      neutralButtonBg: neutralButtonBg ?? this.neutralButtonBg,
      neutralButtonLabel: neutralButtonLabel ?? this.neutralButtonLabel,
      radioBorder: radioBorder ?? this.radioBorder,
      radioFillSelected: radioFillSelected ?? this.radioFillSelected,
      statusAway: statusAway ?? this.statusAway,
      statusIdle: statusIdle ?? this.statusIdle,
      statusOnline: statusOnline ?? this.statusOnline,
      textInput: textInput ?? this.textInput,
      textMessage: textMessage ?? this.textMessage,
      textMessageMuted: textMessageMuted ?? this.textMessageMuted,
      title: title ?? this.title,
      channelColorSwatches: channelColorSwatches ?? this.channelColorSwatches,
      avatarPlaceholderBg: avatarPlaceholderBg ?? this.avatarPlaceholderBg,
      avatarPlaceholderIcon: avatarPlaceholderIcon ?? this.avatarPlaceholderIcon,
      contextMenuCancelBg: contextMenuCancelBg ?? this.contextMenuCancelBg,
      contextMenuCancelPressedBg: contextMenuCancelPressedBg ?? this.contextMenuCancelPressedBg,
      dmHeaderBg: dmHeaderBg ?? this.dmHeaderBg,
      inboxItemIconMarker: inboxItemIconMarker ?? this.inboxItemIconMarker,
      loginOrDivider: loginOrDivider ?? this.loginOrDivider,
      loginOrDividerText: loginOrDividerText ?? this.loginOrDividerText,
      modalBarrierColor: modalBarrierColor ?? this.modalBarrierColor,
      mutedUnreadBadge: mutedUnreadBadge ?? this.mutedUnreadBadge,
      navigationButtonBg: navigationButtonBg ?? this.navigationButtonBg,
      sectionCollapseIcon: sectionCollapseIcon ?? this.sectionCollapseIcon,
      star: star ?? this.star,
      subscriptionListHeaderLine: subscriptionListHeaderLine ?? this.subscriptionListHeaderLine,
      subscriptionListHeaderText: subscriptionListHeaderText ?? this.subscriptionListHeaderText,
      userStatusText: userStatusText ?? this.userStatusText,
      accent: accent ?? this.accent,
      bubble: bubble ?? this.bubble,
      bubbleMention: bubbleMention ?? this.bubbleMention,
      canvasEnd: canvasEnd ?? this.canvasEnd,
      canvasLine: canvasLine ?? this.canvasLine,
      canvasMiddle: canvasMiddle ?? this.canvasMiddle,
      canvasStart: canvasStart ?? this.canvasStart,
      codeBackground: codeBackground ?? this.codeBackground,
      focus: focus ?? this.focus,
      ink: ink ?? this.ink,
      inkDisabled: inkDisabled ?? this.inkDisabled,
      inputBorder: inputBorder ?? this.inputBorder,
      onCanvas: onCanvas ?? this.onCanvas,
      onInk: onInk ?? this.onInk,
      onInkDisabled: onInkDisabled ?? this.onInkDisabled,
      sidebar: sidebar ?? this.sidebar,
      soft: soft ?? this.soft,
    );
  }

  @override
  DesignVariables lerp(DesignVariables other, double t) {
    if (identical(this, other)) {
      return this;
    }
    return DesignVariables._(
      background: Color.lerp(background, other.background, t)!,
      bannerBgIntDanger: Color.lerp(bannerBgIntDanger, other.bannerBgIntDanger, t)!,
      bannerBgIntInfo: Color.lerp(bannerBgIntInfo, other.bannerBgIntInfo, t)!,
      bannerBgIntWarning: Color.lerp(bannerBgIntWarning, other.bannerBgIntWarning, t)!,
      bannerTextIntInfo: Color.lerp(bannerTextIntInfo, other.bannerTextIntInfo, t)!,
      bgBotBar: Color.lerp(bgBotBar, other.bgBotBar, t)!,
      bgContextMenu: Color.lerp(bgContextMenu, other.bgContextMenu, t)!,
      bgCounterUnread: Color.lerp(bgCounterUnread, other.bgCounterUnread, t)!,
      bgMenuButtonActive: Color.lerp(bgMenuButtonActive, other.bgMenuButtonActive, t)!,
      bgMenuButtonSelected: Color.lerp(bgMenuButtonSelected, other.bgMenuButtonSelected, t)!,
      bgMessageRegular: Color.lerp(bgMessageRegular, other.bgMessageRegular, t)!,
      bgSearchInput: Color.lerp(bgSearchInput, other.bgSearchInput, t)!,
      bgTopBar: Color.lerp(bgTopBar, other.bgTopBar, t)!,
      borderBar: Color.lerp(borderBar, other.borderBar, t)!,
      borderMenuButtonSelected: Color.lerp(borderMenuButtonSelected, other.borderMenuButtonSelected, t)!,
      btnBgAttHighIntInfoActive: Color.lerp(btnBgAttHighIntInfoActive, other.btnBgAttHighIntInfoActive, t)!,
      btnBgAttHighIntInfoNormal: Color.lerp(btnBgAttHighIntInfoNormal, other.btnBgAttHighIntInfoNormal, t)!,
      btnBgAttHighIntWarningActive: Color.lerp(btnBgAttHighIntWarningActive, other.btnBgAttHighIntWarningActive, t)!,
      btnBgAttHighIntWarningNormal: Color.lerp(btnBgAttHighIntWarningNormal, other.btnBgAttHighIntWarningNormal, t)!,
      btnBgAttLowIntDangerActive: Color.lerp(btnBgAttLowIntDangerActive, other.btnBgAttLowIntDangerActive, t)!,
      btnBgAttLowIntInfoActive: Color.lerp(btnBgAttLowIntInfoActive, other.btnBgAttLowIntInfoActive, t)!,
      btnBgAttLowIntNeutralActive: Color.lerp(btnBgAttLowIntNeutralActive, other.btnBgAttLowIntNeutralActive, t)!,
      btnBgAttMediumIntDangerActive: Color.lerp(btnBgAttMediumIntDangerActive, other.btnBgAttMediumIntDangerActive, t)!,
      btnBgAttMediumIntDangerNormal: Color.lerp(btnBgAttMediumIntDangerNormal, other.btnBgAttMediumIntDangerNormal, t)!,
      btnBgAttMediumIntInfoActive: Color.lerp(btnBgAttMediumIntInfoActive, other.btnBgAttMediumIntInfoActive, t)!,
      btnBgAttMediumIntInfoNormal: Color.lerp(btnBgAttMediumIntInfoNormal, other.btnBgAttMediumIntInfoNormal, t)!,
      btnBgAttMediumIntWarningActive: Color.lerp(btnBgAttMediumIntWarningActive, other.btnBgAttMediumIntWarningActive, t)!,
      btnBgAttMediumIntWarningNormal: Color.lerp(btnBgAttMediumIntWarningNormal, other.btnBgAttMediumIntWarningNormal, t)!,
      btnLabelAttHigh: Color.lerp(btnLabelAttHigh, other.btnLabelAttHigh, t)!,
      btnLabelAttHighIntWarning: Color.lerp(btnLabelAttHighIntWarning, other.btnLabelAttHighIntWarning, t)!,
      btnLabelAttLowIntDanger: Color.lerp(btnLabelAttLowIntDanger, other.btnLabelAttLowIntDanger, t)!,
      btnLabelAttLowIntInfo: Color.lerp(btnLabelAttLowIntInfo, other.btnLabelAttLowIntInfo, t)!,
      btnLabelAttLowIntNeutral: Color.lerp(btnLabelAttLowIntNeutral, other.btnLabelAttLowIntNeutral, t)!,
      btnLabelAttMediumIntDanger: Color.lerp(btnLabelAttMediumIntDanger, other.btnLabelAttMediumIntDanger, t)!,
      btnLabelAttMediumIntInfo: Color.lerp(btnLabelAttMediumIntInfo, other.btnLabelAttMediumIntInfo, t)!,
      btnLabelAttMediumIntWarning: Color.lerp(btnLabelAttMediumIntWarning, other.btnLabelAttMediumIntWarning, t)!,
      btnShadowAttMed: Color.lerp(btnShadowAttMed, other.btnShadowAttMed, t)!,
      composeBoxBg: Color.lerp(composeBoxBg, other.composeBoxBg, t)!,
      contextMenuBg: Color.lerp(contextMenuBg, other.contextMenuBg, t)!,
      contextMenuBorder: Color.lerp(contextMenuBorder, other.contextMenuBorder, t)!,
      contextMenuCancelText: Color.lerp(contextMenuCancelText, other.contextMenuCancelText, t)!,
      contextMenuItemBg: Color.lerp(contextMenuItemBg, other.contextMenuItemBg, t)!,
      contextMenuItemBgDanger: Color.lerp(contextMenuItemBgDanger, other.contextMenuItemBgDanger, t)!,
      contextMenuItemIcon: Color.lerp(contextMenuItemIcon, other.contextMenuItemIcon, t)!,
      contextMenuItemIconDanger: Color.lerp(contextMenuItemIconDanger, other.contextMenuItemIconDanger, t)!,
      contextMenuItemLabel: Color.lerp(contextMenuItemLabel, other.contextMenuItemLabel, t)!,
      contextMenuItemMeta: Color.lerp(contextMenuItemMeta, other.contextMenuItemMeta, t)!,
      contextMenuItemText: Color.lerp(contextMenuItemText, other.contextMenuItemText, t)!,
      contextMenuItemTextDanger: Color.lerp(contextMenuItemTextDanger, other.contextMenuItemTextDanger, t)!,
      editorButtonPressedBg: Color.lerp(editorButtonPressedBg, other.editorButtonPressedBg, t)!,
      fabBg: Color.lerp(fabBg, other.fabBg, t)!,
      fabBgPressed: Color.lerp(fabBgPressed, other.fabBgPressed, t)!,
      fabLabel: Color.lerp(fabLabel, other.fabLabel, t)!,
      fabLabelPressed: Color.lerp(fabLabelPressed, other.fabLabelPressed, t)!,
      fabShadow: Color.lerp(fabShadow, other.fabShadow, t)!,
      folderText: Color.lerp(folderText, other.folderText, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      groupIcon: Color.lerp(groupIcon, other.groupIcon, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      iconSelected: Color.lerp(iconSelected, other.iconSelected, t)!,
      labelCounterQuantity: Color.lerp(labelCounterQuantity, other.labelCounterQuantity, t)!,
      labelCounterUnread: Color.lerp(labelCounterUnread, other.labelCounterUnread, t)!,
      labelEdited: Color.lerp(labelEdited, other.labelEdited, t)!,
      labelMenuButton: Color.lerp(labelMenuButton, other.labelMenuButton, t)!,
      labelSearchPrompt: Color.lerp(labelSearchPrompt, other.labelSearchPrompt, t)!,
      labelTime: Color.lerp(labelTime, other.labelTime, t)!,
      link: Color.lerp(link, other.link, t)!,
      listMenuItemBg: Color.lerp(listMenuItemBg, other.listMenuItemBg, t)!,
      listMenuItemIcon: Color.lerp(listMenuItemIcon, other.listMenuItemIcon, t)!,
      listMenuItemText: Color.lerp(listMenuItemText, other.listMenuItemText, t)!,
      mainBackground: Color.lerp(mainBackground, other.mainBackground, t)!,
      neutralButtonBg: Color.lerp(neutralButtonBg, other.neutralButtonBg, t)!,
      neutralButtonLabel: Color.lerp(neutralButtonLabel, other.neutralButtonLabel, t)!,
      radioBorder: Color.lerp(radioBorder, other.radioBorder, t)!,
      radioFillSelected: Color.lerp(radioFillSelected, other.radioFillSelected, t)!,
      statusAway: Color.lerp(statusAway, other.statusAway, t)!,
      statusIdle: Color.lerp(statusIdle, other.statusIdle, t)!,
      statusOnline: Color.lerp(statusOnline, other.statusOnline, t)!,
      textInput: Color.lerp(textInput, other.textInput, t)!,
      textMessage: Color.lerp(textMessage, other.textMessage, t)!,
      textMessageMuted: Color.lerp(textMessageMuted, other.textMessageMuted, t)!,
      title: Color.lerp(title, other.title, t)!,
      channelColorSwatches: ChannelColorSwatches.lerp(channelColorSwatches, other.channelColorSwatches, t),
      avatarPlaceholderBg: Color.lerp(avatarPlaceholderBg, other.avatarPlaceholderBg, t)!,
      avatarPlaceholderIcon: Color.lerp(avatarPlaceholderIcon, other.avatarPlaceholderIcon, t)!,
      contextMenuCancelBg: Color.lerp(contextMenuCancelBg, other.contextMenuCancelBg, t)!,
      contextMenuCancelPressedBg: Color.lerp(contextMenuCancelPressedBg, other.contextMenuCancelPressedBg, t)!,
      dmHeaderBg: Color.lerp(dmHeaderBg, other.dmHeaderBg, t)!,
      inboxItemIconMarker: Color.lerp(inboxItemIconMarker, other.inboxItemIconMarker, t)!,
      loginOrDivider: Color.lerp(loginOrDivider, other.loginOrDivider, t)!,
      loginOrDividerText: Color.lerp(loginOrDividerText, other.loginOrDividerText, t)!,
      modalBarrierColor: Color.lerp(modalBarrierColor, other.modalBarrierColor, t)!,
      mutedUnreadBadge: Color.lerp(mutedUnreadBadge, other.mutedUnreadBadge, t)!,
      navigationButtonBg: Color.lerp(navigationButtonBg, other.navigationButtonBg, t)!,
      sectionCollapseIcon: Color.lerp(sectionCollapseIcon, other.sectionCollapseIcon, t)!,
      star: Color.lerp(star, other.star, t)!,
      subscriptionListHeaderLine: Color.lerp(subscriptionListHeaderLine, other.subscriptionListHeaderLine, t)!,
      subscriptionListHeaderText: Color.lerp(subscriptionListHeaderText, other.subscriptionListHeaderText, t)!,
      userStatusText: Color.lerp(userStatusText, other.userStatusText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      bubble: Color.lerp(bubble, other.bubble, t)!,
      bubbleMention: Color.lerp(bubbleMention, other.bubbleMention, t)!,
      canvasEnd: Color.lerp(canvasEnd, other.canvasEnd, t)!,
      canvasLine: Color.lerp(canvasLine, other.canvasLine, t)!,
      canvasMiddle: Color.lerp(canvasMiddle, other.canvasMiddle, t)!,
      canvasStart: Color.lerp(canvasStart, other.canvasStart, t)!,
      codeBackground: Color.lerp(codeBackground, other.codeBackground, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkDisabled: Color.lerp(inkDisabled, other.inkDisabled, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      onCanvas: Color.lerp(onCanvas, other.onCanvas, t)!,
      onInk: Color.lerp(onInk, other.onInk, t)!,
      onInkDisabled: Color.lerp(onInkDisabled, other.onInkDisabled, t)!,
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
    );
  }
}

// This is taken from:
//   https://github.com/zulip/zulip/blob/b248e2d93/web/src/stream_data.ts#L40
const kDefaultChannelColorSwatchBaseColor = 0xffc2c2c2;

/// The theme-appropriate [ChannelColorSwatch] based on [subscription.color].
///
/// If [subscription] is null, [ChannelColorSwatch] will be based on
/// [kDefaultChannelColorSwatchBaseColor].
///
/// For how this value is cached, see [ChannelColorSwatches.forBaseColor].
// TODO(#188) pick different colors for unsubscribed channels
ChannelColorSwatch colorSwatchFor(BuildContext context, Subscription? subscription) {
  return DesignVariables.of(context)
    .channelColorSwatches.forBaseColor(
      subscription?.color ?? kDefaultChannelColorSwatchBaseColor);
}
