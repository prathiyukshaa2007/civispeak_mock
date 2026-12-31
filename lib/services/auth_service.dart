import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:material_ui/material_ui.dart';

import '../core/utils/app_error_handler.dart';
import 'firebase_bootstrap.dart';
import 'firestore_service.dart';

class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.district,
    this.avatarIndex = 0,
    this.isAdmin = false,
  });

  final String name;
  final String email;
  final String district;
  final int avatarIndex;
  final bool isAdmin;

  AuthUser copyWith({
    String? name,
    String? email,
    String? district,
    int? avatarIndex,
    bool? isAdmin,
  }) {
    return AuthUser(
      name: name ?? this.name,
      email: email ?? this.email,
      district: district ?? this.district,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}

class ProfileAvatarPresets {
  const ProfileAvatarPresets._();

  static const List<({IconData icon, Color background, String label})> items = [
    (
      icon: Icons.person_rounded,
      background: Color(0xFF1D4ED8),
      label: 'Classic',
    ),
    (
      icon: Icons.face_rounded,
      background: Color(0xFF1E3A8A),
      label: 'Friendly',
    ),
    (
      icon: Icons.record_voice_over_rounded,
      background: Color(0xFF2563EB),
      label: 'Advocate',
    ),
    (
      icon: Icons.engineering_rounded,
      background: Color(0xFF334155),
      label: 'Builder',
    ),
    (
      icon: Icons.eco_rounded,
      background: Color(0xFF0F766E),
      label: 'Green',
    ),
    (
      icon: Icons.volunteer_activism_rounded,
      background: Color(0xFF1E40AF),
      label: 'Volunteer',
    ),
  ];

  static ({IconData icon, Color background, String label}) at(int index) {
    final safeIndex = index.clamp(0, items.length - 1);
    return items[safeIndex];
  }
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
  AuthService({
    AuthUser? initialUser,
    FirestoreService? firestoreService,
  }) : _currentUser = initialUser,
       _firestoreService = firestoreService ?? FirestoreService() {
    if (initialUser != null) {
      _accounts.putIfAbsent(
        initialUser.email.toLowerCase(),
        () => (password: 'password123', user: initialUser),
      );
    }
  }

  final FirestoreService _firestoreService;

  fb_auth.FirebaseAuth? get _firebaseAuth =>
      FirebaseBootstrap.isInitialized ? fb_auth.FirebaseAuth.instance : null;

  final Map<String, ({String password, AuthUser user})> _accounts = {
    'citizen@civispeak.org': (
      password: 'password123',
      user: const AuthUser(
        name: 'Civic Member',
        email: 'citizen@civispeak.org',
        district: 'Downtown District',
      ),
    ),
    'admin@civispeak.org': (
      password: 'admin123',
      user: const AuthUser(
        name: 'System Admin',
        email: 'admin@civispeak.org',
        district: 'City Hall',
        avatarIndex: 2,
        isAdmin: true,
      ),
    ),
  };

  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  List<AuthUser> get users =>
      _accounts.values.map((record) => record.user).toList();

  void removeUser(String email) {
    if (!isAdmin) return;
    final normalized = email.trim().toLowerCase();
    final target = _accounts[normalized];
    if (target == null || target.user.isAdmin) return;
    _accounts.remove(normalized);
    notifyListeners();
  }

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
    final fbAuth = _firebaseAuth;

    if (fbAuth != null) {
      try {
        final credential = await fbAuth.signInWithEmailAndPassword(
          email: normalized,
          password: password,
        );
        final fbUser = credential.user;
        _currentUser = AuthUser(
          name: fbUser?.displayName?.trim().isNotEmpty == true
              ? fbUser!.displayName!.trim()
              : normalized.split('@').first,
          email: fbUser?.email ?? normalized,
          district: 'Downtown District',
        );
        notifyListeners();
        return const AuthResult.ok();
      } on fb_auth.FirebaseAuthException catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      } catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      }
    }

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
    final resolvedDistrict = district.trim().isEmpty
        ? 'Downtown District'
        : district.trim();
    final fbAuth = _firebaseAuth;

    if (fbAuth != null) {
      try {
        final credential = await fbAuth.createUserWithEmailAndPassword(
          email: normalized,
          password: password,
        );
        await credential.user?.updateDisplayName(name.trim());
        final user = AuthUser(
          name: name.trim(),
          email: normalized,
          district: resolvedDistrict,
        );
        await _firestoreService.saveUserProfile(user);
        _currentUser = user;
        notifyListeners();
        return const AuthResult.ok();
      } on fb_auth.FirebaseAuthException catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      } catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      }
    }

    if (_accounts.containsKey(normalized)) {
      return const AuthResult.error(
        'An account with this email already exists.',
      );
    }

    final user = AuthUser(
      name: name.trim(),
      email: normalized,
      district: resolvedDistrict,
    );

    _accounts[normalized] = (password: password, user: user);
    _currentUser = user;
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> updateProfile({
    required String name,
    required String email,
    required String district,
    int? avatarIndex,
  }) async {
    final current = _currentUser;
    if (current == null) {
      return const AuthResult.error('You must be signed in to edit profile.');
    }

    final normalizedNew = email.trim().toLowerCase();
    final normalizedOld = current.email.trim().toLowerCase();

    if (!isValidEmail(normalizedNew)) {
      return const AuthResult.error('Please enter a valid email address.');
    }

    if (normalizedNew != normalizedOld &&
        _accounts.containsKey(normalizedNew)) {
      return const AuthResult.error(
        'Another account already uses this email address.',
      );
    }

    final existingRecord = _accounts.remove(normalizedOld);
    final updatedUser = current.copyWith(
      name: name.trim(),
      email: normalizedNew,
      district: district.trim().isEmpty
          ? 'Downtown District'
          : district.trim(),
      avatarIndex: avatarIndex ?? current.avatarIndex,
    );

    final fbAuth = _firebaseAuth;
    if (fbAuth?.currentUser != null) {
      try {
        await fbAuth!.currentUser!.updateDisplayName(updatedUser.name);
        await _firestoreService.saveUserProfile(updatedUser);
      } catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      }
    }

    _accounts[normalizedNew] = (
      password: existingRecord?.password ?? 'password123',
      user: updatedUser,
    );
    _currentUser = updatedUser;
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!isValidEmail(normalized)) {
      return const AuthResult.error('Please enter a valid email address.');
    }

    final fbAuth = _firebaseAuth;
    if (fbAuth != null) {
      try {
        await fbAuth.sendPasswordResetEmail(email: normalized);
      } on fb_auth.FirebaseAuthException catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      } catch (error) {
        return AuthResult.error(AppErrorHandler.friendlyMessage(error));
      }
    }
    return const AuthResult.ok();
  }

  void signOut() {
    final fbAuth = _firebaseAuth;
    if (fbAuth != null) {
      fbAuth.signOut();
    }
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
