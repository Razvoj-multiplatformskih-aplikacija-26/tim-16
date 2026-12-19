import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../text/labels.dart';

/// Otkazivanja koja je server odbio, sa razlogom.
///
/// Stoji uz navigaciju, pa se vidi na svakom ekranu. Podaci su iz lokalne
/// baze: poruka čeka kupca i posle gašenja aplikacije, dok je ne potvrdi.
class RejectedCancellations extends StatelessWidget {
  const RejectedCancellations({super.key, required this.onOpen});

  /// Kupac hoće da vidi porudžbinu koja nije otkazana.
  final ValueChanged<OrderId> onOpen;

  @override
  Widget build(BuildContext context) => BlocBuilder<ShopBloc, ShopState>(
    builder: (context, state) {
      if (state is! ShopLoaded || state.rejections.isEmpty) return const SizedBox.shrink();
      return ConstrainedBox(
        // Više odbijenih otkazivanja ne sme da istisne ekran.
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height / 3),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final rejection in state.rejections)
                _Rejection(
                  message: rejectionMessage(rejection, state),
                  onOpen: state.orders.any((order) => order.id == rejection.orderId)
                      ? () => onOpen(rejection.orderId)
                      : null,
                  onRead: () => context.read<ShopBloc>().add(AcknowledgeRejectionEvent(rejection.key)),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Rejection extends StatelessWidget {
  const _Rejection({required this.message, required this.onOpen, required this.onRead});

  final String message;
  final VoidCallback? onOpen;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final buttons = TextButton.styleFrom(foregroundColor: scheme.onErrorContainer);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, color: scheme.onErrorContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
                    ),
                  ),
                ],
              ),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                children: [
                  if (onOpen != null)
                    TextButton(style: buttons, onPressed: onOpen, child: const Text('Otvori porudžbinu')),
                  TextButton(style: buttons, onPressed: onRead, child: const Text('U redu')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Šta nije uspelo, zašto i šta kupac može dalje, bez tehničkog teksta.
String rejectionMessage(RejectedCancellation rejection, ShopLoaded state) {
  final order = state.orders.where((order) => order.id == rejection.orderId).firstOrNull;
  final which = order == null ? 'Porudžbina' : 'Porudžbina „${order.title}“';
  final reason = switch (rejection.reason) {
    CancellationNotAllowed(status: Preparing()) => 'Proizvođač je u međuvremenu počeo da je priprema.',
    CancellationNotAllowed(status: Shipped()) => 'Proizvođač ju je u međuvremenu poslao.',
    CancellationNotAllowed(status: Delivered()) => 'U međuvremenu je isporučena.',
    final error? => error.message,
    null => 'Server nije prihvatio otkazivanje.',
  };
  final next = order == null
      ? null
      : 'Za dogovor se javite proizvođaču: ${state.producerName(order.producerId)}.';
  return ['$which nije otkazana.', reason, ?next].join(' ');
}
