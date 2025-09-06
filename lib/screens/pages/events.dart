import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<String, List<String>> events = {}; // { "2025-09-05": ["Meeting"] }

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  /// Load events from SharedPreferences
  Future<void> _loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("events");
    if (data != null) {
      final decoded = jsonDecode(data) as Map<String, dynamic>;
      setState(() {
        events = decoded.map(
          (key, value) => MapEntry(key, List<String>.from(value)),
        );
      });
    }
  }

  /// Save events to SharedPreferences
  Future<void> _saveEvents() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("events", jsonEncode(events));
  }

  /// Add event
  void _addEvent(String eventTitle) {
    if (_selectedDay == null) return;
    final dateKey = DateFormat("yyyy-MM-dd").format(_selectedDay!);

    setState(() {
      events.putIfAbsent(dateKey, () => []);
      events[dateKey]!.add(eventTitle);
    });

    _saveEvents(); // Save after update
  }

  /// Delete event
  void _deleteEvent(String eventTitle) {
    if (_selectedDay == null) return;
    final dateKey = DateFormat("yyyy-MM-dd").format(_selectedDay!);

    setState(() {
      events[dateKey]?.remove(eventTitle);
      if (events[dateKey]?.isEmpty ?? true) {
        events.remove(dateKey);
      }
    });

    _saveEvents(); // Save after update
  }

  /// Show dialog for adding event
  void _showAddEventDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog( backgroundColor: Colors.grey.shade200,
        title: const Text("Add Event"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: "Enter event title",
            border: UnderlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)),borderSide: BorderSide.none)
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _addEvent(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text(
              "Save",
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('dd, MMMM yyyy').format(DateTime.now());

    final selectedEvents = _selectedDay == null
        ? []
        : events[DateFormat("yyyy-MM-dd").format(_selectedDay!)] ?? [];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey.shade100,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w200,
                color: Colors.grey,
              ),
            ),
            const Text(
              "Events",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              CupertinoIcons.ellipsis_vertical_circle,
              color: Colors.blue,
            ),
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          // Month and Year Selector
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.grey[200],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DropdownButton<int>(
                  dropdownColor: Colors.grey.shade200,
                  value: _focusedDay.month,
                  items: List.generate(12, (index) => index + 1)
                      .map(
                        (month) => DropdownMenuItem(
                          value: month,
                          child: Text('$month'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _focusedDay = DateTime(_focusedDay.year, value!, 1);
                    });
                  },
                ),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  dropdownColor: Colors.grey.shade200,
                  value: _focusedDay.year,
                  items:
                      List.generate(
                            10,
                            (index) => DateTime.now().year + index - 5,
                          )
                          .map(
                            (year) => DropdownMenuItem(
                              value: year,
                              child: Text('$year'),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      _focusedDay = DateTime(value!, _focusedDay.month, 1);
                    });
                  },
                ),
              ],
            ),
          ),
          // Calendar
          TableCalendar(
            firstDay: DateTime.utc(1990, 1, 1),
            lastDay: DateTime.utc(2050, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.blue[200],
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              defaultDecoration: const BoxDecoration(shape: BoxShape.circle),
              outsideDaysVisible: false,
            ),
            headerVisible: false,
          ),
          // Event Section
          Expanded(
            child: ListView(
              children: [
                if (_selectedDay != null)
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Text(
                      'Events for ${_selectedDay!.day}-${_selectedDay!.month}-${_selectedDay!.year}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ...selectedEvents.map(
                  (event) => ListTile(
                    title: Text(event),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteEvent(event),
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('Create New Event'),
                  trailing: const Icon(Icons.add),
                  onTap: _showAddEventDialog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
