import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:instagram/utils/colors.dart';

class UserProfilePage extends StatefulWidget {
  final String uid;

  const UserProfilePage({super.key, required this.uid});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Map<String, dynamic>? userData;
  List<String> postUrls = [];
  int postCount = 0;
  bool isFollowing = false;
  String currentUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    final snap = await FirebaseFirestore.instance.collection('users').doc(widget.uid).get();
    final data = snap.data() as Map<String, dynamic>;

    final postsSnap = await FirebaseFirestore.instance
        .collection('posts')
        .where('uid', isEqualTo: widget.uid)
        .get();

    setState(() {
      userData = data;
      postUrls = postsSnap.docs.map((e) => e['postUrl'] as String).toList();
      postCount = postsSnap.docs.length;
      isFollowing = data['followers'].contains(currentUid);
    });
  }

  Future<void> toggleFollow() async {
    final userRef = FirebaseFirestore.instance.collection('users');
    final doc = await userRef.doc(widget.uid).get();
    final data = doc.data() as Map<String, dynamic>;

    if (isFollowing) {
      // Unfollow
      await userRef.doc(widget.uid).update({
        'followers': FieldValue.arrayRemove([currentUid])
      });
      await userRef.doc(currentUid).update({
        'following': FieldValue.arrayRemove([widget.uid])
      });
    } else {
      // Follow
      await userRef.doc(widget.uid).update({
        'followers': FieldValue.arrayUnion([currentUid])
      });
      await userRef.doc(currentUid).update({
        'following': FieldValue.arrayUnion([widget.uid])
      });
    }

    setState(() {
      isFollowing = !isFollowing;
      userData!['followers'] = isFollowing
          ? [...userData!['followers'], currentUid]
          : (userData!['followers'] as List).where((id) => id != currentUid).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (userData == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 4)),
      );
    }

    return Scaffold(
      backgroundColor: mobileBackGroundColor,
      appBar: AppBar(
        backgroundColor: mobileBackGroundColor,
        title: Text(
          userData!['username'],
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          // Avatar + Stats
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey,
                  radius: 38,
                  backgroundImage: NetworkImage(userData!['photoUrl']),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn(postCount.toString(), 'Posts'),
                      _buildStatColumn(userData!['followers'].length.toString(), 'Followers'),
                      _buildStatColumn(userData!['following'].length.toString(), 'Following'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bio
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                userData!['bio'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Follow Button (hide if same user)
          if (widget.uid != currentUid)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: toggleFollow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFollowing ? Colors.grey[800] : Colors.blueAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  isFollowing ? "Unfollow" : "Follow",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),

          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Text('Posts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21)),
          ),
          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              itemCount: postUrls.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 5,
                mainAxisSpacing: 3,
                childAspectRatio: 0.6,
              ),
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    image: DecorationImage(
                      image: NetworkImage(postUrls[index]),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }
}
