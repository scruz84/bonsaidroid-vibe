/// A plant (bonsai or garden plant) registered by the user.
class Plant {
  final int id;
  final String name;
  final String type;
  final String location;
  final String emoji;
  final int addedDate;
  final int acquiredDate;
  final String? profileImageUri;
  final String notes;
  final String style;
  final double? price;
  final String purchaseLocation;
  /// Per-plant opt-out for local care reminders (see
  /// `ReminderCalculator`/`ReminderService`) — reminders still need the
  /// app-wide Settings toggle on too; this only lets a plant be excluded
  /// from an otherwise-enabled schedule. Defaults to `true` so existing
  /// plants (saved before this field existed) keep getting reminders once
  /// the user turns the feature on, rather than silently opting out.
  final bool remindersEnabled;

  Plant({
    this.id = 0,
    required this.name,
    this.type = '',
    this.location = '',
    this.emoji = '🪴',
    int? addedDate,
    int? acquiredDate,
    this.profileImageUri,
    this.notes = '',
    this.style = '',
    this.price,
    this.purchaseLocation = '',
    this.remindersEnabled = true,
  })  : addedDate = addedDate ?? DateTime.now().millisecondsSinceEpoch,
        acquiredDate = acquiredDate ?? DateTime.now().millisecondsSinceEpoch;

