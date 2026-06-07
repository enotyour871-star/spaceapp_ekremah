import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const SpaceApp());
}

class SpaceApp extends StatelessWidget {
  const SpaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpaceApp_Ekremah',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
      ),
      home: const SplashScreen(),
    );
  }
}

// --- SCREEN 1: SPLASH SCREEN ---
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Custom Rocket Icon (Light Purple Body, Orange Fire)
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Icon(
                    Icons.rocket_launch,
                    size: 100,
                    color: const Color(0xFFD1C4E9), // Light Purple
                  ),
                  Transform.translate(
                    offset: const Offset(0, 18), // Adjust flame position
                    child: Icon(
                      Icons.local_fire_department,
                      size: 35,
                      color: Colors.orangeAccent, // Orange Fire
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                "Space Daily",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Explore the Universe",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const APODScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
                child: const Text("Explore", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SCREEN 2: APOD SCREEN ---
class APODScreen extends StatefulWidget {
  const APODScreen({super.key});

  @override
  State<APODScreen> createState() => _APODScreenState();
}

class _APODScreenState extends State<APODScreen> {
  Map<String, dynamic> apodData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchApod();
  }

  Future<void> fetchApod() async {
    final url = Uri.parse('https://api.nasa.gov/planetary/apod?api_key=DEMO_KEY');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          apodData = json.decode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load APOD');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("NASA Picture of the Day"),
        backgroundColor: const Color(0xFF0D0D1A),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Image Placeholder Zone (Required by the assignment)
                  // This ensures the image box is always at the top.
                  Container(
                    height: 250,
                    margin: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[800],
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: (apodData['media_type'] == 'image' && apodData['url'] != null)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              apodData['url'],
                              width: double.infinity,
                              height: 250,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Text(
                                    "Image Unavailable",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                );
                              },
                            ),
                          )
                        : const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                                SizedBox(height: 8),
                                Text("No Image Available", style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ),
                  ),

                  // 2. Bold Title Zone
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      apodData['title'] ?? "No Title Available",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // 3. Scrollable Description Area
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      apodData['explanation'] ?? "No description available.",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }
}