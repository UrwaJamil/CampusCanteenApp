import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import 'package:smart_canteen/data/seed_data.dart';
import 'package:smart_canteen/models/address_model.dart';
import 'package:smart_canteen/models/category_model.dart';
import 'package:smart_canteen/models/deal_model.dart';
import 'package:smart_canteen/models/product_model.dart';
import 'package:smart_canteen/models/review_model.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/address_service.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/services/launcher_service.dart';
import 'package:smart_canteen/services/location_service.dart';
import 'package:smart_canteen/services/menu_service.dart';
import 'package:smart_canteen/services/route_service.dart';
import 'package:smart_canteen/services/review_service.dart';
import 'package:smart_canteen/services/seed_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_canteen/views/track_order/track_order_view.dart';
import 'package:smart_canteen/utils/app_constants.dart';
import 'package:smart_canteen/utils/app_strings.dart';
import 'package:smart_canteen/services/order_service.dart';
import 'package:smart_canteen/services/photo_service.dart';
import 'package:smart_canteen/services/profile_service.dart';

/// AuthService without Firebase: a signed-in "Steve Harvey" from Lahore.
class FakeAuthService extends AuthService {
  FakeAuthService({this.signedIn = true});

  bool signedIn;
  int signOutCalls = 0;

  static const user = UserModel(
    uid: 'test-uid',
    fullName: 'Steve Harvey',
    phone: '+923001234567',
    addressLine: 'Address Line 1',
    city: 'Lahore',
    state: 'Punjab',
    zipCode: '54000',
    country: 'Pakistan',
    email: 'steve@example.com',
  );

  @override
  String? get currentUid => signedIn ? user.uid : null;

  /// What getUserData returns (tests can change e.g. defaultPaymentMethod).
  UserModel profile = user;

  @override
  Future<UserModel?> getUserData(String uid) async {
    if (getUserDataFailure != null) throw getUserDataFailure!;
    return profile;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    signedIn = false;
    clearRole();
  }

  // ───────── Sign in / up (the real AuthService.signUp runs on top) ─────────

  /// Fake stand-in for the secret admin code that lives only in the real
  /// Firestore rules. This is NOT the real code (never put it in the repo).
  static const String fakeAdminCode = 'fake-admin-code';

  /// Phones (normalised pseudo emails) that already have an Auth account.
  final Set<String> registeredEmails = {};

  /// users/{uid} docs written by sign-up, exactly as sent to Firestore.
  final Map<String, Map<String, dynamic>> writtenDocs = {};
  int createdAuthUsers = 0;
  int deletedCreatedUsers = 0;

  /// Set to make the users/{uid} write fail with this Firestore code
  /// (otherwise the fake rules decide).
  String? writeFailCode;

  /// Set to make getUserData fail (role can't be read).
  AuthFailure? getUserDataFailure;

  @override
  Future<String> signIn(String phone, String password) async {
    if (password != this.password) {
      throw const AuthFailure(AppStrings.incorrectCredentials);
    }
    signedIn = true;
    return user.uid;
  }

  @override
  Future<String> createAuthUser(String email, String password) async {
    if (registeredEmails.contains(email)) {
      throw const AuthFailure(AppStrings.phoneAlreadyRegistered);
    }
    registeredEmails.add(email);
    createdAuthUsers++;
    signedIn = true;
    _createdEmail = email;
    return user.uid;
  }

  String? _createdEmail;

  /// Mirrors the published rules: role 'user', or role 'admin' with the
  /// right adminCode; anything else → permission-denied.
  @override
  Future<void> writeUserDoc(String uid, Map<String, dynamic> data) async {
    if (writeFailCode != null) {
      throw FirebaseException(plugin: 'cloud_firestore', code: writeFailCode);
    }
    final role = data['role'];
    final ok =
        (role == UserModel.roleUser && !data.containsKey('adminCode')) ||
        (role == UserModel.roleAdmin && data['adminCode'] == fakeAdminCode);
    if (!ok) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    writtenDocs[uid] = data;
    profile = UserModel.fromMap(data, uid: uid);
  }

  @override
  Future<void> deleteCreatedUser() async {
    deletedCreatedUsers++;
    registeredEmails.remove(_createdEmail);
    signedIn = false;
  }

