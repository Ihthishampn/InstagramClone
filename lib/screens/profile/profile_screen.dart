import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:instagram/screens/login/widgets/login_screen.dart';
import 'package:instagram/utils/colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;
  List<String> postUrls = [];
  List<String> descriptions = [];
  List<List<dynamic>> likes = [];
List<String> postIds = []; 
  @override
  void initState() {
    super.initState();
    fetchUserdata();
  }

  int postCount = 0;
  void fetchUserdata() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot snap =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

    setState(() {
      userData = snap.data() as Map<String, dynamic>;
    });

    final postsSnap =
        await FirebaseFirestore.instance
            .collection('posts')
            .where('uid', isEqualTo: user.uid)
            .get();

    // Clear lists before re-adding (optional, good practice)
    postUrls.clear();
    descriptions.clear();
    likes.clear();

    for (var doc in postsSnap.docs) {
      String postUrl = doc['postUrl'];
      String description = doc['description'];
      List<dynamic> likeList = doc['likes'];

      postUrls.add(postUrl);
      descriptions.add(description);
      likes.add(likeList);
      postIds.add(doc.id);
    }

    setState(() {
      postCount = postsSnap.docs.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (userData == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 4));
    }
    return Scaffold(
      backgroundColor: mobileBackGroundColor,
      appBar: AppBar(
        backgroundColor: mobileBackGroundColor,
        title: Text(
          userData!['username'],
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text("Settings"),
                      content: ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text("Logout"),
                        onTap: () {
                          Navigator.pop(context); // Close settings dialog
                          showDialog(
                            context: context,
                            builder:
                                (context) => AlertDialog(
                                  title: const Text("Confirm Logout"),
                                  content: const Text(
                                    "Are you sure you want to logout?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("Cancel"),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        Navigator.pop(
                                          context,
                                        ); // Close confirmation
                                        await FirebaseAuth.instance.signOut();

                                        if (mounted) {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => LoginScreen(),
                                            ),
                                          );
                                        }
                                      },
                                      child: const Text("Logout"),
                                    ),
                                  ],
                                ),
                          );
                        },
                      ),
                    ),
              );
            },
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView(
        children: [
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
                      _buildStatColumn(
                        userData!['followers'].length.toString(),
                        'Followers',
                      ),
                      _buildStatColumn(
                        userData!['following'].length.toString(),
                        'Following',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                userData!['bio'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(userData: userData!),
                  ),
                ).then((_) => fetchUserdata()); // Refresh after editing
              },

              style: ButtonStyle(
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              child: const Text(
                "Edit Profile",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Text(
              'My Posts',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
            ),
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
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                       builder: (_) => PostViewScreen(
  postUrl: postUrls[index],
  postId: postIds[index],
  likes: likes[index].length,
),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      image: DecorationImage(
                        image: NetworkImage(postUrls[index]),
                        fit: BoxFit.cover,
                      ),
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

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _usernameController.text = widget.userData['username'];
    _bioController.text = widget.userData['bio'];
  }

  void updateProfile() async {
    setState(() => isLoading = true);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .update({
          'username': _usernameController.text.trim(),
          'bio': _bioController.text.trim(),
        });

    setState(() => isLoading = false);
    if (mounted) Navigator.pop(context); // Go back after save
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Profile",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: updateProfile,
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _usernameController,
                      decoration: const InputDecoration(labelText: "Username"),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _bioController,
                      decoration: const InputDecoration(labelText: "Bio"),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
    );
  }
}
class PostViewScreen extends StatefulWidget {
  final String postUrl;
  final String postId;
  final int likes;

  const PostViewScreen({
    super.key,
    required this.postUrl,
    required this.postId,
    required this.likes,
  });

  @override
  State<PostViewScreen> createState() => _PostViewScreenState();
}

class _PostViewScreenState extends State<PostViewScreen> {
  int commentCount = 0;

  @override
  void initState() {
    super.initState();
    fetchCommentCount();
  }

  Future<void> fetchCommentCount() async {
    final snap = await FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('comments')
        .get();

    setState(() {
      commentCount = snap.docs.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Post',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Hero(
              tag: widget.postUrl,
              child: Image.network(
                widget.postUrl,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          
          Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  child: Row(
    children: [
      Icon(Icons.favorite_border, color: Colors.white),
      const SizedBox(width: 4),
      Text(
        '${widget.likes}',
        style: const TextStyle(color: Colors.white),
      ),
      const SizedBox(width: 16),
      Icon(Icons.comment_outlined, color: Colors.white),
      const SizedBox(width: 4),
      Text(
        '$commentCount',
        style: const TextStyle(color: Colors.white),
      ),
    ],
  ),
),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

}
