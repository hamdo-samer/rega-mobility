class DriverModel {
  String? id;
  String? name;
  String? phone;
  String? email;
  String? city;
  String? zipCode;
  // بيانات السيارة
  String? carModel;
  String? carColor;
  String? carNumber;
  String? carType;
  // روابط الوثائق الرسمية في Firebase Storage
  String? idCardUrl;
  String? licenseUrl;
  String? carDocUrl;
  
  bool isVerified = false; // القيمة الافتراضية

  DriverModel({
    this.id, this.name, this.phone, this.email,
    this.city, this.zipCode,
    this.carModel, this.carColor, this.carNumber, this.carType,
    this.idCardUrl, this.licenseUrl, this.carDocUrl,
  });

  // تحويل البيانات لـ Map لرفعها إلى Firebase
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "phone": phone,
      "email": email,
      "city": city,
      "zipCode": zipCode,
      "car_details": {
        "model": carModel,
        "color": carColor,
        "number": carNumber,
        "type": carType,
      },
      "documents": {
        "idCard": idCardUrl,
        "license": licenseUrl,
        "carDoc": carDocUrl,
      },
      "isVerified": isVerified,
      "status": "offline",
    };
  }
}