import 'package:flutter/material.dart';
import 'package:notes/screens/navigation/bottom_navigation.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;
  int currentIndex = 0;
  final List<Map<String, String>> onboardingData = [
    {
      "title": " Manage your  \n notes easily",
      "desc": "A completely easy way to manage and customize your notes.",
      "image": "assets/images/pic1.png",
    },
    {
      "title": "Organize your \n thoughts",
      "desc": "Most beautiful note taking application..",
      "image": "assets/images/pic2.png",
    },
    {
      "title": "Create cards and \n easy styling",
      "desc": "Making your content legible has never been easier.",
      "image": "assets/images/pic2.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: currentIndex > 0
            ? TextButton.icon(
                onPressed: () {
                  _controller.previousPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                },
                icon: Icon(Icons.arrow_back_ios, color: Colors.blue),
                label: Text(
                  "Back",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue,
                  ),
                ),
              )
            : null,
        actions: [
          if (!isLastPage)
            TextButton(
              onPressed: () {
                _controller.jumpToPage(onboardingData.length - 1);
              },
              child: const Text(
                "Skip",
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // 👉 PageView for Images
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: onboardingData.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                  isLastPage = index == onboardingData.length - 1;
                });
              },
              itemBuilder: (context, index) {
                final data = onboardingData[index];
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Image.asset(data["image"]!, height: 250)],
                );
              },
            ),
          ),

          // 👉 Bottom Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  onboardingData[currentIndex]["title"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  onboardingData[currentIndex]["desc"]!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 25),

                // Indicator
                SmoothPageIndicator(
                  controller: _controller,
                  count: onboardingData.length,
                  effect: const WormEffect(
                    dotHeight: 5,
                    dotWidth: 70,
                    spacing: 4,
                    activeDotColor: Colors.blue,
                  ),
                ),
                const SizedBox(height: 20),

                // Next / Get Started Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Colors.blue,
                    ),
                    onPressed: () {
                      if (isLastPage) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BottomNavigation(),
                          ),
                        );
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(
                      isLastPage ? "Get Started" : "Next",
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
