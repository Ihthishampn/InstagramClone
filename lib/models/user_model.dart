import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String email;
  final String uid;
  final String photoUrl;
  final String username;
  final String bio;
  final List followers;
  final List following;

  const UserModel({
    required this.email,
    required this.uid,
    required this.photoUrl,
    required this.username,
    required this.bio,
    required this.followers,
    required this.following,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'uid': uid,
    'photoUrl': photoUrl,
    'email': email,
    'bio': bio,
    'followers': followers,
    'following': following,
  };

  static UserModel fromSnap(DocumentSnapshot snap) {
    // Check if the document data is null
    if (!snap.exists || snap.data() == null) {
 
      return const UserModel(
        email: '',
        uid: '',
        photoUrl: '',
        username: 'Unknown User',
        bio: '',
        followers: [],
        following: [],
      );
    }

    // Safely cast the data to Map<String, dynamic>
    var snapshot = snap.data() as Map<String, dynamic>;

    return UserModel(
      email: snapshot['email'] ?? '', // Use null-aware operator for safety
      uid: snapshot['uid'] ?? '',
      photoUrl: snapshot['photoUrl'] ?? '',
      username: snapshot['username'] ?? '',
      bio: snapshot['bio'] ?? '',
      followers: snapshot['followers'] ?? [],
      following: snapshot['following'] ?? [],
    );
  }
}