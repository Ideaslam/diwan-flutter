import 'package:material_ui/material_ui.dart';

import '../generated/l10n/zulip_localizations.dart';
import '../model/settings.dart';
import 'app_bar.dart';
import 'canvas.dart';
import 'icons.dart';
import 'page.dart';
import 'store.dart';
import 'theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static AccountRoute<void> buildRoute({required BuildContext context}) {
    return MaterialAccountWidgetRoute(
      context: context, page: const SettingsPage());
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    return _SettingsScaffold(
      appBar: ZulipAppBar(
        title: Text(zulipLocalizations.settingsPageTitle)),
      children: [
        const _ThemeSetting(),
        WindowCard(child: Column(children: [
          const _BrowserPreferenceSetting(),
          const Divider(height: 1),
          const _VisitFirstUnreadSetting(),
          const Divider(height: 1),
          const _MarkReadOnScrollSetting(),
          if (GlobalSettingsStore.experimentalFeatureFlags.isNotEmpty) ...[
            const Divider(height: 1),
            ListTile(
              title: Text(zulipLocalizations.experimentalFeatureSettingsPageTitle),
              trailing: const _Chevron(),
              onTap: () => Navigator.push(context,
                ExperimentalFeaturesPage.buildRoute())),
          ],
        ])),
      ]);
  }
}

/// A page with a list of [WindowCard]s for groups of settings.
class _SettingsScaffold extends StatelessWidget {
  const _SettingsScaffold({required this.appBar, required this.children});

  final PreferredSizeWidget appBar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignVariables.of(context).sidebar,
      appBar: appBar,
      body: SingleChildScrollView(
        child: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: children))))));
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return Icon(ZulipIcons.chevron_right, size: 20,
      color: DesignVariables.of(context).icon);
  }
}

class _ThemeSetting extends StatelessWidget {
  const _ThemeSetting();

  void _handleChange(BuildContext context, ThemeSetting? newThemeSetting) {
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    globalSettings.setThemeSetting(newThemeSetting);
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    return RadioGroup<ThemeSetting?>(
      groupValue: globalSettings.themeSetting,
      onChanged: (newValue) => _handleChange(context, newValue),
      child: WindowCard(
        label: zulipLocalizations.themeSettingTitle,
        child: Column(children: [
          for (final themeSettingOption in [null, ...ThemeSetting.values])
            RadioListTile<ThemeSetting?>.adaptive(
              title: Text(ThemeSetting.displayName(
                themeSetting: themeSettingOption,
                zulipLocalizations: zulipLocalizations)),
              value: themeSettingOption),
        ])));
  }
}

class _BrowserPreferenceSetting extends StatelessWidget {
  const _BrowserPreferenceSetting();

  void _handleChange(BuildContext context, bool newOpenLinksWithInAppBrowser) {
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    globalSettings.setBrowserPreference(
      newOpenLinksWithInAppBrowser ? BrowserPreference.inApp
                                   : BrowserPreference.external);
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    final openLinksWithInAppBrowser =
      globalSettings.effectiveBrowserPreference == BrowserPreference.inApp;
    final designVariables = DesignVariables.of(context);
    return SwitchListTile.adaptive(
      title: Text(zulipLocalizations.openLinksWithInAppBrowser),
      activeThumbColor: designVariables.onInk,
      activeTrackColor: designVariables.ink,
      value: openLinksWithInAppBrowser,
      onChanged: (newValue) => _handleChange(context, newValue));
  }
}

class _VisitFirstUnreadSetting extends StatelessWidget {
  const _VisitFirstUnreadSetting();

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    return ListTile(
      title: Text(zulipLocalizations.initialAnchorSettingTitle),
      subtitle: Text(VisitFirstUnreadSettingPage._valueDisplayName(
        globalSettings.visitFirstUnread, zulipLocalizations: zulipLocalizations)),
      trailing: const _Chevron(),
      onTap: () => Navigator.push(context,
        VisitFirstUnreadSettingPage.buildRoute()));
  }
}

class VisitFirstUnreadSettingPage extends StatelessWidget {
  const VisitFirstUnreadSettingPage({super.key});

  static WidgetRoute<void> buildRoute() {
    return MaterialWidgetRoute(page: const VisitFirstUnreadSettingPage());
  }

  static String _valueDisplayName(VisitFirstUnreadSetting value, {
    required ZulipLocalizations zulipLocalizations,
  }) {
    return switch (value) {
      VisitFirstUnreadSetting.always =>
        zulipLocalizations.initialAnchorSettingFirstUnreadAlways,
      VisitFirstUnreadSetting.conversations =>
        zulipLocalizations.initialAnchorSettingFirstUnreadConversations,
      VisitFirstUnreadSetting.never =>
        zulipLocalizations.initialAnchorSettingNewestAlways,
    };
  }