  // ───────── Account ─────────

  /// The account's password (test only).
  String password = 'secret1';
  int changePasswordCalls = 0;
  int reauthCalls = 0;
  bool deleted = false;

  /// False = the last sign-in is old: the UI must ask for the password.
  bool recentLogin = true;

  /// True = Firebase rejects delete() with requires-recent-login until a
  /// successful reauthenticate().
  bool deleteNeedsReauth = false;

  @override
  bool get needsRecentLogin => !recentLogin;

  @override
  Future<void> reauthenticate(String password) async {
    reauthCalls++;
    if (password != this.password) {
      throw const AuthFailure(AppStrings.incorrectPassword);
    }
    recentLogin = true;
    deleteNeedsReauth = false;
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (currentPassword != password) {
      throw const AuthFailure(AppStrings.currentPasswordIncorrect);
    }
    changePasswordCalls++;
    password = newPassword;
  }

  @override
  Future<void> deleteCurrentUser() async {
    if (deleteNeedsReauth) throw const RecentLoginRequired();
    deleted = true;
    signedIn = false;
  }
}

/// In-memory users/{uid}: emits the current user, then every change.
class FakeProfileService extends ProfileService {
  FakeProfileService([UserModel initial = FakeAuthService.user])
    : current = initial;

  UserModel current;
  final _changes = StreamController<UserModel?>.broadcast();
  int updateCalls = 0;

  /// Set to make the next write fail (e.g. offline).
  AuthFailure? failWith;

  @override
  Stream<UserModel?> watchUser(String uid) async* {
    yield current;
    yield* _changes.stream;
  }

  /// Replaces the user doc and notifies listeners (test setup / seed).
  void emitUser(UserModel user) => _emit(user);

  /// Admin Edit Profile "Update" writes (in call order).
  final List<Map<String, String>> adminProfileWrites = [];

  /// Server acknowledgement of updateAdminProfile (like [photoGate]).
  Completer<void>? adminGate;

  @override
  Future<void> updateAdminProfile(
    String uid, {
    required String businessName,
    required String email,
    required String address,
    required String photoBase64,
  }) {
    final fail = failWith;
    if (fail == null) {
      adminProfileWrites.add({
        'businessName': businessName,
        'email': email,
        'address': address,
        'photoBase64': photoBase64,
      });
      _emit(
        current.copyWith(
          businessName: businessName,
          email: email,
          address: address,
          photoBase64: photoBase64,
        ),
      );
    }
    final gate = adminGate;
    Future<void> ack() async {
      if (gate != null) await gate.future;
      if (fail != null) throw fail;
    }

    return ack();
  }

  void _emit(UserModel user) {
    current = user;
    _changes.add(user);
  }

  @override
  Future<void> updateProfile(
    String uid, {
    required String fullName,
    required String email,
    required String addressLine,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) async {
    if (failWith != null) throw failWith!;
    updateCalls++;
    _emit(
      current.copyWith(
        fullName: fullName,
        email: email,
        addressLine: addressLine,
        city: city,
        state: state,
        zipCode: zipCode,
        country: country,
      ),
    );
  }

  /// Server acknowledgement of updatePhoto: while set and not completed the
  /// Future stays pending, although the photo is applied at once (like
  /// Firestore's local cache). [failWith] = rejected (nothing applied).
  Completer<void>? photoGate;

  @override
  Future<void> updatePhoto(String uid, String? photoBase64) {
    final fail = failWith;
    if (fail == null) _emit(current.copyWith(photoBase64: photoBase64 ?? ''));
    final gate = photoGate;
    Future<void> ack() async {
      if (gate != null) await gate.future;
      if (fail != null) throw fail;
    }

    return ack();
  }

  int deleteAllCalls = 0;

  @override
  Future<void> updateDefaultPaymentMethod(String uid, String methodName) async {
    if (failWith != null) throw failWith!;
    _emit(current.copyWith(defaultPaymentMethod: methodName));
  }

  /// Wipes the fake orders + addresses too (like the real service).
  @override
  Future<void> deleteAllUserData(String uid) async {
    if (failWith != null) throw failWith!;
    deleteAllCalls++;
    fakes.orders.ordersByUser.remove(uid);
    fakes.addresses.byUser.remove(uid);
  }
}

/// In-memory users/{uid}/addresses (+ the "seeded" flag); createdAt from
/// the fakeable clock; watchAddresses is oldest first.
class FakeAddressService extends AddressService {
  final Map<String, List<AddressModel>> byUser = {};
  final Set<String> seeded = {};
  final _changes = StreamController<void>.broadcast();
  int _nextId = 1;
  AuthFailure? failWith;

