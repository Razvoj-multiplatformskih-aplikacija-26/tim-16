import 'dart:convert';

import 'package:blocs/blocs.dart';
import 'package:contract/contract.dart';
import 'package:domain/domain.dart';
import 'package:mapping/mapping.dart';

import 'local/local_database.dart';

/// Prijava koja preživi gašenje aplikacije bez mreže.
///
/// Kada server ne odgovara, kupac ostaje prijavljen kao poslednji put (token
/// je i dalje u bezbednom skladištu), pa vidi svoje poslednje podatke. Kada
/// server kaže da prijava ne važi, podaci prijave se brišu sa uređaja.
final class LocalFirstSessions implements SessionRepository {
  LocalFirstSessions({required this.remote, required this.database});

  final SessionRepository remote;
  final LocalDatabase database;

  @override
  Future<User?> logIn({required String username, required String password}) async {
    final user = await remote.logIn(username: username, password: password);
    if (user != null) await _remember(user);
    return user;
  }

  @override
  Future<User?> current() async {
    try {
      final user = await remote.current();
      if (user == null) {
        await database.clearCache();
        return null;
      }
      await _remember(user);
      return user;
    } on RepositoryUnavailable {
      return _remembered();
    }
  }

  @override
  Future<void> logOut() async {
    try {
      await remote.logOut();
    } finally {
      await database.clearCache();
    }
  }

  @override
  Stream<void> get expirations => remote.expirations.asyncMap((_) => database.clearCache());

  Future<void> _remember(User user) async {
    final remembered = await _remembered();
    // Drugi kupac na istom telefonu ne vidi podatke prethodnog.
    if (remembered != null && remembered.id != user.id) await database.clearCache();
    await database
        .into(database.signedInUsers)
        .insertOnConflictUpdate(
          SignedInUsersCompanion.insert(id: user.id.value, contract: jsonEncode(userToDto(user).toJson())),
        );
  }

  Future<User?> _remembered() async {
    final row = await database.select(database.signedInUsers).getSingleOrNull();
    return row == null ? null : userFromDto(UserDto.fromJson(jsonDecode(row.contract) as JsonMap));
  }
}
