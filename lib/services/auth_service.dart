import 'package:material_ui/material_ui.dart';

class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.district,
  });

  final String name;
  final String email;
  final String district;
}

class AuthResult {
  const AuthResult._({required this.success, this.errorMessage});

  const AuthResult.ok() : this._(success: true);
  const AuthResult.error(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
}

class AuthService extends ChangeNotifier {
  AuthService({AuthUser? initialUser}) : _currentUser = initialUser;

  final Map<String, ({String password, AuthUser user})> _accounts = {
    'citizen@civispeak.org': (
      password: 'password123',
      user: const AuthUser(
        name: 'Civic Member',
        email: 'citizen@civispeak.org',
        district: 'Downtown District',
      ),
    ),
  };

  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    return trimmed.contains('@') &&
        trimmed.contains('.') &&
        !trimmed.contains(' ');
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final record = _accounts[normalized];

    if (record == null || record.password != password) {
      return const AuthResult.error(
        'Invalid email or password. Try citizen@civispeak.org / password123.',
      );
    }

    _currentUser = record.user;
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String district,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      return const AuthResult.error(
        'An account with this email already exists.',
      );
    }

    final user = AuthUser(
      name: name.trim(),
      email: normalized,
      district: district.trim().isEmpty
          ? 'Downtown District'
          : district.trim(),
    );

    _accounts[normalized] = (password: password, user: user);
    _currentUser = user;
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!isValidEmail(normalized)) {
      return const AuthResult.error('Please enter a valid email address.');
    }
    return const AuthResult.ok();
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }
}

class AuthScope extends InheritedNotifier<AuthService> {
  const AuthScope({
    super.key,
    required AuthService authService,
    required super.child,
  }) : super(notifier: authService);

  static AuthService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'No AuthScope found in widget tree.');
    return scope!.notifier!;
  }
}