  List<AddressModel> of(String uid) => byUser[uid] ?? const [];

  @override
  Stream<List<AddressModel>> watchAddresses(String uid) async* {
    yield of(uid);
    await for (final _ in _changes.stream) {
      yield of(uid);
    }
  }

  @override
  Future<bool> seedFromProfileIfNeeded(String uid, UserModel user) async {
    if (seeded.contains(uid)) return false;
    seeded.add(uid);
    final home = AddressModel.fromUser(user);
    if (of(uid).isNotEmpty || home.isEmpty) return false;
    await addAddress(uid, home);
    return true;
  }

  @override
  Future<void> addAddress(String uid, AddressModel address) async {
    if (failWith != null) throw failWith!;
    final saved = AddressModel.fromMap({
      ...address.toFields(),
      'createdAt': Timestamp.fromDate(clock.now()),
    }, id: 'addr-${_nextId++}');
    byUser[uid] = [...of(uid), saved];
    _changes.add(null);
  }

  @override
  Future<void> updateAddress(String uid, AddressModel address) async {
    if (failWith != null) throw failWith!;
    byUser[uid] = [
      for (final a in of(uid))
        if (a.id == address.id)
          AddressModel.fromMap({
            ...address.toFields(),
            'createdAt': Timestamp.fromDate(a.createdAt ?? clock.now()),
          }, id: a.id)
        else
          a,
    ];
    _changes.add(null);
  }

  @override
  Future<void> deleteAddress(String uid, String id) async {
    if (failWith != null) throw failWith!;
    byUser[uid] = of(uid).where((a) => a.id != id).toList();
    _changes.add(null);
  }
}

/// In-memory users/{uid}/orders: saveOrder stamps createdAt with the
/// (fakeable) clock like the server would; watchOrders is newest first.
class FakeOrderService extends OrderService {
  final Map<String, List<OrderModel>> ordersByUser = {};
  final _changes = StreamController<void>.broadcast();
  AuthFailure? failWith;

  List<OrderModel> ordersOf(String uid) => ordersByUser[uid] ?? const [];

  /// Adds an already-dated order (test setup); one with the same doc id is
  /// replaced (like a set on a fixed doc id).
  void seed(String uid, OrderModel order) {
    final list = [
      ...ordersOf(uid).where((o) => o.docKey != order.docKey),
      order,
    ]..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    ordersByUser[uid] = list;
    _changes.add(null);
  }

  @override
  Future<void> saveOrder(String uid, OrderModel order) async {
    if (failWith != null) throw failWith!;
    final others = ordersOf(uid)
        .where((o) => o.orderId != order.orderId)
        .toList();
    final now = clock.now();
    ordersByUser[uid] = [
      order.copyWith(createdAt: now, statusUpdatedAt: now),
      ...others,
    ];
    _changes.add(null);
  }

  // ───────── Admin ─────────

  /// Set to make watchAllOrders fail (e.g. a "requires an index" error).
  Object? watchAllError;

  List<OrderModel> get allOrders => OrderService.newestFirst([
    for (final e in ordersByUser.entries)
      for (final o in e.value) o.copyWith(userId: e.key),
  ]);

  @override
  Stream<List<OrderModel>> watchAllOrders() {
    final error = watchAllError;
    if (error != null) return Stream.error(error);
    return liveStream(_changes.stream, () => allOrders);
  }

  /// (userId, orderId, status) of every updateStatus call.
  final List<(String, int, String)> statusUpdates = [];

  @override
  Future<void> updateStatus(String userId, String docId, String status) async {
    if (failWith != null) throw failWith!;
    final now = clock.now();
    ordersByUser[userId] = [
      for (final o in ordersOf(userId))
        o.docKey == docId
            ? o.copyWith(status: status, statusUpdatedAt: now)
            : o,
    ];
    final updated = _find(userId, docId);
    statusUpdates.add((userId, updated?.orderId ?? 0, status));
    _changes.add(null);
  }

