import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PickupReminderButton extends StatelessWidget{

  const PickupReminderButton({super.key, required this.order, required this.producerName});

  final Order order;
  final String producerName;

  static bool showsFor(Order order) =>
      order.method == DeliveryMethod.pickup &&
          switch (order.status) {
            Pending() || Accepted() || Preparing() || Shipped() => true,
            Delivered() || Cancelled() => false,
          };

  Future<void> _remind(BuildContext context) async {
    final reminders = context.read<PickupReminders>();
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await reminders.remind(order, producerName: producerName);
    messenger.showSnackBar(SnackBar(content: Text(reminderMessageOf(outcome))));
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () => _remind(context),
    icon: const Icon(Icons.event_outlined),
    label: const Text('Dodaj u kalendar'),
  );

}