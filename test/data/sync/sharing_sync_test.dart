import 'package:ceyiz_defteri/data/drift/app_database.dart' show AppDatabase;
import 'package:ceyiz_defteri/data/models/app_user.dart';
import 'package:ceyiz_defteri/data/models/item.dart';
import 'package:ceyiz_defteri/data/models/space_sharing.dart';
import 'package:ceyiz_defteri/data/repository/cloud_sharing_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_budget_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_category_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_item_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_space_repository.dart';
import 'package:ceyiz_defteri/data/sync/remote_store.dart';
import 'package:ceyiz_defteri/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_cloud.dart';

const ayse = AppUser(id: 'ayse', displayName: 'Ayşe');
const mehmet = AppUser(id: 'mehmet', displayName: 'Mehmet');

/// One phone: its own database, signed in as [user], talking to [cloud].
class Phone {
  Phone(FakeCloud cloud, AppUser user, {DateTime Function()? clock})
    : db = AppDatabase(NativeDatabase.memory()),
      auth = FakeAuthRepository(user: user),
      remote = FakeCloudClient(cloud, user.id) {
    spaces = DriftSpaceRepository(db);
    sharing = CloudSharingRepository(
      database: db,
      remote: remote,
      auth: auth,
      spaces: spaces,
      isAvailable: true,
      clock: clock,
    );
    items = DriftItemRepository(db);
    categories = DriftCategoryRepository(db);
    budgets = DriftBudgetRepository(db);
  }

  final AppDatabase db;
  final FakeAuthRepository auth;
  final FakeCloudClient remote;
  late final DriftSpaceRepository spaces;
  late final CloudSharingRepository sharing;
  late final DriftItemRepository items;
  late final DriftCategoryRepository categories;
  late final DriftBudgetRepository budgets;
  SyncEngine? engine;

  Future<String> home({List<String> items = const []}) =>
      spaces.ensureLocalSpace(
        name: 'Çeyizim',
        seeds: [
          (
            name: 'Mutfak',
            icon: 'kitchen',
            items: [for (final name in items) (name: name, quantity: 1)],
          ),
        ],
      );

  Future<String> current() async =>
      await spaces.watchSelectedSpaceId().first ?? await home();

  Future<void> startSync(String spaceId) async {
    await engine?.stop();
    engine = SyncEngine(
      database: db,
      remote: remote,
      spaceId: spaceId,
      pushDelay: Duration.zero,
      retryDelay: const Duration(milliseconds: 10),
    );
    await engine!.start();
  }

  Future<List<Item>> itemsIn(String spaceId) =>
      items.watchItems(spaceId).first;

  Future<void> close() async {
    await engine?.stop();
    await db.close();
  }
}

