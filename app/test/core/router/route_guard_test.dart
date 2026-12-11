import 'package:brewline_app/core/auth/app_role.dart';
import 'package:brewline_app/core/auth/session.dart';
import 'package:brewline_app/core/router/route_guard.dart';
import 'package:brewline_app/core/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

const customer = Session(
  userId: 1,
  displayName: 'Sara',
  role: AppRole.customer,
);
const barista = Session(userId: 2, displayName: 'Ali', role: AppRole.staff);
const owner = Session(userId: 3, displayName: 'Hina', role: AppRole.owner);

String? redirect(
  String location, {
  Session? session,
  bool seen = true,
  bool dev = false,
}) => resolveRedirect(
  location: location,
  session: session,
  hasSeenOnboarding: seen,
  isDeveloperBuild: dev,
);

void main() {
  final home = AppRoutes.home.path;
  final queue = AppRoutes.staffQueue.path;
  final signIn = AppRoutes.signIn.path;
  final onboarding = AppRoutes.onboarding.path;

  group('first launch', () {
    test('guests see onboarding first, wherever they land', () {
      expect(redirect(home, seen: false), onboarding);
      expect(redirect(signIn, seen: false), onboarding);
      expect(redirect(queue, seen: false), onboarding);
      expect(redirect(onboarding, seen: false), isNull);
    });

    test('signed-in users skip onboarding', () {
      expect(redirect(home, session: customer, seen: false), isNull);
      expect(redirect(onboarding, session: barista, seen: false), queue);
    });

    test('onboarding is not shown again once seen', () {
      expect(redirect(onboarding), home);
    });
  });

  group('guests', () {
    test('may browse every customer tab', () {
      for (final tab in AppRoutes.customerTabs) {
        expect(redirect(tab.path), isNull, reason: tab.name);
      }
      expect(redirect('/orders/42'), isNull);
    });

    test('may open sign in', () => expect(redirect(signIn), isNull));

    test('are sent to sign in from staff screens', () {
      expect(redirect(queue), signIn);
    });

    test('unknown paths land on home', () {
      expect(redirect('/nope'), home);
      expect(redirect('/'), home);
    });
  });

  group('customers', () {
    test('use the customer tabs', () {
      expect(redirect(AppRoutes.menu.path, session: customer), isNull);
    });

    test('leave sign in once signed in', () {
      expect(redirect(signIn, session: customer), home);
    });

    test('cannot open staff screens', () {
      expect(redirect(queue, session: customer), home);
    });

    test('return to the screen that sent them to sign in', () {
      final cart = AppRoutes.cart.path;
      expect(redirect('$signIn?from=$cart', session: customer), cart);
      expect(redirect('$signIn?from=$cart'), isNull);
    });

    test('ignore return paths outside the customer app', () {
      for (final from in ['https://evil.test', '//evil.test', queue, '/x']) {
        final location = Uri(
          path: signIn,
          queryParameters: {'from': from},
        ).toString();
        expect(redirect(location, session: customer), home, reason: from);
      }
    });

    test('staff are never sent to a customer return path', () {
      final cart = AppRoutes.cart.path;
      expect(redirect('$signIn?from=$cart', session: barista), queue);
    });

    test('guests must sign in for rewards and delete account', () {
      expect(redirect(AppRoutes.rewards.path), signIn);
      expect(redirect(AppRoutes.deleteAccount.path), signIn);
    });
  });

  group('staff, managers and owners', () {
    test('land on the queue', () {
      for (final session in [barista, owner]) {
        expect(redirect(home, session: session), queue);
        expect(redirect(signIn, session: session), queue);
        expect(redirect('/', session: session), queue);
        expect(redirect(queue, session: session), isNull);
      }
    });
  });

  group('developer routes', () {
    final gallery = AppRoutes.designGallery.path;

    test('open in debug builds, even before onboarding', () {
      expect(redirect(gallery, dev: true, seen: false), isNull);
    });

    test('are closed in release builds', () {
      expect(redirect(gallery), home);
      expect(redirect(gallery, session: barista), queue);
    });
  });

  test('query strings do not defeat redirects', () {
    expect(redirect('$queue?x=1'), signIn);
    expect(redirect('$home?tab=1', seen: false), onboarding);
  });
}
