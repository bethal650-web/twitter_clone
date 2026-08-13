import 'package:flutter/material.dart';
import 'package:flutter_sample_project/services/auth/database/database_provider.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/auth/auth_service.dart';
import '../components/my_post_tile.dart';
import '../components/my_input_alert_box.dart';
import 'follow_list_page.dart';

class ProfilePage extends StatefulWidget {
  final String uid;
  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile? _user;
  final _bioController = TextEditingController();
  final String _currentUid = AuthService().getCurrentUid();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    UserProfile? user = await Provider.of<DatabaseProvider>(context, listen: false).userProfile(widget.uid);
    setState(() {
      _user = user;
    });
    Provider.of<DatabaseProvider>(context, listen: false).loadUserFollowers(widget.uid);
    Provider.of<DatabaseProvider>(context, listen: false).loadUserFollowing(widget.uid);
  }

  void _editBio() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: _bioController,
        hintText: "Edit bio...",
        onPressedText: "Save",
        onPressed: () {
          Provider.of<DatabaseProvider>(context, listen: false).updateBio(_bioController.text);
          _loadUser();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dbProvider = Provider.of<DatabaseProvider>(context);
    final userPosts = dbProvider.allPosts.where((p) => p.uid == widget.uid).toList();
    bool isFollowing = dbProvider.isFollowing(widget.uid);

    return Scaffold(
      appBar: AppBar(title: Text(_user?.username ?? '')),
      body: _user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: Icon(Icons.person, size: 80, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(height: 10),
                Center(child: Text(_user!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
                Center(child: Text("@${_user!.username}", style: TextStyle(color: Theme.of(context).colorScheme.primary))),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => FollowListPage(uid: widget.uid)),
                      ),
                      child: Column(
                        children: [
                          Text('${dbProvider.getFollowerCount(widget.uid)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Text("Followers"),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text('${userPosts.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Text("Posts"),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => FollowListPage(uid: widget.uid)),
                      ),
                      child: Column(
                        children: [
                          Text('${dbProvider.getFollowingCount(widget.uid)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Text("Following"),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                if (widget.uid != _currentUid)
                  ElevatedButton(
                    onPressed: () {
                      if (isFollowing) {
                        dbProvider.unfollowUser(widget.uid);
                      } else {
                        dbProvider.followUser(widget.uid);
                      }
                    },
                    child: Text(isFollowing ? "Unfollow" : "Follow"),
                  ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Text("Bio", style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    if (widget.uid == _currentUid)
                      IconButton(icon: const Icon(Icons.settings), onPressed: _editBio),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_user!.bio.isEmpty ? "Empty bio..." : _user!.bio),
                ),
                const SizedBox(height: 20),
                const Text("Posts", style: TextStyle(fontWeight: FontWeight.bold)),
                ...userPosts.map((post) => MyPostTile(
                      post: post,
                      onUserTap: () {},
                      onPostTap: () {},
                    )),
              ],
            ),
    );
  }
}