import 'dart:convert';

class XrayResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final Map<String, dynamic> raw;

  XrayResponse({
    required this.success,
    this.data,
    this.error,
    required this.raw,
  });

  static XrayResponse<T> fromJson<T>(
    String? jsonString,
    T Function(dynamic json)? fromData,
  ) {
    if (jsonString == null || jsonString.isEmpty) {
      return XrayResponse<T>(
        success: false,
        data: null,
        error: "Empty or null response",
        raw: const {},
      );
    }

    late final Map<String, dynamic> map;

    try {
      map = jsonDecode(jsonString);
    } catch (e) {
      return XrayResponse<T>(
        success: false,
        data: null,
        error: "Invalid JSON: $e",
        raw: {"raw": jsonString},
      );
    }

    final success = map['success'] == true;
    final error = map['error']?.toString();

    final rawData = map['data'];

    T? parsedData;
    if (fromData != null && rawData != null) {
      try {
        parsedData = fromData(rawData);
      } catch (e) {
        return XrayResponse<T>(
          success: false,
          data: null,
          error: "Data parsing error: $e",
          raw: map,
        );
      }
    } else {
      parsedData = rawData as T?;
    }

    return XrayResponse<T>(
      success: success,
      data: parsedData,
      error: error,
      raw: map,
    );
  }

  static XrayResponse<void> fromJsonVoid(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) {
      return XrayResponse<void>(
        success: false,
        data: null,
        error: "Empty or null response",
        raw: const {},
      );
    }

    final map = jsonDecode(jsonString);

    return XrayResponse<void>(
      success: map['success'] == true,
      data: null,
      error: map['error']?.toString(),
      raw: map,
    );
  }
}