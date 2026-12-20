// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ClothingItemsTable extends ClothingItems
    with TableInfo<$ClothingItemsTable, ClothingItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClothingItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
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
  static const VerificationMeta _subtypeMeta = const VerificationMeta(
    'subtype',
  );
  @override
  late final GeneratedColumn<String> subtype = GeneratedColumn<String>(
    'subtype',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorTagsJsonMeta = const VerificationMeta(
    'colorTagsJson',
  );
  @override
  late final GeneratedColumn<String> colorTagsJson = GeneratedColumn<String>(
    'color_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _styleTagsJsonMeta = const VerificationMeta(
    'styleTagsJson',
  );
  @override
  late final GeneratedColumn<String> styleTagsJson = GeneratedColumn<String>(
    'style_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    imagePath,
    category,
    subtype,
    colorTagsJson,
    styleTagsJson,
    brand,
    notes,
    isFavorite,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clothing_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClothingItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('subtype')) {
      context.handle(
        _subtypeMeta,
        subtype.isAcceptableOrUnknown(data['subtype']!, _subtypeMeta),
      );
    } else if (isInserting) {
      context.missing(_subtypeMeta);
    }
    if (data.containsKey('color_tags_json')) {
      context.handle(
        _colorTagsJsonMeta,
        colorTagsJson.isAcceptableOrUnknown(
          data['color_tags_json']!,
          _colorTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('style_tags_json')) {
      context.handle(
        _styleTagsJsonMeta,
        styleTagsJson.isAcceptableOrUnknown(
          data['style_tags_json']!,
          _styleTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClothingItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClothingItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      subtype: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtype'],
      )!,
      colorTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_tags_json'],
      )!,
      styleTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style_tags_json'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ClothingItemsTable createAlias(String alias) {
    return $ClothingItemsTable(attachedDatabase, alias);
  }
}

class ClothingItem extends DataClass implements Insertable<ClothingItem> {
  final String id;
  final String imagePath;
  final String category;
  final String subtype;
  final String colorTagsJson;
  final String styleTagsJson;
  final String? brand;
  final String? notes;
  final bool isFavorite;
  final DateTime createdAt;
  const ClothingItem({
    required this.id,
    required this.imagePath,
    required this.category,
    required this.subtype,
    required this.colorTagsJson,
    required this.styleTagsJson,
    this.brand,
    this.notes,
    required this.isFavorite,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['image_path'] = Variable<String>(imagePath);
    map['category'] = Variable<String>(category);
    map['subtype'] = Variable<String>(subtype);
    map['color_tags_json'] = Variable<String>(colorTagsJson);
    map['style_tags_json'] = Variable<String>(styleTagsJson);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ClothingItemsCompanion toCompanion(bool nullToAbsent) {
    return ClothingItemsCompanion(
      id: Value(id),
      imagePath: Value(imagePath),
      category: Value(category),
      subtype: Value(subtype),
      colorTagsJson: Value(colorTagsJson),
      styleTagsJson: Value(styleTagsJson),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isFavorite: Value(isFavorite),
      createdAt: Value(createdAt),
    );
  }

  factory ClothingItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClothingItem(
      id: serializer.fromJson<String>(json['id']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      category: serializer.fromJson<String>(json['category']),
      subtype: serializer.fromJson<String>(json['subtype']),
      colorTagsJson: serializer.fromJson<String>(json['colorTagsJson']),
      styleTagsJson: serializer.fromJson<String>(json['styleTagsJson']),
      brand: serializer.fromJson<String?>(json['brand']),
      notes: serializer.fromJson<String?>(json['notes']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'imagePath': serializer.toJson<String>(imagePath),
      'category': serializer.toJson<String>(category),
      'subtype': serializer.toJson<String>(subtype),
      'colorTagsJson': serializer.toJson<String>(colorTagsJson),
      'styleTagsJson': serializer.toJson<String>(styleTagsJson),
      'brand': serializer.toJson<String?>(brand),
      'notes': serializer.toJson<String?>(notes),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ClothingItem copyWith({
    String? id,
    String? imagePath,
    String? category,
    String? subtype,
    String? colorTagsJson,
    String? styleTagsJson,
    Value<String?> brand = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isFavorite,
    DateTime? createdAt,
  }) => ClothingItem(
    id: id ?? this.id,
    imagePath: imagePath ?? this.imagePath,
    category: category ?? this.category,
    subtype: subtype ?? this.subtype,
    colorTagsJson: colorTagsJson ?? this.colorTagsJson,
    styleTagsJson: styleTagsJson ?? this.styleTagsJson,
    brand: brand.present ? brand.value : this.brand,
    notes: notes.present ? notes.value : this.notes,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAt: createdAt ?? this.createdAt,
  );
  ClothingItem copyWithCompanion(ClothingItemsCompanion data) {
    return ClothingItem(
      id: data.id.present ? data.id.value : this.id,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      category: data.category.present ? data.category.value : this.category,
      subtype: data.subtype.present ? data.subtype.value : this.subtype,
      colorTagsJson: data.colorTagsJson.present
          ? data.colorTagsJson.value
          : this.colorTagsJson,
      styleTagsJson: data.styleTagsJson.present
          ? data.styleTagsJson.value
          : this.styleTagsJson,
      brand: data.brand.present ? data.brand.value : this.brand,
      notes: data.notes.present ? data.notes.value : this.notes,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClothingItem(')
          ..write('id: $id, ')
          ..write('imagePath: $imagePath, ')
          ..write('category: $category, ')
          ..write('subtype: $subtype, ')
          ..write('colorTagsJson: $colorTagsJson, ')
          ..write('styleTagsJson: $styleTagsJson, ')
          ..write('brand: $brand, ')
          ..write('notes: $notes, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    imagePath,
    category,
    subtype,
    colorTagsJson,
    styleTagsJson,
    brand,
    notes,
    isFavorite,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClothingItem &&
          other.id == this.id &&
          other.imagePath == this.imagePath &&
          other.category == this.category &&
          other.subtype == this.subtype &&
          other.colorTagsJson == this.colorTagsJson &&
          other.styleTagsJson == this.styleTagsJson &&
          other.brand == this.brand &&
          other.notes == this.notes &&
          other.isFavorite == this.isFavorite &&
          other.createdAt == this.createdAt);
}

class ClothingItemsCompanion extends UpdateCompanion<ClothingItem> {
  final Value<String> id;
  final Value<String> imagePath;
  final Value<String> category;
  final Value<String> subtype;
  final Value<String> colorTagsJson;
  final Value<String> styleTagsJson;
  final Value<String?> brand;
  final Value<String?> notes;
  final Value<bool> isFavorite;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ClothingItemsCompanion({
    this.id = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.category = const Value.absent(),
    this.subtype = const Value.absent(),
    this.colorTagsJson = const Value.absent(),
    this.styleTagsJson = const Value.absent(),
    this.brand = const Value.absent(),
    this.notes = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClothingItemsCompanion.insert({
    required String id,
    required String imagePath,
    required String category,
    required String subtype,
    this.colorTagsJson = const Value.absent(),
    this.styleTagsJson = const Value.absent(),
    this.brand = const Value.absent(),
    this.notes = const Value.absent(),
    this.isFavorite = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       imagePath = Value(imagePath),
       category = Value(category),
       subtype = Value(subtype),
       createdAt = Value(createdAt);
  static Insertable<ClothingItem> custom({
    Expression<String>? id,
    Expression<String>? imagePath,
    Expression<String>? category,
    Expression<String>? subtype,
    Expression<String>? colorTagsJson,
    Expression<String>? styleTagsJson,
    Expression<String>? brand,
    Expression<String>? notes,
    Expression<bool>? isFavorite,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (imagePath != null) 'image_path': imagePath,
      if (category != null) 'category': category,
      if (subtype != null) 'subtype': subtype,
      if (colorTagsJson != null) 'color_tags_json': colorTagsJson,
      if (styleTagsJson != null) 'style_tags_json': styleTagsJson,
      if (brand != null) 'brand': brand,
      if (notes != null) 'notes': notes,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClothingItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? imagePath,
    Value<String>? category,
    Value<String>? subtype,
    Value<String>? colorTagsJson,
    Value<String>? styleTagsJson,
    Value<String?>? brand,
    Value<String?>? notes,
    Value<bool>? isFavorite,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ClothingItemsCompanion(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      subtype: subtype ?? this.subtype,
      colorTagsJson: colorTagsJson ?? this.colorTagsJson,
      styleTagsJson: styleTagsJson ?? this.styleTagsJson,
      brand: brand ?? this.brand,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subtype.present) {
      map['subtype'] = Variable<String>(subtype.value);
    }
    if (colorTagsJson.present) {
      map['color_tags_json'] = Variable<String>(colorTagsJson.value);
    }
    if (styleTagsJson.present) {
      map['style_tags_json'] = Variable<String>(styleTagsJson.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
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
    return (StringBuffer('ClothingItemsCompanion(')
          ..write('id: $id, ')
          ..write('imagePath: $imagePath, ')
          ..write('category: $category, ')
          ..write('subtype: $subtype, ')
          ..write('colorTagsJson: $colorTagsJson, ')
          ..write('styleTagsJson: $styleTagsJson, ')
          ..write('brand: $brand, ')
          ..write('notes: $notes, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedOutfitsTable extends SavedOutfits
    with TableInfo<$SavedOutfitsTable, SavedOutfit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedOutfitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _topIdMeta = const VerificationMeta('topId');
  @override
  late final GeneratedColumn<String> topId = GeneratedColumn<String>(
    'top_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bottomIdMeta = const VerificationMeta(
    'bottomId',
  );
  @override
  late final GeneratedColumn<String> bottomId = GeneratedColumn<String>(
    'bottom_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occasionMeta = const VerificationMeta(
    'occasion',
  );
  @override
  late final GeneratedColumn<String> occasion = GeneratedColumn<String>(
    'occasion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wornCountMeta = const VerificationMeta(
    'wornCount',
  );
  @override
  late final GeneratedColumn<int> wornCount = GeneratedColumn<int>(
    'worn_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastWornAtMeta = const VerificationMeta(
    'lastWornAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWornAt = GeneratedColumn<DateTime>(
    'last_worn_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    topId,
    bottomId,
    occasion,
    isFavorite,
    wornCount,
    lastWornAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_outfits';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedOutfit> instance, {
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
    if (data.containsKey('top_id')) {
      context.handle(
        _topIdMeta,
        topId.isAcceptableOrUnknown(data['top_id']!, _topIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topIdMeta);
    }
    if (data.containsKey('bottom_id')) {
      context.handle(
        _bottomIdMeta,
        bottomId.isAcceptableOrUnknown(data['bottom_id']!, _bottomIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bottomIdMeta);
    }
    if (data.containsKey('occasion')) {
      context.handle(
        _occasionMeta,
        occasion.isAcceptableOrUnknown(data['occasion']!, _occasionMeta),
      );
    } else if (isInserting) {
      context.missing(_occasionMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('worn_count')) {
      context.handle(
        _wornCountMeta,
        wornCount.isAcceptableOrUnknown(data['worn_count']!, _wornCountMeta),
      );
    }
    if (data.containsKey('last_worn_at')) {
      context.handle(
        _lastWornAtMeta,
        lastWornAt.isAcceptableOrUnknown(
          data['last_worn_at']!,
          _lastWornAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedOutfit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedOutfit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      topId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top_id'],
      )!,
      bottomId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bottom_id'],
      )!,
      occasion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occasion'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      wornCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}worn_count'],
      )!,
      lastWornAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_worn_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavedOutfitsTable createAlias(String alias) {
    return $SavedOutfitsTable(attachedDatabase, alias);
  }
}

class SavedOutfit extends DataClass implements Insertable<SavedOutfit> {
  final String id;
  final String name;
  final String topId;
  final String bottomId;
  final String occasion;
  final bool isFavorite;
  final int wornCount;
  final DateTime? lastWornAt;
  final DateTime createdAt;
  const SavedOutfit({
    required this.id,
    required this.name,
    required this.topId,
    required this.bottomId,
    required this.occasion,
    required this.isFavorite,
    required this.wornCount,
    this.lastWornAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['top_id'] = Variable<String>(topId);
    map['bottom_id'] = Variable<String>(bottomId);
    map['occasion'] = Variable<String>(occasion);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['worn_count'] = Variable<int>(wornCount);
    if (!nullToAbsent || lastWornAt != null) {
      map['last_worn_at'] = Variable<DateTime>(lastWornAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavedOutfitsCompanion toCompanion(bool nullToAbsent) {
    return SavedOutfitsCompanion(
      id: Value(id),
      name: Value(name),
      topId: Value(topId),
      bottomId: Value(bottomId),
      occasion: Value(occasion),
      isFavorite: Value(isFavorite),
      wornCount: Value(wornCount),
      lastWornAt: lastWornAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWornAt),
      createdAt: Value(createdAt),
    );
  }

  factory SavedOutfit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedOutfit(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      topId: serializer.fromJson<String>(json['topId']),
      bottomId: serializer.fromJson<String>(json['bottomId']),
      occasion: serializer.fromJson<String>(json['occasion']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      wornCount: serializer.fromJson<int>(json['wornCount']),
      lastWornAt: serializer.fromJson<DateTime?>(json['lastWornAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'topId': serializer.toJson<String>(topId),
      'bottomId': serializer.toJson<String>(bottomId),
      'occasion': serializer.toJson<String>(occasion),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'wornCount': serializer.toJson<int>(wornCount),
      'lastWornAt': serializer.toJson<DateTime?>(lastWornAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedOutfit copyWith({
    String? id,
    String? name,
    String? topId,
    String? bottomId,
    String? occasion,
    bool? isFavorite,
    int? wornCount,
    Value<DateTime?> lastWornAt = const Value.absent(),
    DateTime? createdAt,
  }) => SavedOutfit(
    id: id ?? this.id,
    name: name ?? this.name,
    topId: topId ?? this.topId,
    bottomId: bottomId ?? this.bottomId,
    occasion: occasion ?? this.occasion,
    isFavorite: isFavorite ?? this.isFavorite,
    wornCount: wornCount ?? this.wornCount,
    lastWornAt: lastWornAt.present ? lastWornAt.value : this.lastWornAt,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedOutfit copyWithCompanion(SavedOutfitsCompanion data) {
    return SavedOutfit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      topId: data.topId.present ? data.topId.value : this.topId,
      bottomId: data.bottomId.present ? data.bottomId.value : this.bottomId,
      occasion: data.occasion.present ? data.occasion.value : this.occasion,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      wornCount: data.wornCount.present ? data.wornCount.value : this.wornCount,
      lastWornAt: data.lastWornAt.present
          ? data.lastWornAt.value
          : this.lastWornAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedOutfit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('topId: $topId, ')
          ..write('bottomId: $bottomId, ')
          ..write('occasion: $occasion, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('wornCount: $wornCount, ')
          ..write('lastWornAt: $lastWornAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    topId,
    bottomId,
    occasion,
    isFavorite,
    wornCount,
    lastWornAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedOutfit &&
          other.id == this.id &&
          other.name == this.name &&
          other.topId == this.topId &&
          other.bottomId == this.bottomId &&
          other.occasion == this.occasion &&
          other.isFavorite == this.isFavorite &&
          other.wornCount == this.wornCount &&
          other.lastWornAt == this.lastWornAt &&
          other.createdAt == this.createdAt);
}

class SavedOutfitsCompanion extends UpdateCompanion<SavedOutfit> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> topId;
  final Value<String> bottomId;
  final Value<String> occasion;
  final Value<bool> isFavorite;
  final Value<int> wornCount;
  final Value<DateTime?> lastWornAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SavedOutfitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.topId = const Value.absent(),
    this.bottomId = const Value.absent(),
    this.occasion = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.wornCount = const Value.absent(),
    this.lastWornAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedOutfitsCompanion.insert({
    required String id,
    required String name,
    required String topId,
    required String bottomId,
    required String occasion,
    this.isFavorite = const Value.absent(),
    this.wornCount = const Value.absent(),
    this.lastWornAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       topId = Value(topId),
       bottomId = Value(bottomId),
       occasion = Value(occasion),
       createdAt = Value(createdAt);
  static Insertable<SavedOutfit> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? topId,
    Expression<String>? bottomId,
    Expression<String>? occasion,
    Expression<bool>? isFavorite,
    Expression<int>? wornCount,
    Expression<DateTime>? lastWornAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (topId != null) 'top_id': topId,
      if (bottomId != null) 'bottom_id': bottomId,
      if (occasion != null) 'occasion': occasion,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (wornCount != null) 'worn_count': wornCount,
      if (lastWornAt != null) 'last_worn_at': lastWornAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedOutfitsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? topId,
    Value<String>? bottomId,
    Value<String>? occasion,
    Value<bool>? isFavorite,
    Value<int>? wornCount,
    Value<DateTime?>? lastWornAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SavedOutfitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      topId: topId ?? this.topId,
      bottomId: bottomId ?? this.bottomId,
      occasion: occasion ?? this.occasion,
      isFavorite: isFavorite ?? this.isFavorite,
      wornCount: wornCount ?? this.wornCount,
      lastWornAt: lastWornAt ?? this.lastWornAt,
      createdAt: createdAt ?? this.createdAt,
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
    if (topId.present) {
      map['top_id'] = Variable<String>(topId.value);
    }
    if (bottomId.present) {
      map['bottom_id'] = Variable<String>(bottomId.value);
    }
    if (occasion.present) {
      map['occasion'] = Variable<String>(occasion.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (wornCount.present) {
      map['worn_count'] = Variable<int>(wornCount.value);
    }
    if (lastWornAt.present) {
      map['last_worn_at'] = Variable<DateTime>(lastWornAt.value);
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
    return (StringBuffer('SavedOutfitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('topId: $topId, ')
          ..write('bottomId: $bottomId, ')
          ..write('occasion: $occasion, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('wornCount: $wornCount, ')
          ..write('lastWornAt: $lastWornAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannedOutfitsTable extends PlannedOutfits
    with TableInfo<$PlannedOutfitsTable, PlannedOutfit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannedOutfitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, dateKey, outfitId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planned_outfits';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannedOutfit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlannedOutfit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannedOutfit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlannedOutfitsTable createAlias(String alias) {
    return $PlannedOutfitsTable(attachedDatabase, alias);
  }
}

class PlannedOutfit extends DataClass implements Insertable<PlannedOutfit> {
  final String id;
  final String dateKey;
  final String outfitId;
  final DateTime createdAt;
  const PlannedOutfit({
    required this.id,
    required this.dateKey,
    required this.outfitId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['outfit_id'] = Variable<String>(outfitId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlannedOutfitsCompanion toCompanion(bool nullToAbsent) {
    return PlannedOutfitsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      outfitId: Value(outfitId),
      createdAt: Value(createdAt),
    );
  }

  factory PlannedOutfit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannedOutfit(
      id: serializer.fromJson<String>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      outfitId: serializer.fromJson<String>(json['outfitId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'outfitId': serializer.toJson<String>(outfitId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlannedOutfit copyWith({
    String? id,
    String? dateKey,
    String? outfitId,
    DateTime? createdAt,
  }) => PlannedOutfit(
    id: id ?? this.id,
    dateKey: dateKey ?? this.dateKey,
    outfitId: outfitId ?? this.outfitId,
    createdAt: createdAt ?? this.createdAt,
  );
  PlannedOutfit copyWithCompanion(PlannedOutfitsCompanion data) {
    return PlannedOutfit(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannedOutfit(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('outfitId: $outfitId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dateKey, outfitId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannedOutfit &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.outfitId == this.outfitId &&
          other.createdAt == this.createdAt);
}

class PlannedOutfitsCompanion extends UpdateCompanion<PlannedOutfit> {
  final Value<String> id;
  final Value<String> dateKey;
  final Value<String> outfitId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PlannedOutfitsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannedOutfitsCompanion.insert({
    required String id,
    required String dateKey,
    required String outfitId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dateKey = Value(dateKey),
       outfitId = Value(outfitId),
       createdAt = Value(createdAt);
  static Insertable<PlannedOutfit> custom({
    Expression<String>? id,
    Expression<String>? dateKey,
    Expression<String>? outfitId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (outfitId != null) 'outfit_id': outfitId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannedOutfitsCompanion copyWith({
    Value<String>? id,
    Value<String>? dateKey,
    Value<String>? outfitId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PlannedOutfitsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      outfitId: outfitId ?? this.outfitId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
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
    return (StringBuffer('PlannedOutfitsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('outfitId: $outfitId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ClothingItemsTable clothingItems = $ClothingItemsTable(this);
  late final $SavedOutfitsTable savedOutfits = $SavedOutfitsTable(this);
  late final $PlannedOutfitsTable plannedOutfits = $PlannedOutfitsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    clothingItems,
    savedOutfits,
    plannedOutfits,
  ];
}

typedef $$ClothingItemsTableCreateCompanionBuilder =
    ClothingItemsCompanion Function({
      required String id,
      required String imagePath,
      required String category,
      required String subtype,
      Value<String> colorTagsJson,
      Value<String> styleTagsJson,
      Value<String?> brand,
      Value<String?> notes,
      Value<bool> isFavorite,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ClothingItemsTableUpdateCompanionBuilder =
    ClothingItemsCompanion Function({
      Value<String> id,
      Value<String> imagePath,
      Value<String> category,
      Value<String> subtype,
      Value<String> colorTagsJson,
      Value<String> styleTagsJson,
      Value<String?> brand,
      Value<String?> notes,
      Value<bool> isFavorite,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ClothingItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ClothingItemsTable> {
  $$ClothingItemsTableFilterComposer({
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

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtype => $composableBuilder(
    column: $table.subtype,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorTagsJson => $composableBuilder(
    column: $table.colorTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get styleTagsJson => $composableBuilder(
    column: $table.styleTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClothingItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClothingItemsTable> {
  $$ClothingItemsTableOrderingComposer({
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

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtype => $composableBuilder(
    column: $table.subtype,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorTagsJson => $composableBuilder(
    column: $table.colorTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get styleTagsJson => $composableBuilder(
    column: $table.styleTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClothingItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClothingItemsTable> {
  $$ClothingItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subtype =>
      $composableBuilder(column: $table.subtype, builder: (column) => column);

  GeneratedColumn<String> get colorTagsJson => $composableBuilder(
    column: $table.colorTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get styleTagsJson => $composableBuilder(
    column: $table.styleTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ClothingItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClothingItemsTable,
          ClothingItem,
          $$ClothingItemsTableFilterComposer,
          $$ClothingItemsTableOrderingComposer,
          $$ClothingItemsTableAnnotationComposer,
          $$ClothingItemsTableCreateCompanionBuilder,
          $$ClothingItemsTableUpdateCompanionBuilder,
          (
            ClothingItem,
            BaseReferences<_$AppDatabase, $ClothingItemsTable, ClothingItem>,
          ),
          ClothingItem,
          PrefetchHooks Function()
        > {
  $$ClothingItemsTableTableManager(_$AppDatabase db, $ClothingItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClothingItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClothingItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClothingItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> subtype = const Value.absent(),
                Value<String> colorTagsJson = const Value.absent(),
                Value<String> styleTagsJson = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClothingItemsCompanion(
                id: id,
                imagePath: imagePath,
                category: category,
                subtype: subtype,
                colorTagsJson: colorTagsJson,
                styleTagsJson: styleTagsJson,
                brand: brand,
                notes: notes,
                isFavorite: isFavorite,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String imagePath,
                required String category,
                required String subtype,
                Value<String> colorTagsJson = const Value.absent(),
                Value<String> styleTagsJson = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ClothingItemsCompanion.insert(
                id: id,
                imagePath: imagePath,
                category: category,
                subtype: subtype,
                colorTagsJson: colorTagsJson,
                styleTagsJson: styleTagsJson,
                brand: brand,
                notes: notes,
                isFavorite: isFavorite,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClothingItemsTable, ClothingItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClothingItemsTable,
                    ClothingItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClothingItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClothingItemsTable,
      ClothingItem,
      $$ClothingItemsTableFilterComposer,
      $$ClothingItemsTableOrderingComposer,
      $$ClothingItemsTableAnnotationComposer,
      $$ClothingItemsTableCreateCompanionBuilder,
      $$ClothingItemsTableUpdateCompanionBuilder,
      (
        ClothingItem,
        BaseReferences<_$AppDatabase, $ClothingItemsTable, ClothingItem>,
      ),
      ClothingItem,
      PrefetchHooks Function()
    >;
typedef $$SavedOutfitsTableCreateCompanionBuilder =
    SavedOutfitsCompanion Function({
      required String id,
      required String name,
      required String topId,
      required String bottomId,
      required String occasion,
      Value<bool> isFavorite,
      Value<int> wornCount,
      Value<DateTime?> lastWornAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SavedOutfitsTableUpdateCompanionBuilder =
    SavedOutfitsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> topId,
      Value<String> bottomId,
      Value<String> occasion,
      Value<bool> isFavorite,
      Value<int> wornCount,
      Value<DateTime?> lastWornAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SavedOutfitsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedOutfitsTable> {
  $$SavedOutfitsTableFilterComposer({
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

  ColumnFilters<String> get topId => $composableBuilder(
    column: $table.topId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bottomId => $composableBuilder(
    column: $table.bottomId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wornCount => $composableBuilder(
    column: $table.wornCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWornAt => $composableBuilder(
    column: $table.lastWornAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedOutfitsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedOutfitsTable> {
  $$SavedOutfitsTableOrderingComposer({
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

  ColumnOrderings<String> get topId => $composableBuilder(
    column: $table.topId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bottomId => $composableBuilder(
    column: $table.bottomId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wornCount => $composableBuilder(
    column: $table.wornCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWornAt => $composableBuilder(
    column: $table.lastWornAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedOutfitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedOutfitsTable> {
  $$SavedOutfitsTableAnnotationComposer({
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

  GeneratedColumn<String> get topId =>
      $composableBuilder(column: $table.topId, builder: (column) => column);

  GeneratedColumn<String> get bottomId =>
      $composableBuilder(column: $table.bottomId, builder: (column) => column);

  GeneratedColumn<String> get occasion =>
      $composableBuilder(column: $table.occasion, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wornCount =>
      $composableBuilder(column: $table.wornCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastWornAt => $composableBuilder(
    column: $table.lastWornAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedOutfitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedOutfitsTable,
          SavedOutfit,
          $$SavedOutfitsTableFilterComposer,
          $$SavedOutfitsTableOrderingComposer,
          $$SavedOutfitsTableAnnotationComposer,
          $$SavedOutfitsTableCreateCompanionBuilder,
          $$SavedOutfitsTableUpdateCompanionBuilder,
          (
            SavedOutfit,
            BaseReferences<_$AppDatabase, $SavedOutfitsTable, SavedOutfit>,
          ),
          SavedOutfit,
          PrefetchHooks Function()
        > {
  $$SavedOutfitsTableTableManager(_$AppDatabase db, $SavedOutfitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedOutfitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedOutfitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedOutfitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> topId = const Value.absent(),
                Value<String> bottomId = const Value.absent(),
                Value<String> occasion = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> wornCount = const Value.absent(),
                Value<DateTime?> lastWornAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedOutfitsCompanion(
                id: id,
                name: name,
                topId: topId,
                bottomId: bottomId,
                occasion: occasion,
                isFavorite: isFavorite,
                wornCount: wornCount,
                lastWornAt: lastWornAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String topId,
                required String bottomId,
                required String occasion,
                Value<bool> isFavorite = const Value.absent(),
                Value<int> wornCount = const Value.absent(),
                Value<DateTime?> lastWornAt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedOutfitsCompanion.insert(
                id: id,
                name: name,
                topId: topId,
                bottomId: bottomId,
                occasion: occasion,
                isFavorite: isFavorite,
                wornCount: wornCount,
                lastWornAt: lastWornAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedOutfitsTable, SavedOutfit>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedOutfitsTable,
                    SavedOutfit
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedOutfitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedOutfitsTable,
      SavedOutfit,
      $$SavedOutfitsTableFilterComposer,
      $$SavedOutfitsTableOrderingComposer,
      $$SavedOutfitsTableAnnotationComposer,
      $$SavedOutfitsTableCreateCompanionBuilder,
      $$SavedOutfitsTableUpdateCompanionBuilder,
      (
        SavedOutfit,
        BaseReferences<_$AppDatabase, $SavedOutfitsTable, SavedOutfit>,
      ),
      SavedOutfit,
      PrefetchHooks Function()
    >;
typedef $$PlannedOutfitsTableCreateCompanionBuilder =
    PlannedOutfitsCompanion Function({
      required String id,
      required String dateKey,
      required String outfitId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PlannedOutfitsTableUpdateCompanionBuilder =
    PlannedOutfitsCompanion Function({
      Value<String> id,
      Value<String> dateKey,
      Value<String> outfitId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PlannedOutfitsTableFilterComposer
    extends Composer<_$AppDatabase, $PlannedOutfitsTable> {
  $$PlannedOutfitsTableFilterComposer({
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

  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outfitId => $composableBuilder(
    column: $table.outfitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannedOutfitsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannedOutfitsTable> {
  $$PlannedOutfitsTableOrderingComposer({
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

  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outfitId => $composableBuilder(
    column: $table.outfitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannedOutfitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannedOutfitsTable> {
  $$PlannedOutfitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get outfitId =>
      $composableBuilder(column: $table.outfitId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlannedOutfitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannedOutfitsTable,
          PlannedOutfit,
          $$PlannedOutfitsTableFilterComposer,
          $$PlannedOutfitsTableOrderingComposer,
          $$PlannedOutfitsTableAnnotationComposer,
          $$PlannedOutfitsTableCreateCompanionBuilder,
          $$PlannedOutfitsTableUpdateCompanionBuilder,
          (
            PlannedOutfit,
            BaseReferences<_$AppDatabase, $PlannedOutfitsTable, PlannedOutfit>,
          ),
          PlannedOutfit,
          PrefetchHooks Function()
        > {
  $$PlannedOutfitsTableTableManager(
    _$AppDatabase db,
    $PlannedOutfitsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannedOutfitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannedOutfitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannedOutfitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> dateKey = const Value.absent(),
                Value<String> outfitId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedOutfitsCompanion(
                id: id,
                dateKey: dateKey,
                outfitId: outfitId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String dateKey,
                required String outfitId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PlannedOutfitsCompanion.insert(
                id: id,
                dateKey: dateKey,
                outfitId: outfitId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannedOutfitsTable, PlannedOutfit>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlannedOutfitsTable,
                    PlannedOutfit
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannedOutfitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannedOutfitsTable,
      PlannedOutfit,
      $$PlannedOutfitsTableFilterComposer,
      $$PlannedOutfitsTableOrderingComposer,
      $$PlannedOutfitsTableAnnotationComposer,
      $$PlannedOutfitsTableCreateCompanionBuilder,
      $$PlannedOutfitsTableUpdateCompanionBuilder,
      (
        PlannedOutfit,
        BaseReferences<_$AppDatabase, $PlannedOutfitsTable, PlannedOutfit>,
      ),
      PlannedOutfit,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ClothingItemsTableTableManager get clothingItems =>
      $$ClothingItemsTableTableManager(_db, _db.clothingItems);
  $$SavedOutfitsTableTableManager get savedOutfits =>
      $$SavedOutfitsTableTableManager(_db, _db.savedOutfits);
  $$PlannedOutfitsTableTableManager get plannedOutfits =>
      $$PlannedOutfitsTableTableManager(_db, _db.plannedOutfits);
}
