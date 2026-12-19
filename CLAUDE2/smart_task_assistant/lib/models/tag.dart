const Object _sentinel = Object();

/// 标签模型
class Tag {
  /// 解析任务时只引用已有标签，未知名称需用户手动创建。
  static List<Tag> matchExisting(Iterable<String> names, Iterable<Tag> tags) {
    final byName = <String, Tag>{};
    for (final tag in [...getDefaultTags(), ...tags]) {
      byName.putIfAbsent(tag.name.trim().toLowerCase(), () => tag);
    }
    return names
        .map((name) => name.trim().toLowerCase())
        .where((name) => name.isNotEmpty)
        .toSet()
        .map((name) => byName[name])
        .whereType<Tag>()
        .toList();
  }

  final String id;
  String name;
  String color;  // 十六进制颜色值
  String? icon;  // 图标名称
  int sortOrder;
  bool isDefault;  // 是否为默认标签
  DateTime createdAt;

  Tag({
    required this.id,
    required this.name,
    this.color = '#6366f1',
    this.icon,
    this.sortOrder = 0,
    this.isDefault = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 从 JSON 创建
  factory Tag.fromJson(Map<String, dynamic> json) {
    // 验证必需字段
    final id = json['id'];
    final name = json['name'];
    final createdAtStr = json['created_at'];

    if (id == null || name == null || createdAtStr == null) {
      throw FormatException(
        'Invalid tag JSON: missing required fields. '
        'Required: id, name, created_at. '
        'Got: ${json.keys.join(", ")}'
      );
    }

    try {
      // 处理 is_default 字段，支持 int (0/1) 和 bool 类型
      final isDefaultVal = json['is_default'];
      bool isDefault = false;
      if (isDefaultVal != null) {
        if (isDefaultVal is int) {
          isDefault = isDefaultVal == 1;
        } else if (isDefaultVal is bool) {
          isDefault = isDefaultVal;
        }
      }

      return Tag(
        id: id as String,
        name: name as String,
        color: json['color'] as String? ?? '#6366f1',
        icon: json['icon'] as String?,
        sortOrder: json['sort_order'] as int? ?? 0,
        isDefault: isDefault,
        createdAt: DateTime.parse(createdAtStr as String),
      );
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('Failed to parse tag JSON: $e');
    }
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'icon': icon,
      'sort_order': sortOrder,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// 复制并修改
  Tag copyWith({
    String? id,
    String? name,
    String? color,
    Object? icon = _sentinel,
    int? sortOrder,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Tag(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: identical(icon, _sentinel) ? this.icon : icon as String?,
      sortOrder: sortOrder ?? this.sortOrder,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// 默认标签列表
  static List<Tag> getDefaultTags() {
    return [
      Tag(
        id: 'default_work',
        name: '工作',
        color: '#3B82F6',
        sortOrder: 0,
        isDefault: true,
      ),
      Tag(
        id: 'default_personal',
        name: '个人',
        color: '#10B981',
        sortOrder: 1,
        isDefault: true,
      ),
      Tag(
        id: 'default_urgent',
        name: '紧急',
        color: '#EF4444',
        sortOrder: 2,
        isDefault: true,
      ),
      Tag(
        id: 'default_study',
        name: '学习',
        color: '#8B5CF6',
        sortOrder: 3,
        isDefault: true,
      ),
    ];
  }
}
