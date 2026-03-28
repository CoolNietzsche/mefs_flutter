import 'package:equatable/equatable.dart';

class Partner extends Equatable {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String? mobile;
  final String? website;
  final String? street;
  final String? street2;
  final String? city;
  final String? zip;
  final int? stateId;
  final String? stateName;
  final int? countryId;
  final String? countryName;
  final String? companyName;
  final String? function;
  final bool isCompany;
  final bool isCustomer;
  final bool isSupplier;
  final bool active;
  final String? createDate;
  final String? writeDate;

  const Partner({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.mobile,
    this.website,
    this.street,
    this.street2,
    this.city,
    this.zip,
    this.stateId,
    this.stateName,
    this.countryId,
    this.countryName,
    this.companyName,
    this.function,
    this.isCompany = false,
    this.isCustomer = false,
    this.isSupplier = false,
    this.active = true,
    this.createDate,
    this.writeDate,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        mobile,
        website,
        street,
        street2,
        city,
        zip,
        stateId,
        stateName,
        countryId,
        countryName,
        companyName,
        function,
        isCompany,
        isCustomer,
        isSupplier,
        active,
        createDate,
        writeDate,
      ];

  @override
  String toString() => 'Partner(id: $id, name: $name, email: $email)';
}
