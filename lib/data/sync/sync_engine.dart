import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../drift/app_database.dart' as db;
import 'remote_store.dart';

/// Keeps one shared space in step between the local database and the
/// cloud.
///
/// The local database stays the source of truth: screens read and write it
/// as before, and the engine copies changes both ways. When the same row
/// changed on two phones, the later `updatedAt` wins. Photos are not
/// synced yet.
class SyncEngine {
  SyncEngine({
    required db.AppDatabase database,
    required this._remote,
    required this.spaceId,
    this.pushDelay = const Duration(milliseconds: 400),
    this.retryDelay = const Duration(seconds: 30),
  }) : _db = database;

  static const categoriesCollection = 'categories';
  static const itemsCollection = 'items';
  static const budgetCollection = 'budget';
  static const membersCollection = 'members';

  /// Collections in the order they are pushed, so a category reaches the
  /// cloud before its items.
  static const collections = [
    membersCollection,
    categoriesCollection,
    itemsCollection,
    budgetCollection,
  ];

  /// Document id of the single budget document of a space.
  static const budgetDocId = 'budget';

  final db.AppDatabase _db;
  final RemoteStore _remote;
  final String spaceId;
  final Duration pushDelay;

  /// Wait before pushing again after a failed push.
  final Duration retryDelay;

  /// Rows written from the cloud, as `collection/id@updatedAt`, so they are
  /// not pushed straight back.
  final _applied = <String>{};

  /// Items that arrived before their category.
  final _waitingItems = <String, RemoteDoc>{};

  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _pushTimer;
  Future<void> _queue = Future.value();
  bool _running = false;

  String get _lastPushKey => 'sync.lastPush.$spaceId';

