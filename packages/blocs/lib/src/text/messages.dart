import 'package:domain/domain.dart';

import '../bloc/shop_state.dart';
import '../repository/shop_repository.dart';

extension DomainErrorMessage on DomainError {
  String get message => switch (this) {
    QuantityNotPositive() => 'Količina mora biti bar 1.',
    QuantityExceedsStock(:final available) =>
      'Nedovoljna količina na stanju. Dostupno je $available.',
    PriceOutOfRange(:final min, :final max) =>
      'Cena mora biti između $min i $max RSD.',
    StockOutOfRange(:final max) => 'Zaliha mora biti između 0 i $max.',
    TextLengthInvalid(:final kind, :final length, :final min, :final max) =>
      _textLengthMessage(kind, length, min, max),
    TransitionNotAllowed(from: Cancelled(reason: CancelReason.byBuyer)) =>
      'Kupac je otkazao ovu porudžbinu, pa njen status više ne može da se menja.',
    TransitionNotAllowed(:final from, :final to) =>
      'Promena stanja iz „${_statusName(from)}“ u „${_statusName(to)}“ nije dozvoljena.',
    CancellationNotAllowed(:final status) =>
      'Porudžbina u stanju „${_statusName(status)}“ ne može da se otkaže.',
    NotAuthorized() => 'Nemate pravo na ovu radnju.',
    TooManyActiveOrders(:final limit) =>
      'Možete imati najviše $limit aktivnih porudžbina.',
    MixedProducers() =>
      'Porudžbina može da sadrži proizvode samo jednog proizvođača.',
    DuplicateProductInOrder() => 'Proizvod je već u porudžbini.',
    EmptyOrder() => 'Porudžbina je prazna.',
    ProductNotFound() => 'Proizvod nije pronađen ili nije dostupan.',
    OrderNotFound() => 'Porudžbina nije pronađena.',
    AddressRequired() => 'Za isporuku je potrebna adresa.',
    InsufficientStock(:final available) =>
      'Nema dovoljno proizvoda na stanju. Dostupno je $available.',
  };
}

const refusedByServerMessage =
    'Ova radnja trenutno nije dozvoljena. Podaci su osveženi; ako se ponovi, ažurirajte aplikaciju.';

const actionFailedMessage = 'Radnja nije uspela. Pokušajte ponovo.';

/// Zašto podaci nisu osveženi, rečima za korisnika (bez tehničkog teksta).
String refreshFailureMessage(Object cause) => switch (cause) {
  RepositoryUnavailable(serverFault: false) => 'Nema veze sa serverom. Proverite internet.',
  RepositoryUnavailable(serverFault: true) => 'Server trenutno ne radi. Pokušajte malo kasnije.',
  SessionEnded() => 'Prijava je istekla. Prijavite se ponovo.',
  _ => 'Podaci nisu osveženi. Pokušajte ponovo.',
};

/// Akcija nije stigla do servera. Bez veze se ne poručuje: cenu i zalihu
/// u trenutku potvrde proverava server.
String actionFailedMessageOf(ActionFailed failure) => switch (failure.cause) {
  RepositoryUnavailable(serverFault: false) =>
    'Za ovu radnju je potrebna veza sa serverom. Proverite internet i pokušajte ponovo.',
  RepositoryUnavailable(serverFault: true) => 'Server trenutno ne radi, radnja nije izvršena. Pokušajte malo kasnije.',
  _ => actionFailedMessage,
};

String? errorMessageOf(ShopFeedback feedback) => switch (feedback) {
  RuleViolated(:final error) => error.message,
  RefusedByServer() => refusedByServerMessage,
  final ActionFailed failure => actionFailedMessageOf(failure),
  OrderPlaced() || OrderCancelled() || OrderStatusChanged() || ProductDeleted() || ProductAdded() => null,
};

String _statusName(OrderStatus status) => switch (status) {
  Pending() => 'Na čekanju',
  Accepted() => 'Prihvaćena',
  Preparing() => 'U pripremi',
  Shipped() => 'Poslata',
  Delivered() => 'Isporučena',
  Cancelled() => 'Otkazana',
};

String _textLengthMessage(TextKind kind, int length, int min, int max) {
  final field = switch (kind) {
    TextKind.productName => 'Naziv proizvoda',
    TextKind.deliveryAddress => 'Adresa isporuke',
  };
  if (length < min) return '$field mora imati bar $min znakova.';
  return '$field može imati najviše $max znakova.';
}
