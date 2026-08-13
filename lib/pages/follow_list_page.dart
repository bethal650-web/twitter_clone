import 'package:flutter/material.dart';

class FollowListPage extends StatelessWidget {
  final String uid;
  const FollowListPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          bottom: const TabBar(
            tabs: [
              Tab(text: "Followers"),
              Tab(text: "Following"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text("Followers List")),
            Center(child: Text("Following List")),
          ],
        ),
      ),
    );
  }
}