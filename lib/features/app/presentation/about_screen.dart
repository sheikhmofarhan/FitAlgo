// lib/screens/about_screen.dart

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../generated/app_localizations.dart';
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../util/design_constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: l10n.about_fitalgo,
      ),
      body: Stack(
        children: [
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              final version = info?.version ?? '...';
              final buildNumber = info?.buildNumber ?? '...';

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  DesignConstants.spacingXL,
                  topPadding + DesignConstants.spacingXL,
                  DesignConstants.spacingXL,
                  DesignConstants.bottomContentSpacer,
                ),
                children: [
                  // App Logo Card
                  SummaryCard(
                    padding: const EdgeInsets.all(DesignConstants.spacingXL),
                    child: Center(
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/icon/fitalgo_logo.png',
                            height: 100,
                          ),
                          const SizedBox(height: DesignConstants.spacingL),
                          Text(
                            l10n.appTitle,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Version $version ($buildNumber)',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingL),
                  // App Description Card
                  SummaryCard(
                    padding: const EdgeInsets.all(DesignConstants.spacingXL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.about_fitalgo,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: DesignConstants.spacingM),
                        Text(
                          l10n.aboutDescription,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
