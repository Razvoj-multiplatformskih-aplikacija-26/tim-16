import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../text/labels.dart';
import '../widgets/cancel_order_dialog.dart';
import '../widgets/error_view.dart';
import '../widgets/pending_badge.dart';


class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moje porudžbine')),
      body: BlocBuilder<ShopBloc, ShopState>(
        builder: (context, state) => switch (state) {
          ShopLoading() => const Center(child: CircularProgressIndicator()),
          final ShopError error => ErrorView(message: error.userMessage),
          ShopEmpty() => const _EmptyOrders(),
          final ShopLoaded loaded => loaded.orders.isEmpty
              ? const _EmptyOrders()
              : _OrdersList(orders: loaded.orders, pending: loaded.pending),
        },
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Trenutno nemate nijednu porudžbinu.',
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({required this.orders, required this.pending});

  final List<Order> orders;
  final Set<OrderId> pending;

  /// Povuci nadole: osveži sa servera. Indikator nestaje kada stigne odgovor
  /// ili razlog neuspeha, a najkasnije posle isteka vremena zahteva.
  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ShopBloc>();
    final before = bloc.state;
    bloc.add(const LoadShopDataEvent());
    await bloc.stream
        .firstWhere((s) => s.refreshedAt != before.refreshedAt || s.refreshFailure != before.refreshFailure)
        .timeout(const Duration(seconds: 12), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: _list(context),
    );
  }

  Widget _list(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(order.title),
            subtitle: Text(
              '${order.status.detail}\n'
                  '${formatDinars(order.total)} · ${formatDateTime(order.createdAt)}',
            ),
            isThreeLine: true,
              trailing: pending.contains(order.id)
                  ? const PendingBadge()
                  : canCancel(order.status)
                  ? IconButton(
                icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                tooltip: 'Otkaži porudžbinu',
                onPressed: () => confirmCancelOrder(context, order),
              )
                  : null,
            onTap: () => context.push('/orders/${order.id.value}'),
          ),
        );
      },
    );
  }
}