// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, DbProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('es'),
  );
  static const VerificationMeta _savedPaymentsDataMeta = const VerificationMeta(
    'savedPaymentsData',
  );
  @override
  late final GeneratedColumn<String> savedPaymentsData =
      GeneratedColumn<String>(
        'saved_payments_data',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _privateDataMeta = const VerificationMeta(
    'privateData',
  );
  @override
  late final GeneratedColumn<String> privateData = GeneratedColumn<String>(
    'private_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _insuranceCentsMeta = const VerificationMeta(
    'insuranceCents',
  );
  @override
  late final GeneratedColumn<int> insuranceCents = GeneratedColumn<int>(
    'insurance_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serviceFeeCentsMeta = const VerificationMeta(
    'serviceFeeCents',
  );
  @override
  late final GeneratedColumn<int> serviceFeeCents = GeneratedColumn<int>(
    'service_fee_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _preferredPaymentMeta = const VerificationMeta(
    'preferredPayment',
  );
  @override
  late final GeneratedColumn<String> preferredPayment = GeneratedColumn<String>(
    'preferred_payment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    languageCode,
    savedPaymentsData,
    id,
    privateData,
    theme,
    insuranceCents,
    serviceFeeCents,
    preferredPayment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    }
    if (data.containsKey('saved_payments_data')) {
      context.handle(
        _savedPaymentsDataMeta,
        savedPaymentsData.isAcceptableOrUnknown(
          data['saved_payments_data']!,
          _savedPaymentsDataMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('private_data')) {
      context.handle(
        _privateDataMeta,
        privateData.isAcceptableOrUnknown(
          data['private_data']!,
          _privateDataMeta,
        ),
      );
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    }
    if (data.containsKey('insurance_cents')) {
      context.handle(
        _insuranceCentsMeta,
        insuranceCents.isAcceptableOrUnknown(
          data['insurance_cents']!,
          _insuranceCentsMeta,
        ),
      );
    }
    if (data.containsKey('service_fee_cents')) {
      context.handle(
        _serviceFeeCentsMeta,
        serviceFeeCents.isAcceptableOrUnknown(
          data['service_fee_cents']!,
          _serviceFeeCentsMeta,
        ),
      );
    }
    if (data.containsKey('preferred_payment')) {
      context.handle(
        _preferredPaymentMeta,
        preferredPayment.isAcceptableOrUnknown(
          data['preferred_payment']!,
          _preferredPaymentMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbProfile(
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      savedPaymentsData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_payments_data'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      privateData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}private_data'],
      ),
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      )!,
      insuranceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insurance_cents'],
      )!,
      serviceFeeCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_fee_cents'],
      )!,
      preferredPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_payment'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class DbProfile extends DataClass implements Insertable<DbProfile> {
  final String languageCode;
  final String? savedPaymentsData;
  final String id;

  /// Encrypted JSON supplied by LocalDataCipher, never plaintext personal data.
  final String? privateData;
  final String theme;
  final int insuranceCents;
  final int serviceFeeCents;
  final String? preferredPayment;
  const DbProfile({
    required this.languageCode,
    this.savedPaymentsData,
    required this.id,
    this.privateData,
    required this.theme,
    required this.insuranceCents,
    required this.serviceFeeCents,
    this.preferredPayment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['language_code'] = Variable<String>(languageCode);
    if (!nullToAbsent || savedPaymentsData != null) {
      map['saved_payments_data'] = Variable<String>(savedPaymentsData);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || privateData != null) {
      map['private_data'] = Variable<String>(privateData);
    }
    map['theme'] = Variable<String>(theme);
    map['insurance_cents'] = Variable<int>(insuranceCents);
    map['service_fee_cents'] = Variable<int>(serviceFeeCents);
    if (!nullToAbsent || preferredPayment != null) {
      map['preferred_payment'] = Variable<String>(preferredPayment);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      languageCode: Value(languageCode),
      savedPaymentsData: savedPaymentsData == null && nullToAbsent
          ? const Value.absent()
          : Value(savedPaymentsData),
      id: Value(id),
      privateData: privateData == null && nullToAbsent
          ? const Value.absent()
          : Value(privateData),
      theme: Value(theme),
      insuranceCents: Value(insuranceCents),
      serviceFeeCents: Value(serviceFeeCents),
      preferredPayment: preferredPayment == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredPayment),
    );
  }

  factory DbProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbProfile(
      languageCode: serializer.fromJson<String>(json['languageCode']),
      savedPaymentsData: serializer.fromJson<String?>(
        json['savedPaymentsData'],
      ),
      id: serializer.fromJson<String>(json['id']),
      privateData: serializer.fromJson<String?>(json['privateData']),
      theme: serializer.fromJson<String>(json['theme']),
      insuranceCents: serializer.fromJson<int>(json['insuranceCents']),
      serviceFeeCents: serializer.fromJson<int>(json['serviceFeeCents']),
      preferredPayment: serializer.fromJson<String?>(json['preferredPayment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'languageCode': serializer.toJson<String>(languageCode),
      'savedPaymentsData': serializer.toJson<String?>(savedPaymentsData),
      'id': serializer.toJson<String>(id),
      'privateData': serializer.toJson<String?>(privateData),
      'theme': serializer.toJson<String>(theme),
      'insuranceCents': serializer.toJson<int>(insuranceCents),
      'serviceFeeCents': serializer.toJson<int>(serviceFeeCents),
      'preferredPayment': serializer.toJson<String?>(preferredPayment),
    };
  }

  DbProfile copyWith({
    String? languageCode,
    Value<String?> savedPaymentsData = const Value.absent(),
    String? id,
    Value<String?> privateData = const Value.absent(),
    String? theme,
    int? insuranceCents,
    int? serviceFeeCents,
    Value<String?> preferredPayment = const Value.absent(),
  }) => DbProfile(
    languageCode: languageCode ?? this.languageCode,
    savedPaymentsData: savedPaymentsData.present
        ? savedPaymentsData.value
        : this.savedPaymentsData,
    id: id ?? this.id,
    privateData: privateData.present ? privateData.value : this.privateData,
    theme: theme ?? this.theme,
    insuranceCents: insuranceCents ?? this.insuranceCents,
    serviceFeeCents: serviceFeeCents ?? this.serviceFeeCents,
    preferredPayment: preferredPayment.present
        ? preferredPayment.value
        : this.preferredPayment,
  );
  DbProfile copyWithCompanion(ProfilesCompanion data) {
    return DbProfile(
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      savedPaymentsData: data.savedPaymentsData.present
          ? data.savedPaymentsData.value
          : this.savedPaymentsData,
      id: data.id.present ? data.id.value : this.id,
      privateData: data.privateData.present
          ? data.privateData.value
          : this.privateData,
      theme: data.theme.present ? data.theme.value : this.theme,
      insuranceCents: data.insuranceCents.present
          ? data.insuranceCents.value
          : this.insuranceCents,
      serviceFeeCents: data.serviceFeeCents.present
          ? data.serviceFeeCents.value
          : this.serviceFeeCents,
      preferredPayment: data.preferredPayment.present
          ? data.preferredPayment.value
          : this.preferredPayment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbProfile(')
          ..write('languageCode: $languageCode, ')
          ..write('savedPaymentsData: $savedPaymentsData, ')
          ..write('id: $id, ')
          ..write('privateData: $privateData, ')
          ..write('theme: $theme, ')
          ..write('insuranceCents: $insuranceCents, ')
          ..write('serviceFeeCents: $serviceFeeCents, ')
          ..write('preferredPayment: $preferredPayment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    languageCode,
    savedPaymentsData,
    id,
    privateData,
    theme,
    insuranceCents,
    serviceFeeCents,
    preferredPayment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbProfile &&
          other.languageCode == this.languageCode &&
          other.savedPaymentsData == this.savedPaymentsData &&
          other.id == this.id &&
          other.privateData == this.privateData &&
          other.theme == this.theme &&
          other.insuranceCents == this.insuranceCents &&
          other.serviceFeeCents == this.serviceFeeCents &&
          other.preferredPayment == this.preferredPayment);
}

class ProfilesCompanion extends UpdateCompanion<DbProfile> {
  final Value<String> languageCode;
  final Value<String?> savedPaymentsData;
  final Value<String> id;
  final Value<String?> privateData;
  final Value<String> theme;
  final Value<int> insuranceCents;
  final Value<int> serviceFeeCents;
  final Value<String?> preferredPayment;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.languageCode = const Value.absent(),
    this.savedPaymentsData = const Value.absent(),
    this.id = const Value.absent(),
    this.privateData = const Value.absent(),
    this.theme = const Value.absent(),
    this.insuranceCents = const Value.absent(),
    this.serviceFeeCents = const Value.absent(),
    this.preferredPayment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.languageCode = const Value.absent(),
    this.savedPaymentsData = const Value.absent(),
    required String id,
    this.privateData = const Value.absent(),
    this.theme = const Value.absent(),
    this.insuranceCents = const Value.absent(),
    this.serviceFeeCents = const Value.absent(),
    this.preferredPayment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<DbProfile> custom({
    Expression<String>? languageCode,
    Expression<String>? savedPaymentsData,
    Expression<String>? id,
    Expression<String>? privateData,
    Expression<String>? theme,
    Expression<int>? insuranceCents,
    Expression<int>? serviceFeeCents,
    Expression<String>? preferredPayment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (languageCode != null) 'language_code': languageCode,
      if (savedPaymentsData != null) 'saved_payments_data': savedPaymentsData,
      if (id != null) 'id': id,
      if (privateData != null) 'private_data': privateData,
      if (theme != null) 'theme': theme,
      if (insuranceCents != null) 'insurance_cents': insuranceCents,
      if (serviceFeeCents != null) 'service_fee_cents': serviceFeeCents,
      if (preferredPayment != null) 'preferred_payment': preferredPayment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? languageCode,
    Value<String?>? savedPaymentsData,
    Value<String>? id,
    Value<String?>? privateData,
    Value<String>? theme,
    Value<int>? insuranceCents,
    Value<int>? serviceFeeCents,
    Value<String?>? preferredPayment,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      languageCode: languageCode ?? this.languageCode,
      savedPaymentsData: savedPaymentsData ?? this.savedPaymentsData,
      id: id ?? this.id,
      privateData: privateData ?? this.privateData,
      theme: theme ?? this.theme,
      insuranceCents: insuranceCents ?? this.insuranceCents,
      serviceFeeCents: serviceFeeCents ?? this.serviceFeeCents,
      preferredPayment: preferredPayment ?? this.preferredPayment,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (savedPaymentsData.present) {
      map['saved_payments_data'] = Variable<String>(savedPaymentsData.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (privateData.present) {
      map['private_data'] = Variable<String>(privateData.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (insuranceCents.present) {
      map['insurance_cents'] = Variable<int>(insuranceCents.value);
    }
    if (serviceFeeCents.present) {
      map['service_fee_cents'] = Variable<int>(serviceFeeCents.value);
    }
    if (preferredPayment.present) {
      map['preferred_payment'] = Variable<String>(preferredPayment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('languageCode: $languageCode, ')
          ..write('savedPaymentsData: $savedPaymentsData, ')
          ..write('id: $id, ')
          ..write('privateData: $privateData, ')
          ..write('theme: $theme, ')
          ..write('insuranceCents: $insuranceCents, ')
          ..write('serviceFeeCents: $serviceFeeCents, ')
          ..write('preferredPayment: $preferredPayment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FleetCompaniesTable extends FleetCompanies
    with TableInfo<$FleetCompaniesTable, DbFleetCompany> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FleetCompaniesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, phone, sourceUrl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fleet_companies';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbFleetCompany> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbFleetCompany map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbFleetCompany(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
    );
  }

  @override
  $FleetCompaniesTable createAlias(String alias) {
    return $FleetCompaniesTable(attachedDatabase, alias);
  }
}

class DbFleetCompany extends DataClass implements Insertable<DbFleetCompany> {
  final String id;
  final String name;
  final String phone;
  final String sourceUrl;
  const DbFleetCompany({
    required this.id,
    required this.name,
    required this.phone,
    required this.sourceUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    map['source_url'] = Variable<String>(sourceUrl);
    return map;
  }

  FleetCompaniesCompanion toCompanion(bool nullToAbsent) {
    return FleetCompaniesCompanion(
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      sourceUrl: Value(sourceUrl),
    );
  }

  factory DbFleetCompany.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbFleetCompany(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
    };
  }

  DbFleetCompany copyWith({
    String? id,
    String? name,
    String? phone,
    String? sourceUrl,
  }) => DbFleetCompany(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    sourceUrl: sourceUrl ?? this.sourceUrl,
  );
  DbFleetCompany copyWithCompanion(FleetCompaniesCompanion data) {
    return DbFleetCompany(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbFleetCompany(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('sourceUrl: $sourceUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone, sourceUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbFleetCompany &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.sourceUrl == this.sourceUrl);
}

class FleetCompaniesCompanion extends UpdateCompanion<DbFleetCompany> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<String> sourceUrl;
  final Value<int> rowid;
  const FleetCompaniesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FleetCompaniesCompanion.insert({
    required String id,
    required String name,
    required String phone,
    required String sourceUrl,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       phone = Value(phone),
       sourceUrl = Value(sourceUrl);
  static Insertable<DbFleetCompany> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? sourceUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FleetCompaniesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? phone,
    Value<String>? sourceUrl,
    Value<int>? rowid,
  }) {
    return FleetCompaniesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FleetCompaniesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FleetBranchesTable extends FleetBranches
    with TableInfo<$FleetBranchesTable, DbFleetBranch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FleetBranchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyIdMeta = const VerificationMeta(
    'companyId',
  );
  @override
  late final GeneratedColumn<String> companyId = GeneratedColumn<String>(
    'company_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fleet_companies (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    companyId,
    name,
    address,
    latitude,
    longitude,
    sourceUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fleet_branches';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbFleetBranch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('company_id')) {
      context.handle(
        _companyIdMeta,
        companyId.isAcceptableOrUnknown(data['company_id']!, _companyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_companyIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceUrlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbFleetBranch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbFleetBranch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      companyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      )!,
    );
  }

  @override
  $FleetBranchesTable createAlias(String alias) {
    return $FleetBranchesTable(attachedDatabase, alias);
  }
}

class DbFleetBranch extends DataClass implements Insertable<DbFleetBranch> {
  final String id;
  final String companyId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String sourceUrl;
  const DbFleetBranch({
    required this.id,
    required this.companyId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.sourceUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['company_id'] = Variable<String>(companyId);
    map['name'] = Variable<String>(name);
    map['address'] = Variable<String>(address);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['source_url'] = Variable<String>(sourceUrl);
    return map;
  }

  FleetBranchesCompanion toCompanion(bool nullToAbsent) {
    return FleetBranchesCompanion(
      id: Value(id),
      companyId: Value(companyId),
      name: Value(name),
      address: Value(address),
      latitude: Value(latitude),
      longitude: Value(longitude),
      sourceUrl: Value(sourceUrl),
    );
  }

  factory DbFleetBranch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbFleetBranch(
      id: serializer.fromJson<String>(json['id']),
      companyId: serializer.fromJson<String>(json['companyId']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String>(json['address']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      sourceUrl: serializer.fromJson<String>(json['sourceUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'companyId': serializer.toJson<String>(companyId),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String>(address),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'sourceUrl': serializer.toJson<String>(sourceUrl),
    };
  }

  DbFleetBranch copyWith({
    String? id,
    String? companyId,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? sourceUrl,
  }) => DbFleetBranch(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    name: name ?? this.name,
    address: address ?? this.address,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    sourceUrl: sourceUrl ?? this.sourceUrl,
  );
  DbFleetBranch copyWithCompanion(FleetBranchesCompanion data) {
    return DbFleetBranch(
      id: data.id.present ? data.id.value : this.id,
      companyId: data.companyId.present ? data.companyId.value : this.companyId,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbFleetBranch(')
          ..write('id: $id, ')
          ..write('companyId: $companyId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('sourceUrl: $sourceUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, companyId, name, address, latitude, longitude, sourceUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbFleetBranch &&
          other.id == this.id &&
          other.companyId == this.companyId &&
          other.name == this.name &&
          other.address == this.address &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.sourceUrl == this.sourceUrl);
}

class FleetBranchesCompanion extends UpdateCompanion<DbFleetBranch> {
  final Value<String> id;
  final Value<String> companyId;
  final Value<String> name;
  final Value<String> address;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> sourceUrl;
  final Value<int> rowid;
  const FleetBranchesCompanion({
    this.id = const Value.absent(),
    this.companyId = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FleetBranchesCompanion.insert({
    required String id,
    required String companyId,
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    required String sourceUrl,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       companyId = Value(companyId),
       name = Value(name),
       address = Value(address),
       latitude = Value(latitude),
       longitude = Value(longitude),
       sourceUrl = Value(sourceUrl);
  static Insertable<DbFleetBranch> custom({
    Expression<String>? id,
    Expression<String>? companyId,
    Expression<String>? name,
    Expression<String>? address,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? sourceUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (companyId != null) 'company_id': companyId,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FleetBranchesCompanion copyWith({
    Value<String>? id,
    Value<String>? companyId,
    Value<String>? name,
    Value<String>? address,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? sourceUrl,
    Value<int>? rowid,
  }) {
    return FleetBranchesCompanion(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (companyId.present) {
      map['company_id'] = Variable<String>(companyId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FleetBranchesCompanion(')
          ..write('id: $id, ')
          ..write('companyId: $companyId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehiclesTable extends Vehicles
    with TableInfo<$VehiclesTable, DbVehicle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fleet_branches (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _referenceDataMeta = const VerificationMeta(
    'referenceData',
  );
  @override
  late final GeneratedColumn<String> referenceData = GeneratedColumn<String>(
    'reference_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 128,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyRateCentsMeta = const VerificationMeta(
    'dailyRateCents',
  );
  @override
  late final GeneratedColumn<int> dailyRateCents = GeneratedColumn<int>(
    'daily_rate_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transmissionMeta = const VerificationMeta(
    'transmission',
  );
  @override
  late final GeneratedColumn<String> transmission = GeneratedColumn<String>(
    'transmission',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seatsMeta = const VerificationMeta('seats');
  @override
  late final GeneratedColumn<int> seats = GeneratedColumn<int>(
    'seats',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineCcMeta = const VerificationMeta(
    'engineCc',
  );
  @override
  late final GeneratedColumn<int> engineCc = GeneratedColumn<int>(
    'engine_cc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuelMeta = const VerificationMeta('fuel');
  @override
  late final GeneratedColumn<String> fuel = GeneratedColumn<String>(
    'fuel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    branchId,
    referenceData,
    id,
    name,
    brand,
    category,
    kind,
    dailyRateCents,
    image,
    transmission,
    seats,
    engineCc,
    fuel,
    sortOrder,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbVehicle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('reference_data')) {
      context.handle(
        _referenceDataMeta,
        referenceData.isAcceptableOrUnknown(
          data['reference_data']!,
          _referenceDataMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    } else if (isInserting) {
      context.missing(_brandMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('daily_rate_cents')) {
      context.handle(
        _dailyRateCentsMeta,
        dailyRateCents.isAcceptableOrUnknown(
          data['daily_rate_cents']!,
          _dailyRateCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyRateCentsMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    } else if (isInserting) {
      context.missing(_imageMeta);
    }
    if (data.containsKey('transmission')) {
      context.handle(
        _transmissionMeta,
        transmission.isAcceptableOrUnknown(
          data['transmission']!,
          _transmissionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transmissionMeta);
    }
    if (data.containsKey('seats')) {
      context.handle(
        _seatsMeta,
        seats.isAcceptableOrUnknown(data['seats']!, _seatsMeta),
      );
    } else if (isInserting) {
      context.missing(_seatsMeta);
    }
    if (data.containsKey('engine_cc')) {
      context.handle(
        _engineCcMeta,
        engineCc.isAcceptableOrUnknown(data['engine_cc']!, _engineCcMeta),
      );
    }
    if (data.containsKey('fuel')) {
      context.handle(
        _fuelMeta,
        fuel.isAcceptableOrUnknown(data['fuel']!, _fuelMeta),
      );
    } else if (isInserting) {
      context.missing(_fuelMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbVehicle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbVehicle(
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      ),
      referenceData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_data'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      dailyRateCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_rate_cents'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      )!,
      transmission: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transmission'],
      )!,
      seats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seats'],
      )!,
      engineCc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}engine_cc'],
      ),
      fuel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }
}

class DbVehicle extends DataClass implements Insertable<DbVehicle> {
  final String? branchId;
  final String? referenceData;
  final String id;
  final String name;
  final String brand;
  final String category;
  final String kind;
  final int dailyRateCents;
  final String image;
  final String transmission;
  final int seats;
  final int? engineCc;
  final String fuel;
  final int sortOrder;
  final bool archived;
  const DbVehicle({
    this.branchId,
    this.referenceData,
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.kind,
    required this.dailyRateCents,
    required this.image,
    required this.transmission,
    required this.seats,
    this.engineCc,
    required this.fuel,
    required this.sortOrder,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || branchId != null) {
      map['branch_id'] = Variable<String>(branchId);
    }
    if (!nullToAbsent || referenceData != null) {
      map['reference_data'] = Variable<String>(referenceData);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['brand'] = Variable<String>(brand);
    map['category'] = Variable<String>(category);
    map['kind'] = Variable<String>(kind);
    map['daily_rate_cents'] = Variable<int>(dailyRateCents);
    map['image'] = Variable<String>(image);
    map['transmission'] = Variable<String>(transmission);
    map['seats'] = Variable<int>(seats);
    if (!nullToAbsent || engineCc != null) {
      map['engine_cc'] = Variable<int>(engineCc);
    }
    map['fuel'] = Variable<String>(fuel);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      branchId: branchId == null && nullToAbsent
          ? const Value.absent()
          : Value(branchId),
      referenceData: referenceData == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceData),
      id: Value(id),
      name: Value(name),
      brand: Value(brand),
      category: Value(category),
      kind: Value(kind),
      dailyRateCents: Value(dailyRateCents),
      image: Value(image),
      transmission: Value(transmission),
      seats: Value(seats),
      engineCc: engineCc == null && nullToAbsent
          ? const Value.absent()
          : Value(engineCc),
      fuel: Value(fuel),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
    );
  }

  factory DbVehicle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbVehicle(
      branchId: serializer.fromJson<String?>(json['branchId']),
      referenceData: serializer.fromJson<String?>(json['referenceData']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String>(json['brand']),
      category: serializer.fromJson<String>(json['category']),
      kind: serializer.fromJson<String>(json['kind']),
      dailyRateCents: serializer.fromJson<int>(json['dailyRateCents']),
      image: serializer.fromJson<String>(json['image']),
      transmission: serializer.fromJson<String>(json['transmission']),
      seats: serializer.fromJson<int>(json['seats']),
      engineCc: serializer.fromJson<int?>(json['engineCc']),
      fuel: serializer.fromJson<String>(json['fuel']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'branchId': serializer.toJson<String?>(branchId),
      'referenceData': serializer.toJson<String?>(referenceData),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String>(brand),
      'category': serializer.toJson<String>(category),
      'kind': serializer.toJson<String>(kind),
      'dailyRateCents': serializer.toJson<int>(dailyRateCents),
      'image': serializer.toJson<String>(image),
      'transmission': serializer.toJson<String>(transmission),
      'seats': serializer.toJson<int>(seats),
      'engineCc': serializer.toJson<int?>(engineCc),
      'fuel': serializer.toJson<String>(fuel),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  DbVehicle copyWith({
    Value<String?> branchId = const Value.absent(),
    Value<String?> referenceData = const Value.absent(),
    String? id,
    String? name,
    String? brand,
    String? category,
    String? kind,
    int? dailyRateCents,
    String? image,
    String? transmission,
    int? seats,
    Value<int?> engineCc = const Value.absent(),
    String? fuel,
    int? sortOrder,
    bool? archived,
  }) => DbVehicle(
    branchId: branchId.present ? branchId.value : this.branchId,
    referenceData: referenceData.present
        ? referenceData.value
        : this.referenceData,
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    category: category ?? this.category,
    kind: kind ?? this.kind,
    dailyRateCents: dailyRateCents ?? this.dailyRateCents,
    image: image ?? this.image,
    transmission: transmission ?? this.transmission,
    seats: seats ?? this.seats,
    engineCc: engineCc.present ? engineCc.value : this.engineCc,
    fuel: fuel ?? this.fuel,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
  );
  DbVehicle copyWithCompanion(VehiclesCompanion data) {
    return DbVehicle(
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      referenceData: data.referenceData.present
          ? data.referenceData.value
          : this.referenceData,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      category: data.category.present ? data.category.value : this.category,
      kind: data.kind.present ? data.kind.value : this.kind,
      dailyRateCents: data.dailyRateCents.present
          ? data.dailyRateCents.value
          : this.dailyRateCents,
      image: data.image.present ? data.image.value : this.image,
      transmission: data.transmission.present
          ? data.transmission.value
          : this.transmission,
      seats: data.seats.present ? data.seats.value : this.seats,
      engineCc: data.engineCc.present ? data.engineCc.value : this.engineCc,
      fuel: data.fuel.present ? data.fuel.value : this.fuel,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbVehicle(')
          ..write('branchId: $branchId, ')
          ..write('referenceData: $referenceData, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('category: $category, ')
          ..write('kind: $kind, ')
          ..write('dailyRateCents: $dailyRateCents, ')
          ..write('image: $image, ')
          ..write('transmission: $transmission, ')
          ..write('seats: $seats, ')
          ..write('engineCc: $engineCc, ')
          ..write('fuel: $fuel, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    branchId,
    referenceData,
    id,
    name,
    brand,
    category,
    kind,
    dailyRateCents,
    image,
    transmission,
    seats,
    engineCc,
    fuel,
    sortOrder,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbVehicle &&
          other.branchId == this.branchId &&
          other.referenceData == this.referenceData &&
          other.id == this.id &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.category == this.category &&
          other.kind == this.kind &&
          other.dailyRateCents == this.dailyRateCents &&
          other.image == this.image &&
          other.transmission == this.transmission &&
          other.seats == this.seats &&
          other.engineCc == this.engineCc &&
          other.fuel == this.fuel &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived);
}

class VehiclesCompanion extends UpdateCompanion<DbVehicle> {
  final Value<String?> branchId;
  final Value<String?> referenceData;
  final Value<String> id;
  final Value<String> name;
  final Value<String> brand;
  final Value<String> category;
  final Value<String> kind;
  final Value<int> dailyRateCents;
  final Value<String> image;
  final Value<String> transmission;
  final Value<int> seats;
  final Value<int?> engineCc;
  final Value<String> fuel;
  final Value<int> sortOrder;
  final Value<bool> archived;
  final Value<int> rowid;
  const VehiclesCompanion({
    this.branchId = const Value.absent(),
    this.referenceData = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.category = const Value.absent(),
    this.kind = const Value.absent(),
    this.dailyRateCents = const Value.absent(),
    this.image = const Value.absent(),
    this.transmission = const Value.absent(),
    this.seats = const Value.absent(),
    this.engineCc = const Value.absent(),
    this.fuel = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclesCompanion.insert({
    this.branchId = const Value.absent(),
    this.referenceData = const Value.absent(),
    required String id,
    required String name,
    required String brand,
    required String category,
    required String kind,
    required int dailyRateCents,
    required String image,
    required String transmission,
    required int seats,
    this.engineCc = const Value.absent(),
    required String fuel,
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       brand = Value(brand),
       category = Value(category),
       kind = Value(kind),
       dailyRateCents = Value(dailyRateCents),
       image = Value(image),
       transmission = Value(transmission),
       seats = Value(seats),
       fuel = Value(fuel);
  static Insertable<DbVehicle> custom({
    Expression<String>? branchId,
    Expression<String>? referenceData,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? category,
    Expression<String>? kind,
    Expression<int>? dailyRateCents,
    Expression<String>? image,
    Expression<String>? transmission,
    Expression<int>? seats,
    Expression<int>? engineCc,
    Expression<String>? fuel,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (branchId != null) 'branch_id': branchId,
      if (referenceData != null) 'reference_data': referenceData,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (category != null) 'category': category,
      if (kind != null) 'kind': kind,
      if (dailyRateCents != null) 'daily_rate_cents': dailyRateCents,
      if (image != null) 'image': image,
      if (transmission != null) 'transmission': transmission,
      if (seats != null) 'seats': seats,
      if (engineCc != null) 'engine_cc': engineCc,
      if (fuel != null) 'fuel': fuel,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclesCompanion copyWith({
    Value<String?>? branchId,
    Value<String?>? referenceData,
    Value<String>? id,
    Value<String>? name,
    Value<String>? brand,
    Value<String>? category,
    Value<String>? kind,
    Value<int>? dailyRateCents,
    Value<String>? image,
    Value<String>? transmission,
    Value<int>? seats,
    Value<int?>? engineCc,
    Value<String>? fuel,
    Value<int>? sortOrder,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return VehiclesCompanion(
      branchId: branchId ?? this.branchId,
      referenceData: referenceData ?? this.referenceData,
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      kind: kind ?? this.kind,
      dailyRateCents: dailyRateCents ?? this.dailyRateCents,
      image: image ?? this.image,
      transmission: transmission ?? this.transmission,
      seats: seats ?? this.seats,
      engineCc: engineCc ?? this.engineCc,
      fuel: fuel ?? this.fuel,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (referenceData.present) {
      map['reference_data'] = Variable<String>(referenceData.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (dailyRateCents.present) {
      map['daily_rate_cents'] = Variable<int>(dailyRateCents.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (transmission.present) {
      map['transmission'] = Variable<String>(transmission.value);
    }
    if (seats.present) {
      map['seats'] = Variable<int>(seats.value);
    }
    if (engineCc.present) {
      map['engine_cc'] = Variable<int>(engineCc.value);
    }
    if (fuel.present) {
      map['fuel'] = Variable<String>(fuel.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('branchId: $branchId, ')
          ..write('referenceData: $referenceData, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('category: $category, ')
          ..write('kind: $kind, ')
          ..write('dailyRateCents: $dailyRateCents, ')
          ..write('image: $image, ')
          ..write('transmission: $transmission, ')
          ..write('seats: $seats, ')
          ..write('engineCc: $engineCc, ')
          ..write('fuel: $fuel, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReservationsTable extends Reservations
    with TableInfo<$ReservationsTable, DbReservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _quoteContextMeta = const VerificationMeta(
    'quoteContext',
  );
  @override
  late final GeneratedColumn<String> quoteContext = GeneratedColumn<String>(
    'quote_context',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PEN'),
  );
  static const VerificationMeta _savedPaymentSnapshotMeta =
      const VerificationMeta('savedPaymentSnapshot');
  @override
  late final GeneratedColumn<String> savedPaymentSnapshot =
      GeneratedColumn<String>(
        'saved_payment_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _approvalDataMeta = const VerificationMeta(
    'approvalData',
  );
  @override
  late final GeneratedColumn<String> approvalData = GeneratedColumn<String>(
    'approval_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenseIdMeta = const VerificationMeta(
    'licenseId',
  );
  @override
  late final GeneratedColumn<String> licenseId = GeneratedColumn<String>(
    'license_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenseSnapshotMeta = const VerificationMeta(
    'licenseSnapshot',
  );
  @override
  late final GeneratedColumn<String> licenseSnapshot = GeneratedColumn<String>(
    'license_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 160,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _invoiceIdMeta = const VerificationMeta(
    'invoiceId',
  );
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
    'invoice_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _vehicleNameMeta = const VerificationMeta(
    'vehicleName',
  );
  @override
  late final GeneratedColumn<String> vehicleName = GeneratedColumn<String>(
    'vehicle_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyRateCentsMeta = const VerificationMeta(
    'dailyRateCents',
  );
  @override
  late final GeneratedColumn<int> dailyRateCents = GeneratedColumn<int>(
    'daily_rate_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _insuranceCentsMeta = const VerificationMeta(
    'insuranceCents',
  );
  @override
  late final GeneratedColumn<int> insuranceCents = GeneratedColumn<int>(
    'insurance_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serviceFeeCentsMeta = const VerificationMeta(
    'serviceFeeCents',
  );
  @override
  late final GeneratedColumn<int> serviceFeeCents = GeneratedColumn<int>(
    'service_fee_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyIdMeta = const VerificationMeta(
    'companyId',
  );
  @override
  late final GeneratedColumn<String> companyId = GeneratedColumn<String>(
    'company_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _companyNameMeta = const VerificationMeta(
    'companyName',
  );
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
    'company_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _companyAddressMeta = const VerificationMeta(
    'companyAddress',
  );
  @override
  late final GeneratedColumn<String> companyAddress = GeneratedColumn<String>(
    'company_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('request_pending'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    quoteContext,
    currency,
    savedPaymentSnapshot,
    approvalData,
    licenseId,
    licenseSnapshot,
    ownerId,
    id,
    invoiceId,
    customerName,
    country,
    vehicleId,
    vehicleName,
    kind,
    startDate,
    endDate,
    days,
    dailyRateCents,
    insuranceCents,
    serviceFeeCents,
    totalCents,
    companyId,
    companyName,
    companyAddress,
    status,
    createdAt,
    paymentMethod,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbReservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('quote_context')) {
      context.handle(
        _quoteContextMeta,
        quoteContext.isAcceptableOrUnknown(
          data['quote_context']!,
          _quoteContextMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('saved_payment_snapshot')) {
      context.handle(
        _savedPaymentSnapshotMeta,
        savedPaymentSnapshot.isAcceptableOrUnknown(
          data['saved_payment_snapshot']!,
          _savedPaymentSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('approval_data')) {
      context.handle(
        _approvalDataMeta,
        approvalData.isAcceptableOrUnknown(
          data['approval_data']!,
          _approvalDataMeta,
        ),
      );
    }
    if (data.containsKey('license_id')) {
      context.handle(
        _licenseIdMeta,
        licenseId.isAcceptableOrUnknown(data['license_id']!, _licenseIdMeta),
      );
    }
    if (data.containsKey('license_snapshot')) {
      context.handle(
        _licenseSnapshotMeta,
        licenseSnapshot.isAcceptableOrUnknown(
          data['license_snapshot']!,
          _licenseSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(
        _invoiceIdMeta,
        invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('vehicle_name')) {
      context.handle(
        _vehicleNameMeta,
        vehicleName.isAcceptableOrUnknown(
          data['vehicle_name']!,
          _vehicleNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vehicleNameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    } else if (isInserting) {
      context.missing(_daysMeta);
    }
    if (data.containsKey('daily_rate_cents')) {
      context.handle(
        _dailyRateCentsMeta,
        dailyRateCents.isAcceptableOrUnknown(
          data['daily_rate_cents']!,
          _dailyRateCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyRateCentsMeta);
    }
    if (data.containsKey('insurance_cents')) {
      context.handle(
        _insuranceCentsMeta,
        insuranceCents.isAcceptableOrUnknown(
          data['insurance_cents']!,
          _insuranceCentsMeta,
        ),
      );
    }
    if (data.containsKey('service_fee_cents')) {
      context.handle(
        _serviceFeeCentsMeta,
        serviceFeeCents.isAcceptableOrUnknown(
          data['service_fee_cents']!,
          _serviceFeeCentsMeta,
        ),
      );
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    if (data.containsKey('company_id')) {
      context.handle(
        _companyIdMeta,
        companyId.isAcceptableOrUnknown(data['company_id']!, _companyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_companyIdMeta);
    }
    if (data.containsKey('company_name')) {
      context.handle(
        _companyNameMeta,
        companyName.isAcceptableOrUnknown(
          data['company_name']!,
          _companyNameMeta,
        ),
      );
    }
    if (data.containsKey('company_address')) {
      context.handle(
        _companyAddressMeta,
        companyAddress.isAcceptableOrUnknown(
          data['company_address']!,
          _companyAddressMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId, invoiceId},
  ];
  @override
  DbReservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbReservation(
      quoteContext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote_context'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      savedPaymentSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_payment_snapshot'],
      ),
      approvalData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approval_data'],
      ),
      licenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_id'],
      ),
      licenseSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_snapshot'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      invoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_id'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      vehicleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      )!,
      dailyRateCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_rate_cents'],
      )!,
      insuranceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insurance_cents'],
      )!,
      serviceFeeCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_fee_cents'],
      )!,
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      )!,
      companyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_id'],
      )!,
      companyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_name'],
      ),
      companyAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_address'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      ),
    );
  }

  @override
  $ReservationsTable createAlias(String alias) {
    return $ReservationsTable(attachedDatabase, alias);
  }
}

class DbReservation extends DataClass implements Insertable<DbReservation> {
  final String? quoteContext;
  final String currency;
  final String? savedPaymentSnapshot;

  /// Encrypted acceptance record; null for historical requests.
  final String? approvalData;

  /// Historical encrypted snapshot. Deleting a license must not delete history.
  final String? licenseId;
  final String? licenseSnapshot;
  final String ownerId;
  final String id;
  final String invoiceId;
  final String customerName;
  final String country;
  final String vehicleId;
  final String vehicleName;
  final String kind;
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final int dailyRateCents;
  final int insuranceCents;
  final int serviceFeeCents;
  final int totalCents;
  final String companyId;
  final String? companyName;
  final String? companyAddress;
  final String status;
  final DateTime createdAt;
  final String? paymentMethod;
  const DbReservation({
    this.quoteContext,
    required this.currency,
    this.savedPaymentSnapshot,
    this.approvalData,
    this.licenseId,
    this.licenseSnapshot,
    required this.ownerId,
    required this.id,
    required this.invoiceId,
    required this.customerName,
    required this.country,
    required this.vehicleId,
    required this.vehicleName,
    required this.kind,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.dailyRateCents,
    required this.insuranceCents,
    required this.serviceFeeCents,
    required this.totalCents,
    required this.companyId,
    this.companyName,
    this.companyAddress,
    required this.status,
    required this.createdAt,
    this.paymentMethod,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || quoteContext != null) {
      map['quote_context'] = Variable<String>(quoteContext);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || savedPaymentSnapshot != null) {
      map['saved_payment_snapshot'] = Variable<String>(savedPaymentSnapshot);
    }
    if (!nullToAbsent || approvalData != null) {
      map['approval_data'] = Variable<String>(approvalData);
    }
    if (!nullToAbsent || licenseId != null) {
      map['license_id'] = Variable<String>(licenseId);
    }
    if (!nullToAbsent || licenseSnapshot != null) {
      map['license_snapshot'] = Variable<String>(licenseSnapshot);
    }
    map['owner_id'] = Variable<String>(ownerId);
    map['id'] = Variable<String>(id);
    map['invoice_id'] = Variable<String>(invoiceId);
    map['customer_name'] = Variable<String>(customerName);
    map['country'] = Variable<String>(country);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['vehicle_name'] = Variable<String>(vehicleName);
    map['kind'] = Variable<String>(kind);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['days'] = Variable<int>(days);
    map['daily_rate_cents'] = Variable<int>(dailyRateCents);
    map['insurance_cents'] = Variable<int>(insuranceCents);
    map['service_fee_cents'] = Variable<int>(serviceFeeCents);
    map['total_cents'] = Variable<int>(totalCents);
    map['company_id'] = Variable<String>(companyId);
    if (!nullToAbsent || companyName != null) {
      map['company_name'] = Variable<String>(companyName);
    }
    if (!nullToAbsent || companyAddress != null) {
      map['company_address'] = Variable<String>(companyAddress);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(paymentMethod);
    }
    return map;
  }

  ReservationsCompanion toCompanion(bool nullToAbsent) {
    return ReservationsCompanion(
      quoteContext: quoteContext == null && nullToAbsent
          ? const Value.absent()
          : Value(quoteContext),
      currency: Value(currency),
      savedPaymentSnapshot: savedPaymentSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(savedPaymentSnapshot),
      approvalData: approvalData == null && nullToAbsent
          ? const Value.absent()
          : Value(approvalData),
      licenseId: licenseId == null && nullToAbsent
          ? const Value.absent()
          : Value(licenseId),
      licenseSnapshot: licenseSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(licenseSnapshot),
      ownerId: Value(ownerId),
      id: Value(id),
      invoiceId: Value(invoiceId),
      customerName: Value(customerName),
      country: Value(country),
      vehicleId: Value(vehicleId),
      vehicleName: Value(vehicleName),
      kind: Value(kind),
      startDate: Value(startDate),
      endDate: Value(endDate),
      days: Value(days),
      dailyRateCents: Value(dailyRateCents),
      insuranceCents: Value(insuranceCents),
      serviceFeeCents: Value(serviceFeeCents),
      totalCents: Value(totalCents),
      companyId: Value(companyId),
      companyName: companyName == null && nullToAbsent
          ? const Value.absent()
          : Value(companyName),
      companyAddress: companyAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(companyAddress),
      status: Value(status),
      createdAt: Value(createdAt),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
    );
  }

  factory DbReservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbReservation(
      quoteContext: serializer.fromJson<String?>(json['quoteContext']),
      currency: serializer.fromJson<String>(json['currency']),
      savedPaymentSnapshot: serializer.fromJson<String?>(
        json['savedPaymentSnapshot'],
      ),
      approvalData: serializer.fromJson<String?>(json['approvalData']),
      licenseId: serializer.fromJson<String?>(json['licenseId']),
      licenseSnapshot: serializer.fromJson<String?>(json['licenseSnapshot']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      id: serializer.fromJson<String>(json['id']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      customerName: serializer.fromJson<String>(json['customerName']),
      country: serializer.fromJson<String>(json['country']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      vehicleName: serializer.fromJson<String>(json['vehicleName']),
      kind: serializer.fromJson<String>(json['kind']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      days: serializer.fromJson<int>(json['days']),
      dailyRateCents: serializer.fromJson<int>(json['dailyRateCents']),
      insuranceCents: serializer.fromJson<int>(json['insuranceCents']),
      serviceFeeCents: serializer.fromJson<int>(json['serviceFeeCents']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
      companyId: serializer.fromJson<String>(json['companyId']),
      companyName: serializer.fromJson<String?>(json['companyName']),
      companyAddress: serializer.fromJson<String?>(json['companyAddress']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'quoteContext': serializer.toJson<String?>(quoteContext),
      'currency': serializer.toJson<String>(currency),
      'savedPaymentSnapshot': serializer.toJson<String?>(savedPaymentSnapshot),
      'approvalData': serializer.toJson<String?>(approvalData),
      'licenseId': serializer.toJson<String?>(licenseId),
      'licenseSnapshot': serializer.toJson<String?>(licenseSnapshot),
      'ownerId': serializer.toJson<String>(ownerId),
      'id': serializer.toJson<String>(id),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'customerName': serializer.toJson<String>(customerName),
      'country': serializer.toJson<String>(country),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'vehicleName': serializer.toJson<String>(vehicleName),
      'kind': serializer.toJson<String>(kind),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'days': serializer.toJson<int>(days),
      'dailyRateCents': serializer.toJson<int>(dailyRateCents),
      'insuranceCents': serializer.toJson<int>(insuranceCents),
      'serviceFeeCents': serializer.toJson<int>(serviceFeeCents),
      'totalCents': serializer.toJson<int>(totalCents),
      'companyId': serializer.toJson<String>(companyId),
      'companyName': serializer.toJson<String?>(companyName),
      'companyAddress': serializer.toJson<String?>(companyAddress),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'paymentMethod': serializer.toJson<String?>(paymentMethod),
    };
  }

  DbReservation copyWith({
    Value<String?> quoteContext = const Value.absent(),
    String? currency,
    Value<String?> savedPaymentSnapshot = const Value.absent(),
    Value<String?> approvalData = const Value.absent(),
    Value<String?> licenseId = const Value.absent(),
    Value<String?> licenseSnapshot = const Value.absent(),
    String? ownerId,
    String? id,
    String? invoiceId,
    String? customerName,
    String? country,
    String? vehicleId,
    String? vehicleName,
    String? kind,
    DateTime? startDate,
    DateTime? endDate,
    int? days,
    int? dailyRateCents,
    int? insuranceCents,
    int? serviceFeeCents,
    int? totalCents,
    String? companyId,
    Value<String?> companyName = const Value.absent(),
    Value<String?> companyAddress = const Value.absent(),
    String? status,
    DateTime? createdAt,
    Value<String?> paymentMethod = const Value.absent(),
  }) => DbReservation(
    quoteContext: quoteContext.present ? quoteContext.value : this.quoteContext,
    currency: currency ?? this.currency,
    savedPaymentSnapshot: savedPaymentSnapshot.present
        ? savedPaymentSnapshot.value
        : this.savedPaymentSnapshot,
    approvalData: approvalData.present ? approvalData.value : this.approvalData,
    licenseId: licenseId.present ? licenseId.value : this.licenseId,
    licenseSnapshot: licenseSnapshot.present
        ? licenseSnapshot.value
        : this.licenseSnapshot,
    ownerId: ownerId ?? this.ownerId,
    id: id ?? this.id,
    invoiceId: invoiceId ?? this.invoiceId,
    customerName: customerName ?? this.customerName,
    country: country ?? this.country,
    vehicleId: vehicleId ?? this.vehicleId,
    vehicleName: vehicleName ?? this.vehicleName,
    kind: kind ?? this.kind,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    days: days ?? this.days,
    dailyRateCents: dailyRateCents ?? this.dailyRateCents,
    insuranceCents: insuranceCents ?? this.insuranceCents,
    serviceFeeCents: serviceFeeCents ?? this.serviceFeeCents,
    totalCents: totalCents ?? this.totalCents,
    companyId: companyId ?? this.companyId,
    companyName: companyName.present ? companyName.value : this.companyName,
    companyAddress: companyAddress.present
        ? companyAddress.value
        : this.companyAddress,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
  );
  DbReservation copyWithCompanion(ReservationsCompanion data) {
    return DbReservation(
      quoteContext: data.quoteContext.present
          ? data.quoteContext.value
          : this.quoteContext,
      currency: data.currency.present ? data.currency.value : this.currency,
      savedPaymentSnapshot: data.savedPaymentSnapshot.present
          ? data.savedPaymentSnapshot.value
          : this.savedPaymentSnapshot,
      approvalData: data.approvalData.present
          ? data.approvalData.value
          : this.approvalData,
      licenseId: data.licenseId.present ? data.licenseId.value : this.licenseId,
      licenseSnapshot: data.licenseSnapshot.present
          ? data.licenseSnapshot.value
          : this.licenseSnapshot,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      id: data.id.present ? data.id.value : this.id,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      country: data.country.present ? data.country.value : this.country,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      vehicleName: data.vehicleName.present
          ? data.vehicleName.value
          : this.vehicleName,
      kind: data.kind.present ? data.kind.value : this.kind,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      days: data.days.present ? data.days.value : this.days,
      dailyRateCents: data.dailyRateCents.present
          ? data.dailyRateCents.value
          : this.dailyRateCents,
      insuranceCents: data.insuranceCents.present
          ? data.insuranceCents.value
          : this.insuranceCents,
      serviceFeeCents: data.serviceFeeCents.present
          ? data.serviceFeeCents.value
          : this.serviceFeeCents,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      companyId: data.companyId.present ? data.companyId.value : this.companyId,
      companyName: data.companyName.present
          ? data.companyName.value
          : this.companyName,
      companyAddress: data.companyAddress.present
          ? data.companyAddress.value
          : this.companyAddress,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbReservation(')
          ..write('quoteContext: $quoteContext, ')
          ..write('currency: $currency, ')
          ..write('savedPaymentSnapshot: $savedPaymentSnapshot, ')
          ..write('approvalData: $approvalData, ')
          ..write('licenseId: $licenseId, ')
          ..write('licenseSnapshot: $licenseSnapshot, ')
          ..write('ownerId: $ownerId, ')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('customerName: $customerName, ')
          ..write('country: $country, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('vehicleName: $vehicleName, ')
          ..write('kind: $kind, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('days: $days, ')
          ..write('dailyRateCents: $dailyRateCents, ')
          ..write('insuranceCents: $insuranceCents, ')
          ..write('serviceFeeCents: $serviceFeeCents, ')
          ..write('totalCents: $totalCents, ')
          ..write('companyId: $companyId, ')
          ..write('companyName: $companyName, ')
          ..write('companyAddress: $companyAddress, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('paymentMethod: $paymentMethod')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    quoteContext,
    currency,
    savedPaymentSnapshot,
    approvalData,
    licenseId,
    licenseSnapshot,
    ownerId,
    id,
    invoiceId,
    customerName,
    country,
    vehicleId,
    vehicleName,
    kind,
    startDate,
    endDate,
    days,
    dailyRateCents,
    insuranceCents,
    serviceFeeCents,
    totalCents,
    companyId,
    companyName,
    companyAddress,
    status,
    createdAt,
    paymentMethod,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbReservation &&
          other.quoteContext == this.quoteContext &&
          other.currency == this.currency &&
          other.savedPaymentSnapshot == this.savedPaymentSnapshot &&
          other.approvalData == this.approvalData &&
          other.licenseId == this.licenseId &&
          other.licenseSnapshot == this.licenseSnapshot &&
          other.ownerId == this.ownerId &&
          other.id == this.id &&
          other.invoiceId == this.invoiceId &&
          other.customerName == this.customerName &&
          other.country == this.country &&
          other.vehicleId == this.vehicleId &&
          other.vehicleName == this.vehicleName &&
          other.kind == this.kind &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.days == this.days &&
          other.dailyRateCents == this.dailyRateCents &&
          other.insuranceCents == this.insuranceCents &&
          other.serviceFeeCents == this.serviceFeeCents &&
          other.totalCents == this.totalCents &&
          other.companyId == this.companyId &&
          other.companyName == this.companyName &&
          other.companyAddress == this.companyAddress &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.paymentMethod == this.paymentMethod);
}

class ReservationsCompanion extends UpdateCompanion<DbReservation> {
  final Value<String?> quoteContext;
  final Value<String> currency;
  final Value<String?> savedPaymentSnapshot;
  final Value<String?> approvalData;
  final Value<String?> licenseId;
  final Value<String?> licenseSnapshot;
  final Value<String> ownerId;
  final Value<String> id;
  final Value<String> invoiceId;
  final Value<String> customerName;
  final Value<String> country;
  final Value<String> vehicleId;
  final Value<String> vehicleName;
  final Value<String> kind;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<int> days;
  final Value<int> dailyRateCents;
  final Value<int> insuranceCents;
  final Value<int> serviceFeeCents;
  final Value<int> totalCents;
  final Value<String> companyId;
  final Value<String?> companyName;
  final Value<String?> companyAddress;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<String?> paymentMethod;
  final Value<int> rowid;
  const ReservationsCompanion({
    this.quoteContext = const Value.absent(),
    this.currency = const Value.absent(),
    this.savedPaymentSnapshot = const Value.absent(),
    this.approvalData = const Value.absent(),
    this.licenseId = const Value.absent(),
    this.licenseSnapshot = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.id = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.country = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.vehicleName = const Value.absent(),
    this.kind = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.days = const Value.absent(),
    this.dailyRateCents = const Value.absent(),
    this.insuranceCents = const Value.absent(),
    this.serviceFeeCents = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.companyId = const Value.absent(),
    this.companyName = const Value.absent(),
    this.companyAddress = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReservationsCompanion.insert({
    this.quoteContext = const Value.absent(),
    this.currency = const Value.absent(),
    this.savedPaymentSnapshot = const Value.absent(),
    this.approvalData = const Value.absent(),
    this.licenseId = const Value.absent(),
    this.licenseSnapshot = const Value.absent(),
    required String ownerId,
    required String id,
    required String invoiceId,
    required String customerName,
    required String country,
    required String vehicleId,
    required String vehicleName,
    required String kind,
    required DateTime startDate,
    required DateTime endDate,
    required int days,
    required int dailyRateCents,
    this.insuranceCents = const Value.absent(),
    this.serviceFeeCents = const Value.absent(),
    required int totalCents,
    required String companyId,
    this.companyName = const Value.absent(),
    this.companyAddress = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       id = Value(id),
       invoiceId = Value(invoiceId),
       customerName = Value(customerName),
       country = Value(country),
       vehicleId = Value(vehicleId),
       vehicleName = Value(vehicleName),
       kind = Value(kind),
       startDate = Value(startDate),
       endDate = Value(endDate),
       days = Value(days),
       dailyRateCents = Value(dailyRateCents),
       totalCents = Value(totalCents),
       companyId = Value(companyId);
  static Insertable<DbReservation> custom({
    Expression<String>? quoteContext,
    Expression<String>? currency,
    Expression<String>? savedPaymentSnapshot,
    Expression<String>? approvalData,
    Expression<String>? licenseId,
    Expression<String>? licenseSnapshot,
    Expression<String>? ownerId,
    Expression<String>? id,
    Expression<String>? invoiceId,
    Expression<String>? customerName,
    Expression<String>? country,
    Expression<String>? vehicleId,
    Expression<String>? vehicleName,
    Expression<String>? kind,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<int>? days,
    Expression<int>? dailyRateCents,
    Expression<int>? insuranceCents,
    Expression<int>? serviceFeeCents,
    Expression<int>? totalCents,
    Expression<String>? companyId,
    Expression<String>? companyName,
    Expression<String>? companyAddress,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<String>? paymentMethod,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (quoteContext != null) 'quote_context': quoteContext,
      if (currency != null) 'currency': currency,
      if (savedPaymentSnapshot != null)
        'saved_payment_snapshot': savedPaymentSnapshot,
      if (approvalData != null) 'approval_data': approvalData,
      if (licenseId != null) 'license_id': licenseId,
      if (licenseSnapshot != null) 'license_snapshot': licenseSnapshot,
      if (ownerId != null) 'owner_id': ownerId,
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (customerName != null) 'customer_name': customerName,
      if (country != null) 'country': country,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (vehicleName != null) 'vehicle_name': vehicleName,
      if (kind != null) 'kind': kind,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (days != null) 'days': days,
      if (dailyRateCents != null) 'daily_rate_cents': dailyRateCents,
      if (insuranceCents != null) 'insurance_cents': insuranceCents,
      if (serviceFeeCents != null) 'service_fee_cents': serviceFeeCents,
      if (totalCents != null) 'total_cents': totalCents,
      if (companyId != null) 'company_id': companyId,
      if (companyName != null) 'company_name': companyName,
      if (companyAddress != null) 'company_address': companyAddress,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReservationsCompanion copyWith({
    Value<String?>? quoteContext,
    Value<String>? currency,
    Value<String?>? savedPaymentSnapshot,
    Value<String?>? approvalData,
    Value<String?>? licenseId,
    Value<String?>? licenseSnapshot,
    Value<String>? ownerId,
    Value<String>? id,
    Value<String>? invoiceId,
    Value<String>? customerName,
    Value<String>? country,
    Value<String>? vehicleId,
    Value<String>? vehicleName,
    Value<String>? kind,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<int>? days,
    Value<int>? dailyRateCents,
    Value<int>? insuranceCents,
    Value<int>? serviceFeeCents,
    Value<int>? totalCents,
    Value<String>? companyId,
    Value<String?>? companyName,
    Value<String?>? companyAddress,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<String?>? paymentMethod,
    Value<int>? rowid,
  }) {
    return ReservationsCompanion(
      quoteContext: quoteContext ?? this.quoteContext,
      currency: currency ?? this.currency,
      savedPaymentSnapshot: savedPaymentSnapshot ?? this.savedPaymentSnapshot,
      approvalData: approvalData ?? this.approvalData,
      licenseId: licenseId ?? this.licenseId,
      licenseSnapshot: licenseSnapshot ?? this.licenseSnapshot,
      ownerId: ownerId ?? this.ownerId,
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      customerName: customerName ?? this.customerName,
      country: country ?? this.country,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleName: vehicleName ?? this.vehicleName,
      kind: kind ?? this.kind,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      days: days ?? this.days,
      dailyRateCents: dailyRateCents ?? this.dailyRateCents,
      insuranceCents: insuranceCents ?? this.insuranceCents,
      serviceFeeCents: serviceFeeCents ?? this.serviceFeeCents,
      totalCents: totalCents ?? this.totalCents,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      companyAddress: companyAddress ?? this.companyAddress,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (quoteContext.present) {
      map['quote_context'] = Variable<String>(quoteContext.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (savedPaymentSnapshot.present) {
      map['saved_payment_snapshot'] = Variable<String>(
        savedPaymentSnapshot.value,
      );
    }
    if (approvalData.present) {
      map['approval_data'] = Variable<String>(approvalData.value);
    }
    if (licenseId.present) {
      map['license_id'] = Variable<String>(licenseId.value);
    }
    if (licenseSnapshot.present) {
      map['license_snapshot'] = Variable<String>(licenseSnapshot.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (vehicleName.present) {
      map['vehicle_name'] = Variable<String>(vehicleName.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (dailyRateCents.present) {
      map['daily_rate_cents'] = Variable<int>(dailyRateCents.value);
    }
    if (insuranceCents.present) {
      map['insurance_cents'] = Variable<int>(insuranceCents.value);
    }
    if (serviceFeeCents.present) {
      map['service_fee_cents'] = Variable<int>(serviceFeeCents.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (companyId.present) {
      map['company_id'] = Variable<String>(companyId.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (companyAddress.present) {
      map['company_address'] = Variable<String>(companyAddress.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservationsCompanion(')
          ..write('quoteContext: $quoteContext, ')
          ..write('currency: $currency, ')
          ..write('savedPaymentSnapshot: $savedPaymentSnapshot, ')
          ..write('approvalData: $approvalData, ')
          ..write('licenseId: $licenseId, ')
          ..write('licenseSnapshot: $licenseSnapshot, ')
          ..write('ownerId: $ownerId, ')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('customerName: $customerName, ')
          ..write('country: $country, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('vehicleName: $vehicleName, ')
          ..write('kind: $kind, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('days: $days, ')
          ..write('dailyRateCents: $dailyRateCents, ')
          ..write('insuranceCents: $insuranceCents, ')
          ..write('serviceFeeCents: $serviceFeeCents, ')
          ..write('totalCents: $totalCents, ')
          ..write('companyId: $companyId, ')
          ..write('companyName: $companyName, ')
          ..write('companyAddress: $companyAddress, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, DbFavorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, vehicleId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbFavorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, vehicleId};
  @override
  DbFavorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbFavorite(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class DbFavorite extends DataClass implements Insertable<DbFavorite> {
  final String ownerId;
  final String vehicleId;
  final DateTime createdAt;
  const DbFavorite({
    required this.ownerId,
    required this.vehicleId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      ownerId: Value(ownerId),
      vehicleId: Value(vehicleId),
      createdAt: Value(createdAt),
    );
  }

  factory DbFavorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbFavorite(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbFavorite copyWith({
    String? ownerId,
    String? vehicleId,
    DateTime? createdAt,
  }) => DbFavorite(
    ownerId: ownerId ?? this.ownerId,
    vehicleId: vehicleId ?? this.vehicleId,
    createdAt: createdAt ?? this.createdAt,
  );
  DbFavorite copyWithCompanion(FavoritesCompanion data) {
    return DbFavorite(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbFavorite(')
          ..write('ownerId: $ownerId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, vehicleId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbFavorite &&
          other.ownerId == this.ownerId &&
          other.vehicleId == this.vehicleId &&
          other.createdAt == this.createdAt);
}

class FavoritesCompanion extends UpdateCompanion<DbFavorite> {
  final Value<String> ownerId;
  final Value<String> vehicleId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.ownerId = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String ownerId,
    required String vehicleId,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       vehicleId = Value(vehicleId);
  static Insertable<DbFavorite> custom({
    Expression<String>? ownerId,
    Expression<String>? vehicleId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? vehicleId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      ownerId: ownerId ?? this.ownerId,
      vehicleId: vehicleId ?? this.vehicleId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DriverLicensesTable extends DriverLicenses
    with TableInfo<$DriverLicensesTable, DbDriverLicense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DriverLicensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 320,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _privateDataMeta = const VerificationMeta(
    'privateData',
  );
  @override
  late final GeneratedColumn<String> privateData = GeneratedColumn<String>(
    'private_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ownerId, privateData];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'driver_licenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbDriverLicense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('private_data')) {
      context.handle(
        _privateDataMeta,
        privateData.isAcceptableOrUnknown(
          data['private_data']!,
          _privateDataMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_privateDataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbDriverLicense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbDriverLicense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      privateData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}private_data'],
      )!,
    );
  }

  @override
  $DriverLicensesTable createAlias(String alias) {
    return $DriverLicensesTable(attachedDatabase, alias);
  }
}

class DbDriverLicense extends DataClass implements Insertable<DbDriverLicense> {
  final String id;
  final String ownerId;
  final String privateData;
  const DbDriverLicense({
    required this.id,
    required this.ownerId,
    required this.privateData,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['private_data'] = Variable<String>(privateData);
    return map;
  }

  DriverLicensesCompanion toCompanion(bool nullToAbsent) {
    return DriverLicensesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      privateData: Value(privateData),
    );
  }

  factory DbDriverLicense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbDriverLicense(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      privateData: serializer.fromJson<String>(json['privateData']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'privateData': serializer.toJson<String>(privateData),
    };
  }

  DbDriverLicense copyWith({
    String? id,
    String? ownerId,
    String? privateData,
  }) => DbDriverLicense(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    privateData: privateData ?? this.privateData,
  );
  DbDriverLicense copyWithCompanion(DriverLicensesCompanion data) {
    return DbDriverLicense(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      privateData: data.privateData.present
          ? data.privateData.value
          : this.privateData,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbDriverLicense(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('privateData: $privateData')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerId, privateData);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbDriverLicense &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.privateData == this.privateData);
}

class DriverLicensesCompanion extends UpdateCompanion<DbDriverLicense> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> privateData;
  final Value<int> rowid;
  const DriverLicensesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.privateData = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DriverLicensesCompanion.insert({
    required String id,
    required String ownerId,
    required String privateData,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       privateData = Value(privateData);
  static Insertable<DbDriverLicense> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? privateData,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (privateData != null) 'private_data': privateData,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DriverLicensesCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? privateData,
    Value<int>? rowid,
  }) {
    return DriverLicensesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      privateData: privateData ?? this.privateData,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (privateData.present) {
      map['private_data'] = Variable<String>(privateData.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DriverLicensesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('privateData: $privateData, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SupportRecordsTable extends SupportRecords
    with TableInfo<$SupportRecordsTable, DbSupportRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupportRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, id, payload, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'support_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbSupportRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, id};
  @override
  DbSupportRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbSupportRecord(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SupportRecordsTable createAlias(String alias) {
    return $SupportRecordsTable(attachedDatabase, alias);
  }
}

class DbSupportRecord extends DataClass implements Insertable<DbSupportRecord> {
  final String ownerId;
  final String id;
  final String payload;
  final DateTime createdAt;
  const DbSupportRecord({
    required this.ownerId,
    required this.id,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SupportRecordsCompanion toCompanion(bool nullToAbsent) {
    return SupportRecordsCompanion(
      ownerId: Value(ownerId),
      id: Value(id),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory DbSupportRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbSupportRecord(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbSupportRecord copyWith({
    String? ownerId,
    String? id,
    String? payload,
    DateTime? createdAt,
  }) => DbSupportRecord(
    ownerId: ownerId ?? this.ownerId,
    id: id ?? this.id,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  DbSupportRecord copyWithCompanion(SupportRecordsCompanion data) {
    return DbSupportRecord(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbSupportRecord(')
          ..write('ownerId: $ownerId, ')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, id, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbSupportRecord &&
          other.ownerId == this.ownerId &&
          other.id == this.id &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class SupportRecordsCompanion extends UpdateCompanion<DbSupportRecord> {
  final Value<String> ownerId;
  final Value<String> id;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SupportRecordsCompanion({
    this.ownerId = const Value.absent(),
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SupportRecordsCompanion.insert({
    required String ownerId,
    required String id,
    required String payload,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       id = Value(id),
       payload = Value(payload);
  static Insertable<DbSupportRecord> custom({
    Expression<String>? ownerId,
    Expression<String>? id,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SupportRecordsCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? id,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SupportRecordsCompanion(
      ownerId: ownerId ?? this.ownerId,
      id: id ?? this.id,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupportRecordsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompanySearchesTable extends CompanySearches
    with TableInfo<$CompanySearchesTable, DbCompanySearch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompanySearchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queryKeyMeta = const VerificationMeta(
    'queryKey',
  );
  @override
  late final GeneratedColumn<String> queryKey = GeneratedColumn<String>(
    'query_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _radiusMetersMeta = const VerificationMeta(
    'radiusMeters',
  );
  @override
  late final GeneratedColumn<int> radiusMeters = GeneratedColumn<int>(
    'radius_meters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    queryKey,
    kind,
    latitude,
    longitude,
    radiusMeters,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'company_searches';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbCompanySearch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('query_key')) {
      context.handle(
        _queryKeyMeta,
        queryKey.isAcceptableOrUnknown(data['query_key']!, _queryKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_queryKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('radius_meters')) {
      context.handle(
        _radiusMetersMeta,
        radiusMeters.isAcceptableOrUnknown(
          data['radius_meters']!,
          _radiusMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_radiusMetersMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queryKey};
  @override
  DbCompanySearch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbCompanySearch(
      queryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      radiusMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}radius_meters'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CompanySearchesTable createAlias(String alias) {
    return $CompanySearchesTable(attachedDatabase, alias);
  }
}

class DbCompanySearch extends DataClass implements Insertable<DbCompanySearch> {
  final String queryKey;
  final String kind;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final DateTime fetchedAt;
  const DbCompanySearch({
    required this.queryKey,
    required this.kind,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['query_key'] = Variable<String>(queryKey);
    map['kind'] = Variable<String>(kind);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['radius_meters'] = Variable<int>(radiusMeters);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CompanySearchesCompanion toCompanion(bool nullToAbsent) {
    return CompanySearchesCompanion(
      queryKey: Value(queryKey),
      kind: Value(kind),
      latitude: Value(latitude),
      longitude: Value(longitude),
      radiusMeters: Value(radiusMeters),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory DbCompanySearch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbCompanySearch(
      queryKey: serializer.fromJson<String>(json['queryKey']),
      kind: serializer.fromJson<String>(json['kind']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      radiusMeters: serializer.fromJson<int>(json['radiusMeters']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queryKey': serializer.toJson<String>(queryKey),
      'kind': serializer.toJson<String>(kind),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'radiusMeters': serializer.toJson<int>(radiusMeters),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  DbCompanySearch copyWith({
    String? queryKey,
    String? kind,
    double? latitude,
    double? longitude,
    int? radiusMeters,
    DateTime? fetchedAt,
  }) => DbCompanySearch(
    queryKey: queryKey ?? this.queryKey,
    kind: kind ?? this.kind,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  DbCompanySearch copyWithCompanion(CompanySearchesCompanion data) {
    return DbCompanySearch(
      queryKey: data.queryKey.present ? data.queryKey.value : this.queryKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      radiusMeters: data.radiusMeters.present
          ? data.radiusMeters.value
          : this.radiusMeters,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbCompanySearch(')
          ..write('queryKey: $queryKey, ')
          ..write('kind: $kind, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radiusMeters: $radiusMeters, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(queryKey, kind, latitude, longitude, radiusMeters, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbCompanySearch &&
          other.queryKey == this.queryKey &&
          other.kind == this.kind &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.radiusMeters == this.radiusMeters &&
          other.fetchedAt == this.fetchedAt);
}

class CompanySearchesCompanion extends UpdateCompanion<DbCompanySearch> {
  final Value<String> queryKey;
  final Value<String> kind;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<int> radiusMeters;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CompanySearchesCompanion({
    this.queryKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radiusMeters = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompanySearchesCompanion.insert({
    required String queryKey,
    required String kind,
    required double latitude,
    required double longitude,
    required int radiusMeters,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : queryKey = Value(queryKey),
       kind = Value(kind),
       latitude = Value(latitude),
       longitude = Value(longitude),
       radiusMeters = Value(radiusMeters),
       fetchedAt = Value(fetchedAt);
  static Insertable<DbCompanySearch> custom({
    Expression<String>? queryKey,
    Expression<String>? kind,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? radiusMeters,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queryKey != null) 'query_key': queryKey,
      if (kind != null) 'kind': kind,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radiusMeters != null) 'radius_meters': radiusMeters,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompanySearchesCompanion copyWith({
    Value<String>? queryKey,
    Value<String>? kind,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<int>? radiusMeters,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CompanySearchesCompanion(
      queryKey: queryKey ?? this.queryKey,
      kind: kind ?? this.kind,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queryKey.present) {
      map['query_key'] = Variable<String>(queryKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (radiusMeters.present) {
      map['radius_meters'] = Variable<int>(radiusMeters.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompanySearchesCompanion(')
          ..write('queryKey: $queryKey, ')
          ..write('kind: $kind, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radiusMeters: $radiusMeters, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCompaniesTable extends CachedCompanies
    with TableInfo<$CachedCompaniesTable, DbCachedCompany> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCompaniesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queryKeyMeta = const VerificationMeta(
    'queryKey',
  );
  @override
  late final GeneratedColumn<String> queryKey = GeneratedColumn<String>(
    'query_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES company_searches (query_key) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryTypeMeta = const VerificationMeta(
    'primaryType',
  );
  @override
  late final GeneratedColumn<String> primaryType = GeneratedColumn<String>(
    'primary_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    queryKey,
    id,
    name,
    address,
    latitude,
    longitude,
    primaryType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_companies';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbCachedCompany> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('query_key')) {
      context.handle(
        _queryKeyMeta,
        queryKey.isAcceptableOrUnknown(data['query_key']!, _queryKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_queryKeyMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    } else if (isInserting) {
      context.missing(_addressMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('primary_type')) {
      context.handle(
        _primaryTypeMeta,
        primaryType.isAcceptableOrUnknown(
          data['primary_type']!,
          _primaryTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryTypeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queryKey, id};
  @override
  DbCachedCompany map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbCachedCompany(
      queryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_key'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      primaryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_type'],
      )!,
    );
  }

  @override
  $CachedCompaniesTable createAlias(String alias) {
    return $CachedCompaniesTable(attachedDatabase, alias);
  }
}

class DbCachedCompany extends DataClass implements Insertable<DbCachedCompany> {
  final String queryKey;
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String primaryType;
  const DbCachedCompany({
    required this.queryKey,
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.primaryType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['query_key'] = Variable<String>(queryKey);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['address'] = Variable<String>(address);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['primary_type'] = Variable<String>(primaryType);
    return map;
  }

  CachedCompaniesCompanion toCompanion(bool nullToAbsent) {
    return CachedCompaniesCompanion(
      queryKey: Value(queryKey),
      id: Value(id),
      name: Value(name),
      address: Value(address),
      latitude: Value(latitude),
      longitude: Value(longitude),
      primaryType: Value(primaryType),
    );
  }

  factory DbCachedCompany.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbCachedCompany(
      queryKey: serializer.fromJson<String>(json['queryKey']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String>(json['address']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      primaryType: serializer.fromJson<String>(json['primaryType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queryKey': serializer.toJson<String>(queryKey),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String>(address),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'primaryType': serializer.toJson<String>(primaryType),
    };
  }

  DbCachedCompany copyWith({
    String? queryKey,
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? primaryType,
  }) => DbCachedCompany(
    queryKey: queryKey ?? this.queryKey,
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    primaryType: primaryType ?? this.primaryType,
  );
  DbCachedCompany copyWithCompanion(CachedCompaniesCompanion data) {
    return DbCachedCompany(
      queryKey: data.queryKey.present ? data.queryKey.value : this.queryKey,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      primaryType: data.primaryType.present
          ? data.primaryType.value
          : this.primaryType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbCachedCompany(')
          ..write('queryKey: $queryKey, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('primaryType: $primaryType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    queryKey,
    id,
    name,
    address,
    latitude,
    longitude,
    primaryType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbCachedCompany &&
          other.queryKey == this.queryKey &&
          other.id == this.id &&
          other.name == this.name &&
          other.address == this.address &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.primaryType == this.primaryType);
}

class CachedCompaniesCompanion extends UpdateCompanion<DbCachedCompany> {
  final Value<String> queryKey;
  final Value<String> id;
  final Value<String> name;
  final Value<String> address;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> primaryType;
  final Value<int> rowid;
  const CachedCompaniesCompanion({
    this.queryKey = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.primaryType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCompaniesCompanion.insert({
    required String queryKey,
    required String id,
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    required String primaryType,
    this.rowid = const Value.absent(),
  }) : queryKey = Value(queryKey),
       id = Value(id),
       name = Value(name),
       address = Value(address),
       latitude = Value(latitude),
       longitude = Value(longitude),
       primaryType = Value(primaryType);
  static Insertable<DbCachedCompany> custom({
    Expression<String>? queryKey,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? address,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? primaryType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queryKey != null) 'query_key': queryKey,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (primaryType != null) 'primary_type': primaryType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCompaniesCompanion copyWith({
    Value<String>? queryKey,
    Value<String>? id,
    Value<String>? name,
    Value<String>? address,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? primaryType,
    Value<int>? rowid,
  }) {
    return CachedCompaniesCompanion(
      queryKey: queryKey ?? this.queryKey,
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      primaryType: primaryType ?? this.primaryType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queryKey.present) {
      map['query_key'] = Variable<String>(queryKey.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (primaryType.present) {
      map['primary_type'] = Variable<String>(primaryType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCompaniesCompanion(')
          ..write('queryKey: $queryKey, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('primaryType: $primaryType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogCompaniesTable extends CatalogCompanies
    with TableInfo<$CatalogCompaniesTable, DbCatalogCompany> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogCompaniesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _privateDataMeta = const VerificationMeta(
    'privateData',
  );
  @override
  late final GeneratedColumn<String> privateData = GeneratedColumn<String>(
    'private_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ownerId, id, privateData];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_companies';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbCatalogCompany> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('private_data')) {
      context.handle(
        _privateDataMeta,
        privateData.isAcceptableOrUnknown(
          data['private_data']!,
          _privateDataMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_privateDataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, id};
  @override
  DbCatalogCompany map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbCatalogCompany(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      privateData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}private_data'],
      )!,
    );
  }

  @override
  $CatalogCompaniesTable createAlias(String alias) {
    return $CatalogCompaniesTable(attachedDatabase, alias);
  }
}

class DbCatalogCompany extends DataClass
    implements Insertable<DbCatalogCompany> {
  final String ownerId;
  final String id;
  final String privateData;
  const DbCatalogCompany({
    required this.ownerId,
    required this.id,
    required this.privateData,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['id'] = Variable<String>(id);
    map['private_data'] = Variable<String>(privateData);
    return map;
  }

  CatalogCompaniesCompanion toCompanion(bool nullToAbsent) {
    return CatalogCompaniesCompanion(
      ownerId: Value(ownerId),
      id: Value(id),
      privateData: Value(privateData),
    );
  }

  factory DbCatalogCompany.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbCatalogCompany(
      ownerId: serializer.fromJson<String>(json['ownerId']),
      id: serializer.fromJson<String>(json['id']),
      privateData: serializer.fromJson<String>(json['privateData']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerId': serializer.toJson<String>(ownerId),
      'id': serializer.toJson<String>(id),
      'privateData': serializer.toJson<String>(privateData),
    };
  }

  DbCatalogCompany copyWith({
    String? ownerId,
    String? id,
    String? privateData,
  }) => DbCatalogCompany(
    ownerId: ownerId ?? this.ownerId,
    id: id ?? this.id,
    privateData: privateData ?? this.privateData,
  );
  DbCatalogCompany copyWithCompanion(CatalogCompaniesCompanion data) {
    return DbCatalogCompany(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      id: data.id.present ? data.id.value : this.id,
      privateData: data.privateData.present
          ? data.privateData.value
          : this.privateData,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbCatalogCompany(')
          ..write('ownerId: $ownerId, ')
          ..write('id: $id, ')
          ..write('privateData: $privateData')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, id, privateData);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbCatalogCompany &&
          other.ownerId == this.ownerId &&
          other.id == this.id &&
          other.privateData == this.privateData);
}

class CatalogCompaniesCompanion extends UpdateCompanion<DbCatalogCompany> {
  final Value<String> ownerId;
  final Value<String> id;
  final Value<String> privateData;
  final Value<int> rowid;
  const CatalogCompaniesCompanion({
    this.ownerId = const Value.absent(),
    this.id = const Value.absent(),
    this.privateData = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogCompaniesCompanion.insert({
    required String ownerId,
    required String id,
    required String privateData,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       id = Value(id),
       privateData = Value(privateData);
  static Insertable<DbCatalogCompany> custom({
    Expression<String>? ownerId,
    Expression<String>? id,
    Expression<String>? privateData,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (id != null) 'id': id,
      if (privateData != null) 'private_data': privateData,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogCompaniesCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? id,
    Value<String>? privateData,
    Value<int>? rowid,
  }) {
    return CatalogCompaniesCompanion(
      ownerId: ownerId ?? this.ownerId,
      id: id ?? this.id,
      privateData: privateData ?? this.privateData,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (privateData.present) {
      map['private_data'] = Variable<String>(privateData.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogCompaniesCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('id: $id, ')
          ..write('privateData: $privateData, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMigrationsTable extends LocalMigrations
    with TableInfo<$LocalMigrationsTable, DbLocalMigration> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMigrationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedAtMeta = const VerificationMeta(
    'appliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> appliedAt = GeneratedColumn<DateTime>(
    'applied_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, appliedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_migrations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbLocalMigration> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('applied_at')) {
      context.handle(
        _appliedAtMeta,
        appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbLocalMigration map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLocalMigration(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      appliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}applied_at'],
      )!,
    );
  }

  @override
  $LocalMigrationsTable createAlias(String alias) {
    return $LocalMigrationsTable(attachedDatabase, alias);
  }
}

class DbLocalMigration extends DataClass
    implements Insertable<DbLocalMigration> {
  final String id;
  final DateTime appliedAt;
  const DbLocalMigration({required this.id, required this.appliedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['applied_at'] = Variable<DateTime>(appliedAt);
    return map;
  }

  LocalMigrationsCompanion toCompanion(bool nullToAbsent) {
    return LocalMigrationsCompanion(id: Value(id), appliedAt: Value(appliedAt));
  }

  factory DbLocalMigration.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLocalMigration(
      id: serializer.fromJson<String>(json['id']),
      appliedAt: serializer.fromJson<DateTime>(json['appliedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'appliedAt': serializer.toJson<DateTime>(appliedAt),
    };
  }

  DbLocalMigration copyWith({String? id, DateTime? appliedAt}) =>
      DbLocalMigration(
        id: id ?? this.id,
        appliedAt: appliedAt ?? this.appliedAt,
      );
  DbLocalMigration copyWithCompanion(LocalMigrationsCompanion data) {
    return DbLocalMigration(
      id: data.id.present ? data.id.value : this.id,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLocalMigration(')
          ..write('id: $id, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, appliedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLocalMigration &&
          other.id == this.id &&
          other.appliedAt == this.appliedAt);
}

class LocalMigrationsCompanion extends UpdateCompanion<DbLocalMigration> {
  final Value<String> id;
  final Value<DateTime> appliedAt;
  final Value<int> rowid;
  const LocalMigrationsCompanion({
    this.id = const Value.absent(),
    this.appliedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMigrationsCompanion.insert({
    required String id,
    this.appliedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<DbLocalMigration> custom({
    Expression<String>? id,
    Expression<DateTime>? appliedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (appliedAt != null) 'applied_at': appliedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMigrationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? appliedAt,
    Value<int>? rowid,
  }) {
    return LocalMigrationsCompanion(
      id: id ?? this.id,
      appliedAt: appliedAt ?? this.appliedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<DateTime>(appliedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMigrationsCompanion(')
          ..write('id: $id, ')
          ..write('appliedAt: $appliedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $FleetCompaniesTable fleetCompanies = $FleetCompaniesTable(this);
  late final $FleetBranchesTable fleetBranches = $FleetBranchesTable(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $ReservationsTable reservations = $ReservationsTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $DriverLicensesTable driverLicenses = $DriverLicensesTable(this);
  late final $SupportRecordsTable supportRecords = $SupportRecordsTable(this);
  late final $CompanySearchesTable companySearches = $CompanySearchesTable(
    this,
  );
  late final $CachedCompaniesTable cachedCompanies = $CachedCompaniesTable(
    this,
  );
  late final $CatalogCompaniesTable catalogCompanies = $CatalogCompaniesTable(
    this,
  );
  late final $LocalMigrationsTable localMigrations = $LocalMigrationsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    fleetCompanies,
    fleetBranches,
    vehicles,
    reservations,
    favorites,
    driverLicenses,
    supportRecords,
    companySearches,
    cachedCompanies,
    catalogCompanies,
    localMigrations,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reservations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorites', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('driver_licenses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('support_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'company_searches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_companies', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('catalog_companies', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  Value<String> languageCode,
  Value<String?> savedPaymentsData,
  required String id,
  Value<String?> privateData,
  Value<String> theme,
  Value<int> insuranceCents,
  Value<int> serviceFeeCents,
  Value<String?> preferredPayment,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> languageCode,
  Value<String?> savedPaymentsData,
  Value<String> id,
  Value<String?> privateData,
  Value<String> theme,
  Value<int> insuranceCents,
  Value<int> serviceFeeCents,
  Value<String?> preferredPayment,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, DbProfile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReservationsTable, List<DbReservation>>
  _reservationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reservations,
    aliasName: 'profiles__id__reservations__owner_id',
  );

  $$ReservationsTableProcessedTableManager get reservationsRefs {
    final manager = $$ReservationsTableTableManager(
      $_db,
      $_db.reservations,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reservationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoritesTable, List<DbFavorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'profiles__id__favorites__owner_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DriverLicensesTable, List<DbDriverLicense>>
  _driverLicensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.driverLicenses,
    aliasName: 'profiles__id__driver_licenses__owner_id',
  );

  $$DriverLicensesTableProcessedTableManager get driverLicensesRefs {
    final manager = $$DriverLicensesTableTableManager(
      $_db,
      $_db.driverLicenses,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_driverLicensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SupportRecordsTable, List<DbSupportRecord>>
  _supportRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.supportRecords,
    aliasName: 'profiles__id__support_records__owner_id',
  );

  $$SupportRecordsTableProcessedTableManager get supportRecordsRefs {
    final manager = $$SupportRecordsTableTableManager(
      $_db,
      $_db.supportRecords,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_supportRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CatalogCompaniesTable, List<DbCatalogCompany>>
  _catalogCompaniesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.catalogCompanies,
    aliasName: 'profiles__id__catalog_companies__owner_id',
  );

  $$CatalogCompaniesTableProcessedTableManager get catalogCompaniesRefs {
    final manager = $$CatalogCompaniesTableTableManager(
      $_db,
      $_db.catalogCompanies,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _catalogCompaniesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedPaymentsData => $composableBuilder(
    column: $table.savedPaymentsData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get insuranceCents => $composableBuilder(
    column: $table.insuranceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceFeeCents => $composableBuilder(
    column: $table.serviceFeeCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredPayment => $composableBuilder(
    column: $table.preferredPayment,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> reservationsRefs(
    Expression<bool> Function($$ReservationsTableFilterComposer f) f,
  ) {
    final $$ReservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservations,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationsTableFilterComposer(
            $db: $db,
            $table: $db.reservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> driverLicensesRefs(
    Expression<bool> Function($$DriverLicensesTableFilterComposer f) f,
  ) {
    final $$DriverLicensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.driverLicenses,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriverLicensesTableFilterComposer(
            $db: $db,
            $table: $db.driverLicenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> supportRecordsRefs(
    Expression<bool> Function($$SupportRecordsTableFilterComposer f) f,
  ) {
    final $$SupportRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.supportRecords,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupportRecordsTableFilterComposer(
            $db: $db,
            $table: $db.supportRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> catalogCompaniesRefs(
    Expression<bool> Function($$CatalogCompaniesTableFilterComposer f) f,
  ) {
    final $$CatalogCompaniesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogCompanies,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogCompaniesTableFilterComposer(
            $db: $db,
            $table: $db.catalogCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedPaymentsData => $composableBuilder(
    column: $table.savedPaymentsData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get insuranceCents => $composableBuilder(
    column: $table.insuranceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceFeeCents => $composableBuilder(
    column: $table.serviceFeeCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredPayment => $composableBuilder(
    column: $table.preferredPayment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get savedPaymentsData => $composableBuilder(
    column: $table.savedPaymentsData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<int> get insuranceCents => $composableBuilder(
    column: $table.insuranceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceFeeCents => $composableBuilder(
    column: $table.serviceFeeCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredPayment => $composableBuilder(
    column: $table.preferredPayment,
    builder: (column) => column,
  );

  Expression<T> reservationsRefs<T extends Object>(
    Expression<T> Function($$ReservationsTableAnnotationComposer a) f,
  ) {
    final $$ReservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservations,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.reservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> driverLicensesRefs<T extends Object>(
    Expression<T> Function($$DriverLicensesTableAnnotationComposer a) f,
  ) {
    final $$DriverLicensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.driverLicenses,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DriverLicensesTableAnnotationComposer(
            $db: $db,
            $table: $db.driverLicenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> supportRecordsRefs<T extends Object>(
    Expression<T> Function($$SupportRecordsTableAnnotationComposer a) f,
  ) {
    final $$SupportRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.supportRecords,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SupportRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.supportRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> catalogCompaniesRefs<T extends Object>(
    Expression<T> Function($$CatalogCompaniesTableAnnotationComposer a) f,
  ) {
    final $$CatalogCompaniesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.catalogCompanies,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CatalogCompaniesTableAnnotationComposer(
            $db: $db,
            $table: $db.catalogCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          DbProfile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (DbProfile, $$ProfilesTableReferences),
          DbProfile,
          PrefetchHooks Function({
            bool reservationsRefs,
            bool favoritesRefs,
            bool driverLicensesRefs,
            bool supportRecordsRefs,
            bool catalogCompaniesRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> languageCode = const Value.absent(),
                Value<String?> savedPaymentsData = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> privateData = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<int> insuranceCents = const Value.absent(),
                Value<int> serviceFeeCents = const Value.absent(),
                Value<String?> preferredPayment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                languageCode: languageCode,
                savedPaymentsData: savedPaymentsData,
                id: id,
                privateData: privateData,
                theme: theme,
                insuranceCents: insuranceCents,
                serviceFeeCents: serviceFeeCents,
                preferredPayment: preferredPayment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> languageCode = const Value.absent(),
                Value<String?> savedPaymentsData = const Value.absent(),
                required String id,
                Value<String?> privateData = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<int> insuranceCents = const Value.absent(),
                Value<int> serviceFeeCents = const Value.absent(),
                Value<String?> preferredPayment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                languageCode: languageCode,
                savedPaymentsData: savedPaymentsData,
                id: id,
                privateData: privateData,
                theme: theme,
                insuranceCents: insuranceCents,
                serviceFeeCents: serviceFeeCents,
                preferredPayment: preferredPayment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, DbProfile>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                reservationsRefs = false,
                favoritesRefs = false,
                driverLicensesRefs = false,
                supportRecordsRefs = false,
                catalogCompaniesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reservationsRefs) db.reservations,
                    if (favoritesRefs) db.favorites,
                    if (driverLicensesRefs) db.driverLicenses,
                    if (supportRecordsRefs) db.supportRecords,
                    if (catalogCompaniesRefs) db.catalogCompanies,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbProfile,
                          $ProfilesTable,
                          DbReservation,
                          $ReservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._reservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).reservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbProfile,
                          $ProfilesTable,
                          DbFavorite,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (driverLicensesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbProfile,
                          $ProfilesTable,
                          DbDriverLicense,
                          $DriverLicensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._driverLicensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).driverLicensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (supportRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbProfile,
                          $ProfilesTable,
                          DbSupportRecord,
                          $SupportRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._supportRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).supportRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (catalogCompaniesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbProfile,
                          $ProfilesTable,
                          DbCatalogCompany,
                          $CatalogCompaniesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._catalogCompaniesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).catalogCompaniesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      DbProfile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (DbProfile, $$ProfilesTableReferences),
      DbProfile,
      PrefetchHooks Function({
        bool reservationsRefs,
        bool favoritesRefs,
        bool driverLicensesRefs,
        bool supportRecordsRefs,
        bool catalogCompaniesRefs,
      })
    >;
typedef $$FleetCompaniesTableCreateCompanionBuilder =
    FleetCompaniesCompanion Function({
      required String id,
      required String name,
      required String phone,
      required String sourceUrl,
      Value<int> rowid,
    });
typedef $$FleetCompaniesTableUpdateCompanionBuilder =
    FleetCompaniesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> phone,
      Value<String> sourceUrl,
      Value<int> rowid,
    });

final class $$FleetCompaniesTableReferences
    extends
        BaseReferences<_$AppDatabase, $FleetCompaniesTable, DbFleetCompany> {
  $$FleetCompaniesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$FleetBranchesTable, List<DbFleetBranch>>
  _fleetBranchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fleetBranches,
    aliasName: 'fleet_companies__id__fleet_branches__company_id',
  );

  $$FleetBranchesTableProcessedTableManager get fleetBranchesRefs {
    final manager = $$FleetBranchesTableTableManager(
      $_db,
      $_db.fleetBranches,
    ).filter((f) => f.companyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fleetBranchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FleetCompaniesTableFilterComposer
    extends Composer<_$AppDatabase, $FleetCompaniesTable> {
  $$FleetCompaniesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> fleetBranchesRefs(
    Expression<bool> Function($$FleetBranchesTableFilterComposer f) f,
  ) {
    final $$FleetBranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fleetBranches,
      getReferencedColumn: (t) => t.companyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetBranchesTableFilterComposer(
            $db: $db,
            $table: $db.fleetBranches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FleetCompaniesTableOrderingComposer
    extends Composer<_$AppDatabase, $FleetCompaniesTable> {
  $$FleetCompaniesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FleetCompaniesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FleetCompaniesTable> {
  $$FleetCompaniesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  Expression<T> fleetBranchesRefs<T extends Object>(
    Expression<T> Function($$FleetBranchesTableAnnotationComposer a) f,
  ) {
    final $$FleetBranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fleetBranches,
      getReferencedColumn: (t) => t.companyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetBranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.fleetBranches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FleetCompaniesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FleetCompaniesTable,
          DbFleetCompany,
          $$FleetCompaniesTableFilterComposer,
          $$FleetCompaniesTableOrderingComposer,
          $$FleetCompaniesTableAnnotationComposer,
          $$FleetCompaniesTableCreateCompanionBuilder,
          $$FleetCompaniesTableUpdateCompanionBuilder,
          (DbFleetCompany, $$FleetCompaniesTableReferences),
          DbFleetCompany,
          PrefetchHooks Function({bool fleetBranchesRefs})
        > {
  $$FleetCompaniesTableTableManager(
    _$AppDatabase db,
    $FleetCompaniesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FleetCompaniesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FleetCompaniesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FleetCompaniesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FleetCompaniesCompanion(
                id: id,
                name: name,
                phone: phone,
                sourceUrl: sourceUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String phone,
                required String sourceUrl,
                Value<int> rowid = const Value.absent(),
              }) => FleetCompaniesCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                sourceUrl: sourceUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FleetCompaniesTable, DbFleetCompany>(table),
                  $$FleetCompaniesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fleetBranchesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (fleetBranchesRefs) db.fleetBranches,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (fleetBranchesRefs)
                    await $_getPrefetchedDataByColumns<
                      DbFleetCompany,
                      $FleetCompaniesTable,
                      DbFleetBranch,
                      $FleetBranchesTable
                    >(
                      currentTable: table,
                      referencedTable: $$FleetCompaniesTableReferences
                          ._fleetBranchesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FleetCompaniesTableReferences(
                            db,
                            table,
                            p0,
                          ).fleetBranchesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'company_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FleetCompaniesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FleetCompaniesTable,
      DbFleetCompany,
      $$FleetCompaniesTableFilterComposer,
      $$FleetCompaniesTableOrderingComposer,
      $$FleetCompaniesTableAnnotationComposer,
      $$FleetCompaniesTableCreateCompanionBuilder,
      $$FleetCompaniesTableUpdateCompanionBuilder,
      (DbFleetCompany, $$FleetCompaniesTableReferences),
      DbFleetCompany,
      PrefetchHooks Function({bool fleetBranchesRefs})
    >;
typedef $$FleetBranchesTableCreateCompanionBuilder =
    FleetBranchesCompanion Function({
      required String id,
      required String companyId,
      required String name,
      required String address,
      required double latitude,
      required double longitude,
      required String sourceUrl,
      Value<int> rowid,
    });
typedef $$FleetBranchesTableUpdateCompanionBuilder =
    FleetBranchesCompanion Function({
      Value<String> id,
      Value<String> companyId,
      Value<String> name,
      Value<String> address,
      Value<double> latitude,
      Value<double> longitude,
      Value<String> sourceUrl,
      Value<int> rowid,
    });

final class $$FleetBranchesTableReferences
    extends BaseReferences<_$AppDatabase, $FleetBranchesTable, DbFleetBranch> {
  $$FleetBranchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FleetCompaniesTable _companyIdTable(_$AppDatabase db) => db
      .fleetCompanies
      .createAlias('fleet_branches__company_id__fleet_companies__id');

  $$FleetCompaniesTableProcessedTableManager get companyId {
    final $_column = $_itemColumn<String>('company_id')!;

    final manager = $$FleetCompaniesTableTableManager(
      $_db,
      $_db.fleetCompanies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_companyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$VehiclesTable, List<DbVehicle>>
  _vehiclesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.vehicles,
    aliasName: 'fleet_branches__id__vehicles__branch_id',
  );

  $$VehiclesTableProcessedTableManager get vehiclesRefs {
    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.branchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_vehiclesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FleetBranchesTableFilterComposer
    extends Composer<_$AppDatabase, $FleetBranchesTable> {
  $$FleetBranchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  $$FleetCompaniesTableFilterComposer get companyId {
    final $$FleetCompaniesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.companyId,
      referencedTable: $db.fleetCompanies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetCompaniesTableFilterComposer(
            $db: $db,
            $table: $db.fleetCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> vehiclesRefs(
    Expression<bool> Function($$VehiclesTableFilterComposer f) f,
  ) {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FleetBranchesTableOrderingComposer
    extends Composer<_$AppDatabase, $FleetBranchesTable> {
  $$FleetBranchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  $$FleetCompaniesTableOrderingComposer get companyId {
    final $$FleetCompaniesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.companyId,
      referencedTable: $db.fleetCompanies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetCompaniesTableOrderingComposer(
            $db: $db,
            $table: $db.fleetCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FleetBranchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FleetBranchesTable> {
  $$FleetBranchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  $$FleetCompaniesTableAnnotationComposer get companyId {
    final $$FleetCompaniesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.companyId,
      referencedTable: $db.fleetCompanies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetCompaniesTableAnnotationComposer(
            $db: $db,
            $table: $db.fleetCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> vehiclesRefs<T extends Object>(
    Expression<T> Function($$VehiclesTableAnnotationComposer a) f,
  ) {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FleetBranchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FleetBranchesTable,
          DbFleetBranch,
          $$FleetBranchesTableFilterComposer,
          $$FleetBranchesTableOrderingComposer,
          $$FleetBranchesTableAnnotationComposer,
          $$FleetBranchesTableCreateCompanionBuilder,
          $$FleetBranchesTableUpdateCompanionBuilder,
          (DbFleetBranch, $$FleetBranchesTableReferences),
          DbFleetBranch,
          PrefetchHooks Function({bool companyId, bool vehiclesRefs})
        > {
  $$FleetBranchesTableTableManager(_$AppDatabase db, $FleetBranchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FleetBranchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FleetBranchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FleetBranchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> companyId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> sourceUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FleetBranchesCompanion(
                id: id,
                companyId: companyId,
                name: name,
                address: address,
                latitude: latitude,
                longitude: longitude,
                sourceUrl: sourceUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String companyId,
                required String name,
                required String address,
                required double latitude,
                required double longitude,
                required String sourceUrl,
                Value<int> rowid = const Value.absent(),
              }) => FleetBranchesCompanion.insert(
                id: id,
                companyId: companyId,
                name: name,
                address: address,
                latitude: latitude,
                longitude: longitude,
                sourceUrl: sourceUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FleetBranchesTable, DbFleetBranch>(table),
                  $$FleetBranchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({companyId = false, vehiclesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (vehiclesRefs) db.vehicles],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (companyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.companyId,
                        referencedTable: $$FleetBranchesTableReferences
                            ._companyIdTable(db),
                        referencedColumn: $$FleetBranchesTableReferences
                            ._companyIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (vehiclesRefs)
                    await $_getPrefetchedDataByColumns<
                      DbFleetBranch,
                      $FleetBranchesTable,
                      DbVehicle,
                      $VehiclesTable
                    >(
                      currentTable: table,
                      referencedTable: $$FleetBranchesTableReferences
                          ._vehiclesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FleetBranchesTableReferences(
                            db,
                            table,
                            p0,
                          ).vehiclesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'branch_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FleetBranchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FleetBranchesTable,
      DbFleetBranch,
      $$FleetBranchesTableFilterComposer,
      $$FleetBranchesTableOrderingComposer,
      $$FleetBranchesTableAnnotationComposer,
      $$FleetBranchesTableCreateCompanionBuilder,
      $$FleetBranchesTableUpdateCompanionBuilder,
      (DbFleetBranch, $$FleetBranchesTableReferences),
      DbFleetBranch,
      PrefetchHooks Function({bool companyId, bool vehiclesRefs})
    >;
typedef $$VehiclesTableCreateCompanionBuilder = VehiclesCompanion Function({
  Value<String?> branchId,
  Value<String?> referenceData,
  required String id,
  required String name,
  required String brand,
  required String category,
  required String kind,
  required int dailyRateCents,
  required String image,
  required String transmission,
  required int seats,
  Value<int?> engineCc,
  required String fuel,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<int> rowid,
});
typedef $$VehiclesTableUpdateCompanionBuilder = VehiclesCompanion Function({
  Value<String?> branchId,
  Value<String?> referenceData,
  Value<String> id,
  Value<String> name,
  Value<String> brand,
  Value<String> category,
  Value<String> kind,
  Value<int> dailyRateCents,
  Value<String> image,
  Value<String> transmission,
  Value<int> seats,
  Value<int?> engineCc,
  Value<String> fuel,
  Value<int> sortOrder,
  Value<bool> archived,
  Value<int> rowid,
});

final class $$VehiclesTableReferences
    extends BaseReferences<_$AppDatabase, $VehiclesTable, DbVehicle> {
  $$VehiclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FleetBranchesTable _branchIdTable(_$AppDatabase db) =>
      db.fleetBranches.createAlias('vehicles__branch_id__fleet_branches__id');

  $$FleetBranchesTableProcessedTableManager? get branchId {
    final $_column = $_itemColumn<String>('branch_id');
    if ($_column == null) return null;
    final manager = $$FleetBranchesTableTableManager(
      $_db,
      $_db.fleetBranches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_branchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReservationsTable, List<DbReservation>>
  _reservationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reservations,
    aliasName: 'vehicles__id__reservations__vehicle_id',
  );

  $$ReservationsTableProcessedTableManager get reservationsRefs {
    final manager = $$ReservationsTableTableManager(
      $_db,
      $_db.reservations,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reservationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoritesTable, List<DbFavorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'vehicles__id__favorites__vehicle_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VehiclesTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get referenceData => $composableBuilder(
    column: $table.referenceData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyRateCents => $composableBuilder(
    column: $table.dailyRateCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transmission => $composableBuilder(
    column: $table.transmission,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seats => $composableBuilder(
    column: $table.seats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get engineCc => $composableBuilder(
    column: $table.engineCc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuel => $composableBuilder(
    column: $table.fuel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  $$FleetBranchesTableFilterComposer get branchId {
    final $$FleetBranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.fleetBranches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetBranchesTableFilterComposer(
            $db: $db,
            $table: $db.fleetBranches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reservationsRefs(
    Expression<bool> Function($$ReservationsTableFilterComposer f) f,
  ) {
    final $$ReservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservations,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationsTableFilterComposer(
            $db: $db,
            $table: $db.reservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get referenceData => $composableBuilder(
    column: $table.referenceData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyRateCents => $composableBuilder(
    column: $table.dailyRateCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transmission => $composableBuilder(
    column: $table.transmission,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seats => $composableBuilder(
    column: $table.seats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get engineCc => $composableBuilder(
    column: $table.engineCc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuel => $composableBuilder(
    column: $table.fuel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  $$FleetBranchesTableOrderingComposer get branchId {
    final $$FleetBranchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.fleetBranches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetBranchesTableOrderingComposer(
            $db: $db,
            $table: $db.fleetBranches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get referenceData => $composableBuilder(
    column: $table.referenceData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get dailyRateCents => $composableBuilder(
    column: $table.dailyRateCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get transmission => $composableBuilder(
    column: $table.transmission,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seats =>
      $composableBuilder(column: $table.seats, builder: (column) => column);

  GeneratedColumn<int> get engineCc =>
      $composableBuilder(column: $table.engineCc, builder: (column) => column);

  GeneratedColumn<String> get fuel =>
      $composableBuilder(column: $table.fuel, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  $$FleetBranchesTableAnnotationComposer get branchId {
    final $$FleetBranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.fleetBranches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FleetBranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.fleetBranches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reservationsRefs<T extends Object>(
    Expression<T> Function($$ReservationsTableAnnotationComposer a) f,
  ) {
    final $$ReservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservations,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.reservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclesTable,
          DbVehicle,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (DbVehicle, $$VehiclesTableReferences),
          DbVehicle,
          PrefetchHooks Function({
            bool branchId,
            bool reservationsRefs,
            bool favoritesRefs,
          })
        > {
  $$VehiclesTableTableManager(_$AppDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> branchId = const Value.absent(),
                Value<String?> referenceData = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> dailyRateCents = const Value.absent(),
                Value<String> image = const Value.absent(),
                Value<String> transmission = const Value.absent(),
                Value<int> seats = const Value.absent(),
                Value<int?> engineCc = const Value.absent(),
                Value<String> fuel = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion(
                branchId: branchId,
                referenceData: referenceData,
                id: id,
                name: name,
                brand: brand,
                category: category,
                kind: kind,
                dailyRateCents: dailyRateCents,
                image: image,
                transmission: transmission,
                seats: seats,
                engineCc: engineCc,
                fuel: fuel,
                sortOrder: sortOrder,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> branchId = const Value.absent(),
                Value<String?> referenceData = const Value.absent(),
                required String id,
                required String name,
                required String brand,
                required String category,
                required String kind,
                required int dailyRateCents,
                required String image,
                required String transmission,
                required int seats,
                Value<int?> engineCc = const Value.absent(),
                required String fuel,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion.insert(
                branchId: branchId,
                referenceData: referenceData,
                id: id,
                name: name,
                brand: brand,
                category: category,
                kind: kind,
                dailyRateCents: dailyRateCents,
                image: image,
                transmission: transmission,
                seats: seats,
                engineCc: engineCc,
                fuel: fuel,
                sortOrder: sortOrder,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehiclesTable, DbVehicle>(table),
                  $$VehiclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                branchId = false,
                reservationsRefs = false,
                favoritesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reservationsRefs) db.reservations,
                    if (favoritesRefs) db.favorites,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (branchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.branchId,
                            referencedTable: $$VehiclesTableReferences
                                ._branchIdTable(db),
                            referencedColumn: $$VehiclesTableReferences
                                ._branchIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbVehicle,
                          $VehiclesTable,
                          DbReservation,
                          $ReservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._reservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).reservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbVehicle,
                          $VehiclesTable,
                          DbFavorite,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclesTable,
      DbVehicle,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (DbVehicle, $$VehiclesTableReferences),
      DbVehicle,
      PrefetchHooks Function({
        bool branchId,
        bool reservationsRefs,
        bool favoritesRefs,
      })
    >;
typedef $$ReservationsTableCreateCompanionBuilder =
    ReservationsCompanion Function({
      Value<String?> quoteContext,
      Value<String> currency,
      Value<String?> savedPaymentSnapshot,
      Value<String?> approvalData,
      Value<String?> licenseId,
      Value<String?> licenseSnapshot,
      required String ownerId,
      required String id,
      required String invoiceId,
      required String customerName,
      required String country,
      required String vehicleId,
      required String vehicleName,
      required String kind,
      required DateTime startDate,
      required DateTime endDate,
      required int days,
      required int dailyRateCents,
      Value<int> insuranceCents,
      Value<int> serviceFeeCents,
      required int totalCents,
      required String companyId,
      Value<String?> companyName,
      Value<String?> companyAddress,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String?> paymentMethod,
      Value<int> rowid,
    });
typedef $$ReservationsTableUpdateCompanionBuilder =
    ReservationsCompanion Function({
      Value<String?> quoteContext,
      Value<String> currency,
      Value<String?> savedPaymentSnapshot,
      Value<String?> approvalData,
      Value<String?> licenseId,
      Value<String?> licenseSnapshot,
      Value<String> ownerId,
      Value<String> id,
      Value<String> invoiceId,
      Value<String> customerName,
      Value<String> country,
      Value<String> vehicleId,
      Value<String> vehicleName,
      Value<String> kind,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<int> days,
      Value<int> dailyRateCents,
      Value<int> insuranceCents,
      Value<int> serviceFeeCents,
      Value<int> totalCents,
      Value<String> companyId,
      Value<String?> companyName,
      Value<String?> companyAddress,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String?> paymentMethod,
      Value<int> rowid,
    });

final class $$ReservationsTableReferences
    extends BaseReferences<_$AppDatabase, $ReservationsTable, DbReservation> {
  $$ReservationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _ownerIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('reservations__owner_id__profiles__id');

  $$ProfilesTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('reservations__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReservationsTableFilterComposer
    extends Composer<_$AppDatabase, $ReservationsTable> {
  $$ReservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get quoteContext => $composableBuilder(
    column: $table.quoteContext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedPaymentSnapshot => $composableBuilder(
    column: $table.savedPaymentSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approvalData => $composableBuilder(
    column: $table.approvalData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseId => $composableBuilder(
    column: $table.licenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseSnapshot => $composableBuilder(
    column: $table.licenseSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceId => $composableBuilder(
    column: $table.invoiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleName => $composableBuilder(
    column: $table.vehicleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyRateCents => $composableBuilder(
    column: $table.dailyRateCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get insuranceCents => $composableBuilder(
    column: $table.insuranceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serviceFeeCents => $composableBuilder(
    column: $table.serviceFeeCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyId => $composableBuilder(
    column: $table.companyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyAddress => $composableBuilder(
    column: $table.companyAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get ownerId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReservationsTable> {
  $$ReservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get quoteContext => $composableBuilder(
    column: $table.quoteContext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedPaymentSnapshot => $composableBuilder(
    column: $table.savedPaymentSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approvalData => $composableBuilder(
    column: $table.approvalData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseId => $composableBuilder(
    column: $table.licenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseSnapshot => $composableBuilder(
    column: $table.licenseSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceId => $composableBuilder(
    column: $table.invoiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleName => $composableBuilder(
    column: $table.vehicleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyRateCents => $composableBuilder(
    column: $table.dailyRateCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get insuranceCents => $composableBuilder(
    column: $table.insuranceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serviceFeeCents => $composableBuilder(
    column: $table.serviceFeeCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyId => $composableBuilder(
    column: $table.companyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyAddress => $composableBuilder(
    column: $table.companyAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get ownerId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReservationsTable> {
  $$ReservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get quoteContext => $composableBuilder(
    column: $table.quoteContext,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get savedPaymentSnapshot => $composableBuilder(
    column: $table.savedPaymentSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get approvalData => $composableBuilder(
    column: $table.approvalData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get licenseId =>
      $composableBuilder(column: $table.licenseId, builder: (column) => column);

  GeneratedColumn<String> get licenseSnapshot => $composableBuilder(
    column: $table.licenseSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get invoiceId =>
      $composableBuilder(column: $table.invoiceId, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get vehicleName => $composableBuilder(
    column: $table.vehicleName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<int> get dailyRateCents => $composableBuilder(
    column: $table.dailyRateCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get insuranceCents => $composableBuilder(
    column: $table.insuranceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serviceFeeCents => $composableBuilder(
    column: $table.serviceFeeCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get companyId =>
      $composableBuilder(column: $table.companyId, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get companyAddress => $composableBuilder(
    column: $table.companyAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  $$ProfilesTableAnnotationComposer get ownerId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReservationsTable,
          DbReservation,
          $$ReservationsTableFilterComposer,
          $$ReservationsTableOrderingComposer,
          $$ReservationsTableAnnotationComposer,
          $$ReservationsTableCreateCompanionBuilder,
          $$ReservationsTableUpdateCompanionBuilder,
          (DbReservation, $$ReservationsTableReferences),
          DbReservation,
          PrefetchHooks Function({bool ownerId, bool vehicleId})
        > {
  $$ReservationsTableTableManager(_$AppDatabase db, $ReservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> quoteContext = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> savedPaymentSnapshot = const Value.absent(),
                Value<String?> approvalData = const Value.absent(),
                Value<String?> licenseId = const Value.absent(),
                Value<String?> licenseSnapshot = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> invoiceId = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> vehicleName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<int> dailyRateCents = const Value.absent(),
                Value<int> insuranceCents = const Value.absent(),
                Value<int> serviceFeeCents = const Value.absent(),
                Value<int> totalCents = const Value.absent(),
                Value<String> companyId = const Value.absent(),
                Value<String?> companyName = const Value.absent(),
                Value<String?> companyAddress = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservationsCompanion(
                quoteContext: quoteContext,
                currency: currency,
                savedPaymentSnapshot: savedPaymentSnapshot,
                approvalData: approvalData,
                licenseId: licenseId,
                licenseSnapshot: licenseSnapshot,
                ownerId: ownerId,
                id: id,
                invoiceId: invoiceId,
                customerName: customerName,
                country: country,
                vehicleId: vehicleId,
                vehicleName: vehicleName,
                kind: kind,
                startDate: startDate,
                endDate: endDate,
                days: days,
                dailyRateCents: dailyRateCents,
                insuranceCents: insuranceCents,
                serviceFeeCents: serviceFeeCents,
                totalCents: totalCents,
                companyId: companyId,
                companyName: companyName,
                companyAddress: companyAddress,
                status: status,
                createdAt: createdAt,
                paymentMethod: paymentMethod,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> quoteContext = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> savedPaymentSnapshot = const Value.absent(),
                Value<String?> approvalData = const Value.absent(),
                Value<String?> licenseId = const Value.absent(),
                Value<String?> licenseSnapshot = const Value.absent(),
                required String ownerId,
                required String id,
                required String invoiceId,
                required String customerName,
                required String country,
                required String vehicleId,
                required String vehicleName,
                required String kind,
                required DateTime startDate,
                required DateTime endDate,
                required int days,
                required int dailyRateCents,
                Value<int> insuranceCents = const Value.absent(),
                Value<int> serviceFeeCents = const Value.absent(),
                required int totalCents,
                required String companyId,
                Value<String?> companyName = const Value.absent(),
                Value<String?> companyAddress = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservationsCompanion.insert(
                quoteContext: quoteContext,
                currency: currency,
                savedPaymentSnapshot: savedPaymentSnapshot,
                approvalData: approvalData,
                licenseId: licenseId,
                licenseSnapshot: licenseSnapshot,
                ownerId: ownerId,
                id: id,
                invoiceId: invoiceId,
                customerName: customerName,
                country: country,
                vehicleId: vehicleId,
                vehicleName: vehicleName,
                kind: kind,
                startDate: startDate,
                endDate: endDate,
                days: days,
                dailyRateCents: dailyRateCents,
                insuranceCents: insuranceCents,
                serviceFeeCents: serviceFeeCents,
                totalCents: totalCents,
                companyId: companyId,
                companyName: companyName,
                companyAddress: companyAddress,
                status: status,
                createdAt: createdAt,
                paymentMethod: paymentMethod,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservationsTable, DbReservation>(table),
                  $$ReservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$ReservationsTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$ReservationsTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$ReservationsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$ReservationsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReservationsTable,
      DbReservation,
      $$ReservationsTableFilterComposer,
      $$ReservationsTableOrderingComposer,
      $$ReservationsTableAnnotationComposer,
      $$ReservationsTableCreateCompanionBuilder,
      $$ReservationsTableUpdateCompanionBuilder,
      (DbReservation, $$ReservationsTableReferences),
      DbReservation,
      PrefetchHooks Function({bool ownerId, bool vehicleId})
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required String ownerId,
  required String vehicleId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<String> ownerId,
  Value<String> vehicleId,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$FavoritesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoritesTable, DbFavorite> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _ownerIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('favorites__owner_id__profiles__id');

  $$ProfilesTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('favorites__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get ownerId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get ownerId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get ownerId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          DbFavorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (DbFavorite, $$FavoritesTableReferences),
          DbFavorite,
          PrefetchHooks Function({bool ownerId, bool vehicleId})
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                ownerId: ownerId,
                vehicleId: vehicleId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String vehicleId,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                ownerId: ownerId,
                vehicleId: vehicleId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, DbFavorite>(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$FavoritesTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$FavoritesTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$FavoritesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$FavoritesTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      DbFavorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (DbFavorite, $$FavoritesTableReferences),
      DbFavorite,
      PrefetchHooks Function({bool ownerId, bool vehicleId})
    >;
typedef $$DriverLicensesTableCreateCompanionBuilder =
    DriverLicensesCompanion Function({
      required String id,
      required String ownerId,
      required String privateData,
      Value<int> rowid,
    });
typedef $$DriverLicensesTableUpdateCompanionBuilder =
    DriverLicensesCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> privateData,
      Value<int> rowid,
    });

final class $$DriverLicensesTableReferences
    extends
        BaseReferences<_$AppDatabase, $DriverLicensesTable, DbDriverLicense> {
  $$DriverLicensesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _ownerIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('driver_licenses__owner_id__profiles__id');

  $$ProfilesTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DriverLicensesTableFilterComposer
    extends Composer<_$AppDatabase, $DriverLicensesTable> {
  $$DriverLicensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get ownerId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DriverLicensesTableOrderingComposer
    extends Composer<_$AppDatabase, $DriverLicensesTable> {
  $$DriverLicensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get ownerId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DriverLicensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DriverLicensesTable> {
  $$DriverLicensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => column,
  );

  $$ProfilesTableAnnotationComposer get ownerId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DriverLicensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DriverLicensesTable,
          DbDriverLicense,
          $$DriverLicensesTableFilterComposer,
          $$DriverLicensesTableOrderingComposer,
          $$DriverLicensesTableAnnotationComposer,
          $$DriverLicensesTableCreateCompanionBuilder,
          $$DriverLicensesTableUpdateCompanionBuilder,
          (DbDriverLicense, $$DriverLicensesTableReferences),
          DbDriverLicense,
          PrefetchHooks Function({bool ownerId})
        > {
  $$DriverLicensesTableTableManager(
    _$AppDatabase db,
    $DriverLicensesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DriverLicensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DriverLicensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DriverLicensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> privateData = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DriverLicensesCompanion(
                id: id,
                ownerId: ownerId,
                privateData: privateData,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String privateData,
                Value<int> rowid = const Value.absent(),
              }) => DriverLicensesCompanion.insert(
                id: id,
                ownerId: ownerId,
                privateData: privateData,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DriverLicensesTable, DbDriverLicense>(table),
                  $$DriverLicensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$DriverLicensesTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$DriverLicensesTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DriverLicensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DriverLicensesTable,
      DbDriverLicense,
      $$DriverLicensesTableFilterComposer,
      $$DriverLicensesTableOrderingComposer,
      $$DriverLicensesTableAnnotationComposer,
      $$DriverLicensesTableCreateCompanionBuilder,
      $$DriverLicensesTableUpdateCompanionBuilder,
      (DbDriverLicense, $$DriverLicensesTableReferences),
      DbDriverLicense,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $$SupportRecordsTableCreateCompanionBuilder =
    SupportRecordsCompanion Function({
      required String ownerId,
      required String id,
      required String payload,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$SupportRecordsTableUpdateCompanionBuilder =
    SupportRecordsCompanion Function({
      Value<String> ownerId,
      Value<String> id,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$SupportRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SupportRecordsTable, DbSupportRecord> {
  $$SupportRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _ownerIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('support_records__owner_id__profiles__id');

  $$ProfilesTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SupportRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SupportRecordsTable> {
  $$SupportRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get ownerId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SupportRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SupportRecordsTable> {
  $$SupportRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get ownerId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SupportRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupportRecordsTable> {
  $$SupportRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get ownerId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SupportRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupportRecordsTable,
          DbSupportRecord,
          $$SupportRecordsTableFilterComposer,
          $$SupportRecordsTableOrderingComposer,
          $$SupportRecordsTableAnnotationComposer,
          $$SupportRecordsTableCreateCompanionBuilder,
          $$SupportRecordsTableUpdateCompanionBuilder,
          (DbSupportRecord, $$SupportRecordsTableReferences),
          DbSupportRecord,
          PrefetchHooks Function({bool ownerId})
        > {
  $$SupportRecordsTableTableManager(
    _$AppDatabase db,
    $SupportRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupportRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupportRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupportRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SupportRecordsCompanion(
                ownerId: ownerId,
                id: id,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String id,
                required String payload,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SupportRecordsCompanion.insert(
                ownerId: ownerId,
                id: id,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SupportRecordsTable, DbSupportRecord>(table),
                  $$SupportRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$SupportRecordsTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$SupportRecordsTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SupportRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupportRecordsTable,
      DbSupportRecord,
      $$SupportRecordsTableFilterComposer,
      $$SupportRecordsTableOrderingComposer,
      $$SupportRecordsTableAnnotationComposer,
      $$SupportRecordsTableCreateCompanionBuilder,
      $$SupportRecordsTableUpdateCompanionBuilder,
      (DbSupportRecord, $$SupportRecordsTableReferences),
      DbSupportRecord,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $$CompanySearchesTableCreateCompanionBuilder =
    CompanySearchesCompanion Function({
      required String queryKey,
      required String kind,
      required double latitude,
      required double longitude,
      required int radiusMeters,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CompanySearchesTableUpdateCompanionBuilder =
    CompanySearchesCompanion Function({
      Value<String> queryKey,
      Value<String> kind,
      Value<double> latitude,
      Value<double> longitude,
      Value<int> radiusMeters,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

final class $$CompanySearchesTableReferences
    extends
        BaseReferences<_$AppDatabase, $CompanySearchesTable, DbCompanySearch> {
  $$CompanySearchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CachedCompaniesTable, List<DbCachedCompany>>
  _cachedCompaniesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedCompanies,
    aliasName: 'company_searches__query_key__cached_companies__query_key',
  );

  $$CachedCompaniesTableProcessedTableManager get cachedCompaniesRefs {
    final manager =
        $$CachedCompaniesTableTableManager($_db, $_db.cachedCompanies).filter(
          (f) =>
              f.queryKey.queryKey.sqlEquals($_itemColumn<String>('query_key')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _cachedCompaniesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CompanySearchesTableFilterComposer
    extends Composer<_$AppDatabase, $CompanySearchesTable> {
  $$CompanySearchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get queryKey => $composableBuilder(
    column: $table.queryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cachedCompaniesRefs(
    Expression<bool> Function($$CachedCompaniesTableFilterComposer f) f,
  ) {
    final $$CachedCompaniesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queryKey,
      referencedTable: $db.cachedCompanies,
      getReferencedColumn: (t) => t.queryKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedCompaniesTableFilterComposer(
            $db: $db,
            $table: $db.cachedCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CompanySearchesTableOrderingComposer
    extends Composer<_$AppDatabase, $CompanySearchesTable> {
  $$CompanySearchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get queryKey => $composableBuilder(
    column: $table.queryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompanySearchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompanySearchesTable> {
  $$CompanySearchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get queryKey =>
      $composableBuilder(column: $table.queryKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<int> get radiusMeters => $composableBuilder(
    column: $table.radiusMeters,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  Expression<T> cachedCompaniesRefs<T extends Object>(
    Expression<T> Function($$CachedCompaniesTableAnnotationComposer a) f,
  ) {
    final $$CachedCompaniesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queryKey,
      referencedTable: $db.cachedCompanies,
      getReferencedColumn: (t) => t.queryKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedCompaniesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedCompanies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CompanySearchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompanySearchesTable,
          DbCompanySearch,
          $$CompanySearchesTableFilterComposer,
          $$CompanySearchesTableOrderingComposer,
          $$CompanySearchesTableAnnotationComposer,
          $$CompanySearchesTableCreateCompanionBuilder,
          $$CompanySearchesTableUpdateCompanionBuilder,
          (DbCompanySearch, $$CompanySearchesTableReferences),
          DbCompanySearch,
          PrefetchHooks Function({bool cachedCompaniesRefs})
        > {
  $$CompanySearchesTableTableManager(
    _$AppDatabase db,
    $CompanySearchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompanySearchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompanySearchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompanySearchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> queryKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<int> radiusMeters = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompanySearchesCompanion(
                queryKey: queryKey,
                kind: kind,
                latitude: latitude,
                longitude: longitude,
                radiusMeters: radiusMeters,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String queryKey,
                required String kind,
                required double latitude,
                required double longitude,
                required int radiusMeters,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CompanySearchesCompanion.insert(
                queryKey: queryKey,
                kind: kind,
                latitude: latitude,
                longitude: longitude,
                radiusMeters: radiusMeters,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompanySearchesTable, DbCompanySearch>(table),
                  $$CompanySearchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cachedCompaniesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (cachedCompaniesRefs) db.cachedCompanies,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cachedCompaniesRefs)
                    await $_getPrefetchedDataByColumns<
                      DbCompanySearch,
                      $CompanySearchesTable,
                      DbCachedCompany,
                      $CachedCompaniesTable
                    >(
                      currentTable: table,
                      referencedTable: $$CompanySearchesTableReferences
                          ._cachedCompaniesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CompanySearchesTableReferences(
                            db,
                            table,
                            p0,
                          ).cachedCompaniesRefs,
                      currentColumn: 'query_key',
                      referencedColumn: 'query_key',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CompanySearchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompanySearchesTable,
      DbCompanySearch,
      $$CompanySearchesTableFilterComposer,
      $$CompanySearchesTableOrderingComposer,
      $$CompanySearchesTableAnnotationComposer,
      $$CompanySearchesTableCreateCompanionBuilder,
      $$CompanySearchesTableUpdateCompanionBuilder,
      (DbCompanySearch, $$CompanySearchesTableReferences),
      DbCompanySearch,
      PrefetchHooks Function({bool cachedCompaniesRefs})
    >;
typedef $$CachedCompaniesTableCreateCompanionBuilder =
    CachedCompaniesCompanion Function({
      required String queryKey,
      required String id,
      required String name,
      required String address,
      required double latitude,
      required double longitude,
      required String primaryType,
      Value<int> rowid,
    });
typedef $$CachedCompaniesTableUpdateCompanionBuilder =
    CachedCompaniesCompanion Function({
      Value<String> queryKey,
      Value<String> id,
      Value<String> name,
      Value<String> address,
      Value<double> latitude,
      Value<double> longitude,
      Value<String> primaryType,
      Value<int> rowid,
    });

final class $$CachedCompaniesTableReferences
    extends
        BaseReferences<_$AppDatabase, $CachedCompaniesTable, DbCachedCompany> {
  $$CachedCompaniesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CompanySearchesTable _queryKeyTable(_$AppDatabase db) => db
      .companySearches
      .createAlias('cached_companies__query_key__company_searches__query_key');

  $$CompanySearchesTableProcessedTableManager get queryKey {
    final $_column = $_itemColumn<String>('query_key')!;

    final manager = $$CompanySearchesTableTableManager(
      $_db,
      $_db.companySearches,
    ).filter((f) => f.queryKey.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_queryKeyTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CachedCompaniesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCompaniesTable> {
  $$CachedCompaniesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryType => $composableBuilder(
    column: $table.primaryType,
    builder: (column) => ColumnFilters(column),
  );

  $$CompanySearchesTableFilterComposer get queryKey {
    final $$CompanySearchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queryKey,
      referencedTable: $db.companySearches,
      getReferencedColumn: (t) => t.queryKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompanySearchesTableFilterComposer(
            $db: $db,
            $table: $db.companySearches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedCompaniesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCompaniesTable> {
  $$CachedCompaniesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryType => $composableBuilder(
    column: $table.primaryType,
    builder: (column) => ColumnOrderings(column),
  );

  $$CompanySearchesTableOrderingComposer get queryKey {
    final $$CompanySearchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queryKey,
      referencedTable: $db.companySearches,
      getReferencedColumn: (t) => t.queryKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompanySearchesTableOrderingComposer(
            $db: $db,
            $table: $db.companySearches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedCompaniesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCompaniesTable> {
  $$CachedCompaniesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get primaryType => $composableBuilder(
    column: $table.primaryType,
    builder: (column) => column,
  );

  $$CompanySearchesTableAnnotationComposer get queryKey {
    final $$CompanySearchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.queryKey,
      referencedTable: $db.companySearches,
      getReferencedColumn: (t) => t.queryKey,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompanySearchesTableAnnotationComposer(
            $db: $db,
            $table: $db.companySearches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedCompaniesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCompaniesTable,
          DbCachedCompany,
          $$CachedCompaniesTableFilterComposer,
          $$CachedCompaniesTableOrderingComposer,
          $$CachedCompaniesTableAnnotationComposer,
          $$CachedCompaniesTableCreateCompanionBuilder,
          $$CachedCompaniesTableUpdateCompanionBuilder,
          (DbCachedCompany, $$CachedCompaniesTableReferences),
          DbCachedCompany,
          PrefetchHooks Function({bool queryKey})
        > {
  $$CachedCompaniesTableTableManager(
    _$AppDatabase db,
    $CachedCompaniesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCompaniesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCompaniesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCompaniesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> queryKey = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> primaryType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCompaniesCompanion(
                queryKey: queryKey,
                id: id,
                name: name,
                address: address,
                latitude: latitude,
                longitude: longitude,
                primaryType: primaryType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String queryKey,
                required String id,
                required String name,
                required String address,
                required double latitude,
                required double longitude,
                required String primaryType,
                Value<int> rowid = const Value.absent(),
              }) => CachedCompaniesCompanion.insert(
                queryKey: queryKey,
                id: id,
                name: name,
                address: address,
                latitude: latitude,
                longitude: longitude,
                primaryType: primaryType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedCompaniesTable, DbCachedCompany>(table),
                  $$CachedCompaniesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({queryKey = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (queryKey) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.queryKey,
                        referencedTable: $$CachedCompaniesTableReferences
                            ._queryKeyTable(db),
                        referencedColumn: $$CachedCompaniesTableReferences
                            ._queryKeyTable(db)
                            .queryKey,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CachedCompaniesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCompaniesTable,
      DbCachedCompany,
      $$CachedCompaniesTableFilterComposer,
      $$CachedCompaniesTableOrderingComposer,
      $$CachedCompaniesTableAnnotationComposer,
      $$CachedCompaniesTableCreateCompanionBuilder,
      $$CachedCompaniesTableUpdateCompanionBuilder,
      (DbCachedCompany, $$CachedCompaniesTableReferences),
      DbCachedCompany,
      PrefetchHooks Function({bool queryKey})
    >;
typedef $$CatalogCompaniesTableCreateCompanionBuilder =
    CatalogCompaniesCompanion Function({
      required String ownerId,
      required String id,
      required String privateData,
      Value<int> rowid,
    });
typedef $$CatalogCompaniesTableUpdateCompanionBuilder =
    CatalogCompaniesCompanion Function({
      Value<String> ownerId,
      Value<String> id,
      Value<String> privateData,
      Value<int> rowid,
    });

final class $$CatalogCompaniesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CatalogCompaniesTable,
          DbCatalogCompany
        > {
  $$CatalogCompaniesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _ownerIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('catalog_companies__owner_id__profiles__id');

  $$ProfilesTableProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CatalogCompaniesTableFilterComposer
    extends Composer<_$AppDatabase, $CatalogCompaniesTable> {
  $$CatalogCompaniesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get ownerId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CatalogCompaniesTableOrderingComposer
    extends Composer<_$AppDatabase, $CatalogCompaniesTable> {
  $$CatalogCompaniesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get ownerId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CatalogCompaniesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CatalogCompaniesTable> {
  $$CatalogCompaniesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get privateData => $composableBuilder(
    column: $table.privateData,
    builder: (column) => column,
  );

  $$ProfilesTableAnnotationComposer get ownerId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CatalogCompaniesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CatalogCompaniesTable,
          DbCatalogCompany,
          $$CatalogCompaniesTableFilterComposer,
          $$CatalogCompaniesTableOrderingComposer,
          $$CatalogCompaniesTableAnnotationComposer,
          $$CatalogCompaniesTableCreateCompanionBuilder,
          $$CatalogCompaniesTableUpdateCompanionBuilder,
          (DbCatalogCompany, $$CatalogCompaniesTableReferences),
          DbCatalogCompany,
          PrefetchHooks Function({bool ownerId})
        > {
  $$CatalogCompaniesTableTableManager(
    _$AppDatabase db,
    $CatalogCompaniesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogCompaniesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogCompaniesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogCompaniesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> privateData = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogCompaniesCompanion(
                ownerId: ownerId,
                id: id,
                privateData: privateData,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String id,
                required String privateData,
                Value<int> rowid = const Value.absent(),
              }) => CatalogCompaniesCompanion.insert(
                ownerId: ownerId,
                id: id,
                privateData: privateData,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogCompaniesTable, DbCatalogCompany>(table),
                  $$CatalogCompaniesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $$CatalogCompaniesTableReferences
                            ._ownerIdTable(db),
                        referencedColumn: $$CatalogCompaniesTableReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CatalogCompaniesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CatalogCompaniesTable,
      DbCatalogCompany,
      $$CatalogCompaniesTableFilterComposer,
      $$CatalogCompaniesTableOrderingComposer,
      $$CatalogCompaniesTableAnnotationComposer,
      $$CatalogCompaniesTableCreateCompanionBuilder,
      $$CatalogCompaniesTableUpdateCompanionBuilder,
      (DbCatalogCompany, $$CatalogCompaniesTableReferences),
      DbCatalogCompany,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $$LocalMigrationsTableCreateCompanionBuilder =
    LocalMigrationsCompanion Function({
      required String id,
      Value<DateTime> appliedAt,
      Value<int> rowid,
    });
typedef $$LocalMigrationsTableUpdateCompanionBuilder =
    LocalMigrationsCompanion Function({
      Value<String> id,
      Value<DateTime> appliedAt,
      Value<int> rowid,
    });

class $$LocalMigrationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMigrationsTable> {
  $$LocalMigrationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMigrationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMigrationsTable> {
  $$LocalMigrationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get appliedAt => $composableBuilder(
    column: $table.appliedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMigrationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMigrationsTable> {
  $$LocalMigrationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get appliedAt =>
      $composableBuilder(column: $table.appliedAt, builder: (column) => column);
}

class $$LocalMigrationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMigrationsTable,
          DbLocalMigration,
          $$LocalMigrationsTableFilterComposer,
          $$LocalMigrationsTableOrderingComposer,
          $$LocalMigrationsTableAnnotationComposer,
          $$LocalMigrationsTableCreateCompanionBuilder,
          $$LocalMigrationsTableUpdateCompanionBuilder,
          (
            DbLocalMigration,
            BaseReferences<
              _$AppDatabase,
              $LocalMigrationsTable,
              DbLocalMigration
            >,
          ),
          DbLocalMigration,
          PrefetchHooks Function()
        > {
  $$LocalMigrationsTableTableManager(
    _$AppDatabase db,
    $LocalMigrationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMigrationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMigrationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMigrationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> appliedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMigrationsCompanion(
                id: id,
                appliedAt: appliedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime> appliedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMigrationsCompanion.insert(
                id: id,
                appliedAt: appliedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalMigrationsTable, DbLocalMigration>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalMigrationsTable,
                    DbLocalMigration
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMigrationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMigrationsTable,
      DbLocalMigration,
      $$LocalMigrationsTableFilterComposer,
      $$LocalMigrationsTableOrderingComposer,
      $$LocalMigrationsTableAnnotationComposer,
      $$LocalMigrationsTableCreateCompanionBuilder,
      $$LocalMigrationsTableUpdateCompanionBuilder,
      (
        DbLocalMigration,
        BaseReferences<_$AppDatabase, $LocalMigrationsTable, DbLocalMigration>,
      ),
      DbLocalMigration,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$FleetCompaniesTableTableManager get fleetCompanies =>
      $$FleetCompaniesTableTableManager(_db, _db.fleetCompanies);
  $$FleetBranchesTableTableManager get fleetBranches =>
      $$FleetBranchesTableTableManager(_db, _db.fleetBranches);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$ReservationsTableTableManager get reservations =>
      $$ReservationsTableTableManager(_db, _db.reservations);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$DriverLicensesTableTableManager get driverLicenses =>
      $$DriverLicensesTableTableManager(_db, _db.driverLicenses);
  $$SupportRecordsTableTableManager get supportRecords =>
      $$SupportRecordsTableTableManager(_db, _db.supportRecords);
  $$CompanySearchesTableTableManager get companySearches =>
      $$CompanySearchesTableTableManager(_db, _db.companySearches);
  $$CachedCompaniesTableTableManager get cachedCompanies =>
      $$CachedCompaniesTableTableManager(_db, _db.cachedCompanies);
  $$CatalogCompaniesTableTableManager get catalogCompanies =>
      $$CatalogCompaniesTableTableManager(_db, _db.catalogCompanies);
  $$LocalMigrationsTableTableManager get localMigrations =>
      $$LocalMigrationsTableTableManager(_db, _db.localMigrations);
}
