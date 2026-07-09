/// Laravel/MySQL decimal columns can arrive as a JSON number or a numeric
/// string depending on cast — always coerce through here rather than a bare
/// `as double`, which throws on the string form.
double toDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}
