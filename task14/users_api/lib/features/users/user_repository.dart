import 'user.dart';

/// The list and where it came from: the network or the saved file.
typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract the models depend on. [HttpUserRepository] talks to the
/// server, [FakeUserRepository] answers from memory (tests, demo mode).
///
/// Every method returns data or throws an ApiException — nothing else.
abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}
