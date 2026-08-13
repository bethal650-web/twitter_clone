import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_sample_project/models/comment.dart';
import 'package:flutter_sample_project/models/post.dart';
import 'package:flutter_sample_project/models/user.dart';


class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // USER PROFILE
  Future<void> saveUserInfoInFirebase({required String name, required String email}) async {
    String uid = _auth.currentUser!.uid;
    String username = email.split('@')[0];

    UserProfile user = UserProfile(
      uid: uid,
      name: name,
      email: email,
      username: username,
      bio: '',
    );

    await _db.collection("users").doc(uid).set(user.toMap());
  }

  Future<UserProfile?> getUserFromFirebase(String uid) async {
    DocumentSnapshot doc = await _db.collection("users").doc(uid).get();
    if (doc.exists) {
      return UserProfile.fromDocument(doc);
    }
    return null;
  }

  Future<void> updateUserBioInFirebase(String bio) async {
    String uid = _auth.currentUser!.uid;
    await _db.collection("users").doc(uid).update({'bio': bio});
  }

  // POSTS
  Future<void> postMessageInFirebase(String message) async {
    String uid = _auth.currentUser!.uid;
    UserProfile? user = await getUserFromFirebase(uid);

    if (user != null) {
      Post newPost = Post(
        id: '',
        uid: uid,
        name: user.name,
        username: user.username,
        message: message,
        timestamp: Timestamp.now(),
        likeCount: 0,
        likedBy: [],
      );

      await _db.collection("posts").add(newPost.toMap());
    }
  }

  Future<List<Post>> getAllPostsFromFirebase() async {
    QuerySnapshot snapshot = await _db.collection("posts").orderBy('timestamp', descending: true).get();
    return snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();
  }

  Future<void> deletePostFromFirebase(String postId) async {
    await _db.collection("posts").doc(postId).delete();
  }

  // LIKES
  Future<void> toggleLikeInFirebase(Post post) async {
    String uid = _auth.currentUser!.uid;
    DocumentReference postRef = _db.collection("posts").doc(post.id);

    if (post.likedBy.contains(uid)) {
      await postRef.update({
        'likedBy': FieldValue.arrayRemove([uid]),
        'likeCount': FieldValue.increment(-1),
      });
    } else {
      await postRef.update({
        'likedBy': FieldValue.arrayUnion([uid]),
        'likeCount': FieldValue.increment(1),
      });
    }
  }

  // COMMENTS
  Future<void> addCommentInFirebase(String postId, String message) async {
    String uid = _auth.currentUser!.uid;
    UserProfile? user = await getUserFromFirebase(uid);

    if (user != null) {
      Comment newComment = Comment(
        id: '',
        postId: postId,
        uid: uid,
        name: user.name,
        username: user.username,
        message: message,
        timestamp: Timestamp.now(),
      );

      await _db.collection("comments").add(newComment.toMap());
    }
  }

  Future<List<Comment>> getCommentsFromFirebase(String postId) async {
    QuerySnapshot snapshot = await _db.collection("comments").where('postId', isEqualTo: postId).get();
    return snapshot.docs.map((doc) => Comment.fromDocument(doc)).toList();
  }

  Future<void> deleteCommentFromFirebase(String commentId) async {
    await _db.collection("comments").doc(commentId).delete();
  }

  // REPORT & BLOCK
  Future<void> reportUserInFirebase(String postId, String userId) async {
    String currentUid = _auth.currentUser!.uid;
    await _db.collection("reports").add({
      'reportedBy': currentUid,
      'messageId': postId,
      'messageOwnerId': userId,
      'timestamp': Timestamp.now(),
    });
  }

  Future<void> blockUserInFirebase(String userId) async {
    String currentUid = _auth.currentUser!.uid;
    await _db.collection("users").doc(currentUid).collection("blocked_users").doc(userId).set({});
  }

  Future<void> unblockUserInFirebase(String userId) async {
    String currentUid = _auth.currentUser!.uid;
    await _db.collection("users").doc(currentUid).collection("blocked_users").doc(userId).delete();
  }

  Future<List<String>> getBlockedUsersFromFirebase() async {
    String currentUid = _auth.currentUser!.uid;
    QuerySnapshot snapshot = await _db.collection("users").doc(currentUid).collection("blocked_users").get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  Future<void> deleteUserDataFromFirebase(String uid) async {
    WriteBatch batch = _db.batch();

    // Delete User Doc
    batch.delete(_db.collection("users").doc(uid));

    // Delete Posts
    QuerySnapshot userPosts = await _db.collection("posts").where('uid', isEqualTo: uid).get();
    for (var doc in userPosts.docs) {
      batch.delete(doc.reference);
    }

    // Delete Comments
    QuerySnapshot userComments = await _db.collection("comments").where('uid', isEqualTo: uid).get();
    for (var doc in userComments.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  // FOLLOW / UNFOLLOW
  Future<void> followUserInFirebase(String targetUid) async {
    String currentUid = _auth.currentUser!.uid;
    await _db.collection("users").doc(currentUid).collection("following").doc(targetUid).set({});
    await _db.collection("users").doc(targetUid).collection("followers").doc(currentUid).set({});
  }

  Future<void> unfollowUserInFirebase(String targetUid) async {
    String currentUid = _auth.currentUser!.uid;
    await _db.collection("users").doc(currentUid).collection("following").doc(targetUid).delete();
    await _db.collection("users").doc(targetUid).collection("followers").doc(currentUid).delete();
  }

  Future<List<String>> getFollowersFromFirebase(String uid) async {
    QuerySnapshot snapshot = await _db.collection("users").doc(uid).collection("followers").get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  Future<List<String>> getFollowingFromFirebase(String uid) async {
    QuerySnapshot snapshot = await _db.collection("users").doc(uid).collection("following").get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  // SEARCH
  Future<List<UserProfile>> searchUsersInFirebase(String searchTerm) async {
    QuerySnapshot snapshot = await _db.collection("users")
        .where('username', isGreaterThanOrEqualTo: searchTerm)
        .where('username', isLessThanOrEqualTo: '$searchTerm\zf8ff')
        .get();
    return snapshot.docs.map((doc) => UserProfile.fromDocument(doc)).toList();
  }
}