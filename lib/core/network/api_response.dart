class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final T? data;
  final String message;

  const ApiResponse({
    required this.success,
    required this.statusCode,
    this.data,
    required this.message,
  });

  ApiResponse<T> copyWith({
    bool? success,
    int? statusCode,
    T? data,
    String? message,
  }) {
    return ApiResponse<T>(
      success: success ?? this.success,
      statusCode: statusCode ?? this.statusCode,
      data: data ?? this.data,
      message: message ?? this.message,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApiResponse<T> &&
          runtimeType == other.runtimeType &&
          success == other.success &&
          statusCode == other.statusCode &&
          data == other.data &&
          message == other.message;

  @override
  int get hashCode =>
      success.hashCode ^ statusCode.hashCode ^ data.hashCode ^ message.hashCode;

  @override
  String toString() =>
      'ApiResponse<$T>(success: $success, statusCode: $statusCode, '
      'message: $message, data: $data)';
}
