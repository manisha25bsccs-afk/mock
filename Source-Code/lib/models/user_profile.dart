import 'package:equatable/equatable.dart';

/// Local user profile created during login, registration, or guest entry.
class UserProfile extends Equatable {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    this.preferredArea = 'Indiranagar',
    this.isGuest = false,
  });

  final String name;
  final String email;
  final String phone;
  final String preferredArea;
  final bool isGuest;

  static const UserProfile guest = UserProfile(
    name: 'Guest',
    email: 'guest@groomgo.app',
    phone: '',
    isGuest: true,
  );

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? preferredArea,
    bool? isGuest,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      preferredArea: preferredArea ?? this.preferredArea,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  @override
  List<Object?> get props => [name, email, phone, preferredArea, isGuest];
}
