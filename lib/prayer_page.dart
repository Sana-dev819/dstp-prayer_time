
import 'package:flutter/material.dart';
import 'package:prayer_time/models/prayer_model.dart';
import 'package:http/http.dart' as http;

class PrayerTimeScreen extends StatefulWidget {
  const PrayerTimeScreen({super.key});

  @override
  State<PrayerTimeScreen> createState() => _PrayerTimeScreenState();
}

class _PrayerTimeScreenState extends State<PrayerTimeScreen> {
  Day? prayerTime;

  final TextEditingController searchController = TextEditingController();
  final TextEditingController searchCountry = TextEditingController();

  String country = 'Pakistan';
  String city = 'Karachi';

  bool isLoading = false;
  String? errorMessage;

  Future<void> getPrayerTime([
    String country = 'Pakistan',
    String city = 'Karachi',
  ]) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      prayerTime = null;
    });

    try {
      final Uri url = Uri.parse(
        'https://prayertime.info/api/${country.toLowerCase()}/${city.toLowerCase()}.json',
      );

      final response = await http.get(url);

      print('Status code: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final prayer = prayerFromJson(response.body);

        if (prayer.days != null && prayer.days!.isNotEmpty) {
          setState(() {
            prayerTime = prayer.days![0];
          });
        } else {
          setState(() {
            errorMessage = 'Prayer times not found.';
          });
        }
      } else {
        setState(() {
          errorMessage = 'Unable to fetch prayer times.';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Something went wrong. Please check city and country.';
      });

      print('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void searchCity() {
    if (searchController.text.trim().isNotEmpty) {
      setState(() {
        city = searchController.text.trim();
      });

      getPrayerTime(country, city);
    }
  }

  void countrySearch() {
    if (searchCountry.text.trim().isNotEmpty) {
      setState(() {
        country = searchCountry.text.trim();
      });

      getPrayerTime(country, city);
    }
  }

  @override
  void initState() {
    super.initState();
    getPrayerTime(country, city);
  }

  @override
  void dispose() {
    searchController.dispose();
    searchCountry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: TextField(
          controller: searchController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search City...',
            hintStyle: TextStyle(color: Colors.white),
            border: InputBorder.none,
          ),
          onSubmitted: (value) {
            searchCity();
          },
        ),
        actions: [
          IconButton(
            onPressed: searchCity,
            icon: const Icon(
              Icons.search,
              color: Colors.white,
            ),
          ),
        ],
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF29216F),
              Color(0xFF161C3B),
            ],
          ),
          image: DecorationImage(
            image: AssetImage('assets/bg_image.jpeg'),
            fit: BoxFit.cover,
          ),
        ),

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 8,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: searchCountry,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search Country...',
                      hintStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white54),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                    onSubmitted: (value) {
                      countrySearch();
                    },
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'Prayer Time',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text(
                    city,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    DateTime.now().toString().split(' ')[0],
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 22,
                    ),
                  ),

                  const SizedBox(height: 50),

                  if (isLoading)
                    const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  else if (errorMessage != null)
                    Center(
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else ...[
                    PrayerTile(
                      prayerName: 'Fajr',
                      time: prayerTime?.fajr ?? '--',
                    ),

                    const SizedBox(height: 14),

                    PrayerTile(
                      prayerName: 'Dhuhr',
                      time: prayerTime?.dhuhr ?? '--',
                    ),

                    const SizedBox(height: 14),

                    PrayerTile(
                      prayerName: 'Asr',
                      time: prayerTime?.asr ?? '--',
                    ),

                    const SizedBox(height: 14),

                    PrayerTile(
                      prayerName: 'Maghrib',
                      time: prayerTime?.maghrib ?? '--',
                    ),

                    const SizedBox(height: 14),

                    PrayerTile(
                      prayerName: "Isha'a",
                      time: prayerTime?.isha ?? '--',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PrayerTile extends StatelessWidget {
  final String prayerName;
  final String time;

  const PrayerTile({
    super.key,
    required this.prayerName,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: const Color(0xE6091025),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.timer_outlined,
            color: Colors.white,
            size: 27,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              prayerName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Text(
            time,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
            ),
          ),
        ],
      ),
    );
  }
}
