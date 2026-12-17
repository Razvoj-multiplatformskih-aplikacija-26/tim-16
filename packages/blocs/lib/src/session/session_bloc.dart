import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';

import '../repository/session_repository.dart';
import '../repository/shop_repository.dart';

part 'session_event.dart';
part 'session_state.dart';

final class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({required this.sessions, required this.admits}) : super(const SessionUnknown()) {
    on<SessionRestoreRequested>(_onRestoreRequested);
    on<SessionStarted>(_onStarted);
    on<SessionLogOutRequested>(_onLogOutRequested);
    on<SessionExpired>((event, emit) {
      if (state is SignedIn) emit(const SignedOut(reason: SignOutReason.expired));
    });
    _expirations = sessions.expirations.listen((_) => add(const SessionExpired()));
  }

  final SessionRepository sessions;

  final bool Function(User user) admits;

  late final StreamSubscription<void> _expirations;

  Future<void> _onRestoreRequested(SessionRestoreRequested event, Emitter<SessionState> emit) async {
    try {
      final user = await sessions.current();
      if (user == null) return emit(const SignedOut());
      add(SessionStarted(user));
    } on Exception {
      emit(const SignedOut(reason: SignOutReason.unreachable));
    }
  }

  Future<void> _onStarted(SessionStarted event, Emitter<SessionState> emit) async {
    if (admits(event.user)) {
      emit(SignedIn(event.user));
      return;
    }
    await _logOutQuietly();
    emit(const SignedOut(reason: SignOutReason.roleNotAllowed));
  }

  /// Odjava uvek uspeva na uređaju (podaci prijave se brišu); kada server nije
  /// dostupan, korisnik to saznaje kroz [SignOutReason.loggedOutOffline].
  Future<void> _onLogOutRequested(SessionLogOutRequested event, Emitter<SessionState> emit) async {
    try {
      await sessions.logOut();
    } on RepositoryUnavailable {
      emit(const SignedOut(reason: SignOutReason.loggedOutOffline));
      return;
    } on Exception catch (cause, stackTrace) {
      addError(cause, stackTrace);
    }
    emit(const SignedOut(reason: SignOutReason.loggedOut));
  }

  Future<void> _logOutQuietly() async {
    try {
      await sessions.logOut();
    } on Exception catch (cause, stackTrace) {
      addError(cause, stackTrace);
    }
  }

  @override
  Future<void> close() async {
    await _expirations.cancel();
    return super.close();
  }
}