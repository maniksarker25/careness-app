class AppConstants {
  AppConstants._();

  static String bearerToken = "BearerToken";
  static String resetToken = "BearerToken";
  static String userId = "UserId";
  static String onBoard = "Onboard";
  static String isRememberMe = "isRememberMe";
  static String isOwner = "owner";
  static String email = "email";
  static String password = "password";
  static String isEnglishLanguageSelected = 'isEnglishLanguageSelected';

  static String successfull = "Request Successfull";
  static String error = "Oops, something went wrong";
  static String profileID = "profileID";
  static String shopId = "shopId";
  static String shopName = "shopName";
  static String staffId = "staffId";
  static String userStatus = "userStatus";
  static String rememberMe = "rememberMe";
  static String profileImage =
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTqafzhnwwYzuOTjTlaYMeQ7hxQLy_Wq8dnQg&s';
  static String salon1 =
      'https://www.salongold.co.uk/wp-content/uploads/2017/06/1-5.jpg';
  static String emptyImage =
      'https://png.pngtree.com/png-vector/20221125/ourmid/pngtree-no-image-available-icon-flatvector-illustration-picture-coming-creative-vector-png-image_40968940.jpg';
}

enum Status { loading, error, completed, internetError }

enum UserRole {
  customer,
  shopOwner;

  static UserRole parse(dynamic value) {
    if (value is UserRole) return value;
    if (value is Map) {
      return parse(value['role']);
    }
    if (value != null) {
      final str = value.toString().toLowerCase();
      if (str.contains('owner') || str.contains('client')) {
        return UserRole.shopOwner;
      }
    }
    return UserRole.customer;
  }
}

