import 'package:equatable/equatable.dart';

/// Represents a user (post author or story owner).
class User extends Equatable {
  const User({
    required this.id,
    required this.username,
    required this.avatarUrl,
    this.displayName,
  });

  final String id;
  final String username;
  final String avatarUrl;
  final String? displayName;

  @override
  List<Object?> get props => [id, username, avatarUrl, displayName];
}
