import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram/resources/posts_methods.dart';
import 'package:instagram/utils/colors.dart';

class CommentBottomSheet extends StatefulWidget {
  final String postId;
  final String uid;
  final String username;
  final String profilePic;

  const CommentBottomSheet({
    super.key,
    required this.postId,
    required this.uid,
    required this.username,
    required this.profilePic,
  });

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  bool _isPosting = false;

  void postComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isPosting = true;
    });

    await PostsMethods().postComments(
      widget.postId,
      text,
      widget.uid,
      widget.profilePic,
      widget.username,
    );

    _commentController.clear();
    setState(() {
      _isPosting = false;
    });
  }

  @override
Widget build(BuildContext context) {
  return Container(
    height: MediaQuery.of(context).size.height * 0.85,
    decoration: const BoxDecoration(
      color: Color(0xFF121212),
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 10),

        // Live comments list
        Expanded(
          child: StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .doc(widget.postId)
                .collection('comments')
                .orderBy('datePublished', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final comments = snapshot.data!.docs;
              if (comments.isEmpty) {
                return const Center(
                  child: Text(
                    "No comments yet",
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: comments.length,
                itemBuilder: (_, i) {
                  final data = comments[i].data();
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(widget.profilePic),
                    ),
                    title: Text(
                      data['username'],
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      data['text'],
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: IconButton(
                      onPressed: () async {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: mobileBackGroundColor,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          builder: (context) {
                            return SizedBox(
                              height: 60,
                              width: 200,
                              child: ElevatedButton.icon(
                                label: const Text(
                                  'Delete',
                                  style: TextStyle(
                                      color: primaryColor, fontSize: 16),
                                ),
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: Colors.red, size: 26),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: mobileBackGroundColor,
                                ),
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await PostsMethods().deleteComments(
                                    postId: widget.postId,
                                    commentId: comments[i].id,
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                      icon: const Icon(Icons.delete,
                          size: 21, color: Colors.red),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // Fixed input field
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: NetworkImage(widget.profilePic),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                IconButton(
                  icon: _isPosting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        )
                      : const Icon(Icons.send, color: Colors.blue),
                  onPressed: _isPosting ? null : postComment,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

}
