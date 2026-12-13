import 'package:flutter/foundation.dart';

import '../../../core/json_read.dart';

/// Who signed in — what dummyjson's /auth/login returns besides the token
/// (the token itself never leaves ApiClient, R9).
@immutable
class Profile {
  const Profile({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.image,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json.read<num>('id').toInt(),
        username: json.read<String>('username'),
        email: json.read<String>('email'),
        firstName: json.read<String>('firstName'),
        lastName: json.read<String>('lastName'),
        image: json.read<String?>('image'),
      );

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'image': image,
      };

  Profile copyWith({String? firstName, String? lastName}) => Profile(
        id: id,
        username: username,
        email: email,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        image: image,
      );

  @override
  bool operator ==(Object other) =>
      other is Profile && other.id == id && other.username == username;

  @override
  int get hashCode => Object.hash(id, username);
}
