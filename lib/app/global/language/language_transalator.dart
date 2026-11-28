import 'package:carenes/app/global/language/english.dart';
import 'package:carenes/app/global/language/german.dart';
import 'package:get/get.dart';

class Language extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        "en_US": english,
        "de_DE": german,
      };
}
