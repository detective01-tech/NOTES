import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:notes/screens/pages/view_note.dart';
import 'package:notes/widgets/custom_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> notes = [];
  List<Map<String, dynamic>> filteredNotes = [];
  bool showFavourites = false; // 🔘 Toggle All Notes / Favourite
  String searchQuery = "";

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedNotes = prefs.getStringList('notes') ?? [];
    setState(() {
      notes = savedNotes
          .map((e) => jsonDecode(e) as Map<String, dynamic>)
          .toList();

      // If isFavourite key missing (old data), set default = false
      for (var note in notes) {
        note.putIfAbsent("isFavourite", () => false);
      }

      applyFilters();
    });
  }

  Future<void> saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> stringNotes = notes.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList("notes", stringNotes);
  }

  void toggleFavourite(int index) async {
    setState(() {
      notes[index]["isFavourite"] = !(notes[index]["isFavourite"] ?? false);
    });
    await saveNotes();
    applyFilters();
  }

  void applyFilters() {
    setState(() {
      filteredNotes = notes.where((note) {
        final matchesSearch =
            note["title"].toString().toLowerCase().contains(
              searchQuery.toLowerCase(),
            ) ||
            note["description"].toString().toLowerCase().contains(
              searchQuery.toLowerCase(),
            );

        final matchesFav = !showFavourites || (note["isFavourite"] == true);

        return matchesSearch && matchesFav;
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    loadNotes(); //
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Always get fresh date
    String formattedDate = DateFormat('dd, MMMM yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey.shade100,
        title: Column(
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
              "Notes",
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
          // 🔎 Search bar
          Container(
            margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 30),
            height: 35,
            child: TextField(
              onChanged: (value) {
                searchQuery = value;
                applyFilters();
              },
              cursorColor: Colors.black,

              decoration: InputDecoration(
                focusColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                hintText: "Search",
                hintStyle: const TextStyle(fontSize: 15, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 🔘 Buttons Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 40,
                width: size.width *0.42,
                child: CustomButtons(
                  icon: const Icon(
                    Icons.sticky_note_2_outlined,
                    color: Colors.black,
                  ),
                  text: 'All Notes',
                  function: () {
                    setState(() {
                      showFavourites = false;
                      applyFilters();
                    });
                  },
                  color: !showFavourites
                      ? Colors.blue.shade300
                      : Colors.grey.shade300,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 40,
              width: size.width *0.42,
                child: CustomButtons(
                  icon: const Icon(Icons.favorite_border, color: Colors.black),
                  text: 'Favourite',
                  function: () {
                    setState(() {
                      showFavourites = true;
                      applyFilters();
                    });
                  },
                  color: showFavourites
                      ? Colors.yellow.shade300
                      : Colors.grey.shade300,
                ),
              ),
            ],
          ),

          Container(
            margin: EdgeInsets.symmetric(horizontal: 30, vertical: 5),
            alignment: Alignment.topLeft,
            child: Text(
              "Recent Notes",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
            ),
          ),

          // 📝 Notes list
          Expanded(
            child: filteredNotes.isEmpty
                ? const Center(child: Text("No notes found"))
                : ListView.builder(
                    itemCount: filteredNotes.length,
                    itemBuilder: (context, index) {
                      final note = filteredNotes[index];
                      final noteIndex = notes.indexOf(
                        note,
                      ); // 🔑 to update correct note

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViewNote(
                                index: index,
                                title: note['title'],
                                description:
                                    note['description'], //
                              ),
                            ),
                          ).then((result) {
                            if (result == true) {
                              loadNotes(); // refresh after delete
                            }
                          });
                        },
                        child: Container(
                          height: size.height*0.20,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          margin: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 30,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Favourite button
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      toggleFavourite(noteIndex);
                                    },
                                    icon: Icon(
                                      note["isFavourite"] == true
                                          ? Icons.favorite
                                          : Icons.favorite_border_outlined,
                                      color: note["isFavourite"] == true
                                          ? Colors.red
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                note['title'] ?? '',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                note['description'] ?? '',
                                maxLines: 2, // show only 2 lines
                                overflow: TextOverflow.ellipsis, // add "..."
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const Spacer(),
                              Text(
                                note['date'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
