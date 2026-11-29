/// Decoders for the backend's `{data, message}` envelope.
typedef JsonMap = Map<String, dynamic>;

JsonMap asJsonMap(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : <String, dynamic>{};

Object? envelopeData(Object? body) => body is Map ? body['data'] : null;

String? envelopeMessage(Object? body) {
  final message = body is Map ? body['message'] : null;
  return message is String && message.trim().isNotEmpty ? message : null;
}

T decodeObject<T>(Object? body, T Function(JsonMap json) fromJson) =>
    fromJson(asJsonMap(envelopeData(body)));

List<T> decodeList<T>(Object? body, T Function(JsonMap json) fromJson) {
  final data = envelopeData(body);
  if (data is! List) return const [];
  return data.map((item) => fromJson(asJsonMap(item))).toList(growable: false);
}

/// For calls whose useful answer is only that they succeeded.
String? decodeAck(Object? body) => envelopeMessage(body);
