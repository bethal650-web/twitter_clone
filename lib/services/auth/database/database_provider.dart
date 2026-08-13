import 'package:flutter/material.dart';
import 'package:flutter_sample_project/models/comment.dart';
import 'package:flutter_sample_project/models/post.dart';
import 'package:flutter_sample_project/models/user.dart';
import 'package:flutter_sample_project/services/auth/auth_service.dart';
import 'database_service.dart';


class DatabaseProvider extends ChangeNotifier {
  final _db = DatabaseService();
  final _auth = AuthService();

  // Profile
  Future<UserProfile?> userProfile(String uid) => _db.getUserFromFirebase(uid);
  Future<void> updateBio(String bio) async {
    await _db.updateUserBioInFirebase(bio);
    notifyListeners();
  }

  // Posts
  List<Post> _allPosts = [];
  List<Post> _followingPosts = [];
  List<Post> get allPosts => _allPosts;
  List<Post> get followingPosts => _followingPosts;

  Future<void> loadAllPosts() async {
    _allPosts = await _db.getAllPostsFromFirebase();
    List<String> blockedUserIds = await _db.getBlockedUsersFromFirebase();
    _allPosts = _allPosts.where((post) => !blockedUserIds.contains(post.uid)).toList();
    initializeLikeMap();
    filterFollowingPosts();
    notifyListeners();
  }

  void filterFollowingPosts() async {
    String currentUid = _auth.getCurrentUid();
    List<String> followingUids = await _db.getFollowingFromFirebase(currentUid);
    _followingPosts = _allPosts.where((post) => followingUids.contains(post.uid)).toList();
    notifyListeners();
  }

  Future<void> postMessage(String message) async {
    await _db.postMessageInFirebase(message);
    await loadAllPosts();
  }

  Future<void> deletePost(String postId) async {
    await _db.deletePostFromFirebase(postId);
    await loadAllPosts();
  }

  // Likes Local Map
  Map<String, int> _likeCounts = {};
  List<String> _likedPosts = [];

  bool isPostLikedByCurrentUser(String postId) => _likedPosts.contains(postId);
  int getLikeCount(String postId) => _likeCounts[postId] ?? 0;

  void initializeLikeMap() {
    String currentUid = _auth.getCurrentUid();
    _likeCounts.clear();
    _likedPosts.clear();

    for (var post in _allPosts) {
      _likeCounts[post.id] = post.likeCount;
      if (post.likedBy.contains(currentUid)) {
        _likedPosts.add(post.id);
      }
    }
  }

  Future<void> toggleLike(Post post) async {
    String postId = post.id;
    bool isLiked = _likedPosts.contains(postId);

    if (isLiked) {
      _likedPosts.remove(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 1) - 1;
    } else {
      _likedPosts.add(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) + 1;
    }
    notifyListeners();

    try {
      await _db.toggleLikeInFirebase(post);
    } catch (e) {
      if (isLiked) {
        _likedPosts.add(postId);
        _likeCounts[postId] = (_likeCounts[postId] ?? 0) + 1;
      } else {
        _likedPosts.remove(postId);
        _likeCounts[postId] = (_likeCounts[postId] ?? 1) - 1;
      }
      notifyListeners();
    }
  }

  // Comments
  Map<String, List<Comment>> _comments = {};
  List<Comment> getComments(String postId) => _comments[postId] ?? [];

  Future<void> loadComments(String postId) async {
    List<Comment> comments = await _db.getCommentsFromFirebase(postId);
    _comments[postId] = comments;
    notifyListeners();
  }

  Future<void> addComment(String postId, String message) async {
    await _db.addCommentInFirebase(postId, message);
    await loadComments(postId);
  }

  Future<void> deleteComment(String commentId, String postId) async {
    await _db.deleteCommentFromFirebase(commentId);
    await loadComments(postId);
  }

  // Block & Report
  List<UserProfile> _blockedUsers = [];
  List<UserProfile> get blockedUsers => _blockedUsers;

  Future<void> loadBlockedUsers() async {
    List<String> blockedUids = await _db.getBlockedUsersFromFirebase();
    _blockedUsers = [];
    for (String uid in blockedUids) {
      UserProfile? user = await _db.getUserFromFirebase(uid);
      if (user != null) _blockedUsers.add(user);
    }
    notifyListeners();
  }

  Future<void> reportUser(String postId, String userId) async {
    await _db.reportUserInFirebase(postId, userId);
  }

  Future<void> blockUser(String userId) async {
    await _db.blockUserInFirebase(userId);
    await loadAllPosts();
    await loadBlockedUsers();
  }

  Future<void> unblockUser(String userId) async {
    await _db.unblockUserInFirebase(userId);
    await loadAllPosts();
    await loadBlockedUsers();
  }

  // Follow & Unfollow
  Map<String, List<String>> _followers = {};
  Map<String, List<String>> _following = {};

  int getFollowerCount(String uid) => _followers[uid]?.length ?? 0;
  int getFollowingCount(String uid) => _following[uid]?.length ?? 0;

  bool isFollowing(String uid) {
    String currentUid = _auth.getCurrentUid();
    return _followers[uid]?.contains(currentUid) ?? false;
  }

  Future<void> loadUserFollowers(String uid) async {
    List<String> followers = await _db.getFollowersFromFirebase(uid);
    _followers[uid] = followers;
    notifyListeners();
  }

  Future<void> loadUserFollowing(String uid) async {
    List<String> following = await _db.getFollowingFromFirebase(uid);
    _following[uid] = following;
    notifyListeners();
  }

  Future<void> followUser(String targetUid) async {
    String currentUid = _auth.getCurrentUid();
    _followers[targetUid] ??= [];
    _followers[targetUid]!.add(currentUid);
    notifyListeners();

    await _db.followUserInFirebase(targetUid);
    await loadUserFollowers(targetUid);
    await loadUserFollowing(currentUid);
  }

  Future<void> unfollowUser(String targetUid) async {
    String currentUid = _auth.getCurrentUid();
    _followers[targetUid]?.remove(currentUid);
    notifyListeners();

    await _db.unfollowUserInFirebase(targetUid);
    await loadUserFollowers(targetUid);
    await loadUserFollowing(currentUid);
  }

  // Search
  List<UserProfile> _searchResults = [];
  List<UserProfile> get searchResults => _searchResults;

  Future<void> searchUsers(String searchTerm) async {
    _searchResults = await _db.searchUsersInFirebase(searchTerm);
    notifyListeners();
  }
}