  @override
  Stream<List<OrderModel>> watchOrders(String uid) =>
      liveStream(_changes.stream, () => ordersOf(uid));

  OrderModel? _find(String uid, String docId) {
    for (final o in ordersOf(uid)) {
      if (o.docKey == docId) return o;
    }
    return null;
  }

  @override
  Stream<OrderModel?> watchOrder(String uid, String docId) =>
      liveStream(_changes.stream, () => _find(uid, docId));

  /// Simulates the future rider app writing courierLat / courierLng.
  void moveCourier(String uid, int orderId, LatLng position) {
    ordersByUser[uid] = [
      for (final o in ordersOf(uid))
        o.orderId == orderId
            ? o.copyWith(
                courierLat: position.latitude,
                courierLng: position.longitude,
              )
            : o,
    ];
    _changes.add(null);
  }
}

/// OSRM without the network: returns [route], or throws [failWith].
class FakeRouteService extends RouteService {
  List<LatLng>? route;
  RouteFailure? failWith;
  int calls = 0;

  @override
  Future<List<LatLng>> fetchRoute(LatLng from, LatLng to) async {
    calls++;
    if (failWith != null) throw failWith!;
    return route ??
        [from, LatLng((from.latitude + to.latitude) / 2, from.longitude), to];
  }
}

/// geolocator without a platform: returns [result].
class FakeLocationService extends LocationService {
  static const LatLng testDevice = LatLng(28.4000, 70.3000);
  LocationResult result = const LocationResult(LocationStatus.ok, testDevice);
  int calls = 0;
  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;

  @override
  Future<LocationResult> currentLocation() async {
    calls++;
    return result;
  }

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCalls++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    openLocationSettingsCalls++;
    return true;
  }
}

/// Dialer without a platform.
class FakeLauncherService extends LauncherService {
  final List<String> calledNumbers = [];
  bool succeed = true;
  final List<LatLng> directions = [];

  @override
  Future<bool> openDirections(LatLng destination) async {
    directions.add(destination);
    return succeed;
  }

  @override
  Future<bool> call(String phone) async {
    calledNumbers.add(phone);
    return succeed;
  }
}

/// Blank 1x1 tiles, so map tests never hit the network.
class BlankTileProvider extends TileProvider {
  static final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_png);
}

/// Gallery picker without a platform: returns [next] (null = cancelled).
class FakePhotoService extends PhotoService {
  Uint8List? next;
  int pickCalls = 0;

  /// Arguments of the last call.
  double? lastMaxWidth;
  double? lastMaxHeight;
  int? lastQuality;

  @override
  Future<Uint8List?> pickFromGallery({
    double? maxWidth = AppConstants.photoMaxSize,
    double? maxHeight = AppConstants.photoMaxSize,
    int quality = AppConstants.photoQuality,
  }) async {
    pickCalls++;
    lastMaxWidth = maxWidth;
    lastMaxHeight = maxHeight;
    lastQuality = quality;
    return next;
  }
}

/// In-memory categories / products / deals. Starts with the seeded menu
/// ([SeedData.fullMenuCategories] / [SeedData.fullMenuProducts], as after
/// SeedService ran on a fresh database; no deal: [seedFakes] adds it)
/// unless [empty].
class FakeMenuService extends MenuService {
  FakeMenuService({bool empty = false}) {
    if (!empty) {
      categories.addAll(SeedData.fullMenuCategories(seedTime));
      products.addAll(SeedData.fullMenuProducts(seedTime));
    }
  }

  /// Fixed seed time (list order = seed order).
  static final DateTime seedTime = DateTime(2026, 1, 1);

  final List<CategoryModel> categories = [];
  final List<ProductModel> products = [];
  final List<DealModel> deals = [];
  final _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  /// Adds or replaces [deal] by id (like a set on a fixed doc id).
  void putDeal(DealModel deal) {
    deals
      ..removeWhere((d) => d.id == deal.id)
      ..add(deal);
    _changed();
  }

