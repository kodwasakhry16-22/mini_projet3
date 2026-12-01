
import 'package:flutter/material.dart';
import 'itineraries_page.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF183D32),
        foregroundColor: Colors.white,
        title: const Text('Discover Tunisia'),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Bienvenue en Tunisie!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF183D32),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Découvrez les plus beaux endroits de notre pays.',
            style: TextStyle(fontSize: 15),
          ),

          const SizedBox(height: 25),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ItinerariesPage(),
                  ),
                );
              },
              icon: const Icon(Icons.route),
              label: const Text('Mes itinéraires'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF183D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Destinations populaires',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          destinationCard(
            'Sidi Bou Said',
            'Tunis',
            'assets/images/sidi_bz.jpg'
          ),

          destinationCard(
            'Amphithéâtre d El Jem',
            'Mahdia',
              'assets/images/el_jem.jpg'
          ),

          destinationCard(
            'Djerba',
            'Médenine',
              'assets/images/jerba.jpg'
          ),

          const SizedBox(height: 20),

          const Text(
            'Explorez la Tunisie et découvrez son patrimoine !',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF183D32),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget destinationCard(
      String name,
      String location,
      String imageUrl,
      ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            imageUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 180,
                color: Colors.grey.shade300,
                child: const Center(
                  child: Icon(Icons.image_not_supported),
                ),
              );
            },
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  location,
                  style: const TextStyle(
                    color: Colors.grey,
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
