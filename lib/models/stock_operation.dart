/// What happens to the stock: it comes in (receive) or goes out (ship).
enum StockOperation {
  receive(label: 'Приход', action: 'Принять', done: 'Принято'),
  ship(label: 'Расход', action: 'Списать', done: 'Списано');

  const StockOperation({
    required this.label,
    required this.action,
    required this.done,
  });

  /// Name on the switch: "Приход".
  final String label;

  /// Text of the confirm button: "Принять".
  final String action;

  /// Start of the success message: "Принято 5 шт.".
  final String done;
}