  Future<void> start() async {
    if (_running) return;
    _running = true;
    _subscriptions.add(
      _db
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              _db.categories,
              _db.items,
              _db.budgets,
              _db.spaceMembers,
            ]),
          )
          .listen((_) => _schedulePush()),
    );
    for (final collection in collections) {
      _subscriptions.add(
        _remote
            .watchDocs(spaceId, collection)
            .listen(
              (docs) => _enqueue(() => _apply(collection, docs)),
              onError: (Object e) => debugPrint('sync: watch $collection: $e'),
            ),
      );
    }
    _enqueue(_push);
    await _queue;
  }

  Future<void> stop() async {
    _running = false;
    _pushTimer?.cancel();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    await _queue;
  }

  /// Pushes pending changes now and waits until all queued work is done.
  @visibleForTesting
  Future<void> settle() async {
    if (_pushTimer?.isActive ?? false) {
      _pushTimer!.cancel();
      _enqueue(_push);
    }
    await _queue;
  }

  void _schedulePush([Duration? delay]) {
    if (!_running) return;
    _pushTimer?.cancel();
    _pushTimer = Timer(delay ?? pushDelay, () => _enqueue(_push));
  }

  void _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) async {
      if (!_running) return;
      try {
        await task();
      } on Object catch (e) {
        debugPrint('sync: $e');
        // Try again later; a new local change also tries again sooner.
        if (task == _push) _schedulePush(retryDelay);
      }
    });
  }

  // ---------------------------------------------------------------------
  // Push

  Future<void> _push() async {
    final since = int.tryParse(await _db.readSetting(_lastPushKey) ?? '') ?? 0;
    var newest = since;

    Future<void> send(
      String collection,
      Iterable<(RemoteDoc, DateTime)> rows,
    ) async {
      final docs = <RemoteDoc>[];
      for (final (doc, updatedAt) in rows) {
        final micros = updatedAt.microsecondsSinceEpoch;
        if (micros <= since) continue;
        if (_applied.contains(_tag(collection, doc.id, updatedAt))) continue;
        docs.add(doc);
        if (micros > newest) newest = micros;
      }
      if (docs.isNotEmpty) {
        await _remote.upsertDocs(spaceId, collection, docs);
      }
    }

    final members = await (_db.select(
      _db.spaceMembers,
    )..where((m) => m.spaceId.equals(spaceId))).get();
    await send(membersCollection, [
      for (final m in members) (memberToDoc(m), m.updatedAt),
    ]);

    final categories = await (_db.select(
      _db.categories,
    )..where((c) => c.spaceId.equals(spaceId))).get();
    await send(categoriesCollection, [
      for (final c in categories) (categoryToDoc(c), c.updatedAt),
    ]);

    final items = await (_db.select(
      _db.items,
    )..where((i) => i.spaceId.equals(spaceId))).get();
    await send(itemsCollection, [
      for (final i in items) (itemToDoc(i), i.updatedAt),
    ]);

    final budget = await (_db.select(
      _db.budgets,
    )..where((b) => b.spaceId.equals(spaceId))).getSingleOrNull();
    await send(budgetCollection, [
      if (budget != null) (budgetToDoc(budget), budget.updatedAt),
    ]);

    if (newest != since) {
      await _db.writeSetting(_lastPushKey, '$newest');
    }
  }

  // ---------------------------------------------------------------------
  // Pull

  Future<void> _apply(String collection, List<RemoteDoc> docs) async {
    if (docs.isEmpty) return;
    await _db.transaction(() async {
      for (final doc in docs) {
        switch (collection) {
          case membersCollection:
            await _applyMember(doc);
          case categoriesCollection:
            await _applyCategory(doc);
          case itemsCollection:
            await _applyItem(doc);
          case budgetCollection:
            await _applyBudget(doc);
        }
      }
      if (collection == categoriesCollection && _waitingItems.isNotEmpty) {
        final waiting = [..._waitingItems.values];
        _waitingItems.clear();
        for (final doc in waiting) {
          await _applyItem(doc);
        }
      }
    });
  }

  bool _isNewer(DateTime remote, DateTime? local) =>
      local == null || remote.isAfter(local);

  void _remember(String collection, String id, DateTime updatedAt) =>
      _applied.add(_tag(collection, id, updatedAt));

  Future<void> _applyMember(RemoteDoc doc) async {
    final updatedAt = _time(doc.data['updatedAt']);
    final local =
        await (_db.select(_db.spaceMembers)..where(
              (m) => m.spaceId.equals(spaceId) & m.userId.equals(doc.id),
            ))
            .getSingleOrNull();
    if (!_isNewer(updatedAt, local?.updatedAt)) return;
    await _db
        .into(_db.spaceMembers)
        .insertOnConflictUpdate(memberFromDoc(spaceId, doc));
    _remember(membersCollection, doc.id, updatedAt);
  }

  Future<void> _applyCategory(RemoteDoc doc) async {
    final updatedAt = _time(doc.data['updatedAt']);
    final local = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(doc.id))).getSingleOrNull();
    if (!_isNewer(updatedAt, local?.updatedAt)) return;
    await _db
        .into(_db.categories)
        .insertOnConflictUpdate(categoryFromDoc(spaceId, doc));
    _remember(categoriesCollection, doc.id, updatedAt);
  }

  Future<void> _applyItem(RemoteDoc doc) async {
    final updatedAt = _time(doc.data['updatedAt']);
    final local = await (_db.select(
      _db.items,
    )..where((i) => i.id.equals(doc.id))).getSingleOrNull();
    if (!_isNewer(updatedAt, local?.updatedAt)) return;
    final categoryId = doc.data['categoryId'] as String?;
    final category = categoryId == null
        ? null
        : await (_db.select(
            _db.categories,
          )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
    if (category == null) {
      _waitingItems[doc.id] = doc;
      return;
    }
    await _db.into(_db.items).insertOnConflictUpdate(itemFromDoc(spaceId, doc));
    _remember(itemsCollection, doc.id, updatedAt);
  }

  Future<void> _applyBudget(RemoteDoc doc) async {
    final updatedAt = _time(doc.data['updatedAt']);
    final local = await (_db.select(
      _db.budgets,
    )..where((b) => b.spaceId.equals(spaceId))).getSingleOrNull();
    if (!_isNewer(updatedAt, local?.updatedAt)) return;
    await _db
        .into(_db.budgets)
        .insertOnConflictUpdate(budgetFromDoc(spaceId, doc));
    _remember(budgetCollection, budgetDocId, updatedAt);
  }
}

// -----------------------------------------------------------------------
// Row <-> document conversion. Times are milliseconds since epoch.

