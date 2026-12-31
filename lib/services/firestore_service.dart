import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';
import '../models/civic_issue.dart';
import '../models/connection_request.dart';
import '../models/language_opportunity.dart';
import 'auth_service.dart';
import 'firebase_bootstrap.dart';

/// Connects CiviSpeak domain models to Cloud Firestore collections.
///
/// Operations safely no-op when Firebase is not yet configured with live
/// project credentials so local demo mode and widget tests stay resilient.
class FirestoreService {
  FirestoreService([this._firestore]);

  final FirebaseFirestore? _firestore;

  FirebaseFirestore? get _db {
    if (_firestore != null) return _firestore;
    if (!FirebaseBootstrap.isInitialized) return null;
    return FirebaseFirestore.instance;
  }

  Future<void> saveUserProfile(AuthUser user) async {
    final db = _db;
    if (db == null) return;
    await db.collection('users').doc(user.email.toLowerCase()).set({
      'name': user.name,
      'email': user.email.toLowerCase(),
      'district': user.district,
      'avatarIndex': user.avatarIndex,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveCivicIssue(CivicIssue issue) async {
    final db = _db;
    if (db == null) return;
    await db.collection('issues').doc(issue.id).set({
      'id': issue.id,
      'title': issue.title,
      'description': issue.description,
      'category': issue.category,
      'location': issue.location,
      'status': issue.status.name,
      'createdAt': Timestamp.fromDate(issue.createdAt),
      'upvotes': issue.upvotes,
    }, SetOptions(merge: true));
  }

  Future<void> saveOpportunity(LanguageOpportunity opportunity) async {
    final db = _db;
    if (db == null) return;
    await db.collection('opportunities').doc(opportunity.id).set({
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
    }, SetOptions(merge: true));
  }

  Future<void> saveConnectionRequest(ConnectionRequest request) async {
    final db = _db;
    if (db == null) return;
    await db.collection('connection_requests').doc(request.id).set({
      'id': request.id,
      'participantName': request.participantName,
      'opportunityTitle': request.opportunityTitle,
      'message': request.message,
      'direction': request.direction.name,
      'status': request.status.name,
      'statusNote': request.statusNote,
      'createdAt': Timestamp.fromDate(request.createdAt),
      'updatedAt': Timestamp.fromDate(request.updatedAt),
    }, SetOptions(merge: true));
  }

  Future<void> saveNotification(AppNotification notification) async {
    final db = _db;
    if (db == null) return;
    await db.collection('notifications').doc(notification.id).set({
      'id': notification.id,
      'title': notification.title,
      'message': notification.message,
      'createdAt': Timestamp.fromDate(notification.createdAt),
      'isRead': notification.isRead,
    }, SetOptions(merge: true));
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>? watchOpportunities() {
    final db = _db;
    if (db == null) return null;
    return db.collection('opportunities').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>? watchConnectionRequests() {
    final db = _db;
    if (db == null) return null;
    return db.collection('connection_requests').snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>? watchNotifications() {
    final db = _db;
    if (db == null) return null;
    return db.collection('notifications').snapshots();
  }
}
