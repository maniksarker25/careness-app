import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_error_message.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/social_auth_service.dart';
import 'package:carenes/app/global/widgets/social_sign_in/social_sign_in_dialogs.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'dart:io';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carenes/app/data/services/notification_service.dart';
import 'package:carenes/app/data/services/socket_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';

class AuthController extends GetxController {
  Future<bool> isTokenValid() async {
    String? token = await loadToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.bearerToken);
  }

  RxBool isRemember = false.obs;

  RxInt size = 0.obs;

  void toggleRemember() {
    isRemember.value = !isRemember.value;
    refresh();
    SharePrefsHelper.setBool(AppConstants.isRememberMe, isRemember.value);
  }

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController signUpEmailController = TextEditingController();
  TextEditingController signUpPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController referralController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController userNameController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController pinController = TextEditingController();
  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController ageController = TextEditingController();
  RxString customerProfileImage = "".obs;

  void clearCredentials() {
    emailController.clear();
    passwordController.clear();
    signUpEmailController.clear();
    signUpPasswordController.clear();
    confirmPasswordController.clear();
    oldPasswordController.clear();
    newPasswordController.clear();
    pinController.clear();
    isRemember.value = false;
    resetTextFiledClear();
  }

  Future<void> pickCustomerProfileImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (image != null) {
        customerProfileImage.value = image.path;
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error picking customer profile image: $e");
    }
  }

  @override
  void onInit() async {
    super.onInit();

    // Only the e-mail is restored, never the password
    final bool remember =
        await SharePrefsHelper.getBool(AppConstants.rememberMe) ?? false;
    if (remember) {
      emailController.text =
          await SharePrefsHelper.getString(AppConstants.email);
    } else {
      emailController.clear();
      passwordController.clear();
    }
  }

  Future<Null> signIn() async {
    isSignInLoading.value = true;
    refresh();
    String platform = Platform.isIOS ? 'ios' : 'android';
    String playerId = OneSignal.User.pushSubscription.id ?? '';

    Map<String, String> body = {
      "email": emailController.text,
      "password": passwordController.text,
      "platform": platform,
      "playerId": playerId,
    };

    log("Hudai Test  ----->>${jsonEncode(body)}");
    var response = await ApiClient.postData(
      ApiUrl.login,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      // Persist the e-mail only with remember me; never the password
      if (isRemember.value) {
        await SharePrefsHelper.setString(
            AppConstants.email, emailController.text);
      } else {
        await SharePrefsHelper.remove(AppConstants.email);
        await SharePrefsHelper.remove(AppConstants.password);
      }
      SharePrefsHelper.setBool(AppConstants.rememberMe, isRemember.value);
      resetTextFiledClear();
      await completeSignIn(response.body['data']);
    } else {
      SharePrefsHelper.setBool(AppConstants.rememberMe, false);
      SharePrefsHelper.setBool(AppConstants.isOwner, false);
      // A failed login is not an expired session
      final String errorMessage = ApiErrorMessage.from(response);
      debugPrint('[AUTH] login failed ${response.statusCode}: ${response.body}');
      toastMessage(
        message: errorMessage.isNotEmpty
            ? errorMessage
            : "Something went wrong. Please try again.".tr,
      );
    }
    isSignInLoading.value = false;
    refresh();
  }

  /// Shared by e-mail and social sign-in: store session, connect socket + push, route
  Future<void> completeSignIn(dynamic data) async {
    // Clear the previous session to prevent cross-account bleed
    await SharePrefsHelper.remove(AppConstants.profileID);
    await SharePrefsHelper.remove(AppConstants.shopId);
    await SharePrefsHelper.remove(AppConstants.staffId);
    await SharePrefsHelper.remove(AppConstants.userId);

    // Reset chat and profile state before loading the new account
    if (Get.isRegistered<SocketChatController>()) {
      Get.find<SocketChatController>().clearSession();
    }
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().clearProfile();
    }


    Map<String, dynamic> decodedToken =
        JwtDecoder.decode(data['accessToken']);
    String role = decodedToken['role'];

    final String newAccessToken = data["accessToken"];
    ApiClient.bearerToken = newAccessToken;
    await SharePrefsHelper.setString(
        AppConstants.bearerToken, newAccessToken);
    await SharePrefsHelper.setString(AppConstants.userId, decodedToken['id']);

    debugPrint('========================================================');
    debugPrint(
        '🔐 [AUTH] ${role == "client" ? "Owner" : "Customer"} Signed In Successfully!');
    debugPrint('🔐 [AUTH] User ID: ${decodedToken['id']}');
    debugPrint('🔌 [AUTH] Connecting Socket Now...');
    debugPrint('========================================================');

    await SocketApi.init(token: newAccessToken);

    // Reconnect chat with the new credentials
    if (Get.isRegistered<SocketChatController>()) {
      final chat = Get.find<SocketChatController>();
      chat.clearSession();
      chat.userId.value = decodedToken['id'];
      await chat.reconnectSocket(token: newAccessToken);
    }

    // Load the profile now: chat needs profileID
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().getProfile();
    }

    NotificationService().loginUser(decodedToken['id']);

    if (role == 'client') {
      SharePrefsHelper.setBool(AppConstants.isOwner, false);
    } else if (role == 'customer') {
      SharePrefsHelper.setBool(AppConstants.isOwner, true);
    }

    if (role == 'client') {
      bool isShopInfoProvided = true;
      int totalStaff = 1;
      if (data != null) {
        var user = data['user'];
        if (user != null && user is Map) {
          isShopInfoProvided = user['isShopInfoProvided'] ?? true;
          totalStaff = user['totalStaff'] ?? 1;
        } else if (data is Map) {
          isShopInfoProvided = data['isShopInfoProvided'] ?? true;
          totalStaff = data['totalStaff'] ?? 1;
        }
      }

      if (isShopInfoProvided == false) {
        Get.offAllNamed(AppRoute.ownerCompleteShopProfile);
      } else if (totalStaff == 0) {
        Get.offAllNamed(AppRoute.staffScreen, arguments: {'hideBack': true});
      } else {
        Get.offAllNamed(AppRoute.ownerHomeScreen);
      }
    } else if (role == 'customer') {
      bool isProfileCompleted = true;
      if (data != null) {
        var user = data['user'];
        if (user != null && user is Map) {
          isProfileCompleted = user['isProfileCompleted'] ?? true;
        } else if (data is Map) {
          isProfileCompleted = data['isProfileCompleted'] ?? true;
        }
      }

      if (isProfileCompleted == false) {
        Get.offAllNamed(AppRoute.userCompleteProfile);
      } else {
        Get.offAllNamed(AppRoute.homeScreen);
      }
    }
  }

  // R-05 Google / Apple sign-in (customer + shop owner)
  /// provider currently signing in ('google' / 'apple'), '' when idle
  RxString socialLoading = ''.obs;

  Future<void> socialSignIn(String provider, {String? role}) async {
    if (socialLoading.value.isNotEmpty) return;
    socialLoading.value = provider;
    try {
      final credential = await SocialAuthService.signIn(provider);
      if (credential == null) return; // cancelled by the user
      await _postSocialLogin(credential, role: role);
    } on SocialAuthException catch (e) {
      debugPrint('[AUTH] social sign-in failed: $e');
      toastMessage(message: "Sign-in failed. Please try again.".tr);
    } catch (e) {
      debugPrint('[AUTH] social sign-in error: $e');
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      socialLoading.value = '';
    }
  }

  Future<void> _postSocialLogin(SocialCredential credential,
      {String? role, String? firstName, String? lastName}) async {
    final body = <String, dynamic>{
      ...credential.toJson(),
      if (role != null) 'role': role,
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      'platform': Platform.isIOS ? 'ios' : 'android',
      'playerId': OneSignal.User.pushSubscription.id ?? '',
    };
    final response = await ApiClient.postData(ApiUrl.socialLogin, jsonEncode(body));
    if (response.statusCode == 200) {
      await completeSignIn(response.body['data']);
      return;
    }
    final code = response.body is Map ? response.body['code']?.toString() : null;
    if (code == 'AUTH_SOCIAL_ROLE_REQUIRED') {
      // first Google / Apple sign-in from the sign-in screen: new account
      final chosen = await showSocialRoleDialog();
      if (chosen == null) return;
      return _postSocialLogin(credential,
          role: chosen, firstName: firstName, lastName: lastName);
    }
    if (code == 'AUTH_SOCIAL_NAME_REQUIRED') {
      final name = await showSocialNameDialog(
          firstName: firstName ?? credential.firstName,
          lastName: lastName ?? credential.lastName);
      if (name == null) return;
      return _postSocialLogin(credential,
          role: role, firstName: name[0], lastName: name[1]);
    }
    debugPrint('[AUTH] social login failed ${response.statusCode}: ${response.body}');
    final message = ApiErrorMessage.from(response);
    toastMessage(
        message: message.isNotEmpty
            ? message
            : "Something went wrong. Please try again.".tr);
  }

  RxBool isSignUpClientLoading = false.obs;

  Future<void> signUpClient() async {
    isSignUpClientLoading.value = true;
    refresh();
    Map<String, dynamic> body = {
      "password": signUpPasswordController.text,
      "confirmPassword": confirmPasswordController.text,
      "client": {
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": signUpEmailController.text.trim(),
        "city": cityController.text.trim(),
        "country": countryController.text.trim(),
      }
    };
    var response = await ApiClient.postData(
      ApiUrl.registerClient,
      jsonEncode(body),
    );
    if (response.statusCode == 201) {
      Get.toNamed(AppRoute.otpScreen, parameters: {
        AppStrings.signUp: "true",
        AppStrings.email: signUpEmailController.text,
      });
      toastMessage(
        message: response.body["message"],
      );
    } else if (response.status.code == 500) {
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isSignUpClientLoading.value = false;
    refresh();
  }

  RxBool isSignUpCustomerLoading = false.obs;

  Future<void> signUpCustomer() async {
    isSignUpCustomerLoading.value = true;
    refresh();

    String fullPhoneNumber = phoneNumberController.text.trim().isNotEmpty
        ? CountryDetectorHelper.formatFullPhoneNumber(
            phoneNumberController.text, phoneCode.value)
        : "";

    String formattedGender = genderController.text.trim();
    if (formattedGender.toLowerCase() == 'male' ||
        formattedGender.toLowerCase() == 'männlich') {
      formattedGender = 'Male';
    } else if (formattedGender.toLowerCase() == 'female' ||
        formattedGender.toLowerCase() == 'weiblich') {
      formattedGender = 'Female';
    } else if (formattedGender.toLowerCase() == 'other' ||
        formattedGender.toLowerCase() == 'others' ||
        formattedGender.toLowerCase() == 'divers') {
      formattedGender = 'Others';
    } else if (formattedGender.isNotEmpty) {
      formattedGender = 'Others';
    }

    Map<String, dynamic> body = {
      "password": signUpPasswordController.text,
      "confirmPassword": confirmPasswordController.text,
      "customer": {
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": signUpEmailController.text.trim(),
        "city": cityController.text.trim(),
        "country": countryController.text.trim(),
        "address": addressController.text.trim(),
        "gender": formattedGender,
        "age": ageController.text.trim(),
        "phoneNumber": fullPhoneNumber,
      }
    };

    var response = await ApiClient.postData(
      ApiUrl.registerCustomer,
      jsonEncode(body),
    );
    if (response.statusCode == 201) {
      Get.toNamed(AppRoute.otpScreen, parameters: {
        AppStrings.signUp: "true",
        AppStrings.email: signUpEmailController.text,
      });
      toastMessage(
        message: response.body["message"],
      );
    } else if (response.status.code == 500) {
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isSignUpCustomerLoading.value = false;
    refresh();
  }

  String activationCode = "";
  RxBool isSignUpClientOtp = false.obs;

  void clearOTp() {
    signUpEmailController.clear();
    signUpPasswordController.clear();
    confirmPasswordController.clear();
    nameController.clear();
    firstNameController.clear();
    lastNameController.clear();
    cityController.clear();
    countryController.clear();
    countryFlag.value = "";
    phoneCode.value = "+1";
    phoneFlag.value = "🇺🇸";
    addressController.clear();
    genderController.clear();
    ageController.clear();
    phoneNumberController.clear();
    customerProfileImage.value = "";
  }

  Future<void> signUpVerifyOTPClient() async {
    isSignUpClientOtp.value = true;
    refresh();
    int resetCode = int.tryParse(activationCode) ?? 0;

    Map<dynamic, dynamic> body = {
      "email": signUpEmailController.text,
      "verifyCode": resetCode
    };

    var response =
        await ApiClient.postData(ApiUrl.verifyCode, jsonEncode(body));
    isSignUpClientOtp.value = false;
    refresh();
    if (response.statusCode == 200) {
      clearOTp();

      // Clear the previous session to prevent cross-account bleed
      await SharePrefsHelper.remove(AppConstants.profileID);
      await SharePrefsHelper.remove(AppConstants.shopId);
      await SharePrefsHelper.remove(AppConstants.staffId);
      await SharePrefsHelper.remove(AppConstants.userId);

      // Reset chat and profile state before loading the new account
      if (Get.isRegistered<SocketChatController>()) {
        Get.find<SocketChatController>().clearSession();
      }
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().clearProfile();
      }

      final String newAccessToken = response.body['data']["accessToken"];
      ApiClient.bearerToken = newAccessToken;
      await SharePrefsHelper.setString(
          AppConstants.bearerToken, newAccessToken);

      Map<String, dynamic> decodedToken =
          JwtDecoder.decode(response.body["data"]['accessToken']);
      String role = decodedToken['role'];
      await SharePrefsHelper.setString(AppConstants.userId, decodedToken['id']);

      debugPrint('========================================================');
      debugPrint(
          '🔐 [AUTH] OTP Verified & ${role == "client" ? "Owner" : "Customer"} Signed In Successfully!');
      debugPrint('🔐 [AUTH] User ID: ${decodedToken['id']}');
      debugPrint('🔌 [AUTH] Connecting Socket Now...');
      debugPrint('========================================================');

      await SocketApi.init(token: newAccessToken);

      // Reconnect chat with the new credentials
      if (Get.isRegistered<SocketChatController>()) {
        final chat = Get.find<SocketChatController>();
        chat.clearSession();
        chat.userId.value = decodedToken['id'];
        await chat.reconnectSocket(token: newAccessToken);
      }

      // Load the profile now: chat needs profileID
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().getProfile();
      }

      NotificationService().loginUser(decodedToken['id']);

      if (role == 'client') {
        SharePrefsHelper.setBool(AppConstants.isOwner, false);

        bool isShopInfoProvided = true;
        int totalStaff = 1;
        var data = response.body['data'];
        if (data != null) {
          var user = data['user'];
          if (user != null && user is Map) {
            isShopInfoProvided = user['isShopInfoProvided'] ?? true;
            totalStaff = user['totalStaff'] ?? 1;
          } else if (data is Map) {
            isShopInfoProvided = data['isShopInfoProvided'] ?? true;
            totalStaff = data['totalStaff'] ?? 1;
          }
        }

        if (isShopInfoProvided == false) {
          Get.offAllNamed(AppRoute.ownerCompleteShopProfile);
        } else if (totalStaff == 0) {
          Get.offAllNamed(AppRoute.staffScreen, arguments: {'hideBack': true});
        } else {
          Get.offAllNamed(AppRoute.ownerHomeScreen);
        }
      } else if (role == 'customer') {
        SharePrefsHelper.setBool(AppConstants.isOwner, true);

        bool isProfileCompleted = true;
        var data = response.body['data'];
        if (data != null) {
          var user = data['user'];
          if (user != null && user is Map) {
            isProfileCompleted = user['isProfileCompleted'] ?? true;
          } else if (data is Map) {
            isProfileCompleted = data['isProfileCompleted'] ?? true;
          }
        }

        if (isProfileCompleted == false) {
          Get.offAllNamed(AppRoute.userCompleteProfile);
        } else {
          Get.offAllNamed(AppRoute.homeScreen);
        }
      } else {
        return;
      }
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isSignUpClientOtp.value = false;
    refresh();
  }

  RxBool isSignInLoading = false.obs;

  RxBool isForgetLoading = false.obs;

  Future<void> forgetPassword() async {
    isForgetLoading.value = true;
    refresh();
    Map<dynamic, String> body = {"email": emailController.text};
    var response =
        await ApiClient.postData(ApiUrl.forgetPassword, jsonEncode(body));
    isForgetLoading.value = false;
    refresh();
    if (response.statusCode == 200) {
      Get.toNamed(
        AppRoute.otpScreen,
        parameters: {
          AppStrings.signUp: "false",
          AppStrings.email: emailController.text,
        },
      );
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isForgetLoading.value = false;
    refresh();
  }

  String resetCodeInput = "";
  RxBool isForgetOtpLoading = false.obs;

  Future<void> forgetOtp() async {
    isForgetOtpLoading.value = true;
    refresh();

    int resetCode = int.tryParse(resetCodeInput) ?? 0;

    Map<String, dynamic> body = {
      "email": emailController.text,
      "resetCode": resetCode
    };

    var response = await ApiClient.postData(ApiUrl.forgetOtp, jsonEncode(body));

    isForgetOtpLoading.value = false;
    refresh();

    if (response.statusCode == 200) {
      passwordController.clear();
      Get.offAllNamed(AppRoute.resetPasswordScreen);
      toastMessage(
        message: response.body["message"],
      );
    } else if (response.statusCode == 400) {
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }

    isForgetOtpLoading.value = false;
    refresh();
  }

  RxBool isResendOtpLoading = false.obs;
  RxInt resendCountdown = 0.obs;
  Timer? _resendTimer;

  // Start the OTP resend cooldown
  void startResendCountdown({int seconds = 60}) {
    // Cancel the old timer to avoid racing timers
    _resendTimer?.cancel();
    resendCountdown.value = seconds;

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCountdown.value > 0) {
        resendCountdown.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void cancelResendTimer() {
    // Stop the cooldown timer on dispose / navigation
    _resendTimer?.cancel();
    resendCountdown.value = 0;
  }

  Future<bool> resendResetCode({required String email}) async {
    final String targetEmail = email.trim();
    if (targetEmail.isEmpty) {
      toastMessage(
        message: "Email address is required to resend the code.".tr,
      );
      return false;
    }

    isResendOtpLoading.value = true;
    refresh();

    // Backend needs the e-mail to send a new OTP
    final Map<String, dynamic> body = {
      "email": targetEmail,
    };

    final response = await ApiClient.postData(
      ApiUrl.resendResetCode,
      jsonEncode(body),
    );

    isResendOtpLoading.value = false;
    refresh();

    if (response.statusCode == 200 || response.statusCode == 201) {
      toastMessage(
        message: response.body["message"] ?? "Reset code resend successfully",
      );
      // Cooldown avoids server rate limiting
      startResendCountdown(seconds: 60);
      return true;
    } else {
      ApiChecker.checkApi(response);
      return false;
    }
  }

  RxBool isResentPassword = false.obs;

  Future<void> resetPassword() async {
    isResentPassword.value = true;
    refresh();
    Map<String, String> body = {
      "email": emailController.text,
      "password": passwordController.text,
      "confirmPassword": confirmPasswordController.text
    };
    var response = await ApiClient.postData(
      ApiUrl.resetPassword,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      resetTextFiledClear();
      Get.offAllNamed(AppRoute.signInScreen);
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isResentPassword.value = false;
    refresh();
  }

  resetTextFiledClear() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  RxBool isChangeLoading = false.obs;

  /// R-05: null = loading. Accounts created with Google / Apple have no
  /// password until they set one (no "current password" then).
  Rxn<bool> hasPassword = Rxn<bool>();
  RxList<String> linkedProviders = <String>[].obs;

  Future<void> loadLoginMethods() async {
    hasPassword.value = null;
    try {
      final response = await ApiClient.getData(ApiUrl.loginMethods);
      if (response.statusCode == 200 && response.body['data'] is Map) {
        final data = response.body['data'];
        linkedProviders.assignAll(((data['providers'] as List?) ?? [])
            .map((p) => (p is Map ? p['provider'] : '').toString())
            .where((p) => p.isNotEmpty));
        hasPassword.value = data['hasPassword'] != false;
        return;
      }
    } catch (e) {
      debugPrint('[AUTH] login-methods failed: $e');
    }
    // older backend: every account has a password
    linkedProviders.clear();
    hasPassword.value = true;
  }

  Future<void> changePassword() async {
    isChangeLoading.value = true;
    refresh();
    Map<String, String> body = {
      // empty when a Google / Apple account sets its first password
      "oldPassword": hasPassword.value == false ? "" : oldPasswordController.text,
      "newPassword": newPasswordController.text,
      "confirmNewPassword": confirmPasswordController.text
    };

    var response = await ApiClient.postData(
      ApiUrl.changePassword,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      Get.back();
      toastMessage(
          message: hasPassword.value == false
              ? "Your password has been set. You can now also sign in with your e-mail address."
                  .tr
              : response.body["message"]);
      hasPassword.value = true;
    } else {
      ApiChecker.checkApi(response);
    }
    isChangeLoading.value = false;
  }

  TextEditingController bankNameController = TextEditingController();
  TextEditingController accountNumberController = TextEditingController();
  TextEditingController accountNameController = TextEditingController();
  TextEditingController branchCodeController = TextEditingController();
  TextEditingController branchCityController = TextEditingController();

  RxBool isAddBankDetails = false.obs;

  Future<void> shopBankDetails() async {
    isAddBankDetails.value = true;
    refresh();
    Map<String, String> body = {
      "bankName": bankNameController.text,
      "bankAccountName": accountNameController.text,
      "bankAccountNumber": accountNumberController.text,
      "branchCode": branchCodeController.text,
      "bankCity": branchCityController.text
    };
    var response = await ApiClient.postData(
      ApiUrl.ownerBankDetails,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      bankDetailsTextFiledClear();
      Get.toNamed(AppRoute.signInScreen);
      toastMessage(
        message: response.body["message"],
      );
    } else if (response.status.code == 403) {
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isAddBankDetails.value = false;
    refresh();
  }

  void bankDetailsTextFiledClear() {
    bankNameController.clear();
    accountNumberController.clear();
    accountNameController.clear();
    branchCodeController.clear();
    branchCityController.clear();
  }

  TextEditingController paymentPreferencesController = TextEditingController();

  TextEditingController genderController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  String? selectedCountryCode;
  RxString countryFlag = "".obs;
  RxString phoneCode = "+1".obs;
  RxString phoneFlag = "🇺🇸".obs;

  RxBool isCustomerComplete = false.obs;

  Future<void> customerCompleteProfile() async {
    isCustomerComplete.value = true;
    refresh();

    String fullPhoneNumber = phoneNumberController.text.trim().isNotEmpty
        ? CountryDetectorHelper.formatFullPhoneNumber(
            phoneNumberController.text, phoneCode.value)
        : "";

    String formattedGender = genderController.text.trim();
    if (formattedGender.toLowerCase() == 'male' ||
        formattedGender.toLowerCase() == 'männlich') {
      formattedGender = 'Male';
    } else if (formattedGender.toLowerCase() == 'female' ||
        formattedGender.toLowerCase() == 'weiblich') {
      formattedGender = 'Female';
    } else if (formattedGender.toLowerCase() == 'other' ||
        formattedGender.toLowerCase() == 'others' ||
        formattedGender.toLowerCase() == 'divers') {
      formattedGender = 'Others';
    } else {
      formattedGender = 'Others';
    }

    // GDPR data minimisation: phone, gender, country, city are optional
    final Map<String, String> body = {};
    if (fullPhoneNumber.isNotEmpty) {
      body["phoneNumber"] = fullPhoneNumber;
    }
    if (genderController.text.trim().isNotEmpty) {
      body["gender"] = formattedGender;
    }
    if (countryController.text.trim().isNotEmpty) {
      body["country"] = countryController.text.trim();
    }
    if (cityController.text.trim().isNotEmpty) {
      body["city"] = cityController.text.trim();
    }
    var response = await ApiClient.postData(
      ApiUrl.customerCompleteProfile,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      customerProfileTextFieldClear();
      Get.toNamed(AppRoute.signInScreen);
      toastMessage(
        message: response.body["message"],
      );
    } else if (response.status.code == 403) {
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isCustomerComplete.value = false;
    refresh();
  }

  void customerProfileTextFieldClear() {
    phoneNumberController.clear();
    genderController.clear();
    cityController.clear();
    countryController.clear();
    countryFlag.value = "";
  }

  RxBool isDeleteLoading = false.obs;
  final deletePasswordController = TextEditingController();

  /// L-06 (Art. 17 GDPR): delete account; § 147 AO records are blocked server-side
  Future<void> deleteAccount() async {
    if (isDeleteLoading.value) return;
    Map<String, dynamic> confirmation;
    if (hasPassword.value == false) {
      // R-05: no password: confirm with a fresh Google / Apple sign-in
      final provider = linkedProviders.contains('apple') &&
              SocialAuthService.isAppleAvailable
          ? 'apple'
          : linkedProviders.contains('google') &&
                  SocialAuthService.isGoogleAvailable
              ? 'google'
              : null;
      if (provider == null) {
        Get.back();
        toastMessage(
            message: "Please set a password first, then delete your account."
                .tr);
        return;
      }
      isDeleteLoading.value = true;
      SocialCredential? credential;
      try {
        credential = await SocialAuthService.signIn(provider);
      } catch (_) {
        credential = null;
      }
      if (credential == null) {
        isDeleteLoading.value = false;
        return; // cancelled: popup stays open
      }
      confirmation = credential.toJson();
    } else {
      final password = deletePasswordController.text;
      if (password.isEmpty) {
        Get.back();
        toastMessage(message: "Please enter your password.".tr);
        return;
      }
      confirmation = {"password": password};
    }
    isDeleteLoading.value = true;
    refresh();
    try {
      final response = await ApiClient.patchData(
          ApiUrl.deleteAccount, jsonEncode(confirmation));
      if (response.statusCode == 200) {
        deletePasswordController.clear();
        Get.back();
        await Get.dialog(
          AlertDialog(
            title: Text("Account deleted".tr),
            content: Text("account_deleted_text".tr),
            actions: [
              TextButton(onPressed: () => Get.back(), child: Text("OK".tr)),
            ],
          ),
          barrierDismissible: false,
        );
        await ApiChecker.handleLogout(showMessage: false);
        return;
      }
      Get.back();
      if (response.statusCode == 400 ||
          response.statusCode == 403 ||
          response.statusCode == 404) {
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (_) {
      Get.back();
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isDeleteLoading.value = false;
      refresh();
    }
  }

  RxBool isExportLoading = false.obs;

  /// L-06 (Art. 15/20 GDPR): all account data as JSON, sent by e-mail.
  Future<void> exportMyData() async {
    if (isExportLoading.value) return;
    isExportLoading.value = true;
    try {
      final response = await ApiClient.postData(ApiUrl.exportMyData, jsonEncode({}));
      if (response.statusCode == 200) {
        final email = response.body is Map && response.body["data"] is Map
            ? (response.body["data"]["email"] ?? "").toString()
            : "";
        toastMessage(
            message: "We have sent your data to @email."
                .trParams({'email': email}));
      } else if (response.statusCode == 429 || response.statusCode == 400) {
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (_) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isExportLoading.value = false;
    }
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