String _tag(String collection, String id, DateTime updatedAt) =>
    '$collection/$id@${updatedAt.millisecondsSinceEpoch}';

int _ms(DateTime time) => time.millisecondsSinceEpoch;

DateTime _time(Object? value) =>
    DateTime.fromMillisecondsSinceEpoch((value as num?)?.toInt() ?? 0);

int? _int(Object? value) => (value as num?)?.toInt();

bool _bool(Object? value) => value == true;

RemoteDoc memberToDoc(db.SpaceMember m) => (
  id: m.userId,
  data: {
    'displayName': m.displayName,
    'joinedAt': _ms(m.joinedAt),
    'isDeleted': m.isDeleted,
    'updatedAt': _ms(m.updatedAt),
  },
);

db.SpaceMembersCompanion memberFromDoc(String spaceId, RemoteDoc doc) =>
    db.SpaceMembersCompanion.insert(
      spaceId: spaceId,
      userId: doc.id,
      displayName: Value(doc.data['displayName'] as String?),
      joinedAt: Value(_time(doc.data['joinedAt'])),
      isDeleted: Value(_bool(doc.data['isDeleted'])),
      updatedAt: Value(_time(doc.data['updatedAt'])),
    );

@visibleForTesting
RemoteDoc categoryToDoc(db.Category c) => (
  id: c.id,
  data: {
    'name': c.name,
    'icon': c.icon,
    'sortOrder': c.sortOrder,
    'isDeleted': c.isDeleted,
    'updatedAt': _ms(c.updatedAt),
  },
);

db.CategoriesCompanion categoryFromDoc(String spaceId, RemoteDoc doc) =>
    db.CategoriesCompanion.insert(
      id: doc.id,
      spaceId: spaceId,
      name: doc.data['name'] as String? ?? '?',
      icon: Value(doc.data['icon'] as String? ?? 'category'),
      sortOrder: Value(_int(doc.data['sortOrder']) ?? 0),
      isDeleted: Value(_bool(doc.data['isDeleted'])),
      updatedAt: Value(_time(doc.data['updatedAt'])),
    );

@visibleForTesting
RemoteDoc itemToDoc(db.Item i) => (
  id: i.id,
  data: {
    'categoryId': i.categoryId,
    'name': i.name,
    'quantity': i.quantity,
    'plannedPrice': i.plannedPrice,
    'paidPrice': i.paidPrice,
    'status': i.status.name,
    'note': i.note,
    'createdAt': _ms(i.createdAt),
    'isDeleted': i.isDeleted,
    'updatedAt': _ms(i.updatedAt),
  },
);

db.ItemsCompanion itemFromDoc(String spaceId, RemoteDoc doc) {
  final status = db.ItemStatus.values.asNameMap()[doc.data['status']];
  return db.ItemsCompanion.insert(
    id: doc.id,
    spaceId: spaceId,
    categoryId: doc.data['categoryId']! as String,
    name: doc.data['name'] as String? ?? '?',
    quantity: Value(_int(doc.data['quantity']) ?? 1),
    plannedPrice: Value(_int(doc.data['plannedPrice'])),
    paidPrice: Value(_int(doc.data['paidPrice'])),
    status: Value(status ?? db.ItemStatus.planned),
    note: Value(doc.data['note'] as String?),
    createdAt: Value(_time(doc.data['createdAt'])),
    isDeleted: Value(_bool(doc.data['isDeleted'])),
    updatedAt: Value(_time(doc.data['updatedAt'])),
  );
}

@visibleForTesting
RemoteDoc budgetToDoc(db.Budget b) => (
  id: SyncEngine.budgetDocId,
  data: {
    'totalAmount': b.totalAmount,
    'isDeleted': b.isDeleted,
    'updatedAt': _ms(b.updatedAt),
  },
);

db.BudgetsCompanion budgetFromDoc(String spaceId, RemoteDoc doc) =>
    db.BudgetsCompanion.insert(
      spaceId: spaceId,
      totalAmount: Value(_int(doc.data['totalAmount']) ?? 0),
      isDeleted: Value(_bool(doc.data['isDeleted'])),
      updatedAt: Value(_time(doc.data['updatedAt'])),
    );
