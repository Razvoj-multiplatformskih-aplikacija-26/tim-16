import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';

import '../repository/shop_feed.dart';
import '../repository/shop_repository.dart';
import 'shop_event.dart';
import 'shop_state.dart';

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  /// Ekrani dobijaju podatke samo iz [feed]; [repository] služi za upise.
  /// Bez [feed] podaci žive samo u memoriji ([OnlineShopFeed]).
  ShopBloc({
    required this.repository,
    required this.currentUser,
    ShopFeed? feed,
    DateTime Function() clock = DateTime.now,
    this.refreshEvery,
  }) : feed = feed ?? OnlineShopFeed(repository: repository, clock: clock),
       _clock = clock,
       super(const ShopLoading()) {
    on<LoadShopDataEvent>(_onLoad);
    on<ShopSnapshotArrived>(_onSnapshotArrived);
    on<CreateOrderEvent>(_onCreateOrder);
    on<CancelOrderEvent>(_onCancelOrder);
    on<AcknowledgeRejectionEvent>((event, emit) => this.feed.acknowledge(event.key));
    on<ChangeOrderStatusEvent>(_onChangeOrderStatus);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<AddProductEvent>(_onAddProduct);
  }

  static const loadFailedMessage = 'Došlo je do greške pri učitavanju podataka.';

  final ShopRepository repository;
  final ShopFeed feed;
  final User currentUser;
  final DateTime Function() _clock;

  /// Koliko često se server pita sam od sebe; `null` znači samo na zahtev.
  final Duration? refreshEvery;
  StreamSubscription<ShopSnapshot?>? _snapshots;
  Timer? _poll;

  Future<void> _onLoad(LoadShopDataEvent event, Emitter<ShopState> emit) async {
    _snapshots ??= feed.watch().listen((snapshot) => add(ShopSnapshotArrived(snapshot)));
    if (refreshEvery case final period? when _poll == null) {
      // Bez ovoga bi stanje veze na ekranu zastarelo dok korisnik ništa ne radi.
      _poll = Timer.periodic(period, (_) {
        if (!isClosed) add(const LoadShopDataEvent(background: true));
      });
    }
    // Ponovni pokušaj posle greške pokazuje da se nešto dešava; osvežavanje
    // u pozadini ne sme da zameni ekran indikatorom učitavanja.
    if (!event.background && state is ShopError) emit(const ShopLoading());
    await _refresh(emit);
  }

  /// Ekran se menja samo kada izvor javi nove podatke.
  void _onSnapshotArrived(ShopSnapshotArrived event, Emitter<ShopState> emit) {
    final snapshot = event.snapshot;
    if (snapshot == null) return;
    final current = state;
    // Noviji uspešan odgovor servera briše razlog prethodnog neuspeha;
    // podaci iz izvora koji su stariji od neuspeha ga zadržavaju.
    final failure = switch (current.refreshedAt) {
      final previous? when snapshot.refreshedAt.isAfter(previous) => null,
      _ => current.refreshFailure,
    };
    final visible = snapshot.products.where((p) => p.published).toList();
    if (visible.isEmpty && snapshot.orders.isEmpty && snapshot.rejections.isEmpty) {
      emit(ShopEmpty(refreshedAt: snapshot.refreshedAt, refreshFailure: failure));
      return;
    }
    emit(_loadedFrom(snapshot, refreshFailure: failure));
  }

  /// Pita server preko izvora. Kada ne uspe, poslednji podaci ostaju, uz razlog.
  Future<void> _refresh(Emitter<ShopState> emit) async {
    try {
      await feed.refresh();
      final current = state;
      switch (current) {
        case ShopLoaded(refreshFailure: _?):
          emit(current.copyWith(clearRefreshFailure: true));
        case ShopEmpty(refreshFailure: _?):
          emit(ShopEmpty(refreshedAt: current.refreshedAt));
        default:
          break;
      }
    } catch (cause) {
      final current = state;
      switch (current) {
        case ShopLoaded():
          emit(current.copyWith(refreshFailure: cause));
        case ShopEmpty():
          emit(ShopEmpty(refreshedAt: current.refreshedAt, refreshFailure: cause));
        case ShopLoading() || ShopError():
          emit(ShopError(loadFailedMessage, cause: cause));
      }
    }
  }

  ShopLoaded _loadedFrom(ShopSnapshot snapshot, {ShopFeedback? feedback, Object? refreshFailure}) => ShopLoaded(
    products: snapshot.products.where((p) => p.published).toList(),
    orders: snapshot.orders,
    producers: {for (final u in snapshot.producers) u.id: u},
    feedback: feedback,
    refreshedAt: snapshot.refreshedAt,
    refreshFailure: refreshFailure,
    pending: snapshot.pending,
    rejections: snapshot.rejections,
  );

  /// Server je odbio akciju pravilom jer je klijent radio nad zastarelim
  /// podacima. Korisnik vidi razlog (ista poruka kao kada pravilo proveri
  /// klijent), a izvor se osveži podacima po kojima je server odlučio.
  Future<void> _reloadAfter(ShopFeedback feedback, Emitter<ShopState> emit) async {
    final latest = state;
    if (latest is! ShopLoaded) return;
    try {
      emit(_loadedFrom(await feed.refresh(), feedback: feedback));
    } catch (cause) {
      // Osvežavanje nije uspelo, ali razlog odbijanja i dalje važi.
      emit(latest.copyWith(feedback: feedback, refreshFailure: cause));
    }
  }

  Future<void> _onAddProduct(AddProductEvent event, Emitter<ShopState> emit) async {
    final current = state;
    if (current is! ShopLoaded) return;
    emit(current.copyWith());
    final productRepository = repository;
    if (productRepository is! ProductManagementRepository) {
      emit(current.copyWith(feedback: const ActionFailed()));
      return;
    }
    final managementRepository = productRepository as ProductManagementRepository;
    final result = createProduct(
      id: ProductId('p-${_clock().microsecondsSinceEpoch}'),
      actor: currentUser,
      name: event.name,
      description: event.description,
      category: event.category,
      unit: event.unit,
      priceDinars: event.priceDinars,
      stockUnits: event.stockUnits,
    );
    switch (result) {
      case Failure(:final error):
        emit(current.copyWith(feedback: RuleViolated(error)));
      case Success(:final value):
        final Product saved;
        try {
          saved = await managementRepository.addProduct(value);
        } on ActionRejected catch (rejection) {
          await _reloadAfter(RuleViolated(rejection.error), emit);
          return;
        } on ActionRefused catch (refusal) {
          await _reloadAfter(RefusedByServer(refusal.code), emit);
          return;
        } catch (cause) {
          emit(current.copyWith(feedback: ActionFailed(cause: cause)));
          return;
        }
        final latest = state;
        if (latest is! ShopLoaded) return;
        emit(latest.copyWith(products: [saved, ...latest.products], feedback: ProductAdded(saved)));
        await _refresh(emit);
    }
  }

  Future<void> _onChangeOrderStatus(ChangeOrderStatusEvent event, Emitter<ShopState> emit) async {
    final current = state;
    if (current is! ShopLoaded) return;
    final order = current.orders.where((item) => item.id == event.orderId).firstOrNull;
    if (order == null) {
      emit(current.copyWith(feedback: RuleViolated(OrderNotFound(event.orderId))));
      return;
    }
    final result = changeOrderStatus(order, event.status, actor: currentUser);
    switch (result) {
      case Failure(:final error):
        emit(current.copyWith(feedback: RuleViolated(error)));
      case Success(:final value):
        final Order saved;
        try {
          saved = await repository.saveOrder(value);
        } on ActionRejected catch (rejection) {
          await _reloadAfter(RuleViolated(rejection.error), emit);
          return;
        } on ActionRefused catch (refusal) {
          await _reloadAfter(RefusedByServer(refusal.code), emit);
          return;
        } catch (cause) {
          emit(current.copyWith(feedback: ActionFailed(cause: cause)));
          return;
        }
        await _orderSaved(saved, OrderStatusChanged(saved), emit);
    }
  }

  Future<void> _onDeleteProduct(DeleteProductEvent event, Emitter<ShopState> emit) async {
    final current = state;
    if (current is! ShopLoaded) return;
    if (!current.products.any((item) => item.id == event.productId)) return;
    final productRepository = repository;
    if (productRepository is! ProductManagementRepository) {
      emit(current.copyWith(feedback: const ActionFailed()));
      return;
    }
    final managementRepository = productRepository as ProductManagementRepository;
    try {
      await managementRepository.deleteProduct(event.productId);
    } on ActionRejected catch (rejection) {
      await _reloadAfter(RuleViolated(rejection.error), emit);
      return;
    } on ActionRefused catch (refusal) {
      await _reloadAfter(RefusedByServer(refusal.code), emit);
      return;
    } catch (cause) {
      emit(current.copyWith(feedback: ActionFailed(cause: cause)));
      return;
    }
    final latest = state;
    if (latest is! ShopLoaded) return;
    emit(latest.copyWith(
      products: latest.products.where((item) => item.id != event.productId).toList(),
      feedback: ProductDeleted(event.productId),
    ));
    await _refresh(emit);
  }

  Future<void> _onCreateOrder(CreateOrderEvent event, Emitter<ShopState> emit) async {
    final current = state;
    if (current is! ShopLoaded) return;
    emit(current.copyWith());

    final now = _clock();
    final result = placeOrder(
      id: OrderId('o-${now.microsecondsSinceEpoch}'),
      buyer: currentUser,
      request: [
        OrderRequestLine(productId: event.productId, quantity: event.quantity),
      ],
      catalog: current.products,
      existingOrders: current.orders,
      method: event.method,
      address: event.address,
      now: now,
    );

    switch (result) {
      case Failure(:final error):
        emit(current.copyWith(feedback: RuleViolated(error)));
      case Success(:final value):
        final Order saved;
        try {
          saved = await repository.saveOrder(value);
        } on ActionRejected catch (rejection) {
          await _reloadAfter(RuleViolated(rejection.error), emit);
          return;
        } on ActionRefused catch (refusal) {
          await _reloadAfter(RefusedByServer(refusal.code), emit);
          return;
        } catch (cause) {
          emit(current.copyWith(feedback: ActionFailed(cause: cause)));
          return;
        }
        await _orderSaved(saved, OrderPlaced(saved), emit);
    }
  }

  Future<void> _onCancelOrder(CancelOrderEvent event, Emitter<ShopState> emit) async {
    final current = state;
    if (current is! ShopLoaded) return;
    emit(current.copyWith());

    final order = current.orders.where((o) => o.id == event.orderId).firstOrNull;
    if (order == null) {
      emit(current.copyWith(feedback: RuleViolated(OrderNotFound(event.orderId))));
      return;
    }

    final result = cancelOrder(order, actor: currentUser);

    switch (result) {
      case Failure(:final error):
        emit(current.copyWith(feedback: RuleViolated(error)));
      case Success(:final value):
        try {
          await feed.cancelOrder(value);
        } on ActionRejected catch (rejection) {
          await _reloadAfter(RuleViolated(rejection.error), emit);
          return;
        } on ActionRefused catch (refusal) {
          await _reloadAfter(RefusedByServer(refusal.code), emit);
          return;
        } catch (cause) {
          emit(current.copyWith(feedback: ActionFailed(cause: cause)));
          return;
        }
        final latest = state;
        if (latest is ShopLoaded) {
          emit(latest.copyWith(
            orders: [for (final o in latest.orders) o.id == value.id ? value : o],
            feedback: OrderCancelled(value),
          ));
        }
    }
  }

  /// Poruka o uspehu ide odmah, a porudžbina kakvu je server vratio upisuje
  /// se u izvor, odakle je dobijaju svi ekrani koji ga prate.
  Future<void> _orderSaved(Order saved, ShopFeedback feedback, Emitter<ShopState> emit) async {
    final latest = state;
    if (latest is ShopLoaded) {
      final known = latest.orders.any((o) => o.id == saved.id);
      emit(latest.copyWith(
        orders: known ? [for (final o in latest.orders) o.id == saved.id ? saved : o] : [saved, ...latest.orders],
        feedback: feedback,
      ));
    }
    await feed.keepOrder(saved);
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _snapshots?.cancel();
    return super.close();
  }
}
