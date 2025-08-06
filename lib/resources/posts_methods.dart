import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram/models/postModels.dart';
import 'package:instagram/resources/Cloudinary_Storage_Methods.dart';
import 'package:uuid/uuid.dart';

class PostsMethods {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  Future<String> uplodPost(
    String decription,
    Uint8List file,
    String uid,
    String username,
    String profImg,
  ) async {
    String res = ' some error occured';

    try {
      String photoUrl = await CloudinaryStorageMethods().uplodImageToStorage(
        'posts',
        file,
        true,
      );
      String postId = const Uuid().v1();
      // for uniq post id for all post we use uuid so firebase will take care that
      Postmodels post = Postmodels(
        description: decription,
        uid: uid,
        username: username,
        postId: postId,
        datePublished: DateTime.now(),
        postUrl: photoUrl,
        profileImage: profImg,
        likes: [],
      );

      // store to firebase collection
      _firebaseFirestore.collection('posts').doc(postId).set(post.toJson());
      res = 'success';
    } catch (e) {
      res = e.toString();
    }
    return res;
  }

  // New method for liking/unliking a post
  Future<void> likePost(String postId, String uid, List likes) async {
    try {
      if (likes.contains(uid)) {
        // If the user already liked, remove their UID from the likes array
        await _firebaseFirestore.collection('posts').doc(postId).update({
          'likes': FieldValue.arrayRemove([uid]),
        });
      } else {
        // If the user hasn't liked, add their UID to the likes array
        await _firebaseFirestore.collection('posts').doc(postId).update({
          'likes': FieldValue.arrayUnion([uid]),
        });
      }
    } catch (e) {
      print(e.toString()); // For debugging
    }
  }

  /// delete the pose
  Future<void> deletePost(String PostId) async {
    try {
      await _firebaseFirestore.collection('posts').doc(PostId).delete();
    } catch (e) {
      print('Error deleting post: $e');
    }
  }
  // delete commments

  Future<void> deleteComments({
    required String postId,
    required String commentId,
  }) async {
    await FirebaseFirestore.instance
        .collection('posts')
        .doc(postId)
        .collection('comments')
        .doc(commentId)
        .delete();
  }

  // comments
  Future<String> postComments(
    String postId,
    String text,
    String uid,
    String profilePic,
    String username,
  ) async {
    String res = 'Some error occurred';

    try {
      if (text.isNotEmpty) {
        String commentId = const Uuid().v1();

        await _firebaseFirestore
            .collection('posts')
            .doc(postId)
            .collection('comments')
            .doc(commentId)
            .set({
              'profilePic': profilePic,
              'username': username,
              'text': text,
              'uid': uid,
              'postId': postId,
              'datePublished': DateTime.now(),
            });

        res = 'success';
      }
    } catch (e) {
      print('Error posting comment: $e');
    }

    return res;
  }
}