  void _changed() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) => liveStream(_changes.stream, read);

  @override
  Stream<List<CategoryModel>> watchCategories() =>
      _watch(() => List.of(categories));

  @override
  Stream<List<ProductModel>> watchProducts() => _watch(() => List.of(products));

  @override
  Stream<List<ProductModel>> watchProductsByCategory(String categoryId) =>
      _watch(() => products.where((p) => p.categoryId == categoryId).toList());

  @override
  Stream<List<DealModel>> watchDeals() => _watch(() => List.of(deals));

  /// Replaces a product (tests: availability, images).
  void setProduct(ProductModel product) {
    final i = products.indexWhere((p) => p.id == product.id);
    if (i >= 0) {
      products[i] = product;
    } else {
      products.add(product);
    }
    _changed();
  }

  /// When set, the next write is REJECTED by the "server": the local change
  /// is not kept (like Firestore rolling back) and the returned Future
  /// fails with it (after [writeGate], if set). Then it is cleared.
  AuthFailure? failNext;

  /// Server acknowledgement gate: while set and not completed, write
  /// Futures stay pending (an uncompleted Completer = a write that never
  /// completes, e.g. offline), although the change is applied at once.
  Completer<void>? writeGate;

  /// Writes started (in call order).
  int writesStarted = 0;

  /// Like Firestore: [apply] runs synchronously (listeners see it at once);
  /// the Future completes on the "server acknowledgement".
  Future<void> _write(void Function() apply) {
    writesStarted++;
    final fail = failNext;
    failNext = null;
    if (fail == null) {
      apply();
      _changed();
    }
    final gate = writeGate;
    Future<void> ack() async {
      if (gate != null) await gate.future;
      if (fail != null) throw fail;
    }

    return ack();
  }

  @override
  Future<void> createCategory(String name) => _write(() {
    final id = 'cat-${_nextId++}';
    categories.add(
      CategoryModel(id: id, name: name, createdAt: DateTime(2026, 6, _nextId)),
    );
  });

  /// Like the real batch: the category and the given products'
  /// categoryName.
  @override
  Future<void> renameCategory(
    String id,
    String name,
    Iterable<String> productIds,
  ) => _write(() {
    final i = categories.indexWhere((c) => c.id == id);
    final old = categories[i];
    categories[i] = CategoryModel(
      id: id,
      name: name,
      imageAsset: old.imageAsset,
      imageBase64: old.imageBase64,
      createdAt: old.createdAt,
    );
    final ids = productIds.toSet();
    for (var j = 0; j < products.length; j++) {
      if (ids.contains(products[j].id)) {
        products[j] = products[j].copyWith(categoryName: name);
      }
    }
  });

  @override
  Future<void> deleteCategory(String id) =>
      _write(() => categories.removeWhere((c) => c.id == id));

  /// Saved products in call order (add + update), for assertions.
  final List<ProductModel> productWrites = [];

  @override
  Future<void> addProduct(ProductModel product) => _write(() {
    final saved = ProductModel.fromMap({
      ...product.toMap()..remove('createdAt'),
    }, id: 'prod-${_nextId++}');
    products.add(saved);
    productWrites.add(saved);
  });

  @override
  Future<void> updateProduct(ProductModel product) => _write(() {
    final i = products.indexWhere((p) => p.id == product.id);
    products[i] = product;
    productWrites.add(product);
  });

  @override
  Future<void> deleteProduct(String id) =>
      _write(() => products.removeWhere((p) => p.id == id));

  /// Saved deals in call order (add + update), for assertions.
  final List<DealModel> dealWrites = [];

  @override
  Future<void> addDeal(DealModel deal) => _write(() {
    final saved = DealModel.fromMap({
      ...deal.toMap()..remove('createdAt'),
    }, id: 'deal-${_nextId++}');
    deals.add(saved);
    dealWrites.add(saved);
  });

  @override
  Future<void> updateDeal(DealModel deal) => _write(() {
    final i = deals.indexWhere((d) => d.id == deal.id);
    deals[i] = deal;
    dealWrites.add(deal);
  });

  @override
  Future<void> deleteDeal(String id) =>
      _write(() => deals.removeWhere((d) => d.id == id));
}

