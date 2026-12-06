import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/health_entry.dart';

class CloudSyncService {
  final _db = FirebaseFirestore.instance;
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Future<void> syncEntry(HealthEntry entry) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('health_entries').add({
      'type': entry.type, 'title': entry.title, 'amount': entry.amount,
      'unit': entry.unit, 'createdAt': Timestamp.fromDate(entry.createdAt),
    });
  }
  Future<List<Map<String, dynamic>>> fetchEntries() async {
    final uid = _uid;
    if (uid == null) return [];
    final snapshot = await _db.collection('users').doc(uid).collection('health_entries').orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((d) => d.data()).toList();
  }
  Future<void> syncBooking({required String consultant, required DateTime date, required String note}) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('bookings').add({
      'consultant': consultant, 'date': Timestamp.fromDate(date), 'note': note,
      'status': 'Menunggu', 'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveProfilePhoto(String? base64Photo) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final docRef = _db.collection('users').doc(user.uid);
    final snap = await docRef.get();
    final value = base64Photo ?? '';
    if (snap.exists) {
      await docRef.update({'photoBase64': value});
    } else {
      final name = (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : 'Pengguna SehatKu';
      final email = (user.email?.trim().isNotEmpty ?? false)
          ? user.email!.trim()
          : 'user@sehatku.app';
      await docRef.set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'photoBase64': value,
      });
    }
  }

  Future<String?> fetchProfilePhoto() async {
    final uid = _uid;
    if (uid == null) return null;
    final snap = await _db.collection('users').doc(uid).get();
    final val = snap.data()?['photoBase64'] as String?;
    return (val == null || val.isEmpty) ? null : val;
  }
}
