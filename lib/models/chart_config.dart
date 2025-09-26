class ChartConfig {
  final String id;
  final String type;
  final String title;
  final String? xField;
  final String? yField;
  final double height;
  final Map<String, dynamic>? filters;

  ChartConfig({
    required this.id,
    required this.type,
    required this.title,
    this.xField,
    this.yField,
    this.height = 300.0,
    this.filters,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'xField': xField,
      'yField': yField,
      'height': height,
      'filters': filters,
    };
  }

  factory ChartConfig.fromJson(Map<String, dynamic> json) {
    final config = json['config'] as Map<String, dynamic>? ?? {};
    return ChartConfig(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      title: config['title'] ?? '',
      xField: config['xField'],
      yField: config['yField'],
      height: (config['height'] ?? 300.0).toDouble(),
      filters: config['filters'],
    );
  }

  ChartConfig copyWith({
    String? id,
    String? type,
    String? title,
    String? xField,
    String? yField,
    double? height,
    Map<String, dynamic>? filters,
  }) {
    return ChartConfig(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      xField: xField ?? this.xField,
      yField: yField ?? this.yField,
      height: height ?? this.height,
      filters: filters ?? this.filters,
    );
  }
}

class AvailableColumn {
  final String name;
  final String type;
  final String description;

  AvailableColumn({
    required this.name,
    required this.type,
    required this.description,
  });

  factory AvailableColumn.fromJson(Map<String, dynamic> json) {
    return AvailableColumn(
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
