import 'dart:async';
import 'package:flutter/material.dart';
import 'package:personal_task/models/task_model.dart';
import 'package:personal_task/services/local_db.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _task = [];
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final db = TaskDatabase.instance;
    final allTasks = await db.readAllTask();
    setState(() {
      _task = allTasks;
    });
  }

  Future<void> _addTask(String title) async {
    final db = TaskDatabase.instance;
    final newTask = Task(title: title, isDone: false);
    await db.create(newTask);
    _loadTasks();
  }

  Future<void> _deleteTask(int id) async {
    final db  = TaskDatabase.instance;
    await db.delete(id);
    _loadTasks();
  }

  Future<void> _toggleDone(Task task) async {
    final db = TaskDatabase.instance;
    final updatedTask = task.copy(isDone: !task.isDone);
    await db.update(updatedTask);
    _loadTasks();
  }

  Future<void> _editTask(Task task) async {
    final controller = TextEditingController(text: task.title);
    final newTitle = await showDialog<String>(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text("Edit Task"),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: "Task Name"
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
              TextButton(onPressed: () => Navigator.pop(context, controller.text), child: Text("Save")),
            ],
          );
        }
    );
    if (newTitle != null && newTitle.isNotEmpty) {
      final db = TaskDatabase.instance;
      final updated = task.copy(title: newTitle);
      await db.update(updated);
      _loadTasks();
    }
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
          backgroundColor: Color(0xFFD9D9D9),
          title: Text("Personal Task"),
        centerTitle: true,
      ),
      body: Column(
        // crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 56,),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                  onPressed: () async {
                    final title = await _showAddDialog();
                    if (title != null && title.isNotEmpty){
                      _addTask(title);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff81DC73),
                    minimumSize: Size(300, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)
                    )
                  ),
                  child: Text("Add Task")),
            ],
          ),
          SizedBox(height: 20,),
          Expanded(
              child: ListView.builder(
                  itemCount: _task.length,
                  itemBuilder: (context, index){
                    final task = _task[index];
                    return ListTile(
                      leading: Checkbox(
                          value: task.isDone,
                          onChanged: (value)=>_toggleDone(task)),
                      title: Text(task.title,
                      style: TextStyle(
                        decoration: task.isDone ? TextDecoration.lineThrough : TextDecoration.none
                      ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              onPressed: ()=> _editTask(task), icon: Icon(Icons.edit)),
                          IconButton(
                              onPressed: ()=> _deleteTask(task.id!), icon: Icon(Icons.delete))
                        ],
                      ),
                    );
                  }
              )
          ),
        ],
      ),
    );
  }
  Future<String?> _showAddDialog() async {
    final controller = TextEditingController();
    return showDialog(
        context: context,
        builder: (context){
          return AlertDialog(
            title: Text("Add Task"),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(labelText: "Task Name"),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancel")),
              TextButton(
                  onPressed: () => Navigator.pop(context, controller.text),
                  child: Text("Add"))
            ],
          );
        }
        );
  }
}
