import 'package:flutter/material.dart';
import 'package:flutter_sample_project/services/auth/database/database_provider.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../components/my_post_tile.dart';
import '../components/my_input_alert_box.dart';

class PostPage extends StatefulWidget {
  final Post post;
  const PostPage({super.key, required this.post});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<DatabaseProvider>(context, listen: false).loadComments(widget.post.id);
  }

  void _addComment() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: _commentController,
        hintText: "Type a comment...",
        onPressedText: "Comment",
        onPressed: () {
          if (_commentController.text.isNotEmpty) {
            Provider.of<DatabaseProvider>(context, listen: false).addComment(widget.post.id, _commentController.text);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comments = Provider.of<DatabaseProvider>(context).getComments(widget.post.id);

    return Scaffold(
      appBar: AppBar(title: const Text("Post")),
      body: ListView(
        children: [
          MyPostTile(
            post: widget.post,
            onUserTap: () {},
            onPostTap: () {},
          ),
          IconButton(onPressed: _addComment, icon: const Icon(Icons.comment_bank)),
          const Divider(),
          if (comments.isEmpty)
            const Center(child: Text("No comments yet..."))
          else
            ...comments.map((comment) => ListTile(
                  title: Text(comment.message),
                  subtitle: Text("@${comment.username}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => Provider.of<DatabaseProvider>(context, listen: false)
                        .deleteComment(comment.id, widget.post.id),
                  ),
                )),
        ],
      ),
    );
  }
}