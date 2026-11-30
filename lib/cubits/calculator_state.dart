class CalcState {
  const CalcState({this.result, this.error, this.busy = false});
  final Map<String, Object?>? result;
  final String? error;
  final bool busy;
}
