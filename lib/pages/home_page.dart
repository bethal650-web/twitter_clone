import 'package:flutter/material.dart';
import 'package:flutter_sample_project/services/auth/database/database_provider.dart';
import 'package:provider/provider.dart';
import '../components/my_drawer.dart';
import '../components/my_post_tile.dart';
import '../components/my_input_alert_box.dart';
import 'profile_page.dart';
import 'post_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _postController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<DatabaseProvider>(context, listen: false).loadAllPosts();
  }

  void _openPostMessageBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: _postController,
        hintText: "What's on your mind?",
        onPressedText: "Post",
        onPressed: () {
          if (_postController.text.isNotEmpty) {
            Provider.of<DatabaseProvider>(context, listen: false).postMessage(_postController.text);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        drawer: MyDrawer(),
        appBar: AppBar(
          title: const Text("W I T T E R"),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: "For you"),
              Tab(text: "Following"),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openPostMessageBox,
          child: const Icon(Icons.add),
        ),
        body: TabBarView(
          children: [
            _buildPostList(Provider.of<DatabaseProvider>(context).allPosts),
            _buildPostList(Provider.of<DatabaseProvider>(context).followingPosts),
          ],
        ),
      ),
    );
  }

  Widget _buildPostList(List posts) {
    if (posts.isEmpty) {
      return const Center(child: Text("No posts found..."));
    }
    return ListView.builder(
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return MyPostTile(
          post: post,
          onUserTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ProfilePage(uid: post.uid)),
          ),
          onPostTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PostPage(post: post)),
          ),
        );
      },
    );
  }
}