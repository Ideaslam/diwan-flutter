import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../generated/l10n/zulip_localizations.dart';
import '../model/binding.dart';
import 'actions.dart';
import 'banner.dart';
import 'button.dart';
import 'canvas.dart';
import 'icons.dart';
import 'logo.dart';
import 'page.dart';
import 'theme.dart';

Uri _releaseNotesUrl(String version) =>
  Uri.parse('https://github.com/zulip/zulip-flutter/releases/tag/v$version');

final _upstreamUrl = Uri.parse('https://github.com/zulip/zulip-flutter');

class AboutZulipPage extends StatelessWidget {
  const AboutZulipPage({super.key});

  static Route<void> buildRoute(BuildContext context) {
    return MaterialWidgetRoute(page: const AboutZulipPage());
  }

  @override
  Widget build(BuildContext context) {
    final zulipLocalizations = ZulipLocalizations.of(context);
    final designVariables = DesignVariables.of(context);
    final version = ZulipBinding.instance.syncPackageInfo?.version;
    return Scaffold(
      backgroundColor: designVariables.sidebar,
      appBar: AppBar(title: Text(zulipLocalizations.aboutPageTitle)),
      body: SingleChildScrollView(
        child: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .stretch,
                spacing: 16,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(kWindowRadius),
                    child: const DiwanCanvas(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: DiwanLogo(height: 56))))),
                  // The version is null if the prefetch at startup failed.
                  if (version == null)
                    FloatingBanner(
                      intent: .warning,
                      label: zulipLocalizations.aboutPageAppVersionUnknown)
                  else
                    MenuButtonsShape(outlined: true, buttons: [
                      ZulipMenuItemButton(
                        style: .list,
                        label: zulipLocalizations.aboutPageAppVersion,
                        subLabel: TextSpan(text: version),
                        trailingIcon: ZulipIcons.copy,
                        onPressed: () => PlatformActions.copyWithPopup(context: context,
                          data: ClipboardData(text: version),
                          successContent: Text(zulipLocalizations.successAppVersionCopied))),
                      ZulipMenuItemButton(
                        style: .list,
                        label: zulipLocalizations.aboutPageReleaseNotes,
                        trailingIcon: ZulipIcons.external_link,
                        onPressed: () =>
                          PlatformActions.launchUrl(context, _releaseNotesUrl(version))),
                    ]),
                  MenuButtonsShape(outlined: true, buttons: [
                    ZulipMenuItemButton(
                      style: .list,
                      label: zulipLocalizations.aboutPageBasedOnZulip,
                      trailingIcon: ZulipIcons.external_link,
                      onPressed: () =>
                        PlatformActions.launchUrl(context, _upstreamUrl)),
                    ZulipMenuItemButton(
                      style: .list,
                      label: zulipLocalizations.aboutPageOpenSourceLicenses,
                      trailingIcon: ZulipIcons.chevron_right,
                      onPressed: () => showLicensePage(context: context)),
                  ]),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(zulipLocalizations.aboutPageCredit,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        color: designVariables.labelTime))),
                ])))),
      ));
  }
}