/// Lets queued pushes and the cloud's events reach every phone.
Future<void> settle(List<Phone> phones) async {
  for (var round = 0; round < 4; round++) {
    for (final phone in phones) {
      await phone.engine?.settle();
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  // Two phones means two databases in one test.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakeCloud cloud;
  late Phone a;
  late Phone b;

  setUp(() {
    cloud = FakeCloud();
    a = Phone(cloud, ayse);
    b = Phone(cloud, mehmet);
  });

  tearDown(() async {
    await a.close();
    await b.close();
  });

  /// Ayşe shares her list, Mehmet joins it, both sync.
  Future<String> shareAndJoin({List<String> items = const ['Tencere']}) async {
    final spaceId = await a.home(items: items);
    await b.home(items: ['Mehmet’in kendi eşyası']);
    final invite = await a.sharing.createInvite(spaceId);
    await a.startSync(spaceId);
    final joined = await b.sharing.joinWithCode(invite.code);
    await b.startSync(joined);
    await settle([a, b]);
    return spaceId;
  }

  group('invites', () {
    test('sharing copies the space to the cloud with its owner', () async {
      final spaceId = await a.home(items: ['Tencere']);
      final invite = await a.sharing.createInvite(spaceId);

      expect(invite.code, hasLength(6));
      expect(cloud.invites[invite.code]!.spaceId, spaceId);
      expect(cloud.spaces[spaceId]!.memberIds, ['ayse']);
      expect(cloud.spaces[spaceId]!.ownerId, 'ayse');

      final sharingState = await a.spaces.watchSharing(spaceId).first;
      expect(sharingState.isShared, isTrue);
      expect(sharingState.members.single.displayName, 'Ayşe');

      await a.startSync(spaceId);
      await settle([a]);
      expect(cloud.docs['$spaceId/items'], hasLength(1));
      expect(cloud.docs['$spaceId/categories'], hasLength(1));
    });

    test('joining shows the shared list instead of your own', () async {
      final spaceId = await shareAndJoin(items: ['Tencere', 'Çatal']);

      expect(await b.current(), spaceId);
      final names = [for (final i in await b.itemsIn(spaceId)) i.name];
      expect(names, unorderedEquals(['Tencere', 'Çatal']));

      // Ayşe sees Mehmet as a member, with his name.
      final members = (await a.spaces.watchSharing(spaceId).first).members;
      expect([for (final m in members) m.displayName], ['Ayşe', 'Mehmet']);
      expect(members.first.isOwner, isTrue);
    });

    test('codes are read without case, spaces or the dash', () async {
      final spaceId = await a.home();
      final invite = await a.sharing.createInvite(spaceId);
      final typed =
          '${invite.code.substring(0, 3).toLowerCase()} - '
          '${invite.code.substring(3)}';
      expect(await b.sharing.joinWithCode(typed), spaceId);
    });

    test('a wrong code is refused', () async {
      await a.home();
      await expectLater(
        b.sharing.joinWithCode('AAA-AAA'),
        throwsA(
          isA<SharingException>().having(
            (e) => e.error,
            'error',
            SharingError.invalidCode,
          ),
        ),
      );
      await expectLater(
        b.sharing.joinWithCode('kısa'),
        throwsA(
          isA<SharingException>().having(
            (e) => e.error,
            'error',
            SharingError.invalidCode,
          ),
        ),
      );
    });

    test('a code older than seven days is refused', () async {
      var now = DateTime(2026, 11, 1);
      final owner = Phone(cloud, ayse, clock: () => now);
      final joiner = Phone(cloud, mehmet, clock: () => now);
      addTearDown(owner.close);
      addTearDown(joiner.close);
      final invite = await owner.sharing.createInvite(await owner.home());

      now = now.add(const Duration(days: 8));
      await expectLater(
        joiner.sharing.joinWithCode(invite.code),
        throwsA(
          isA<SharingException>().having(
            (e) => e.error,
            'error',
            SharingError.expiredCode,
          ),
        ),
      );
    });

    test('signing in is needed to share', () async {
      final spaceId = await a.home();
      await a.auth.signOut();
      await expectLater(
        a.sharing.createInvite(spaceId),
        throwsA(
          isA<SharingException>().having(
            (e) => e.error,
            'error',
            SharingError.notSignedIn,
          ),
        ),
      );
    });

    test('being offline is reported, and the list stays local', () async {
      final spaceId = await a.home();
      cloud.offline = true;
      await expectLater(
        a.sharing.createInvite(spaceId),
        throwsA(
          isA<SharingException>().having(
            (e) => e.error,
            'error',
            SharingError.network,
          ),
        ),
      );
      expect((await a.spaces.watchSharing(spaceId).first).isShared, isFalse);
    });
  });

  group('sync', () {
    test('changes on one phone reach the other', () async {
      final spaceId = await shareAndJoin();
      final tencere = (await b.itemsIn(spaceId)).single;

      // Mehmet buys it, Ayşe sees it.
      await b.items.markBought(tencere.id, paidPrice: 125000);
      await settle([a, b]);
      final onA = (await a.itemsIn(spaceId)).single;
      expect(onA.status, ItemStatus.bought);
      expect(onA.paidPrice, 125000);

      // Ayşe adds an item and sets the budget, Mehmet sees them.
      final category = (await a.categories.watchCategories(spaceId).first)
          .single;
      await a.items.createItem(
        spaceId,
        ItemInput(categoryId: category.id, name: 'Nevresim'),
      );
      await a.budgets.setTotalBudget(spaceId, 5000000);
      await settle([a, b]);
      expect(
        [for (final i in await b.itemsIn(spaceId)) i.name],
        unorderedEquals(['Tencere', 'Nevresim']),
      );
      expect(await b.budgets.watchTotalBudget(spaceId).first, 5000000);
    });

    test('a new category and its items reach the other phone', () async {
      final spaceId = await shareAndJoin(items: []);
      final banyo = await b.categories.createCategory(
        spaceId: spaceId,
        name: 'Banyo',
        icon: 'bathtub',
      );
      await b.items.createItem(
        spaceId,
        ItemInput(categoryId: banyo.id, name: 'Havlu'),
      );
      await settle([a, b]);
      final names = [
        for (final c in await a.categories.watchCategories(spaceId).first)
          c.name,
      ];
      expect(names, contains('Banyo'));
      expect((await a.itemsIn(spaceId)).single.name, 'Havlu');
    });

    test('deleting on one phone deletes on the other', () async {
      final spaceId = await shareAndJoin();
      final item = (await a.itemsIn(spaceId)).single;
      await a.items.deleteItem(item.id);
      await settle([a, b]);
      expect(await b.itemsIn(spaceId), isEmpty);
    });

    test('when both edit the same item, the later edit wins', () async {
      final spaceId = await shareAndJoin();
      final item = (await a.itemsIn(spaceId)).single;
      final input = ItemInput(categoryId: item.categoryId, name: item.name);

      cloud.offline = true;
      await a.items.updateItem(item.id, input.copyWithName('Tencere A'));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await b.items.updateItem(item.id, input.copyWithName('Tencere B'));
      await settle([a, b]);
      cloud.offline = false;
      // The engines retry the failed pushes by themselves.
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await settle([a, b]);

      expect((await a.itemsIn(spaceId)).single.name, 'Tencere B');
      expect((await b.itemsIn(spaceId)).single.name, 'Tencere B');
    });

    test('items that arrive before their category wait for it', () async {
      final spaceId = await shareAndJoin(items: []);
      // Write the item first, then its category, straight to the cloud.
      cloud.actingAs = 'ayse';
      final now = DateTime.now().millisecondsSinceEpoch;
      await cloud.upsertDocs(spaceId, SyncEngine.itemsCollection, [
        (
          id: 'i-late',
          data: {
            'categoryId': 'c-late',
            'name': 'Masa örtüsü',
            'quantity': 1,
            'status': 'planned',
            'createdAt': now,
            'isDeleted': false,
            'updatedAt': now,
          },
        ),
      ]);
      await settle([b]);
      await cloud.upsertDocs(spaceId, SyncEngine.categoriesCollection, [
        (
          id: 'c-late',
          data: {
            'name': 'Salon',
            'icon': 'chair',
            'sortOrder': 5,
            'isDeleted': false,
            'updatedAt': now,
          },
        ),
      ]);
      await settle([b]);
      expect((await b.itemsIn(spaceId)).single.name, 'Masa örtüsü');
    });

    test('pushes only what changed since the last push', () async {
      final spaceId = await shareAndJoin(items: ['Tencere', 'Çatal']);
      final writes = <String>[];
      final spy = _SpyRemote(a.remote, writes);
      await a.engine!.stop();
      a.engine = SyncEngine(
        database: a.db,
        remote: spy,
        spaceId: spaceId,
        pushDelay: Duration.zero,
      );
      await a.engine!.start();
      await settle([a]);
      // After a restart, rows that came from Mehmet may be sent back once.
      expect(writes, everyElement(startsWith('members/')));
      writes.clear();

      final item = (await a.itemsIn(spaceId)).first;
      await a.items.markBought(item.id, paidPrice: null);
      await settle([a]);
      expect(writes, ['items/${item.id}']);
    });
  });

  group('leaving', () {
    test('the joiner leaves and goes back to their own list', () async {
      final spaceId = await shareAndJoin();
      await b.engine!.stop();
      await b.sharing.leaveSpace(spaceId);

      final home = await b.current();
      expect(home, isNot(spaceId));
      expect(
        [for (final i in await b.itemsIn(home)) i.name],
        ['Mehmet’in kendi eşyası'],
      );
      expect(cloud.spaces[spaceId]!.memberIds, ['ayse']);
      await settle([a]);
      final members = (await a.spaces.watchSharing(spaceId).first).members;
      expect([for (final m in members) m.userId], ['ayse']);
    });

    test('the owner cannot leave', () async {
      final spaceId = await shareAndJoin();
      await expectLater(
        a.sharing.leaveSpace(spaceId),
        throwsA(
          isA<SharingException>().having(
            (e) => e.error,
            'error',
            SharingError.ownerCannotLeave,
          ),
        ),
      );
    });
  });
}

extension on ItemInput {
  ItemInput copyWithName(String name) => ItemInput(
    categoryId: categoryId,
    name: name,
    quantity: quantity,
    plannedPrice: plannedPrice,
    paidPrice: paidPrice,
    note: note,
  );
}

class _SpyRemote implements RemoteStore {
  _SpyRemote(this._inner, this.writes);

  final RemoteStore _inner;
  final List<String> writes;

  @override
  Future<void> upsertDocs(
    String spaceId,
    String collection,
    List<RemoteDoc> docs,
  ) {
    writes.addAll([for (final d in docs) '$collection/${d.id}']);
    return _inner.upsertDocs(spaceId, collection, docs);
  }

  @override
  Stream<List<RemoteDoc>> watchDocs(String spaceId, String collection) =>
      _inner.watchDocs(spaceId, collection);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
