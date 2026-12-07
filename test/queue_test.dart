import 'package:flutter_test/flutter_test.dart';
import 'package:duri_clinic_queue/data/queue_store.dart';
import 'package:duri_clinic_queue/models/clinic.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<QueueStore> fresh() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    return QueueStore(await SharedPreferences.getInstance());
  }

  test('queue numbers climb per doctor and slots become taken', () async {
    final store = await fresh();
    final doctor = Doctor.seed.first;
    final first = await store.book(doctor, '10:00');
    final second = await store.book(doctor, '10:15');
    expect(first.queueNumber, 1);
    expect(second.queueNumber, 2);
    expect(store.isSlotTaken(doctor.id, '10:00'), isTrue);
    expect(store.isSlotTaken(doctor.id, '11:00'), isFalse);
    expect(store.waitingCount(doctor.id), 2);
  });

  test('queue numbers are per doctor', () async {
    final store = await fresh();
    await store.book(Doctor.seed[0], '10:00');
    final other = await store.book(Doctor.seed[1], '09:30');
    expect(other.queueNumber, 1);
  });

  test('now serving is the earliest slot today', () async {
    final store = await fresh();
    final doctor = Doctor.seed.first;
    await store.book(doctor, '11:00');
    await store.book(doctor, '10:00');
    expect(store.nowServing(doctor.id)!.slot, '10:00');
  });

  test('cancelling frees the slot', () async {
    final store = await fresh();
    final doctor = Doctor.seed.first;
    final booking = await store.book(doctor, '10:00');
    await store.cancel(booking.id);
    expect(store.isSlotTaken(doctor.id, '10:00'), isFalse);
    expect(store.bookings, isEmpty);
  });

  test('bookings survive a reload', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final store = QueueStore(prefs);
    await store.book(Doctor.seed.first, '10:30');
    final reloaded = QueueStore(prefs);
    expect(reloaded.bookings.length, 1);
    expect(reloaded.bookings.first.slot, '10:30');
  });

  test('json round trip keeps the queue number', () {
    final booking = Booking(
      id: 'b1',
      doctorId: 'd1',
      doctorName: 'د. منى عبد الرحمن',
      slot: '10:00',
      queueNumber: 4,
      day: '2026-12-07',
    );
    final back = Booking.decodeAll(Booking.encodeAll(<Booking>[booking])).single;
    expect(back.queueNumber, 4);
    expect(back.doctorName, booking.doctorName);
    expect(back.day, '2026-12-07');
  });

  test('initials drop the doctor title', () {
    expect(Doctor.seed.first.initials, 'ما');
  });
}
