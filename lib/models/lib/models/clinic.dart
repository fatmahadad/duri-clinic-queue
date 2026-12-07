import 'dart:convert';

/// A doctor, the slots the clinic offers today, and how long a visit takes.
class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.avgMinutes,
    required this.slots,
  });

  final String id;
  final String name;
  final String specialty;
  final int avgMinutes;

  /// Slot labels as HH:mm, in order.
  final List<String> slots;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty && !p.contains('.'))
        .toList();
    if (parts.isEmpty) return '؟';
    final a = parts.first.substring(0, 1);
    final b = parts.length > 1 ? parts.last.substring(0, 1) : '';
    return a + b;
  }

  static const List<Doctor> seed = <Doctor>[
    Doctor(
      id: 'd1',
      name: 'د. منى عبد الرحمن',
      specialty: 'باطنة',
      avgMinutes: 15,
      slots: <String>['10:00', '10:15', '10:30', '11:00', '11:15', '11:30', '12:00'],
    ),
    Doctor(
      id: 'd2',
      name: 'د. كريم شوقي',
      specialty: 'أسنان',
      avgMinutes: 20,
      slots: <String>['09:30', '09:50', '10:10', '10:30', '11:10', '11:30'],
    ),
    Doctor(
      id: 'd3',
      name: 'د. هالة سمير',
      specialty: 'أطفال',
      avgMinutes: 12,
      slots: <String>['12:00', '12:12', '12:24', '12:36', '13:00', '13:12'],
    ),
  ];
}

/// One booked slot. The queue number is what the patient watches on screen.
class Booking {
  const Booking({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.slot,
    required this.queueNumber,
    required this.day,
  });

  final String id;
  final String doctorId;
  final String doctorName;
  final String slot;
  final int queueNumber;

  /// yyyy-mm-dd, so bookings from other days do not mix into today's queue.
  final String day;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'slot': slot,
        'queueNumber': queueNumber,
        'day': day,
      };

  static Booking fromJson(Map<String, dynamic> json) => Booking(
        id: json['id'] as String,
        doctorId: json['doctorId'] as String,
        doctorName: json['doctorName'] as String,
        slot: json['slot'] as String,
        queueNumber: (json['queueNumber'] as num).toInt(),
        day: json['day'] as String,
      );

  static String encodeAll(List<Booking> bookings) =>
      jsonEncode(bookings.map((b) => b.toJson()).toList());

  static List<Booking> decodeAll(String raw) {
    if (raw.trim().isEmpty) return <Booking>[];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
  }
}
