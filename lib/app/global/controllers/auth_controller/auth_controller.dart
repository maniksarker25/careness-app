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
  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Remember💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  Future<bool> isTokenValid() async {
    String? token = await loadToken();
    return token != null && token.isNotEmpty; // Token আছে কিনা চেক করা
  }

  Future<String?> loadToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.bearerToken); // Token retrieve হচ্ছে
  }

  RxBool isRemember = false.obs;

  RxInt size = 0.obs;

  void toggleRemember() {
    isRemember.value = !isRemember.value;
    refresh();
    SharePrefsHelper.setBool(AppConstants.isRememberMe, isRemember.value);
  }

  /// credentials
  ///
  /// Owner
  /// rexacow301@discounp.com
  ///
  /// bosipev393@fftube.com
  ///
  ///
  /// Customer
  /// masumrna927@gmail.com
  /// Masum017

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Controller Here💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  // clear form credentials and remember state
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

  // initialize controller state and check for remembered email
  @override
  void onInit() async {
    super.onInit();

    // Only restore email if the user previously opted into remember me; passwords are never auto-restored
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

    // print('================= SIGN IN INFO =================');
    // print('Platform: $platform');
    // print('PlayerId: ${playerId.isEmpty ? "EMPTY (See Warning Below)" : playerId}');
    // print('================================================');

    // if (playerId.isEmpty) {
    // print('⚠️ WARNING: OneSignal Player ID is EMPTY! ⚠️');
    // print('Why is this happening?');
    // print(
    //     '1. You are using an Android Emulator without Google Play Services.');
    // print('2. You clicked "Deny" on the Notification Permission prompt.');
    // print(
    //     '3. The device has no internet connection to register with Google/Apple.');
    // print(
    //     '4. You clicked login too fast before OneSignal finished initializing in the background.');
    // print(
    //     '--> To fix this, test on a REAL physical device and accept the permission prompt!');
    // }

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
      // Only persist email when user explicitly enables remember me; never persist passwords in local storage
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
      // toastMessage(
      //   message: response.body["message"],
      // );
    } else {
      SharePrefsHelper.setBool(AppConstants.rememberMe, false);
      SharePrefsHelper.setBool(AppConstants.isOwner, false);
      // Show the server error directly; a failed login must never be treated as an expired session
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

  /// Shared by e-mail and Google / Apple sign-in: stores the session,
  /// connects socket + push and routes like before.
  Future<void> completeSignIn(dynamic data) async {
    // Clear any previous user profile and session data to prevent cross-account identity bleed
    await SharePrefsHelper.remove(AppConstants.profileID);
    await SharePrefsHelper.remove(AppConstants.shopId);
    await SharePrefsHelper.remove(AppConstants.staffId);
    await SharePrefsHelper.remove(AppConstants.userId);

    // Reset in-memory chat session and profile state before loading new account data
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

    // Connect socket immediately with newly received access token and user ID
    await SocketApi.init(token: newAccessToken);

    // Sync fresh credentials to SocketChatController and reconnect
    if (Get.isRegistered<SocketChatController>()) {
      final chat = Get.find<SocketChatController>();
      chat.clearSession();
      chat.userId.value = decodedToken['id'];
      await chat.reconnectSocket(token: newAccessToken);
    }

    // Eagerly refresh active profile so profileID is immediately ready for chat routing
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().getProfile();
    }

    // Tell OneSignal this user is logged in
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

  ///: R-05 Google / Apple sign-in (customer + shop owner)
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Sign Up as a client💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Sign Up as a Customer💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Verify Otp client💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

      // Clear any previous user profile and session data to prevent cross-account identity bleed
      await SharePrefsHelper.remove(AppConstants.profileID);
      await SharePrefsHelper.remove(AppConstants.shopId);
      await SharePrefsHelper.remove(AppConstants.staffId);
      await SharePrefsHelper.remove(AppConstants.userId);

      // Reset in-memory chat session and profile state before loading new account data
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

      // Connect socket immediately with newly received access token and user ID
      await SocketApi.init(token: newAccessToken);

      // Sync fresh credentials to SocketChatController and reconnect
      if (Get.isRegistered<SocketChatController>()) {
        final chat = Get.find<SocketChatController>();
        chat.clearSession();
        chat.userId.value = decodedToken['id'];
        await chat.reconnectSocket(token: newAccessToken);
      }

      // Eagerly refresh active profile so profileID is immediately ready for chat routing
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().getProfile();
      }

      // Tell OneSignal this user is logged in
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
      // Get.offAllNamed(AppRoute.userCompleteProfile);
      toastMessage(
        message: response.body["message"],
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isSignUpClientOtp.value = false;
    refresh();
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Login💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  RxBool isSignInLoading = false.obs;

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Forgot Password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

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
          AppStrings.email: emailController.text, // Use a proper key for email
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Forgot Otp💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  String resetCodeInput = ""; // Example input for the reset code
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Resend Reset Code💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  RxBool isResendOtpLoading = false.obs;
  RxInt resendCountdown = 0.obs;
  Timer? _resendTimer;

  // start cooldown countdown timer for otp resend
  void startResendCountdown({int seconds = 60}) {
    // The previous timer instance must be cancelled to avoid racing timers and memory leaks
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

  // cancel cooldown timer
  void cancelResendTimer() {
    // Stop the active periodic countdown when navigating away or screen disposes
    _resendTimer?.cancel();
    resendCountdown.value = 0;
  }

  // resend reset code api request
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

    // The backend expects email in the request body to issue and send a new OTP code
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
      // Start cooldown timer to throttle requests and avoid server rate limiting
      startResendCountdown(seconds: 60);
      return true;
    } else {
      ApiChecker.checkApi(response);
      return false;
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Reset password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///=========Clear reset Method=============
  resetTextFiledClear() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Change password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Add bank Details💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///=========Clear Bank Details Method=============
  void bankDetailsTextFiledClear() {
    bankNameController.clear();
    accountNumberController.clear();
    accountNameController.clear();
    branchCodeController.clear();
    branchCityController.clear();
  }

  TextEditingController paymentPreferencesController = TextEditingController();

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Customer Complete Profile💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  TextEditingController genderController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  String? selectedCountryCode; // Stores the country code for city picker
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

    // GDPR data minimization: All 4 fields (phoneNumber, gender, country, city) are optional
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

  ///===================CompleteTextFiled===========

  void customerProfileTextFieldClear() {
    phoneNumberController.clear();
    genderController.clear();
    cityController.clear();
    countryController.clear();
    countryFlag.value = "";
  }

  RxBool isDeleteLoading = false.obs;
  final deletePasswordController = TextEditingController();

  /// L-06 (Art. 17 GDPR): deletes the account after the password check.
  /// Records kept under § 147 AO are blocked on the server; the user is told.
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
        Get.back(); // confirmation popup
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
    // Cancel background periodic timer when the controller is destroyed
    _resendTimer?.cancel();
    super.onClose();
  }
}
