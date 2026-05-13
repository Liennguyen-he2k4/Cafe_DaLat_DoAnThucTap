class AppUserModel {
  final String uid;
  final String email;
  final String displayName;
  final String phone;
  final String photoUrl;

  AppUserModel({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.phone = '',
    this.photoUrl = '',
  });

  factory AppUserModel.fromMap(Map<String, dynamic> map) {
    return AppUserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      phone: map['phone'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phone': phone,
      'photoUrl': photoUrl,
    };
  }
}