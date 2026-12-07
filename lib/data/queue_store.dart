import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/clinic.dart';

/// Holds today's bookings. Slots already taken today are unavailable, and a new
/// booking takes the next queue number for that doctor.
class QueueStore extends ChangeNotifier {
  QueueStore(this._prefs) {
    _load();
  }

  static const String key = 'duri.bookings.v1';

  final SharedPreferences _prefs;
  final List<Booking> _bookings = <Booking>[];

  List<Booking> get bookings => List<Booking>.unmodifiable(_bookings);

  String _today() => Booking.dayKey(DateTime.now());

  List<Booking> todayBookings() =>
      _bookings.where((b) => b.day == _today()).toList()
        ..sort((a, b) => a.slot.compareTo(b.slot));

  List<Booking> bookingsFor(String doctorId) =>
      todayBookings().where((b) => b.doctorId == doctorId).toList();

  bool isSlotTaken(String doctorId, String slot) => bookingsFor(doctorId)
      .any((b) => b.slot == slot);

  /// The patient currently being seen: the earliest slot today.
  Booking? nowServing(String doctorId) {
    final list = bookingsFor(doctorId);
    return list.isEmpty ? null : list.first;
  }

  int waitingCount(String doctorId) => bookingsFor(doctorId).length;

  void _load() {
    final raw = _prefs.getString(key);
    if (raw == null) return;
    try {
      _bookings
        ..clear()
        ..addAll(Booking.decodeAll(raw));
    } on FormatException {
      _bookings.clear();
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(key, Booking.encodeAll(_bookings));
  }

  Future<Booking> book(Doctor doctor, String slot) async {
    final number = bookingsFor(doctor.id).length + 1;
    final booking = Booking(
      id: 'b-${DateTime.now().microsecondsSinceEpoch}',
      doctorId: doctor.id,
      doctorName: doctor.name,
      slot: slot,
      queueNumber: number,
      day: _today(),
    );
    _bookings.add(booking);
    notifyListeners();
    await _persist();
    return booking;
  }

  Future<void> cancel(String bookingId) async {
    _bookings.removeWhere((b) => b.id == bookingId);
    notifyListeners();
    await _persist();
  }

  Future<void> clearAll() async {
    _bookings.clear();
    notifyListeners();
    await _persist();
  }
}
