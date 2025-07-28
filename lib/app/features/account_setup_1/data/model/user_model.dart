import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:jothidam/app/config/cache/account_setup_1/data/model/skills.dart';
import 'package:jothidam/app/features/manage_avalibility/data/model/availability.dart';

class UserModel {
  String? id;
  String? name;
  String? gender;
  String? mobileNumber;
  String? email;
  String? profilePictureUrl;
  String? country;
  DateTime? dateOfBirth;
  List<Language>? languages;
  List<LanguagesKnown>? knownLanguages;
  List<ServiceType>? serviceTypes;
  String? experienceYear;
  String? experienceMonth;
  String? shortBiography;
  String? address;
  String? identification;
  String? qualification;
  List<Award>? awards;
  List<Certificate>? certificates;
  List<ProviderIdentificationFile>? providerIdentificationFiles;
  List? providerSkills;
  List<Availability>? availabilities;
  String? charges;
  String? providerPercentage;
  bool? termsAndCondition;
  String? status;
  String? youtubeLink;
  bool? isActive;
  String? countryCode; // New field added

  UserModel({
    this.id,
    this.name,
    this.gender,
    this.mobileNumber,
    this.email,
    this.profilePictureUrl,
    this.languages,
    this.knownLanguages,
    this.dateOfBirth,
    this.serviceTypes,
    this.experienceYear,
    this.experienceMonth,
    this.country,
    this.shortBiography,
    this.address,
    this.identification,
    this.qualification,
    this.awards,
    this.certificates,
    this.providerIdentificationFiles,
    this.providerSkills,
    this.availabilities,
    this.charges,
    this.providerPercentage,
    this.termsAndCondition = false,
    this.status,
    this.youtubeLink,
    this.isActive,
    this.countryCode, // Added to constructor
  });

  // Updated factory method
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
        id: json['id'],
        name: json['name'],
        gender: json['gender'],
        mobileNumber: json['mobileNumber'],
        country: json['country'],
        email: json['email'],
        profilePictureUrl: json['profilePictureUrl'],
        languages: json['languages'] != null
            ? List<Language>.from(
                json['languages'].map((x) => Language.fromJson(x)))
            : [],
        knownLanguages: json['knownLanguages'] != null
            ? List<LanguagesKnown>.from(
                json['knownLanguages'].map((x) => LanguagesKnown.fromJson(x)))
            : [],
        serviceTypes: json['serviceTypes'] != null
            ? List<ServiceType>.from(
                json['serviceTypes'].map((x) => ServiceType.fromJson(x)))
            : [],
        qualification: json['qualification'],
        awards: json['awards'] != null
            ? List<Award>.from(json['awards'].map((x) => Award.fromJson(x)))
            : [],
        certificates: json['certificates'] != null
            ? List<Certificate>.from(
                json['certificates'].map((x) => Certificate.fromJson(x)))
            : [],
        providerIdentificationFiles: json['providerIdentificationFiles'] != null
            ? List<ProviderIdentificationFile>.from(
                json['providerIdentificationFiles']
                    .map((x) => ProviderIdentificationFile.fromJson(x)))
            : [],
        providerSkills: json['providerSkills'] as List<dynamic>?,
        availabilities: json['availabilities'] != null
            ? List<Availability>.from(
                json['availabilities'].map((x) => Availability.fromJson(x)))
            : [],
        dateOfBirth:
            json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth']) : null,
        experienceYear: json['experienceYear'],
        experienceMonth: json['experienceMonth'],
        shortBiography: json['shortBiography'],
        address: json['address'],
        identification: json['identification'],
        charges: json['charges'],
        providerPercentage: json['providerPercentage'],
        termsAndCondition: json['termsAndCondition'],
        status: json['status'],
        youtubeLink: json['youtubeLink'],
        isActive: json['isActive'],
        countryCode: json['countryCode']);
  }

  // Updated toJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'country': country,
      'mobileNumber': mobileNumber,
      'email': email,
      'profilePictureUrl': profilePictureUrl,
      'languages': languages != null
          ? List<dynamic>.from(languages!.map((x) => x.toJson()))
          : null,
      'knownLanguages': knownLanguages != null
          ? List<dynamic>.from(knownLanguages!.map((x) => x.toJson()))
          : null,
      'serviceTypes': serviceTypes != null
          ? List<dynamic>.from(serviceTypes!.map((x) => x.toJson()))
          : null,
      'qualification': qualification,
      'awards': awards != null
          ? List<dynamic>.from(awards!.map((x) => x.toJson()))
          : null,
      'certificates': certificates != null
          ? List<dynamic>.from(certificates!.map((x) => x.toJson()))
          : null,
      'providerIdentificationFiles': providerIdentificationFiles != null
          ? List<dynamic>.from(
              providerIdentificationFiles!.map((x) => x.toJson()))
          : null,
      'providerSkills': providerSkills != null
          ? providerSkills!
          //  List<dynamic>.from(skills!.map((x) => x.toJson()))
          : [],
      'availabilities': availabilities != null
          ? List<dynamic>.from(availabilities!.map((x) => x.toJson()))
          : null,
      'dateOfBirth': dateOfBirth != null
          ? DateFormat('yyyy-MM-dd').format(dateOfBirth!)
          : null,
      'experienceYear': experienceYear,
      'experienceMonth': experienceMonth,
      'shortBiography': shortBiography,
      'address': address,
      'identification': identification,
      'charges': charges,
      'providerPercentage': providerPercentage,
      'termsAndCondition': termsAndCondition,
      'status': status,
      'youtubeLink': youtubeLink,
      'isActive': isActive,
      'countryCode': countryCode, // Added to toJson
    };
  }

  // Updated toString method
  @override
  String toString() {
    return 'UserModel(\n'
        '  id: $id,\n'
        '  name: $name,\n'
        '  gender: $gender,\n'
        '  country: $country,\n'
        '  mobileNumber: $mobileNumber,\n'
        '  email: $email,\n'
        '  profilePictureUrl: $profilePictureUrl,\n'
        '  dateOfBirth: ${dateOfBirth != null ? DateFormat('yyyy-MM-dd').format(dateOfBirth!) : null},\n'
        '  languages: ${languages?.map((e) => e.toString()).toList()},\n'
        '  knownLanguages: ${knownLanguages?.map((e) => e.toString()).toList()},\n'
        '  serviceTypes: ${serviceTypes?.map((e) => e.toString()).toList()},\n'
        '  experienceYear: $experienceYear,\n'
        '  experienceMonth: $experienceMonth,\n'
        '  shortBiography: $shortBiography,\n'
        '  address: $address,\n'
        '  identification: $identification,\n'
        '  qualification: $qualification,\n'
        '  awards: ${awards?.map((e) => e.toString()).toList()},\n'
        '  certificates: ${certificates?.map((e) => e.toString()).toList()},\n'
        '  providerIdentificationFiles: ${providerIdentificationFiles?.map((e) => e.toString()).toList()},\n'
        '  skill: $providerSkills,\n'
        '  availabilities: ${availabilities?.map((e) => e.toString()).toList()},\n'
        '  charges: $charges,\n'
        '  providerPercentage: $providerPercentage,\n'
        '  termsAndCondition: $termsAndCondition,\n'
        '  status: $status,\n'
        '  youtubeLink: $youtubeLink,\n'
        '  isActive: $isActive,\n'
        '  countryCode: $countryCode,\n' // Added to toString
        ')';
  }
}

