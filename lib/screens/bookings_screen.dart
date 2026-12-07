import 'package:flutter/material.dart';

import '../data/queue_store.dart';
import '../models/clinic.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key, required this.store});

  final QueueStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookings = store.todayBookings();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          Text('حجوزاتي', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            'النهاردة · ${Booking.dayKey(DateTime.now())}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          if (bookings.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Column(
                children: <Widget>[
                  Icon(Icons.event_available_outlined, size: 64, color: theme.colorScheme.outline),
                  const SizedBox(height: 12),
                  Text('مفيش حجوزات', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'اختاري دكتور من التبويب الأول واحجزي دورك',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            )
          else
            for (final booking in bookings)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.tertiaryContainer,
                    child: Text(
                      '${booking.queueNumber}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                  title: Text(booking.doctorName),
                  subtitle: Text('دور رقم ${booking.queueNumber} · ${booking.slot}'),
                  trailing: IconButton(
                    tooltip: 'إلغاء',
                    icon: const Icon(Icons.close),
                    onPressed: () => _confirmCancel(context, booking),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, Booking booking) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إلغاء الدور'),
        content: Text('هيتشال دورك رقم ${booking.queueNumber} الساعة ${booking.slot}.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('رجوع')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('إلغاء الدور')),
        ],
      ),
    );
    if (ok == true) await store.cancel(booking.id);
  }
}
