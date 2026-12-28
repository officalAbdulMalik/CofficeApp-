import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/auth/session_controller.dart';
import 'core/brand/brand_config.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_palettes.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';

/// Root widget. The signed-in role picks the shell: customers get the phone
/// artboard and light palette, staff the tablet artboard and bar dark.
class BrewlineApp extends ConsumerWidget {
  const BrewlineApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shell =
        ref.watch(sessionControllerProvider)?.role.shell ?? AppShell.customer;
    final brand = ref.watch(brandConfigProvider);
    final themeId = shell == AppShell.staff
        ? AppThemeId.barDark
        : AppThemeId.light;

    return ScreenUtilInit(
      designSize: AppConfig.designSizeFor(shell, MediaQuery.sizeOf(context)),
      minTextAdapt: true,
      builder: (context, _) => MaterialApp.router(
        routerConfig: ref.watch(routerProvider),
        onGenerateTitle: (context) =>
            brand.name ?? AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(
          AppPalettes.branded(themeId, accent: brand.accentColor),
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        // The default for every screen. Without it, a screen would keep the
        // status bar of the one it was opened from.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: child!,
        ),
      ),
    );
  }
}