  Plant copyWith({
    int? id,
    String? name,
    String? type,
    String? location,
    String? emoji,
    int? addedDate,
    int? acquiredDate,
    String? profileImageUri,
    String? notes,
    String? style,
    double? price,
    String? purchaseLocation,
    bool? remindersEnabled,
  }) {
    return Plant(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      location: location ?? this.location,
      emoji: emoji ?? this.emoji,
      addedDate: addedDate ?? this.addedDate,
      acquiredDate: acquiredDate ?? this.acquiredDate,
      profileImageUri: profileImageUri ?? this.profileImageUri,
      notes: notes ?? this.notes,
      style: style ?? this.style,
      price: price ?? this.price,
      purchaseLocation: purchaseLocation ?? this.purchaseLocation,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  /// Omits `id` entirely when it's the not-yet-persisted sentinel (`0`, the
  /// default constructor value) so `INSERT` leaves the column NULL and
  /// SQLite actually autoincrements it — an explicit literal `0` is a real
  /// value to SQLite, not "please assign one", and collides on every insert
  /// after the first. Never omitted for a real (already-inserted, always
  /// >0 — AUTOINCREMENT never assigns 0) row, so `UPDATE ... WHERE id = ?`
  /// call sites are unaffected.
  Map<String, Object?> toMap() {
    return {
      if (id != 0) 'id': id,
      'name': name,
      'type': type,
      'location': location,
      'emoji': emoji,
      'addedDate': addedDate,
      'acquiredDate': acquiredDate,
      'profileImageUri': profileImageUri,
      'notes': notes,
      'style': style,
      'price': price,
      'purchaseLocation': purchaseLocation,
      'remindersEnabled': remindersEnabled ? 1 : 0,
    };
  }

  factory Plant.fromMap(Map<String, Object?> map) {
    return Plant(
      id: map['id'] as int? ?? 0,
      name: (map['name'] as String? ?? ''),
      type: map['type'] as String? ?? '',
      location: map['location'] as String? ?? '',
      emoji: map['emoji'] as String? ?? '🪴',
      addedDate: map['addedDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      acquiredDate: map['acquiredDate'] as int? ?? map['addedDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      profileImageUri: map['profileImageUri'] as String?,
      notes: map['notes'] as String? ?? '',
      style: map['style'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble(),
      purchaseLocation: map['purchaseLocation'] as String? ?? '',
      remindersEnabled: (map['remindersEnabled'] as int? ?? 1) != 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'location': location,
      'emoji': emoji,
      'addedDate': addedDate,
      'acquiredDate': acquiredDate,
      if (profileImageUri != null) 'profileImageUri': profileImageUri,
      'notes': notes,
      'style': style,
      if (price != null) 'price': price,
      'purchaseLocation': purchaseLocation,
      'remindersEnabled': remindersEnabled,
    };
  }

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      location: json['location'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🪴',
      addedDate: json['addedDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      acquiredDate: json['acquiredDate'] as int? ?? json['addedDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      profileImageUri: json['profileImageUri'] as String?,
      notes: json['notes'] as String? ?? '',
      style: json['style'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble(),
      purchaseLocation: json['purchaseLocation'] as String? ?? '',
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
    );
  }
}

/// A maintenance job / work log registered against one (or more) plants.
/// The [taskType] stores the display-name-with-emoji, e.g. "Riego 💧".
class PlantWorkLog {
  final int id;
  final int plantId;
  final String plantName;
  final String taskType;
  final int workDate;
  final String notes;
  final int rating; // 1-5 health level

  PlantWorkLog({
    this.id = 0,
    required this.plantId,
    required this.plantName,
    required this.taskType,
    int? workDate,
    this.notes = '',
    this.rating = 5,
  }) : workDate = workDate ?? DateTime.now().millisecondsSinceEpoch;

  PlantWorkLog copyWith({
    int? id,
    int? plantId,
    String? plantName,
    String? taskType,
    int? workDate,
    String? notes,
    int? rating,
  }) {
    return PlantWorkLog(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      plantName: plantName ?? this.plantName,
      taskType: taskType ?? this.taskType,
      workDate: workDate ?? this.workDate,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
    );
  }

  /// See [Plant.toMap] — omits `id` when it's the not-yet-persisted `0`
  /// sentinel so SQLite actually autoincrements a fresh one.
  Map<String, Object?> toMap() {
    return {
      if (id != 0) 'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'taskType': taskType,
      'workDate': workDate,
      'notes': notes,
      'rating': rating,
    };
  }

  factory PlantWorkLog.fromMap(Map<String, Object?> map) {
    return PlantWorkLog(
      id: map['id'] as int? ?? 0,
      plantId: map['plantId'] as int? ?? 0,
      plantName: map['plantName'] as String? ?? '',
      taskType: map['taskType'] as String? ?? '',
      workDate: map['workDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      notes: map['notes'] as String? ?? '',
      rating: map['rating'] as int? ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'plantName': plantName,
      'taskType': taskType,
      'workDate': workDate,
      'notes': notes,
      'rating': rating,
    };
  }

  factory PlantWorkLog.fromJson(Map<String, dynamic> json) {
    return PlantWorkLog(
      id: json['id'] as int? ?? 0,
      plantId: json['plantId'] as int? ?? 0,
      plantName: json['plantName'] as String? ?? '',
      taskType: json['taskType'] as String? ?? '',
      workDate: json['workDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      notes: json['notes'] as String? ?? '',
      rating: json['rating'] as int? ?? 5,
    );
  }
}

/// An evolution photo registered against a plant.
class PlantPhoto {
  final int id;
  final int plantId;
  final String imageUri;
  final String notes;
  final int addedDate;

  PlantPhoto({
    this.id = 0,
    required this.plantId,
    required this.imageUri,
    this.notes = '',
    int? addedDate,
  }) : addedDate = addedDate ?? DateTime.now().millisecondsSinceEpoch;

  PlantPhoto copyWith({
    int? id,
    int? plantId,
    String? imageUri,
    String? notes,
    int? addedDate,
  }) {
    return PlantPhoto(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      imageUri: imageUri ?? this.imageUri,
      notes: notes ?? this.notes,
      addedDate: addedDate ?? this.addedDate,
    );
  }

  /// See [Plant.toMap] — omits `id` when it's the not-yet-persisted `0`
  /// sentinel so SQLite actually autoincrements a fresh one.
  Map<String, Object?> toMap() {
    return {
      if (id != 0) 'id': id,
      'plantId': plantId,
      'imageUri': imageUri,
      'notes': notes,
      'addedDate': addedDate,
    };
  }

  factory PlantPhoto.fromMap(Map<String, Object?> map) {
    return PlantPhoto(
      id: map['id'] as int? ?? 0,
      plantId: map['plantId'] as int? ?? 0,
      imageUri: map['imageUri'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      addedDate: map['addedDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plantId': plantId,
      'imageUri': imageUri,
      'notes': notes,
      'addedDate': addedDate,
    };
  }

  factory PlantPhoto.fromJson(Map<String, dynamic> json) {
    return PlantPhoto(
      id: json['id'] as int? ?? 0,
      plantId: json['plantId'] as int? ?? 0,
      imageUri: json['imageUri'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      addedDate: json['addedDate'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}