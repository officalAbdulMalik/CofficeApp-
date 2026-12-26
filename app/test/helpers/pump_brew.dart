import 'package:brewline_app/core/config/app_config.dart';
import 'package:brewline_app/core/theme/app_palettes.dart';
import 'package:brewline_app/core/theme/app_theme.dart';
import 'package:brewline_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const goldenKey = ValueKey('golden');

bool _fontsLoaded = false;

/// Loads the bundled fonts so goldens show real glyphs instead of boxes.
Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  const families = {
    'BricolageGrotesque': ['SemiBold', 'Bold', 'ExtraBold'],
    'Inter': ['Regular', 'Medium', 'SemiBold', 'Bold'],
  };
  for (final MapEntry(key: family, value: weights) in families.entries) {
    final loader = FontLoader(family);
    for (final w in weights) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
    }
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
  _fontsLoaded = true;
}

/// Pumps [child] inside the real theme, l10n and ScreenUtil setup. [wrap]
/// goes above the navigator, so sheets and dialogs see it too.
Future<void> pumpBrew(
  WidgetTester tester,
  Widget child, {
  AppThemeId theme = AppThemeId.light,
  Size size = const Size(390, 844),
  double textScale = 1,
  AppShell shell = AppShell.customer,
  bool wrapInScaffold = true,
  Widget Function(Widget app)? wrap,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);

  final app = ScreenUtilInit(
    designSize: AppConfig.designSizeFor(shell, size),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(AppPalettes.of(theme)),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: wrapInScaffold ? Scaffold(body: child) : child,
    ),
  );
  await tester.pumpWidget(wrap?.call(app) ?? app);
  await tester.pump();
}

/// Frames a widget at the customer content width for golden snapshots.
Widget goldenFrame(Widget child) {
  return Center(
    child: RepaintBoundary(
      key: goldenKey,
      child: Builder(
        builder: (context) => ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: 350, child: IntrinsicHeight(child: child)),
          ),
        ),
      ),
    ),
  );
}
