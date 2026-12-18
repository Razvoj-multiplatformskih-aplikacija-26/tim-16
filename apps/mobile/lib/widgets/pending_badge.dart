import 'package:flutter/material.dart';

/// Oznaka da operacija čeka u redu da stigne na server.
class PendingBadge extends StatelessWidget {
  const PendingBadge({super.key});

  @override
  Widget build(BuildContext context) => const Chip(
    avatar: Icon(Icons.schedule_send_outlined, size: 18),
    label: Text('Čeka slanje'),
    visualDensity: VisualDensity.compact,
  );
}