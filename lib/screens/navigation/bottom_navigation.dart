import 'package:flutter/material.dart';
import 'package:notes/screens/pages/create.dart';
import 'package:notes/screens/pages/events.dart';
import 'package:notes/screens/pages/home.dart';

class BottomNavigation extends StatefulWidget {
  const BottomNavigation({super.key});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  var selectedIndex = 0;
  final pages = [HomePage(), EventsPage(), CreatePage()];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        onTap: (value) {
          setState(() {
            selectedIndex = value;
          });
        },
        backgroundColor: Colors.white,
        currentIndex: selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        showSelectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: [
          BottomNavigationBarItem(
            backgroundColor: Colors.white,
            label: "Notes",
            icon: Image.asset(
              "assets/images/note.png",
              color: selectedIndex == 0 ? Colors.blue : Colors.grey,
              height: 24,
              width: 24,
            ),
          ),
          BottomNavigationBarItem(
            backgroundColor: Colors.white,
            label: "Events",
            icon: Image.asset(
              "assets/images/events.png",
              color: selectedIndex == 1 ? Colors.blue : Colors.grey,
              height: 24,
              width: 24,
            ),
          ),
          BottomNavigationBarItem(
            backgroundColor: Colors.white,
            label: "Create",
            icon: Image.asset(
              "assets/images/create.png",
              color: selectedIndex == 3 ? Colors.blue : Colors.grey,
              height: 24,
              width: 24,
            ),
          ),
        ],
      ),
    );
  }
}
