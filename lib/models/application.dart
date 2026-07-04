class AppStatus {
  static const String processing = 'diproses';
  static const String interview = 'interview';
  static const String accepted = 'diterima';

  static String label(String status) {
    switch (status) {
      case interview:
        return 'Undangan Interview';
      case accepted:
        return 'Lamaran Diterima';
      case processing:
      default:
        return 'Sedang Diproses';
    }
  }
}

class ApplicationModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String userSkill;
  final String userEmail;
  final String userPhone;
  final String userDisability;
  final String companyId;
  final String companyName;
  final String companyImage;
  final String status;
  final String createdAt;
  final String biodata;
  final String cvName;
  final String interviewAt;
  final String interviewNote;

  ApplicationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.userSkill,
    this.userEmail = '',
    this.userPhone = '',
    this.userDisability = '',
    required this.companyId,
    required this.companyName,
    required this.companyImage,
    required this.status,
    required this.createdAt,
    this.biodata = '',
    this.cvName = '',
    this.interviewAt = '',
    this.interviewNote = '',
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      userAvatar: json['userAvatar']?.toString() ?? '',
      userSkill: json['userSkill']?.toString() ?? '',
      userEmail: json['userEmail']?.toString() ?? '',
      userPhone: json['userPhone']?.toString() ?? '',
      userDisability: json['userDisability']?.toString() ?? '',
      companyId: json['companyId']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? '',
      companyImage: json['companyImage']?.toString() ?? '',
      status: json['status']?.toString() ?? AppStatus.processing,
      createdAt: json['createdAt']?.toString() ?? '',
      biodata: json['biodata']?.toString() ?? '',
      cvName: json['cvName']?.toString() ?? '',
      interviewAt: json['interviewAt']?.toString() ?? '',
      interviewNote: json['interviewNote']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'userSkill': userSkill,
        'userEmail': userEmail,
        'userPhone': userPhone,
        'userDisability': userDisability,
        'companyId': companyId,
        'companyName': companyName,
        'companyImage': companyImage,
        'status': status,
        'createdAt': createdAt,
        'biodata': biodata,
        'cvName': cvName,
        'interviewAt': interviewAt,
        'interviewNote': interviewNote,
      };

  ApplicationModel copyWith({
    String? status,
    String? interviewAt,
    String? interviewNote,
    String? biodata,
    String? cvName,
  }) {
    return ApplicationModel(
      id: id,
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      userSkill: userSkill,
      userEmail: userEmail,
      userPhone: userPhone,
      userDisability: userDisability,
      companyId: companyId,
      companyName: companyName,
      companyImage: companyImage,
      status: status ?? this.status,
      createdAt: createdAt,
      biodata: biodata ?? this.biodata,
      cvName: cvName ?? this.cvName,
      interviewAt: interviewAt ?? this.interviewAt,
      interviewNote: interviewNote ?? this.interviewNote,
    );
  }
}
