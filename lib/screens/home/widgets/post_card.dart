import 'package:flutter/material.dart';
import 'package:instagram/providers/user_provider.dart'; // Import UserProvider
import 'package:instagram/resources/posts_methods.dart';
import 'package:instagram/screens/home/widgets/CommentBottomSheet.dart';
import 'package:instagram/screens/home/widgets/like_animaiton.dart';
import 'package:instagram/screens/search/search_user_profile.dart';
import 'package:instagram/utils/colors.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:share_plus/share_plus.dart';

// Define your custom cache manager
class CustomCacheManager {
  static CacheManager instance = CacheManager(
    Config(
      'customInstagramCache',
      stalePeriod: const Duration(
        days: 7,
      ), // Images are considered fresh for 7 days
      maxNrOfCacheObjects: 200,
    ),
  );
}

class PostCard extends StatefulWidget {
  final snap;
  const PostCard({super.key, required this.snap});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool isLikeAnimating = false;

  // Function to handle liking/unliking a post
  void likePost(String postId, String uid, List likes) async {
    await PostsMethods().likePost(postId, uid, likes);
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).getUser; // Get current user

    return Container(
      color: mobileBackGroundColor,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
      child: Column(
        children: [
          // top
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(widget.snap['profileImage']),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserProfilePage(uid: widget.snap['uid']),
                        ),
                      );
                    },
                    child: Text(
                      widget.snap['username'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    backgroundColor: Colors.grey[900],
                    builder:
                        (context) => Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ListTile(
                                leading: Icon(Icons.delete, color: Colors.red),
                                title: Text(
                                  'Delete Post',
                                  style: TextStyle(color: Colors.red),
                                ),
                                onTap: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder:
                                        (ctx) => AlertDialog(
                                          title: const Text(
                                            'Delete Post',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          content: const Text(
                                            'Are you sure you want to delete this post?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed:
                                                  () => Navigator.of(
                                                    ctx,
                                                  ).pop(false),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed:
                                                  () => Navigator.of(
                                                    ctx,
                                                  ).pop(true),
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                  );

                                  if (confirm == true) {
                                    await PostsMethods().deletePost(
                                      widget.snap['postId'],
                                    );
                                    if (mounted) {
                                      Navigator.pop(
                                        context,
                                      ); // Close bottom sheet
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Post deleted'),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                              const Divider(color: Colors.white24),
                              ListTile(
                                title: Center(
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                onTap: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                        ),
                  );
                },
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),

          // image
          GestureDetector(
            onDoubleTap: () {
              // Check if user is logged in before allowing like
              if (user != null) {
                likePost(widget.snap['postId'], user.uid, widget.snap['likes']);
                setState(() {
                  isLikeAnimating = true;
                });
              }
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.35,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: widget.snap['postUrl'],
                    placeholder:
                        (context, url) => const Center(
                          child: CircularProgressIndicator(strokeWidth: 4),
                        ),
                    errorWidget:
                        (context, url, error) => const Icon(Icons.error),
                    fit: BoxFit.cover,
                    useOldImageOnUrlChange: true,
                    cacheManager: CustomCacheManager.instance,
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: isLikeAnimating ? 1 : 0,
                  child: LikeAnimaiton(
                    isAnimating: isLikeAnimating,
                    duration: const Duration(milliseconds: 400),
                    onEnd: () {
                      setState(() {
                        isLikeAnimating = false;
                      });
                    },
                    smallLike: false,
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
                      size: 100,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // below image
          Row(
            children: [
              LikeAnimaiton(
                isAnimating:
                    user != null && widget.snap['likes'].contains(user.uid),
                smallLike: true,
                duration: const Duration(
                  milliseconds: 400,
                ), // Added duration for smallLike
                child: IconButton(
                  onPressed: () {
                    if (user != null) {
                      likePost(
                        widget.snap['postId'],
                        user.uid,
                        widget.snap['likes'],
                      );
                    }
                  },
                  icon: Icon(
                    user != null && widget.snap['likes'].contains(user.uid)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color:
                        user != null && widget.snap['likes'].contains(user.uid)
                            ? Colors.red
                            : Colors.white,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,

                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    isScrollControlled: true,
                    isDismissible: true,
                    enableDrag: true,
                    backgroundColor: Colors.grey[900],
                    builder:
                        (context) => Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom,
                          ),
                          child: SingleChildScrollView(
                            reverse: true,
                            child: SizedBox(
                              height: MediaQuery.of(context).size.height * 0.85,
                              child: CommentBottomSheet(
                                postId: widget.snap['postId'],
                                uid: widget.snap['uid'],
                                username: widget.snap['username'],
                                profilePic: widget.snap['profileImage'],
                              ),
                            ),
                          ),
                        ),
                  );
                },
                icon: const Icon(Icons.comment_outlined),
              ),
              IconButton(
                onPressed: () async {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: 'Check what I send\n${widget.snap['postUrl']}',
                      subject: 'Post by ${widget.snap['username']}',
                    ),
                  );
                },
                icon: const Icon(Icons.send),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.bookmark_border),
                  ),
                ),
              ),
            ],
          ),

          // description and number of comments
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.snap['likes'].length} likes',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 8),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: primaryColor),
                      children: [
                        TextSpan(
                          text: widget.snap['username'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: ' ${widget.snap['description']}'),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    DateFormat.yMMMd().format(
                      widget.snap['datePublished'].toDate(),
                    ),
                    style: const TextStyle(fontSize: 12, color: secondaryColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
