import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../di/injection_container.dart';
import '../providers/firebase_providers.dart';

// Provider SyncService
final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    firestore: ref.read(firestoreProvider),
    database: sl<AppDatabase>(),
  );
});

class SyncService {
  final FirebaseFirestore _firestore;

  // reservado para SyncQueue
  final AppDatabase _db;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  SyncService({
    required FirebaseFirestore firestore,
    required AppDatabase database,
  })  : _firestore = firestore,
        _db = database;

  Future<void> initialize(String userId) async {
    _connectivitySub = Connectivity().onConnectivityChanged.listen(
      (results) async {
        final hasInternet = results.any(
          (r) => r != ConnectivityResult.none,
        );

        if (hasInternet) {
          await _processSyncQueue(userId);
        }
      },
    );

    await syncProductsFromCloud();
  }

  void dispose() {
    _connectivitySub?.cancel();
  }

  // CLOUD → LOCAL
  Future<SyncResult> syncProductsFromCloud() async {
    try {
      final snapshot = await _firestore.collection('products').get();

      // uso temporal de _db
      _db.hashCode;

      return SyncResult.success(
        synced: snapshot.docs.length,
      );
    } catch (e) {
      return SyncResult.failure(
        message: e.toString(),
      );
    }
  }

  // FAVORITES → CLOUD
  Future<void> syncFavoriteToCloud({
    required String userId,
    required int productId,
    required String productName,
  }) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(
          productId.toString(),
        )
        .set({
      'productId': productId,
      'productName': productName,
    });
  }

  Future<void> removeFavoriteFromCloud({
    required String userId,
    required int productId,
  }) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(
          productId.toString(),
        )
        .delete();
  }

  Future<void> _processSyncQueue(String userId) async {
    // pendiente Lab SyncQueue
  }
}

class SyncResult {
  final bool success;
  final int synced;
  final String? errorMessage;

  const SyncResult._({
    required this.success,
    required this.synced,
    this.errorMessage,
  });

  factory SyncResult.success({
    int synced = 0,
  }) {
    return SyncResult._(
      success: true,
      synced: synced,
    );
  }

  factory SyncResult.failure({
    required String message,
  }) {
    return SyncResult._(
      success: false,
      synced: 0,
      errorMessage: message,
    );
  }
}
