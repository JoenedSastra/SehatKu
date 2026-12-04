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
}
