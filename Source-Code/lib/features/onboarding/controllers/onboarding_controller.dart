import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/user_profile.dart';

/// Holds onboarding completion, local session profile, and auth loading state.
class OnboardingState extends Equatable {
  const OnboardingState({
    this.hasCompletedOnboarding = false,
    this.user,
    this.rememberMe = true,
    this.isSubmitting = false,
    this.isHydrated = false,
  });

  final bool hasCompletedOnboarding;
  final UserProfile? user;
  final bool rememberMe;
  final bool isSubmitting;
  final bool isHydrated;

  bool get isAuthenticated => user != null;

  OnboardingState copyWith({
    bool? hasCompletedOnboarding,
    UserProfile? user,
    bool clearUser = false,
    bool? rememberMe,
    bool? isSubmitting,
    bool? isHydrated,
  }) {
    return OnboardingState(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      user: clearUser ? null : (user ?? this.user),
      rememberMe: rememberMe ?? this.rememberMe,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isHydrated: isHydrated ?? this.isHydrated,
    );
  }

  @override
  List<Object?> get props => [
        hasCompletedOnboarding,
        user,
        rememberMe,
        isSubmitting,
        isHydrated,
      ];
}

class OnboardingController extends Notifier<OnboardingState> {
  static const _onboardingKey = 'groomgo_onboarding_done';
  static const _userNameKey = 'groomgo_user_name';
  static const _userEmailKey = 'groomgo_user_email';
  static const _userPhoneKey = 'groomgo_user_phone';
  static const _isGuestKey = 'groomgo_user_guest';

  @override
  OnboardingState build() => const OnboardingState();

  /// Loads persisted onboarding and user session state if available.
  Future<void> hydrate() async {
    if (state.isHydrated) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final done = prefs.getBool(_onboardingKey) ?? false;
      final savedEmail = prefs.getString(_userEmailKey);
      UserProfile? restoredUser;
      if (savedEmail != null && savedEmail.isNotEmpty) {
        restoredUser = UserProfile(
          name: prefs.getString(_userNameKey) ?? 'Member',
          email: savedEmail,
          phone: prefs.getString(_userPhoneKey) ?? '',
          isGuest: prefs.getBool(_isGuestKey) ?? false,
        );
      }
      state = state.copyWith(
        hasCompletedOnboarding: done,
        user: restoredUser,
        isHydrated: true,
      );
    } catch (_) {
      state = state.copyWith(isHydrated: true);
    }
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(hasCompletedOnboarding: true);
    await _persistOnboarding(true);
  }

  Future<void> resetOnboarding() async {
    state = state.copyWith(hasCompletedOnboarding: false, clearUser: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_onboardingKey);
      await prefs.remove(_userNameKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_userPhoneKey);
      await prefs.remove(_isGuestKey);
    } catch (_) {
      // Ignore storage failures in test/restricted environments.
    }
  }

  void setRememberMe(bool value) {
    state = state.copyWith(rememberMe: value);
  }

  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final cleanEmail = email.trim().toLowerCase();
    final derivedName = _nameFromEmail(cleanEmail);
    final profile = UserProfile(
      name: derivedName,
      email: cleanEmail,
      phone: '',
    );

    state = state.copyWith(
      user: profile,
      hasCompletedOnboarding: true,
      isSubmitting: false,
    );

    await _persistOnboarding(true);
    if (state.rememberMe) {
      await _persistUser(profile);
    }
    return profile;
  }

  Future<UserProfile> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final profile = UserProfile(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.replaceAll(RegExp(r'\D'), ''),
    );

    state = state.copyWith(
      user: profile,
      hasCompletedOnboarding: true,
      isSubmitting: false,
    );

    await _persistOnboarding(true);
    await _persistUser(profile);
    return profile;
  }

  Future<UserProfile> continueAsGuest() async {
    state = state.copyWith(
      user: UserProfile.guest,
      hasCompletedOnboarding: true,
    );
    await _persistOnboarding(true);
    return UserProfile.guest;
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String preferredArea,
  }) async {
    final current = state.user ?? UserProfile.guest;
    final updated = current.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.replaceAll(RegExp(r'\D'), ''),
      preferredArea: preferredArea.trim(),
      isGuest: false,
    );
    state = state.copyWith(user: updated);
    await _persistUser(updated);
  }

  Future<void> signOut() async {
    state = state.copyWith(clearUser: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userNameKey);
      await prefs.remove(_userEmailKey);
      await prefs.remove(_userPhoneKey);
      await prefs.remove(_isGuestKey);
    } catch (_) {
      // Ignore storage failures.
    }
  }

  Future<void> _persistOnboarding(bool done) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, done);
    } catch (_) {
      // Ignore storage failures.
    }
  }

  Future<void> _persistUser(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userNameKey, profile.name);
      await prefs.setString(_userEmailKey, profile.email);
      await prefs.setString(_userPhoneKey, profile.phone);
      await prefs.setBool(_isGuestKey, profile.isGuest);
    } catch (_) {
      // Ignore storage failures.
    }
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first;
    final parts = local
        .split(RegExp(r'[._\-]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1));
    final joined = parts.join(' ');
    return joined.isEmpty ? 'Member' : joined;
  }
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
