import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../data/account_repository.dart';
import '../domain/customer_profile.dart';

/// Profile of the signed-in customer; reloads when the session changes.
final customerProfileProvider = FutureProvider<CustomerProfile>((ref) {
  // Guests have no profile; this loads as soon as someone signs in.
  if (ref.watch(sessionControllerProvider) == null) {
    return Completer<CustomerProfile>().future;
  }
  return ref.watch(accountRepositoryProvider).fetchProfile();
});
