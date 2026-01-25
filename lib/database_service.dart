import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current User ID
  String? get currentUserId => _auth.currentUser?.uid;
  String? get currentUserEmail => _auth.currentUser?.email;

  // 1. STREAM: Listen to user's progress in real-time
  Stream<DocumentSnapshot> getUserProgressStream() {
    if (currentUserId == null) return const Stream.empty();
    
    return _db.collection('users').doc(currentUserId).snapshots();
  }

  // 2. INIT: Create user document if it doesn't exist (First time login)
  Future<void> initUserProgress() async {
    if (currentUserId == null) return;

    final userDoc = _db.collection('users').doc(currentUserId);
    final snapshot = await userDoc.get();

    if (!snapshot.exists) {
      // Create default data for new user
      await userDoc.set({
        'email': currentUserEmail,
        'totalMantras': 0,
        'totalMinutes': 0,
        'lastActive': FieldValue.serverTimestamp(),
        // Initialize weekly activity (Mon-Sun)
        'weeklyActivity': {
          'Mon': 0, 'Tue': 0, 'Wed': 0, 'Thu': 0, 'Fri': 0, 'Sat': 0, 'Sun': 0
        }
      });
    }
  }

  // 3. UPDATE: Call this function from your Counter/Chanting Screen
  Future<void> updateProgress({required int mantrasToAdd, required int minutesToAdd}) async {
    if (currentUserId == null) return;

    final userDoc = _db.collection('users').doc(currentUserId);
    
    // Get today's day abbreviation (e.g., "Mon")
    // Note: You'll need logic to map DateTime.weekday to string keys
    
    await userDoc.update({
      'totalMantras': FieldValue.increment(mantrasToAdd),
      'totalMinutes': FieldValue.increment(minutesToAdd),
      'lastActive': FieldValue.serverTimestamp(),
    });
  }
}