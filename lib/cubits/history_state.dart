class HistoryState {
  const HistoryState({this.rows = const [], this.loading = false, this.error});
  final List<Map<String, Object?>> rows;
  final bool loading;
  final String? error;
}
