import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/business_model.dart';
import '../models/store_model.dart';
import '../services/auth_service.dart';
import '../services/store_service.dart';
import '../services/database_service.dart';

class AppProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final StoreService _storeService = StoreService();

  UserModel? _currentUser;
  BusinessModel? _currentBusiness;
  StoreModel? _currentStore;
  List<BusinessModel> _businesses = [];
  List<StoreModel> _stores = [];
  bool _isLoading = false;
  bool _isOnline = true;
  bool _isGuestMode = false;

  UserModel? get currentUser => _currentUser;
  BusinessModel? get currentBusiness => _currentBusiness;
  StoreModel? get currentStore => _currentStore;
  List<BusinessModel> get businesses => _businesses;
  List<StoreModel> get stores => _stores;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isGuestMode => _isGuestMode;
  bool get hasSelectedBusiness => _currentBusiness != null;
  bool get hasSelectedStore => _currentStore != null;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setOnlineStatus(bool value) {
    _isOnline = value;
    notifyListeners();
  }

  Future<void> loadUserData() async {
    setLoading(true);
    try {
      _currentUser = await _authService.getUserProfile();
      _businesses = await _authService.getUserBusinesses();

      // If user has only one business, auto-select it
      if (_businesses.length == 1) {
        await selectBusiness(_businesses.first);
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
    setLoading(false);
  }

  Future<void> selectBusiness(BusinessModel business) async {
    _currentBusiness = business;
    _currentStore = null;

    // Load stores for this business
    _stores = await _storeService.getStores(business.id);

    // If only one store, auto-select it
    if (_stores.length == 1) {
      _currentStore = _stores.first;
    }

    notifyListeners();
  }

  void selectStore(StoreModel store) {
    _currentStore = store;
    notifyListeners();
  }

  Future<BusinessModel> createBusiness({
    required String name,
    required String type,
    String? address,
    String? phone,
  }) async {
    final business = await _authService.createBusiness(
      name: name,
      type: type,
      address: address,
      phone: phone,
    );

    _businesses.add(business);
    notifyListeners();

    return business;
  }

  Future<StoreModel> createStore({
    required String name,
    String? address,
    String? phone,
  }) async {
    if (_currentBusiness == null) {
      throw Exception('No business selected');
    }

    final store = await _storeService.createStore(
      businessId: _currentBusiness!.id,
      name: name,
      address: address,
      phone: phone,
      businessType: _currentBusiness!.type,
    );

    _stores.add(store);
    notifyListeners();

    return store;
  }

  void logout() {
    _currentUser = null;
    _currentBusiness = null;
    _currentStore = null;
    _isGuestMode = false;
    _authService.signOut();
    notifyListeners();
  }

  Future<void> setGuestMode(bool isGuest) async {
    _isGuestMode = isGuest;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest_mode', isGuest);
    if (isGuest) {
      await prefs.setBool('has_setup', true);
    }
    notifyListeners();
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isGuestMode = prefs.getBool('is_guest_mode') ?? false;
    notifyListeners();
  }

  Future<void> loadGuestBusiness() async {
    try {
      final db = DatabaseService();
      final businesses = await db.database.then(
        (db) => db.query(
          'businesses',
          where: 'synced = ?',
          whereArgs: [0],
          limit: 1,
        ),
      );

      if (businesses.isNotEmpty) {
        _currentBusiness = BusinessModel.fromJson(businesses.first);

        // Load default store
        final stores = await db.database.then(
          (db) => db.query(
            'stores',
            where: 'business_id = ? AND is_active = ?',
            whereArgs: [_currentBusiness!.id, 1],
            limit: 1,
          ),
        );

        if (stores.isNotEmpty) {
          _currentStore = StoreModel.fromJson(stores.first);
        }

        _isGuestMode = true;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading guest business: $e');
    }
  }

  Future<void> setCurrentBusinessAndStore(
    BusinessModel business,
    StoreModel store,
  ) async {
    _currentBusiness = business;
    _currentStore = store;
    notifyListeners();
  }

  Future<void> connectAccount() async {
    // This will be called from settings when user wants to backup
    // Will navigate to login/register and sync local data to Supabase
    _authService.signOut();
    notifyListeners();
  }

  void clearSelection() {
    _currentBusiness = null;
    _currentStore = null;
    _stores = [];
    notifyListeners();
  }
}
