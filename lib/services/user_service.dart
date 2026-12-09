import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/auth/domain/user_profile_model.dart';

class UserService {
  final FirebaseFirestore _firestore;

  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  /// Creates a UserProfile document if it doesn't already exist in Firestore.
  /// Returns the current/newly created UserProfile.
  Future<UserProfile> createOrGetUser(User firebaseUser) async {
    final docRef = _usersRef.doc(firebaseUser.uid);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists && docSnapshot.data() != null) {
      return UserProfile.fromMap(docSnapshot.data()!, docSnapshot.id);
    }

    final newProfile = UserProfile(
      uid: firebaseUser.uid,
      displayName: firebaseUser.displayName ?? 'Pengguna Veria',
      email: firebaseUser.email ?? '',
      photoUrl: firebaseUser.photoURL,
      role: UserRole.buyer,
      createdAt: DateTime.now(),
    );

    await docRef.set(newProfile.toMap());
    return newProfile;
  }

  /// Fetches a UserProfile by UID.
  Future<UserProfile?> getUserProfile(String uid) async {
    final docSnapshot = await _usersRef.doc(uid).get();
    if (!docSnapshot.exists || docSnapshot.data() == null) {
      return null;
    }
    return UserProfile.fromMap(docSnapshot.data()!, docSnapshot.id);
  }

  /// Streams real-time updates for a UserProfile by UID.
  Stream<UserProfile?> userProfileStream(String uid) {
    return _usersRef.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return UserProfile.fromMap(snapshot.data()!, snapshot.id);
    });
  }

  /// Updates user role in Firestore (used for prototype role toggle).
  Future<void> updateUserRole(String uid, UserRole role) async {
    await _usersRef.doc(uid).update({'role': role.toMap()});
  }
}
