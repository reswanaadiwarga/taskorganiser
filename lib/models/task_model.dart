class Task {
  String name;
  bool isDone;
  DateTime date;

  Task({
    required this.name,
    this.isDone = false,
    required this.date,
  });

  void toggleDone() {
    isDone = !isDone;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isDone': isDone,
      'date': date.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      name: json['name'],
      isDone: json['isDone'],
      date: DateTime.parse(json['date']),
    );
  }
}