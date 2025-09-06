import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; // for date formatting

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  TextEditingController title = TextEditingController();
  TextEditingController description = TextEditingController();

  void saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Get current date
    String date = DateFormat('dd, MMMM yyyy').format(DateTime.now());

    // Save note as Map
    Map<String, String> saveNote = {
      'title': title.text,
      'description': description.text,
      'date': date, // store date also
    };

    List<String> existingNotes = prefs.getStringList('notes') ?? [];
    existingNotes.add(jsonEncode(saveNote));
    await prefs.setStringList('notes', existingNotes);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Note is saved"),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
    title.clear();
    description.clear();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey.shade100,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // ✅ fixed
              ),
            ),
            onPressed: saveData,
            child: const Text("Save"),
          ),
          const SizedBox(width: 10),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(
                hintText: "Enter Title",
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
            const Divider(
              color: Colors.grey,
              thickness: 2,
              indent: 10,
              endIndent: 10,
            ),
            TextField(
              controller: description,
              maxLines: 20,
              decoration: const InputDecoration(
                hintText: "Enter Description",
                hintStyle: TextStyle(
                  color: Colors.grey,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
