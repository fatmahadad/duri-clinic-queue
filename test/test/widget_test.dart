import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:duri_clinic_queue/data/queue_store.dart';
import 'package:duri_clinic_queue/main.dart';
import 'package:duri_clinic_queue/models/clinic.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<QueueStore> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final store = QueueStore(await SharedPreferences.getInstance());
  await tester.pumpWidget(DuriApp(store: store));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('lists the doctors with the queue state', (tester) async {
    await pumpApp(tester);
    expect(find.text('دوري'), findsOneWidget);
    expect(find.text('د. منى عبد الرحمن'), findsOneWidget);
    expect(find.text('د. كريم شوقي'), findsOneWidget);
    expect(find.text('د. هالة سمير'), findsOneWidget);
    expect(find.text('0 في الانتظار'), findsNWidgets(3));
  });

  testWidgets('booking a slot shows the queue number and lands in bookings', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.text('د. منى عبد الرحمن'));
    await tester.pumpAndSettle();
    expect(find.text('المواعيد المتاحة النهاردة'), findsOneWidget);

    await tester.tap(find.text('10:00'));
    await tester.pumpAndSettle();
    expect(find.text('تم الحجز'), findsOneWidget);
    expect(find.textContaining('دورك رقم 1'), findsOneWidget);
    await tester.tap(find.text('تمام'));
    await tester.pumpAndSettle();

    expect(store.bookings.length, 1);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حجوزاتي'));
    await tester.pumpAndSettle();
    expect(find.textContaining('دور رقم 1'), findsOneWidget);
  });

  testWidgets('a booked slot is disabled', (tester) async {
    final store = await pumpApp(tester);
    await store.book(Doctor.seed.first, '10:00');
    await tester.pumpAndSettle();
    await tester.tap(find.text('د. منى عبد الرحمن'));
    await tester.pumpAndSettle();
    final chip = tester.widget<ActionChip>(
      find.ancestor(of: find.text('10:00'), matching: find.byType(ActionChip)),
    );
    expect(chip.onPressed, isNull);
  });

  testWidgets('cancelling from bookings empties the list', (tester) async {
    final store = await pumpApp(tester);
    await store.book(Doctor.seed.first, '10:00');
    await tester.pumpAndSettle();
    await tester.tap(find.text('حجوزاتي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'إلغاء الدور'));
    await tester.pumpAndSettle();
    expect(store.bookings, isEmpty);
    expect(find.text('مفيش حجوزات'), findsOneWidget);
  });
}