/// In-memory `reviews` (admin): watchReviews newest first; deleteReview
/// applies at once and its Future is the "server acknowledgement"
/// ([writeGate] holds it, [failNext] rejects it and keeps the review).
class FakeReviewService extends ReviewService {
  final List<ReviewModel> reviews = [];
  final _changes = StreamController<void>.broadcast();
  Completer<void>? writeGate;
  AuthFailure? failNext;
  final List<String> deleted = [];

  /// Adds [review]; one with the same id is replaced.
  void seed(ReviewModel review) {
    reviews
      ..removeWhere((r) => r.id == review.id)
      ..add(review);
    _changes.add(null);
  }

  List<ReviewModel> get _sorted => ReviewService.newestFirst(List.of(reviews));

  @override
  Stream<List<ReviewModel>> watchReviews() =>
      liveStream(_changes.stream, () => _sorted);

  @override
  Future<void> deleteReview(String id) {
    final fail = failNext;
    failNext = null;
    if (fail == null) {
      reviews.removeWhere((r) => r.id == id);
      deleted.add(id);
      _changes.add(null);
    }
    final gate = writeGate;
    Future<void> ack() async {
      if (gate != null) await gate.future;
      if (fail != null) throw fail;
    }

    return ack();
  }
}

/// SeedService without Firebase. [upToDate] stands for meta/seed.version
/// (true = already seeded: the dashboard does nothing). [seed] writes
/// [SeedData] into the other fakes at once ([seedFakes]); its Future is
/// the "server acknowledgement" ([writeGate] holds it, [failNext] rejects
/// it and nothing is written).
class FakeSeedService extends SeedService {
  bool upToDate = true;
  int seedCalls = 0;
  Completer<void>? writeGate;
  AuthFailure? failNext;

  @override
  Future<bool> needsSeed() async => !upToDate;

  /// Tests act as the demo admin (no Firestore read).
  @override
  Future<bool> isDemoAdmin(String? uid) async => true;

  @override
  Future<void> seed({DateTime? now, String? adminUid}) {
    seedCalls++;
    final fail = failNext;
    failNext = null;
    if (fail == null) {
      seedFakes(now: now, adminUid: adminUid);
      upToDate = true;
    }
    final gate = writeGate;
    Future<void> ack() async {
      if (gate != null) await gate.future;
      if (fail != null) throw fail;
    }

    return ack();
  }
}

/// Puts the Firestore state of a completed SeedService run into [fakes]:
/// the menu (re-applied), the deal, the sample customers' orders and the
/// reviews (+ seed v2: the [adminUid] profile's empty fields), dated
/// relative to [now] (default: the fakeable clock). Fixed
/// ids: calling it again replaces, never duplicates.
void seedFakes({DateTime? now, String? adminUid}) {
  final at = now ?? clock.now();
  final menu = fakes.menu;
  // Seeded docs overwrite their fixed ids; the old pizza ids are deleted.
  final seeded = SeedData.products(at);
  final replaced = {...SeedData.legacyPizzaIds, for (final p in seeded) p.id};
  final kept = menu.products.where((p) => !replaced.contains(p.id)).toList();
  menu.products
    ..clear()
    ..addAll(MenuService.sortByCreated([...kept, ...seeded]));
  for (final c in SeedData.categories(at)) {
    final i = menu.categories.indexWhere((e) => e.id == c.id);
    i < 0 ? menu.categories.add(c) : menu.categories[i] = c;
  }
  menu.putDeal(SeedData.deal(at));
  for (final o in SeedData.orders(at)) {
    fakes.orders.seed(o.userId, o.order);
  }
  for (final r in SeedData.reviews(at)) {
    fakes.reviews.seed(r);
  }
  // Seed v2: the seeding admin's EMPTY profile fields only.
  final profile = fakes.profile;
  if (adminUid != null && profile.current.uid == adminUid) {
    final fill = SeedData.adminFieldsToFill({
      'businessName': profile.current.businessName,
      'email': profile.current.email,
      'address': profile.current.address,
    });
    if (fill.isNotEmpty) {
      profile.emitUser(
        profile.current.copyWith(
          businessName: fill['businessName'],
          email: fill['email'],
          address: fill['address'],
        ),
      );
    }
  }
}

