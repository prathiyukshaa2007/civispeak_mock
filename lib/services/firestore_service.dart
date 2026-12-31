import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/app_error_handler.dart';
import '../models/app_notification.dart';
import '../models/civic_issue.dart';
import '../models/connection_request.dart';
import '../models/language_opportunity.dart';
import 'auth_service.dart';
import 'firebase_bootstrap.dart';

/// Connects CiviSpeak domain models to Cloud Firestore collections with full
/// Create, Read, Update, and Delete (CRUD) operations and resilient internet /
/// database error handling.
class FirestoreService {
  FirestoreService([this._firestore]);

  static const String usersCollection = 'users';
  static const String opportunitiesCollection = 'opportunities';
  static const String participantRequestsCollection = 'participant_requests';
  static const String issuesCollection = 'issues';
  static const String notificationsCollection = 'notifications';

  final FirebaseFirestore? _firestore;

  String? lastErrorMessage;

  FirebaseFirestore? get _db {
    if (_firestore != null) return _firestore;
    if (!FirebaseBootstrap.isInitialized) return null;
    return FirebaseFirestore.instance;
  }

  Future<T?> _guard<T>(Future<T?> Function(FirebaseFirestore db) action) async {
    final db = _db;
    if (db == null) return null;
    try {
      lastErrorMessage = null;
      return await action(db);
    } catch (error) {
      lastErrorMessage = AppErrorHandler.friendlyMessage(error);
      debugPrint('FirestoreService error: $lastErrorMessage');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // USERS COLLECTION CRUD (`users/{email}`)
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _userToMap(AuthUser user) => {
    'name': user.name,
    'email': user.email.toLowerCase(),
    'district': user.district,
    'avatarIndex': user.avatarIndex,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Create a user document in `users`.
  Future<void> createUser(AuthUser user) async {
    await _guard(
      (db) => db
          .collection(usersCollection)
          .doc(user.email.toLowerCase())
          .set({
            ..._userToMap(user),
            'createdAt': FieldValue.serverTimestamp(),
          }),
    );
  }

  /// Read a single user document from `users`.
  Future<Map<String, dynamic>?> getUser(String email) async {
    return _guard((db) async {
      final snapshot = await db
          .collection(usersCollection)
          .doc(email.toLowerCase())
          .get();
      return snapshot.data();
    });
  }

  /// Stream all documents in `users`.
  Stream<QuerySnapshot<Map<String, dynamic>>>? watchUsers() {
    final db = _db;
    if (db == null) return null;
    return db.collection(usersCollection).snapshots();
  }

  /// Update an existing user document in `users`.
  Future<void> updateUser(AuthUser user) async {
    await _guard(
      (db) => db
          .collection(usersCollection)
          .doc(user.email.toLowerCase())
          .set(_userToMap(user), SetOptions(merge: true)),
    );
  }

  /// Delete a user document from `users`.
  Future<void> deleteUser(String email) async {
    await _guard(
      (db) => db
          .collection(usersCollection)
          .doc(email.toLowerCase())
          .delete(),
    );
  }

  Future<void> saveUserProfile(AuthUser user) => updateUser(user);

  // ---------------------------------------------------------------------------
  // OPPORTUNITIES COLLECTION CRUD (`opportunities/{id}`)
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _opportunityToMap(LanguageOpportunity opportunity) => {
    'id': opportunity.id,
    'title': opportunity.title,
    'language': opportunity.language,
    'category': opportunity.category,
    'level': opportunity.level,
    'schedule': opportunity.schedule,
    'location': opportunity.location,
    'description': opportunity.description,
    'outcome': opportunity.outcome,
    'requirements': opportunity.requirements,
    'availability': opportunity.availability,
    'participantsCount': opportunity.participantsCount,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Create a new opportunity document in `opportunities`.
  Future<void> createOpportunity(LanguageOpportunity opportunity) async {
    await _guard(
      (db) => db.collection(opportunitiesCollection).doc(opportunity.id).set({
        ..._opportunityToMap(opportunity),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  /// Read a single opportunity document by ID.
  Future<Map<String, dynamic>?> getOpportunity(String id) async {
    return _guard((db) async {
      final snapshot = await db
          .collection(opportunitiesCollection)
          .doc(id)
          .get();
      return snapshot.data();
    });
  }

  /// Read all opportunities from `opportunities`.
  Future<List<Map<String, dynamic>>> getOpportunities() async {
    final result = await _guard((db) async {
      final snapshot = await db.collection(opportunitiesCollection).get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
    return result ?? const [];
  }

  /// Stream all opportunities in real time.
  Stream<QuerySnapshot<Map<String, dynamic>>>? watchOpportunities() {
    final db = _db;
    if (db == null) return null;
    return db.collection(opportunitiesCollection).snapshots();
  }

  /// Update an existing opportunity document in `opportunities`.
  Future<void> updateOpportunity(LanguageOpportunity opportunity) async {
    await _guard(
      (db) => db
          .collection(opportunitiesCollection)
          .doc(opportunity.id)
          .set(_opportunityToMap(opportunity), SetOptions(merge: true)),
    );
  }

  /// Delete an opportunity document from `opportunities`.
  Future<void> deleteOpportunity(String id) async {
    await _guard(
      (db) => db.collection(opportunitiesCollection).doc(id).delete(),
    );
  }

  Future<void> saveOpportunity(LanguageOpportunity opportunity) =>
      updateOpportunity(opportunity);

  // ---------------------------------------------------------------------------
  // PARTICIPANT REQUESTS COLLECTION CRUD (`participant_requests/{id}`)
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _requestToMap(ConnectionRequest request) => {
    'id': request.id,
    'participantName': request.participantName,
    'opportunityTitle': request.opportunityTitle,
    'message': request.message,
    'direction': request.direction.name,
    'status': request.status.name,
    'statusNote': request.statusNote,
    'createdAt': Timestamp.fromDate(request.createdAt),
    'updatedAt': Timestamp.fromDate(request.updatedAt),
  };

  /// Create a new participant request in `participant_requests`.
  Future<void> createParticipantRequest(ConnectionRequest request) async {
    await _guard(
      (db) => db
          .collection(participantRequestsCollection)
          .doc(request.id)
          .set(_requestToMap(request)),
    );
  }

  /// Read a single participant request by ID.
  Future<Map<String, dynamic>?> getParticipantRequest(String id) async {
    return _guard((db) async {
      final snapshot = await db
          .collection(participantRequestsCollection)
          .doc(id)
          .get();
      return snapshot.data();
    });
  }

  /// Read all participant requests.
  Future<List<Map<String, dynamic>>> getParticipantRequests() async {
    final result = await _guard((db) async {
      final snapshot = await db.collection(participantRequestsCollection).get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
    return result ?? const [];
  }

  /// Stream all participant requests in real time.
  Stream<QuerySnapshot<Map<String, dynamic>>>? watchParticipantRequests() {
    final db = _db;
    if (db == null) return null;
    return db.collection(participantRequestsCollection).snapshots();
  }

  /// Update an entire participant request document.
  Future<void> updateParticipantRequest(ConnectionRequest request) async {
    await _guard(
      (db) => db
          .collection(participantRequestsCollection)
          .doc(request.id)
          .set(_requestToMap(request), SetOptions(merge: true)),
    );
  }

  /// Update only the status and status note of a participant request.
  Future<void> updateParticipantRequestStatus({
    required String id,
    required ConnectionStatus status,
    required String statusNote,
  }) async {
    await _guard(
      (db) => db.collection(participantRequestsCollection).doc(id).update({
        'status': status.name,
        'statusNote': statusNote,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  /// Delete a participant request document.
  Future<void> deleteParticipantRequest(String id) async {
    await _guard(
      (db) => db.collection(participantRequestsCollection).doc(id).delete(),
    );
  }

  Future<void> saveConnectionRequest(ConnectionRequest request) =>
      updateParticipantRequest(request);

  Stream<QuerySnapshot<Map<String, dynamic>>>? watchConnectionRequests() =>
      watchParticipantRequests();

  // ---------------------------------------------------------------------------
  // CIVIC ISSUES & NOTIFICATIONS HELPERS
  // ---------------------------------------------------------------------------

  Future<void> saveCivicIssue(CivicIssue issue) async {
    await _guard(
      (db) => db.collection(issuesCollection).doc(issue.id).set({
        'id': issue.id,
        'title': issue.title,
        'description': issue.description,
        'category': issue.category,
        'location': issue.location,
        'status': issue.status.name,
        'createdAt': Timestamp.fromDate(issue.createdAt),
        'upvotes': issue.upvotes,
      }, SetOptions(merge: true)),
    );
  }

  Future<void> saveNotification(AppNotification notification) async {
    await _guard(
      (db) => db.collection(notificationsCollection).doc(notification.id).set({
        'id': notification.id,
        'title': notification.title,
        'message': notification.message,
        'createdAt': Timestamp.fromDate(notification.createdAt),
        'isRead': notification.isRead,
      }, SetOptions(merge: true)),
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>? watchNotifications() {
    final db = _db;
    if (db == null) return null;
    return db.collection(notificationsCollection).snapshots();
  }
}
