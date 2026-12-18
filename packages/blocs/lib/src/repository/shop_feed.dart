import 'dart:async';

import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

import 'shop_repository.dart';

/// Izvor podataka za ekrane kupca.
///
/// Ekran ne pita server direktno: prati tok [watch] i prikazuje ono što u
/// njemu stigne. [refresh] pita server i upisuje odgovor u izvor, a promenu
/// ekran dobija kroz isti tok. Verzija sa lokalnom bazom je adapter u
/// aplikaciji; zajednički paket zna samo za ovaj port.
abstract interface class ShopFeed {
  /// Poslednji poznati podaci, pa svaka sledeća promena; `null` dok ih nema.
  Stream<ShopSnapshot?> watch();

  /// Pita server i upisuje odgovor. Baca ako server nije dostupan ili odbije,
  /// a poslednji podaci tada ostaju.
  Future<ShopSnapshot> refresh();

  /// Upisuje porudžbinu kakvu je server vratio posle akcije (npr. otkazivanja).
  Future<void> keepOrder(Order order);

  /// Kupac je otkazao porudžbinu. Izvor sa lokalnom bazom je upisuje u red
  /// i šalje kad može; izvor bez baze je šalje odmah i baca ako ne uspe.
  Future<void> cancelOrder(Order cancelled);
}

/// Podaci jedne prijave u trenutku poslednjeg uspešnog osvežavanja.
final class ShopSnapshot extends Equatable {
  const ShopSnapshot({
    required this.products,
    required this.orders,
    required this.producers,
    required this.refreshedAt,
    this.pending=const {},
  });

  final List<Product> products;
  final List<Order> orders;
  final List<User> producers;

  /// Kada je server poslednji put uspešno odgovorio.
  final DateTime refreshedAt;

  final Set<OrderId>pending;

  ShopSnapshot withOrder(Order order) {
    final known = orders.any((item) => item.id == order.id);
    return ShopSnapshot(
      products: products,
      orders: known ? [for (final item in orders) item.id == order.id ? order : item] : [order, ...orders],
      producers: producers,
      refreshedAt: refreshedAt,
      pending: pending,
    );
  }

  @override
  List<Object?> get props => [products, orders, producers, refreshedAt,pending];
}

/// Izvor bez lokalne baze: podaci žive samo dok je aplikacija upaljena.
///
/// Koriste ga backoffice i lažni podaci; mobilna aplikacija ga zamenjuje
/// izvorom nad lokalnom bazom.
final class OnlineShopFeed implements ShopFeed {
  OnlineShopFeed({required this.repository, this._clock = DateTime.now});

  final ShopRepository repository;
  final DateTime Function() _clock;
  ShopSnapshot? _latest;
  final _changes = StreamController<ShopSnapshot>.broadcast();

  @override
  Stream<ShopSnapshot?> watch() => Stream.multi((listener) {
    listener.add(_latest);
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
  });

  @override
  Future<ShopSnapshot> refresh() async {
    final products = await repository.loadProducts();
    final orders = await repository.loadOrders();
    final producers = await repository.loadProducers();
    return _publish(
      ShopSnapshot(products: products, orders: orders, producers: producers, refreshedAt: _clock()),
    );
  }

  @override
  Future<void> keepOrder(Order order) async {
    if (_latest case final latest?) _publish(latest.withOrder(order));
  }

  /// Bez lokalne baze nema reda: otkazivanje odmah ide na server, a greška
  /// stiže do ekrana kao i do sada.
  @override
  Future<void> cancelOrder(Order cancelled) async => keepOrder(await repository.saveOrder(cancelled));

  ShopSnapshot _publish(ShopSnapshot snapshot) {
    _latest = snapshot;
    _changes.add(snapshot);
    return snapshot;
  }
}