/// The fakes registered by [registerFakeAuth], for tests that inspect them.
class Fakes {
  Fakes(
    this.auth,
    this.profile,
    this.orders,
    this.photos,
    this.addresses,
    this.routes,
    this.location,
    this.launcher,
    this.menu,
    this.reviews,
    this.seed,
  );
  final FakeAuthService auth;
  final FakeProfileService profile;
  final FakeOrderService orders;
  final FakePhotoService photos;
  final FakeAddressService addresses;
  final FakeRouteService routes;
  final FakeLocationService location;
  final FakeLauncherService launcher;
  final FakeMenuService menu;
  final FakeReviewService reviews;
  final FakeSeedService seed;
}

/// The last fakes registered by [registerFakeAuth].
late Fakes fakes;

/// Registers fakes before the app's bindings run (GetX lazyPut never
/// replaces an existing registration): AuthService (signed in) plus
/// in-memory ProfileService, OrderService, PhotoService, AddressService,
/// RouteService, LocationService, LauncherService, MenuService (seeded
/// menu) and ReviewService (empty; shared_preferences mocked) (+ blank map tiles),
/// so no test touches Firebase, the network or a platform plugin. Also in
/// [fakes].
/// [emptyMenu]: start with no categories / products (seed tests).
FakeAuthService registerFakeAuth({bool emptyMenu = false}) {
  final auth = FakeAuthService();
  final profile = FakeProfileService();
  final orders = FakeOrderService();
  final photos = FakePhotoService();
  final addresses = FakeAddressService();
  final routes = FakeRouteService();
  final location = FakeLocationService();
  final launcher = FakeLauncherService();
  final menu = FakeMenuService(empty: emptyMenu);
  final reviews = FakeReviewService();
  final seed = FakeSeedService();
  Get.put<AuthService>(auth, permanent: true);
  Get.put<ProfileService>(profile, permanent: true);
  Get.put<OrderService>(orders, permanent: true);
  Get.put<PhotoService>(photos, permanent: true);
  Get.put<AddressService>(addresses, permanent: true);
  Get.put<RouteService>(routes, permanent: true);
  Get.put<LocationService>(location, permanent: true);
  Get.put<LauncherService>(launcher, permanent: true);
  Get.put<MenuService>(menu, permanent: true);
  Get.put<ReviewService>(reviews, permanent: true);
  Get.put<SeedService>(seed, permanent: true);
  // NotificationSeenService (bell dot) uses shared_preferences: in-memory.
  SharedPreferences.setMockInitialValues({});
  TrackOrderView.tileProviderOverride = BlankTileProvider();
  fakes = Fakes(
    auth,
    profile,
    orders,
    photos,
    addresses,
    routes,
    location,
    launcher,
    menu,
    reviews,
    seed,
  );
  return auth;
}

/// Settles pending frames. Orders no longer move by time (status-driven),
/// so this only flushes animations; kept for the existing call sites.
///
Future<void> finishOngoingOrders(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

/// Sets the test view to [size] (logical px). [figmaInsets] adds the
/// iPhone 44px status bar and 34px home indicator.
void useScreen(WidgetTester tester, Size size, {bool figmaInsets = true}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  if (figmaInsets) {
    tester.view.padding = FakeViewPadding(top: 44, bottom: 34);
    tester.view.viewPadding = FakeViewPadding(top: 44, bottom: 34);
  }
  addTearDown(tester.view.reset);
}

const Size figmaFrame = Size(375, 812);
const Size smallPhone = Size(360, 640);

/// A larger Android phone (e.g. Pixel 7 class), for equal-margin checks.
const Size largePhone = Size(411, 891);

/// Like a Firestore snapshot stream: emits [read] on listen and after
/// every [changes] event. It subscribes to [changes] synchronously on
/// listen, so a write made right after listening is never missed (an
/// `async*` generator would subscribe only after its first value).
Stream<T> liveStream<T>(Stream<void> changes, T Function() read) {
  StreamSubscription<void>? sub;
  late final StreamController<T> controller;
  controller = StreamController<T>(
    sync: true,
    onListen: () {
      controller.add(read());
      sub = changes.listen((_) => controller.add(read()));
    },
    onCancel: () => sub?.cancel(),
  );
  return controller.stream;
}
