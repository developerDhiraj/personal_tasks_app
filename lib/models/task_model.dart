

class TaskFields {
  static const String tableName = "task";
  static const String id = "id";
  static const String title = "title";
  static const String isDone = "isDone";
  static final List<String> values = [id,title,isDone];
}

class Task {
  final int? id;
  final String title;
  final bool isDone;
  Task ({
    this.id,
    required this.title,
    required this.isDone
});
  Task copy({
    int? id,
    String? title,
    bool? isDone
})
  {
    return Task(
        id: id ?? this.id,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone
       );
  }
  static Task fromJson(Map<String, Object?>json){
    return Task(
        id: json[TaskFields.id] as int?,
        title: json[TaskFields.title] as String,
        isDone: (json[TaskFields.isDone] as int) == 1
    );
  }
  Map<String, Object?> toJson(){
    return {
      TaskFields.id: id,
      TaskFields.title: title,
      TaskFields.isDone: isDone ? 1 : 0
    };
  }
}