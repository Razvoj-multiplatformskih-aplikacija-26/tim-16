import 'package:equatable/equatable.dart';

sealed class OrderStatus extends Equatable{
  const OrderStatus();
}

final class Pending extends OrderStatus {
  const Pending();

  @override
  List<Object?> get props => [];
}

final class Accepted extends OrderStatus {
  const Accepted({required this.acceptedAt});
  final DateTime acceptedAt;

  @override
  List<Object?> get props => [acceptedAt];
}

final class Preparing extends OrderStatus{
  const Preparing();

  @override
  List<Object?> get props => [];
}

final class Shipped extends OrderStatus{
  const Shipped({required this.shippedAt});
  final DateTime shippedAt;

  @override
  List<Object?> get props => [shippedAt];
}

final class Delivered extends OrderStatus{
  const Delivered();

  @override
  List<Object?> get props => [];
}

enum CancelReason {byBuyer,byProducer}

final class Cancelled extends OrderStatus{
  const Cancelled(this.reason);
  final CancelReason reason;

  @override
  List<Object?> get props => [reason];
}
