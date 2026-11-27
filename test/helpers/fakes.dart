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

import 'package:smart_canteen/models/address_model.dart';
import 'package:smart_canteen/models/order_model.dart';
import 'package:smart_canteen/models/user_model.dart';
import 'package:smart_canteen/services/address_service.dart';
import 'package:smart_canteen/services/auth_service.dart';
import 'package:smart_canteen/services/launcher_service.dart';
import 'package:smart_canteen/services/location_service.dart';
import 'package:smart_canteen/services/route_service.dart';
import 'package:smart_canteen/views/track_order/track_order_view.dart';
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
  Future<UserModel?> getUserData(String uid) async => profile;

  @override
  Future<void> signOut() async {
    signOutCalls++;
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

  /// When set, updatePhoto waits for it (to see the saving spinner).
  Completer<void>? photoGate;

  @override
  Future<void> updatePhoto(String uid, String? photoBase64) async {
    if (photoGate != null) await photoGate!.future;
    if (failWith != null) throw failWith!;
    _emit(current.copyWith(photoBase64: photoBase64 ?? ''));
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

  /// Adds an already-dated order (test setup).
  void seed(String uid, OrderModel order) {
    final list = [...ordersOf(uid), order]
      ..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    ordersByUser[uid] = list;
    _changes.add(null);
  }

  @override
  Future<void> saveOrder(String uid, OrderModel order) async {
    if (failWith != null) throw failWith!;
    final others = ordersOf(uid)
        .where((o) => o.orderId != order.orderId)
        .toList();
    ordersByUser[uid] = [order.withCreatedAt(clock.now()), ...others];
    _changes.add(null);
  }

  @override
  Stream<List<OrderModel>> watchOrders(String uid) async* {
    yield ordersOf(uid);
    await for (final _ in _changes.stream) {
      yield ordersOf(uid);
    }
  }

  OrderModel? _find(String uid, int orderId) {
    for (final o in ordersOf(uid)) {
      if (o.orderId == orderId) return o;
    }
    return null;
  }

  @override
  Stream<OrderModel?> watchOrder(String uid, int orderId) async* {
    yield _find(uid, orderId);
    await for (final _ in _changes.stream) {
      yield _find(uid, orderId);
    }
  }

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

  @override
  Future<Uint8List?> pickFromGallery() async {
    pickCalls++;
    return next;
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
  );
  final FakeAuthService auth;
  final FakeProfileService profile;
  final FakeOrderService orders;
  final FakePhotoService photos;
  final FakeAddressService addresses;
  final FakeRouteService routes;
  final FakeLocationService location;
  final FakeLauncherService launcher;
}

/// The last fakes registered by [registerFakeAuth].
late Fakes fakes;

/// Registers fakes before the app's bindings run (GetX lazyPut never
/// replaces an existing registration): AuthService (signed in) plus
/// in-memory ProfileService, OrderService, PhotoService, AddressService,
/// RouteService, LocationService and LauncherService (+ blank map tiles),
/// so no test touches Firebase, the network or a platform plugin. Also in
/// [fakes].
FakeAuthService registerFakeAuth() {
  final auth = FakeAuthService();
  final profile = FakeProfileService();
  final orders = FakeOrderService();
  final photos = FakePhotoService();
  final addresses = FakeAddressService();
  final routes = FakeRouteService();
  final location = FakeLocationService();
  final launcher = FakeLauncherService();
  Get.put<AuthService>(auth, permanent: true);
  Get.put<ProfileService>(profile, permanent: true);
  Get.put<OrderService>(orders, permanent: true);
  Get.put<PhotoService>(photos, permanent: true);
  Get.put<AddressService>(addresses, permanent: true);
  Get.put<RouteService>(routes, permanent: true);
  Get.put<LocationService>(location, permanent: true);
  Get.put<LauncherService>(launcher, permanent: true);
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
  );
  return auth;
}

/// Ongoing orders keep a 1-minute refresh timer alive in ProfileController.
/// Tests that end on Home with an ongoing order call this so the order
/// moves to History and the timer stops (no pending timers).
Future<void> finishOngoingOrders(WidgetTester tester) async {
  await tester.pump(const Duration(minutes: 21));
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
