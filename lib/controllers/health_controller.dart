import 'package:get/get.dart';
import '../models/health_entry.dart';
import '../services/cloud_sync_service.dart';
import '../services/exercise_api_service.dart';
import '../services/local_database_service.dart';
import '../services/notification_service.dart';

class HealthController extends GetxController {
  final entries = <HealthEntry>[].obs;
  final bookings = <Map<String, Object?>>[].obs;
  final exercises = <Map<String, dynamic>>[].obs;
  final waterTarget = 2000.obs;
  final workoutTarget = 30.obs;
  final apiLoading = false.obs;
  final apiError = ''.obs;
  final _local = LocalDatabaseService.instance;
  final _cloud = CloudSyncService();

  @override
  void onInit() { super.onInit(); refreshAll(); }
  Future<void> refreshAll() async {
    await _local.adoptLegacyData();
    entries.assignAll(await _local.getEntries());
    bookings.assignAll(await _local.getBookings());
    final goals = await _local.getGoals();
    waterTarget.value = goals['water_target'] as int;
    workoutTarget.value = goals['workout_target'] as int;
  }
  int get waterToday => entries.where((e) => e.type == 'water' && _sameDay(e.createdAt, DateTime.now())).fold(0, (s, e) => s + e.amount.round());
  int get workoutToday => entries.where((e) => e.type == 'workout' && _sameDay(e.createdAt, DateTime.now())).fold(0, (s, e) => s + e.amount.round());
  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> addWater(int ml) async => addEntry(type: 'water', title: 'Air minum', amount: ml.toDouble(), unit: 'ml');
  Future<void> addWorkout(String title, int minutes) async => addEntry(type: 'workout', title: title, amount: minutes.toDouble(), unit: 'menit');
  Future<void> addEntry({required String type, required String title, required double amount, required String unit}) async {
    final entry = HealthEntry(type: type, title: title, amount: amount, unit: unit, createdAt: DateTime.now());
    await _local.addEntry(entry);
    try { await _cloud.syncEntry(entry); } catch (_) { /* Data tetap tersimpan lokal saat offline. */ }
    await refreshAll();
    await NotificationService.instance.showReminder(id: DateTime.now().millisecondsSinceEpoch % 100000, title: 'SehatKu tersimpan', body: '$title berhasil dicatat.');
  }
  Future<void> deleteEntry(int id) async {
    await _local.deleteEntry(id);
    await refreshAll();
  }
  Future<void> updateEntry(HealthEntry entry) async {
    await _local.updateEntry(entry);
    await refreshAll();
  }

  Future<void> saveGoals(int water, int workout) async {
    await _local.updateGoals(water: water, workout: workout);
    await refreshAll();
  }
  Future<void> addBooking(String consultant, DateTime date, String note) async {
    await _local.addBooking(consultant: consultant, date: date.toIso8601String(), note: note);
    try { await _cloud.syncBooking(consultant: consultant, date: date, note: note); } catch (_) {}
    await refreshAll();
  }
  Future<void> updateBookingNote(int id, String note) async {
    await _local.updateBookingNote(id, note);
    await refreshAll();
  }
  Future<void> deleteBooking(int id) async {
    await _local.deleteBooking(id);
    await refreshAll();
  }
  Future<void> loadExercises() async {
    apiLoading.value = true; apiError.value = '';
    try { exercises.assignAll(await ExerciseApiService().getExercises()); }
    catch (e) { apiError.value = e.toString(); }
    finally { apiLoading.value = false; }
  }
}
