import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthController extends GetxController {
  final SupabaseService _supabaseService = SupabaseService();
  
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<User?> currentUser = Rx<User?>(null);

  @override
  void onInit() {
    super.onInit();
    checkCurrentUser();
  }

  Future<void> checkCurrentUser() async {
    currentUser.value = _supabaseService.currentUser;
    isLoggedIn.value = currentUser.value != null;
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final response = await _supabaseService.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      
      if (response.user != null) {
        currentUser.value = response.user;
        isLoggedIn.value = true;
        return true;
      }
      return false;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'An error occurred during registration';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final response = await _supabaseService.signIn(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        currentUser.value = response.user;
        isLoggedIn.value = true;
        return true;
      }
      return false;
    } on AuthException catch (e) {
      errorMessage.value = e.message;
      return false;
    } catch (e) {
      errorMessage.value = 'An error occurred during login';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _supabaseService.signOut();
      currentUser.value = null;
      isLoggedIn.value = false;
      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'Error logging out';
    }
  }
}