import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';
import '../widgets/task_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- State Variables ---
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // --- Data Source ---
  List<Task> allTasks = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadTasks();
  }

  // --- Storage Logic ---

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('tasks_data');

    if (tasksString != null) {
      final List<dynamic> decodedList = jsonDecode(tasksString);
      setState(() {
        allTasks = decodedList.map((item) => Task.fromJson(item)).toList();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(allTasks.map((e) => e.toJson()).toList());
    await prefs.setString('tasks_data', encodedList);
  }

  // --- App Logic ---

  List<Task> _getTasksForDay(DateTime day) {
    return allTasks.where((task) {
      return isSameDay(task.date, day);
    }).toList();
  }

  void _addTask(String title) {
    if (title.isNotEmpty) {
      setState(() {
        allTasks.add(Task(
          name: title, 
          date: _selectedDay ?? DateTime.now(), 
        ));
      });
      _saveTasks();
      Navigator.of(context).pop();
    }
  }

  void _deleteTask(Task task) {
    setState(() {
      allTasks.remove(task);
    });
    _saveTasks();
  }

  void _toggleTask(Task task) {
    setState(() {
      task.toggleDone();
    });
    _saveTasks();
  }

  void _showAddDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Tugas Baru'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Apa kegiatanmu?"),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('Batal')
          ),
          ElevatedButton(
            onPressed: () => _addTask(controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // --- UI Build ---
  @override
  Widget build(BuildContext context) {
    final currentTasks = _getTasksForDay(_selectedDay!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Calendar Tasks'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Widget Kalender
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            
            // Format Logic
            calendarFormat: _calendarFormat,
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            
            // Selection Logic
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            
            // Styling
            headerStyle: const HeaderStyle(
              titleCentered: true,
              formatButtonVisible: true,
              formatButtonShowsNext: false,
            ),
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
              selectedDecoration: BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle),
            ),
          ),
          
          const Divider(height: 20, thickness: 1),
          
          // Task List View
          Expanded(
            child: currentTasks.isEmpty
                ? Center(child: Text("Tidak ada tugas.", style: TextStyle(color: Colors.grey.shade500)))
                : ListView.builder(
                    itemCount: currentTasks.length,
                    itemBuilder: (context, index) {
                      final task = currentTasks[index];
                      return TaskTile(
                        task: task,
                        onCheckboxChanged: () => _toggleTask(task),
                        onDelete: () => _deleteTask(task),
                      );
                    },
                  ),
          ),
        ],
      ),
      
      // Tombol Tambah
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}