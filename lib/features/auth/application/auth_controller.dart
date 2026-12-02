import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole { buyer, owner, agent, admin }

class AuthState {
  const AuthState({
    this.isAuthenticated = false,
    this.userId,
    this.role = UserRole.buyer,
  });

  final bool isAuthenticated;
  final String? userId;
  final UserRole role;
}

/// Session state + auth actions.
///
/// The starter runs in MOCK MODE: `signInMock` flips the flag and the
/// go_router redirect takes over (app/router.dart).
///
/// TODO(sprint 1): wire Supabase Auth (spec §4, wireframes S03):
///  - phone OTP via `supabase.auth.signInWithOtp(phone: ...)` + verifyOtp
///  - listen to `onAuthStateChange` and map to [AuthState]
///  - Apple/Google sign-in only if Google social login ships (store rules)
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  void signInMock({UserRole role = UserRole.buyer}) {
    state = AuthState(isAuthenticated: true, userId: 'mock-user', role: role);
  }

  void signOut() {
    state = const AuthState();
  }

  void setRole(UserRole role) {
    state = AuthState(
      isAuthenticated: state.isAuthenticated,
      userId: state.userId,
      role: role,
    );
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