class Skill {
  String? skill;

  Skill({this.skill});

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(skill: json['skill']);
  }

  Map<String, dynamic> toJson() {
    return {
      'skill': skill,
    };
  }

  @override
  String toString() {
    return 'Skill(skill: $skill)';
  }
}

class ProviderIdentificationFile {
  String? fileUrl; // Only fileUrl is required

  ProviderIdentificationFile({this.fileUrl});

  factory ProviderIdentificationFile.fromJson(Map<String, dynamic> json) {
    return ProviderIdentificationFile(
      fileUrl: json['fileUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileUrl': fileUrl,
    };
  }

  @override
  String toString() {
    return 'ProviderIdentificationFile(fileUrl: $fileUrl)';
  }
}

class Certificate {
  String? certificateName;
  DateTime? certificateDate;
  List<CertificateFile>? certificateFiles;

  Certificate({
    this.certificateName,
    this.certificateDate,
    this.certificateFiles,
  });

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      certificateName: json['certificate'],
      certificateDate: json['certificateDate'] != null
          ? DateTime.parse(json['certificateDate']) // Convert to DateTime
          : null,
      certificateFiles: json['certificateFiles'] != null
          ? List<CertificateFile>.from(
              json['certificateFiles'].map((x) => CertificateFile.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'certificate': certificateName,
      'certificateDate': certificateDate != null
          ? DateFormat('yyyy-MM-dd')
              .format(certificateDate!) // Convert to date-only format
          : null,
      'certificateFiles': certificateFiles != null
          ? List<dynamic>.from(certificateFiles!.map((x) => x.toJson()))
          : null,
    };
  }

  @override
  String toString() {
    return 'Certificate(\n'
        '  certificateName: $certificateName,\n'
        '  certificateDate: ${certificateDate != null ? DateFormat('yyyy-MM-dd').format(certificateDate!) : null},\n'
        '  certificateFiles: ${certificateFiles?.map((e) => e.toString()).toList()},\n'
        ')';
  }
}

class CertificateFile {
  String? fileUrl;

