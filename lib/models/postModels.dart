// models/Postmodels.dart
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:instagram/resources/posts_methods.dart'; // This import is not needed here

class Postmodels {
  final String description;
  final String uid;
  final String username;
  final String postId;
  final dynamic datePublished; // Keep dynamic for Firebase Timestamp
  final String postUrl;
  final String profileImage;
  final List likes;

  const Postmodels({
    required this.description,
    required this.uid,
    required this.username,
    required this.postId,
    required this.datePublished,
    required this.postUrl,
    required this.profileImage,
    required this.likes,
  });

  // to
  Map<String, dynamic> toJson() => {
        'description': description,
        'uid': uid,
        'username': username,
        'postId': postId,
        'datePublished': datePublished,
        'postUrl': postUrl,
        'profileImage': profileImage,
        'likes': likes,
      };

  // from
  static Postmodels fromSnap(DocumentSnapshot snap) {
    // It's good practice to check if the document actually exists
    // before attempting to cast its data.
    if (!snap.exists || snap.data() == null) {
      // You might want to return a default Postmodels or throw an error
      // depending on how you want to handle non-existent post documents.
      // For now, let's return a default with empty/placeholder values.
      return Postmodels(
        description: '',
        uid: '',
        username: 'Deleted User', // Placeholder for missing user
        postId: snap.id, // Use the document ID even if data is null
        datePublished: Timestamp.now(), // Default timestamp
        postUrl: '', // Default empty URL
        profileImage: '', // Default empty URL
        likes: [],
      );
    }

    var snapshot = snap.data() as Map<String, dynamic>;
    return Postmodels(
      description: snapshot['description'] ?? '',
      uid: snapshot['uid'] ?? '',
      username: snapshot['username'] ?? 'Unknown User', // Fallback for username
      postId: snapshot['postId'] ?? snap.id, // Use doc ID if postId field is missing
      datePublished: snapshot['datePublished'] ?? Timestamp.now(), // Fallback timestamp
      postUrl: snapshot['postUrl'] ?? '', // Fallback for post URL
      profileImage: snapshot['profileImage'] ?? '', // Fallback for profile image
      likes: snapshot['likes'] ?? [],
    );
  }
}