  void _handleChange(BuildContext context, VisitFirstUnreadSetting? value) {
    if (value == null) return; // TODO(log); can this actually happen? how?
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    globalSettings.setVisitFirstUnread(value);
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    return _SettingsScaffold(
      appBar: AppBar(title: Text(zulipLocalizations.initialAnchorSettingTitle)),
      children: [RadioGroup<VisitFirstUnreadSetting>(
        groupValue: globalSettings.visitFirstUnread,
        onChanged: (newValue) => _handleChange(context, newValue),
        child: WindowCard(
          label: zulipLocalizations.initialAnchorSettingDescription,
          child: Column(children: [
            for (final value in VisitFirstUnreadSetting.values)
              RadioListTile<VisitFirstUnreadSetting>.adaptive(
                title: Text(_valueDisplayName(value,
                  zulipLocalizations: zulipLocalizations)),
                value: value),
          ])))]);
  }
}

class _MarkReadOnScrollSetting extends StatelessWidget {
  const _MarkReadOnScrollSetting();

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    return ListTile(
      title: Text(zulipLocalizations.markReadOnScrollSettingTitle),
      subtitle: Text(MarkReadOnScrollSettingPage._valueDisplayName(
        globalSettings.markReadOnScroll, zulipLocalizations: zulipLocalizations)),
      trailing: const _Chevron(),
      onTap: () => Navigator.push(context,
        MarkReadOnScrollSettingPage.buildRoute()));
  }
}

class MarkReadOnScrollSettingPage extends StatelessWidget {
  const MarkReadOnScrollSettingPage({super.key});

  static WidgetRoute<void> buildRoute() {
    return MaterialWidgetRoute(page: const MarkReadOnScrollSettingPage());
  }

  static String _valueDisplayName(MarkReadOnScrollSetting value, {
    required ZulipLocalizations zulipLocalizations,
  }) {
    return switch (value) {
      MarkReadOnScrollSetting.always =>
        zulipLocalizations.markReadOnScrollSettingAlways,
      MarkReadOnScrollSetting.conversations =>
        zulipLocalizations.markReadOnScrollSettingConversations,
      MarkReadOnScrollSetting.never =>
        zulipLocalizations.markReadOnScrollSettingNever,
    };
  }

  static String? _valueDescription(MarkReadOnScrollSetting value, {
    required ZulipLocalizations zulipLocalizations,
  }) {
    return switch (value) {
      MarkReadOnScrollSetting.always => null,
      MarkReadOnScrollSetting.conversations =>
        zulipLocalizations.markReadOnScrollSettingConversationsDescription,
      MarkReadOnScrollSetting.never => null,
    };
  }

  void _handleChange(BuildContext context, MarkReadOnScrollSetting? value) {
    if (value == null) return; // TODO(log); can this actually happen? how?
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    globalSettings.setMarkReadOnScroll(value);
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    return _SettingsScaffold(
      appBar: AppBar(title: Text(zulipLocalizations.markReadOnScrollSettingTitle)),
      children: [RadioGroup<MarkReadOnScrollSetting>(
        groupValue: globalSettings.markReadOnScroll,
        onChanged: (newValue) => _handleChange(context, newValue),
        child: WindowCard(
          label: zulipLocalizations.markReadOnScrollSettingDescription,
          child: Column(children: [
            for (final value in MarkReadOnScrollSetting.values)
              RadioListTile<MarkReadOnScrollSetting>.adaptive(
                title: Text(_valueDisplayName(value,
                  zulipLocalizations: zulipLocalizations)),
                subtitle: () {
                  final result = _valueDescription(value,
                    zulipLocalizations: zulipLocalizations);
                  return result == null ? null : Text(result);
                }(),
                value: value),
          ])))]);
  }
}

class ExperimentalFeaturesPage extends StatelessWidget {
  const ExperimentalFeaturesPage({super.key});

  static WidgetRoute<void> buildRoute() {
    return MaterialWidgetRoute(page: const ExperimentalFeaturesPage());
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final globalSettings = GlobalStoreWidget.settingsOf(context);
    final flags = GlobalSettingsStore.experimentalFeatureFlags;
    assert(flags.isNotEmpty);
    final designVariables = DesignVariables.of(context);
    return _SettingsScaffold(
      appBar: AppBar(
        title: Text(zulipLocalizations.experimentalFeatureSettingsPageTitle)),
      children: [WindowCard(
        label: zulipLocalizations.experimentalFeatureSettingsWarning,
        child: Column(children: [
          for (final flag in flags)
            SwitchListTile.adaptive(
              title: Text(flag.name), // no i18n; these are developer-facing settings
              activeThumbColor: designVariables.onInk,
              activeTrackColor: designVariables.ink,
              value: globalSettings.getBool(flag),
              onChanged: (value) => globalSettings.setBool(flag, value)),
        ]))]);
  }
}
