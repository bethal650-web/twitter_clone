import 'package:flutter/material.dart';
import 'package:flutter_sample_project/services/auth/database/database_provider.dart';
import 'package:provider/provider.dart';
import '../../models/post.dart';
import '../../services/auth/auth_service.dart';
import '../../helper/time_formatter.dart';

class MyPostTile extends StatelessWidget {
  final Post post;
  final void Function()? onUserTap;
  final void Function()? onPostTap;

  const MyPostTile({
    super.key,
    required this.post,
    required this.onUserTap,
    required this.onPostTap,
  });

  void _showOptions(BuildContext context, bool isOwnPost) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              if (isOwnPost)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Delete'),
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<DatabaseProvider>(
                      context,
                      listen: false,
                    ).deletePost(post.id);
                  },
                )
              else ...[
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: const Text('Report'),
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<DatabaseProvider>(
                      context,
                      listen: false,
                    ).reportUser(post.id, post.uid);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Reported successfully")),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.block),
                  title: const Text('Block User'),
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<DatabaseProvider>(
                      context,
                      listen: false,
                    ).blockUser(post.uid);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("User blocked")),
                    );
                  },
                ),
              ],
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isLiked = Provider.of<DatabaseProvider>(
      context,
    ).isPostLikedByCurrentUser(post.id);
    int likeCount = Provider.of<DatabaseProvider>(
      context,
    ).getLikeCount(post.id);
    String currentUid = AuthService().getCurrentUid();
    bool isOwnPost = post.uid == currentUid;

    return GestureDetector(
      onTap: onPostTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: onUserTap,
                  child: Row(
                    children: [
                      Icon(
                        Icons.person,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        post.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "@${post.username}",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  formatTimestamp(post.timestamp),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  onPressed: () => _showOptions(context, isOwnPost),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.message),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Provider.of<DatabaseProvider>(
                          context,
                          listen: false,
                        ).toggleLike(post),
                        child: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: isLiked
                              ? Colors.red
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (likeCount > 0) Text('$likeCount'),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.comment,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