  CertificateFile({this.fileUrl});

  factory CertificateFile.fromJson(Map<String, dynamic> json) {
    return CertificateFile(
      fileUrl: json['fileUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileUrl': fileUrl,
    };
  }

  @override
  String toString() {
    return 'CertificateFile(fileUrl: $fileUrl)';
  }
}

class Language {
  String? language;

  Language({
    this.language,
  });

  factory Language.fromJson(Map<String, dynamic> json) {
    return Language(
      language: json['language'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': language,
    };
  }

  @override
  String toString() {
    return 'Language(language: $language)';
  }
}

class LanguagesKnown {
  String? knownLanguage;

  LanguagesKnown({this.knownLanguage});

  factory LanguagesKnown.fromJson(Map<String, dynamic> json) {
    return LanguagesKnown(
      knownLanguage: json['knownLanguage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'knownLanguage': knownLanguage,
    };
  }

  @override
  String toString() {
    return 'LanguagesKnown(knownLanguage: $knownLanguage)';
  }
}

class ServiceType {
  String? serviceType;

  ServiceType({
    this.serviceType,
  });

  factory ServiceType.fromJson(Map<String, dynamic> json) {
    return ServiceType(
      serviceType: json['serviceType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceType': serviceType,
    };
  }

  @override
  String toString() {
    return 'ServiceType(serviceType: $serviceType)';
  }
}

class Award {
  String? awardName;
  DateTime? awardDate; // Updated to DateTime
  List<AwardFile>? awardFiles;

  Award({
    this.awardName,
    this.awardDate,
    this.awardFiles,
  });

  factory Award.fromJson(Map<String, dynamic> json) {
    return Award(
      awardName: json['award'],
      awardDate: json['awardDate'] != null
          ? DateTime.parse(json['awardDate']) // Convert to DateTime
          : null,
      awardFiles: json['awardFiles'] != null
          ? List<AwardFile>.from(
              json['awardFiles'].map((x) => AwardFile.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'award': awardName,
      'awardDate': awardDate != null
          ? DateFormat('yyyy-MM-dd')
              .format(awardDate!) // Convert to date-only format
          : null,
      'awardFiles': awardFiles != null
          ? List<dynamic>.from(awardFiles!.map((x) => x.toJson()))
          : null,
    };
  }

  @override
  String toString() {
    return 'Award(\n'
        '  award: $awardName,\n'
        '  awardDate: ${awardDate != null ? DateFormat('yyyy-MM-dd').format(awardDate!) : null},\n'
        '  awardFiles: ${awardFiles?.map((e) => e.toString()).toList()},\n'
        ')';
  }
}

class AwardFile {
  String? fileUrl;

  AwardFile({this.fileUrl});

  factory AwardFile.fromJson(Map<String, dynamic> json) {
    return AwardFile(
      fileUrl: json['fileUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileUrl': fileUrl,
    };
  }

  @override
  String toString() {
    return 'AwardFile(fileUrl: $fileUrl)';
  }
}

class TimeSlot {
  final String? slotId;
  final String startHour;
  final String startMinute;
  final String endHour;
  final String endMinute;

  TimeSlot(
      {required this.startHour,
      required this.startMinute,
      required this.endHour,
      required this.endMinute,
      this.slotId});

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      slotId: json['id'],
      startHour: json['startHour'],
      startMinute: json['startMinute'],
      endHour: json['endHour'],
      endMinute: json['endMinute'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': slotId,
      'startHour': startHour,
      'startMinute': startMinute,
      'endHour': endHour,
      'endMinute': endMinute,
    };
  }

  String formatTimeOfDay(String hour, String minute) {
    final time = TimeOfDay(
      hour: int.parse(hour),
      minute: int.parse(minute),
    );
    final now = DateTime.now();
    final dateTime =
        DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format24Hour = DateFormat('hh:mm a'); // 12-hour format with AM/PM
    final formattedTime = format24Hour.format(dateTime);

    // Capitalize AM/PM
    final capitalizedTime =
        formattedTime.replaceAllMapped(RegExp(r'(AM|PM)'), (match) {
      return match.group(0)!.toUpperCase();
    });

    return capitalizedTime;
  }

  @override
  String toString() {
    return 'TimeSlot(\n'
        '  slotId: $slotId,\n'
        '  startHour: $startHour,\n'
        '  startMinute: $startMinute,\n'
        '  endHour: $endHour,\n'
        '  endMinute: $endMinute,\n'
        ')';
  }
}
