class PredictedPlaces {
  String? mainText;
  String? secondaryText;
  String? placeID;

  PredictedPlaces({this.mainText, this.secondaryText, this.placeID});

  // إصلاح الأخطاء الإملائية في مفاتيح الـ JSON لضمان عملها مع جوجل
  PredictedPlaces.fromJson(Map<String, dynamic> jsonData) {
    placeID = jsonData["place_id"];

    // تأمين جلب النصوص في حال كان structured_formatting فارغاً
    if (jsonData["structured_formatting"] != null) {
      mainText = jsonData["structured_formatting"]["main_text"];
      secondaryText = jsonData["structured_formatting"]["secondary_text"];
    }
  }
}
