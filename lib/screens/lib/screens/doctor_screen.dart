import 'package:flutter/material.dart';

import '../data/queue_store.dart';
import '../models/clinic.dart';

class DoctorScreen extends StatelessWidget {
  const DoctorScreen({super.key, required this.store, required this.doctor});

  final QueueStore store;
  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final serving = store.nowServing(doctor.id);
    final bookings = store.bookingsFor(doctor.id);

    return Scaffold(
      appBar: AppBar(title: Text(doctor.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Icon(Icons.campaign_outlined, color: theme.colorScheme.onPrimaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          serving == null ? 'الطابور فاضي' : 'الدور الحالي ${serving.slot}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bookings.isEmpty
                              ? 'مفيش حجوزات النهاردة'
                              : '${bookings.length} محجوز · متوسط الانتظار ${bookings.length * doctor.avgMinutes} دقيقة',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('المواعيد المتاحة النهاردة', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final slot in doctor.slots)
                _SlotChip(
                  slot: slot,
                  taken: store.isSlotTaken(doctor.id, slot),
                  onTap: () => _book(context, slot),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('التعليمات', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            'تقدري تلغي دورك في أي وقت من تبويب "حجوزاتي". الدور بيتأكد في العيادة بالاسم والرقم.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _book(BuildContext context, String slot) async {
    final booking = await store.book(doctor, slot);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تم الحجز'),
        content: Text(
          'دورك رقم ${booking.queueNumber} الساعة ${booking.slot} مع ${booking.doctorName}.',
        ),
        actions: <Widget>[
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('تمام')),
        ],
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.slot, required this.taken, required this.onTap});

  final String slot;
  final bool taken;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ActionChip(
      onPressed: taken ? null : onTap,
      avatar: Icon(
        taken ? Icons.lock_outline : Icons.schedule,
        size: 16,
        color: taken ? theme.colorScheme.outline : theme.colorScheme.primary,
      ),
      label: Text(slot),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: taken ? theme.colorScheme.outline : null,
        decoration: taken ? TextDecoration.lineThrough : null,
      ),
    );
  }
}
