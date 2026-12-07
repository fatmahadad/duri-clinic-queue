import 'package:flutter/material.dart';

import '../data/queue_store.dart';
import '../models/clinic.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key, required this.store, required this.onOpen});

  final QueueStore store;
  final void Function(Doctor) onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          Text('دوري', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          Text(
            'احجزي دورك قبل ما تروحي العيادة',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (final doctor in Doctor.seed)
            _DoctorCard(
              doctor: doctor,
              waiting: store.waitingCount(doctor.id),
              serving: store.nowServing(doctor.id),
              onTap: () => onOpen(doctor),
            ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.waiting,
    required this.serving,
    required this.onTap,
  });

  final Doctor doctor;
  final int waiting;
  final Booking? serving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  doctor.initials,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(doctor.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${doctor.specialty} · الكشف حوالي ${doctor.avgMinutes} دقيقة',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        Icon(Icons.groups_outlined, size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 4),
                        Text('$waiting في الانتظار', style: theme.textTheme.labelMedium),
                        if (serving != null) ...<Widget>[
                          const SizedBox(width: 10),
                          Text(
                            'الدور الحالي ${serving!.slot}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left),
            ],
          ),
        ),
      ),
    );
  }
}
