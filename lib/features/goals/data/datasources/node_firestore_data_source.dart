import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/goal_node.dart';
import '../models/goal_node_map.dart';
import 'node_data_source.dart';

/// One person's nodes in `users/{uid}/nodes`. Firestore keeps a copy on the
/// phone and sends changes when there is a connection.
class NodeFirestoreDataSource implements NodeDataSource {
  NodeFirestoreDataSource(this._firestore, String userId)
    : _nodes = _firestore.collection('users').doc(userId).collection('nodes');

  /// Firestore takes at most 500 writes at a time.
  static const _batchSize = 450;

  final FirebaseFirestore _firestore;
  final CollectionReference<Map<String, dynamic>> _nodes;

  @override
  Stream<List<GoalNode>> watchNodes() => _nodes.snapshots().map(_read);

  /// Reads the phone's copy, which [watchNodes] keeps current. Asking the
  /// server would stall every change while offline.
  @override
  Future<List<GoalNode>> getNodes() async =>
      _read(await _nodes.get(const GetOptions(source: Source.cache)));

  @override
  String newId() => _nodes.doc().id;

  @override
  Future<void> save(Iterable<GoalNode> nodes) async {
    for (final chunk in nodes.slicesOf(_batchSize)) {
      final batch = _firestore.batch();
      for (final node in chunk) {
        batch.set(_nodes.doc(node.id), GoalNodeMap.write(node));
      }
      _send(batch);
    }
  }

  @override
  Future<void> delete(Iterable<String> ids) async {
    for (final chunk in ids.slicesOf(_batchSize)) {
      final batch = _firestore.batch();
      for (final id in chunk) {
        batch.delete(_nodes.doc(id));
      }
      _send(batch);
    }
  }

  @override
  Future<void> deleteEverything() async {
    // So a goal still on its way cannot arrive after the rest are gone.
    await _firestore.waitForPendingWrites();
    final stored = await _nodes.get(const GetOptions(source: Source.server));
    for (final chunk in stored.docs.slicesOf(_batchSize)) {
      final batch = _firestore.batch();
      for (final doc in chunk) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  /// The write is on the phone at once. Its future completes only when the
  /// server has it, which offline is never, so nothing waits for it.
  void _send(WriteBatch batch) {
    unawaited(
      batch.commit().catchError((Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      }),
    );
  }

  List<GoalNode> _read(QuerySnapshot<Map<String, dynamic>> snapshot) => [
    for (final doc in snapshot.docs) GoalNodeMap.read(doc.id, doc.data()),
  ];
}

extension _Slices<T> on Iterable<T> {
  Iterable<List<T>> slicesOf(int size) sync* {
    final all = toList();
    for (var start = 0; start < all.length; start += size) {
      yield all.sublist(
        start,
        start + size > all.length ? all.length : start + size,
      );
    }
  }
}
