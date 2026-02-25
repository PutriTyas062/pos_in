import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';
import '../models/business_model.dart';
import 'database_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final DatabaseService _db = DatabaseService();
  SupabaseClient get _supabase => Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'phone': phone},
    );

    if (response.user != null) {
      // Create user profile in database
      final now = DateTime.now();
      final userModel = UserModel(
        id: response.user!.id,
        email: email,
        name: name,
        phone: phone,
        createdAt: now,
        updatedAt: now,
      );

      await _supabase
          .from(SupabaseConfig.usersTable)
          .insert(userModel.toJson());

      // Save locally
      await _db.insert('users', {...userModel.toJson(), 'synced': 1});
    }

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user != null) {
      await _loadUserData(response.user!.id);
    }

    return response;
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  Future<UserModel?> getUserProfile() async {
    if (currentUser == null) return null;

    try {
      final response = await _supabase
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', currentUser!.id)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      // Try to get from local database
      final local = await _db.query(
        'users',
        where: 'id = ?',
        whereArgs: [currentUser!.id],
      );
      if (local.isNotEmpty) {
        return UserModel.fromJson(local.first);
      }
      return null;
    }
  }

  Future<List<BusinessModel>> getUserBusinesses() async {
    if (currentUser == null) return [];

    try {
      final response = await _supabase
          .from(SupabaseConfig.businessesTable)
          .select()
          .eq('user_id', currentUser!.id);

      final businesses = (response as List)
          .map((e) => BusinessModel.fromJson(e))
          .toList();

      // Save locally
      for (final business in businesses) {
        await _db.insert('businesses', {...business.toJson(), 'synced': 1});
      }

      return businesses;
    } catch (e) {
      // Get from local database
      final local = await _db.query(
        'businesses',
        where: 'user_id = ?',
        whereArgs: [currentUser!.id],
      );
      return local.map((e) => BusinessModel.fromJson(e)).toList();
    }
  }

  Future<void> _loadUserData(String userId) async {
    try {
      // Load user profile
      final userResponse = await _supabase
          .from(SupabaseConfig.usersTable)
          .select()
          .eq('id', userId)
          .single();

      await _db.insert('users', {...userResponse, 'synced': 1});

      // Load businesses
      final businessResponse = await _supabase
          .from(SupabaseConfig.businessesTable)
          .select()
          .eq('user_id', userId);

      for (final business in businessResponse) {
        await _db.insert('businesses', {...business, 'synced': 1});

        // Load stores for each business
        final storeResponse = await _supabase
            .from(SupabaseConfig.storesTable)
            .select()
            .eq('business_id', business['id']);

        for (final store in storeResponse) {
          await _db.insert('stores', {...store, 'synced': 1});
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  Future<BusinessModel> createBusiness({
    required String name,
    required String type,
    String? address,
    String? phone,
  }) async {
    if (currentUser == null) throw Exception('User not logged in');

    final now = DateTime.now();
    final business = BusinessModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: currentUser!.id,
      name: name,
      type: type,
      address: address,
      phone: phone,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _supabase
          .from(SupabaseConfig.businessesTable)
          .insert(business.toJson());
      await _db.insert('businesses', {...business.toJson(), 'synced': 1});
    } catch (e) {
      await _db.insert('businesses', {...business.toJson(), 'synced': 0});
      await _db.addSyncLog('businesses', business.id, 'insert');
    }

    return business;
  }
}
