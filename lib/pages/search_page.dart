import 'package:flutter/material.dart';
import 'package:flutter_sample_project/services/auth/database/database_provider.dart';
import 'package:provider/provider.dart';
import 'profile_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final searchResults = Provider.of<DatabaseProvider>(context).searchResults;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: const InputDecoration(hintText: "Search users..."),
          onChanged: (val) {
            if (val.isNotEmpty) {
              Provider.of<DatabaseProvider>(context, listen: false).searchUsers(val);
            }
          },
        ),
      ),
      body: searchResults.isEmpty
          ? const Center(child: Text("No users found"))
          : ListView.builder(
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                final user = searchResults[index];
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text("@${user.username}"),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfilePage(uid: user.uid)),
                  ),
                );
              },
            ),
    );
  }
}