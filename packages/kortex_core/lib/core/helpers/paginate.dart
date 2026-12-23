import 'dart:convert';

/// Paginação agnóstica de backend.
///
/// [skip]/[take] suportam paginação por offset. [cursor] carrega um token
/// opaco para paginação por cursor (ex.: `startAfter` no Firestore); o tipo
/// concreto é interpretado pelo adapter.
class Paginate {
  final int? take;
  final int? skip;

  /// Cursor opaco interpretado pelo adapter (agnóstico de backend).
  final Object? cursor;

  const Paginate({this.take = 15, this.skip = 0, this.cursor});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Paginate &&
        other.skip == skip &&
        other.take == take &&
        other.cursor == cursor;
  }

  @override
  int get hashCode => Object.hash(skip, take, cursor);

  Map<String, dynamic> toMap() {
    return {
      'take': take?.toString(),
      'skip': skip?.toString(),
      if (cursor != null) 'cursor': cursor,
    };
  }

  factory Paginate.fromMap(Map<String, dynamic> map) {
    return Paginate(
      take: _toInt(map['take']),
      skip: _toInt(map['skip']),
      cursor: map['cursor'],
    );
  }

  static int? _toInt(dynamic value) {
    return value is int ? value : int.tryParse(value?.toString() ?? '');
  }

  String toJson() => json.encode(toMap());

  factory Paginate.fromJson(String source) =>
      Paginate.fromMap(json.decode(source));
}
