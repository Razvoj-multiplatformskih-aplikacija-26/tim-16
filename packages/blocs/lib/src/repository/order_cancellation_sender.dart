import 'package:domain/domain.dart';


abstract interface class OrderCancellationSender {
  Future<Order> sendCancellation(OrderId orderId, {required String idempotencyKey});
}