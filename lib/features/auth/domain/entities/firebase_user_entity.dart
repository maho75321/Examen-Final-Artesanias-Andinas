import 'package:equatable/equatable.dart';

enum LoginProvider {
  google,
  apple,
  email,
  anonymous,
}

class FirebaseUserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool emailVerified;
  final LoginProvider provider;
  final String idToken;

  const FirebaseUserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.emailVerified,
    required this.provider,
    required this.idToken,
  });

  bool get isAuthenticated =>
      uid.isNotEmpty && idToken.isNotEmpty;

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        photoUrl,
        emailVerified,
        provider,
        idToken,
      ];
}