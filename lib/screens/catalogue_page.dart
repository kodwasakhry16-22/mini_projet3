
import 'package:flutter/material.dart';
class CataloguePage extends StatefulWidget {
  const CataloguePage({super.key});

  static List<Map<String, String>> get destinations =>
      _CataloguePageState.destinations;
  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
  final Color primaryColor = const Color(0xFF183D32);

  String searchText = '';
  String selectedGovernorate = 'Tous';
  String selectedCategory = 'Toutes';

  static final List<Map<String, String>> destinations = [
    {
      'name': 'Sidi Bou Said',
      'governorate': 'Tunis',
      'category': 'Culture',
      'description':
      'Un magnifique village connu pour ses maisons blanches et ses portes bleues. Il offre une vue exceptionnelle sur la mer.',
      'location': 'Sidi Bou Said, Tunis',
      'image':
      'https://commons.wikimedia.org/wiki/Special:FilePath/Sidi_Bou_Said,_Tunisia.jpg',
    },
    {
      'name': 'Amphithéâtre d’El Jem',
      'governorate': 'Mahdia',
      'category': 'Patrimoine',
      'description':
      'Un monument historique romain célèbre, classé au patrimoine mondial de l’UNESCO.',
      'location': 'El Jem, Mahdia',
      'image':
      'https://commons.wikimedia.org/wiki/Special:FilePath/Amphitheatre,_El_Jem,_Tunisia.jpg',
    },
    {
      'name': 'Djerba',
      'governorate': 'Médenine',
      'category': 'Plage',
      'description':
      'Une île magnifique connue pour ses plages, sa culture et ses paysages.',
      'location': 'Djerba, Médenine',
      'image':
      'https://images.unsplash.com/photo-1500375592092-40eb2168fd21',
    },
    {
      'name': 'Oasis de Tozeur',
      'governorate': 'Tozeur',
      'category': 'Nature',
      'description':
      'Une oasis célèbre pour ses palmiers, ses dattes et ses paysages sahariens.',
      'location': 'Tozeur',
      'image':
      'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8',
    },
    {
      'name': 'Kairouan',
      'governorate': 'Kairouan',
      'category': 'Patrimoine',
      'description':
      'Une ville historique connue pour sa grande mosquée et son patrimoine culturel.',
      'location': 'Kairouan',
      'image':
      'https://images.unsplash.com/photo-1518005020951-eccb494ad742',
    },
    {
      'name': 'Parc national de l’Ichkeul',
      'governorate': 'Bizerte',
      'category': 'Nature',
      'description':
      'Un espace naturel exceptionnel connu pour son lac et ses oiseaux migrateurs.',
      'location': 'Bizerte',
      'image':
      'https://images.unsplash.com/photo-1470770841072-f978cf4d019e',
    },
  ];

  List<String> get governorates {
    return [
      'Tous',
      ...CataloguePage.destinations
          .map((place) => place['governorate']!).toSet()
    ];
  }

  List<String> get categories {
    return [
      'Toutes',
      ...CataloguePage.destinations
          .map((place) => place['category']!).toSet()
    ];
  }

  List<Map<String, String>> get filteredDestinations {
    return CataloguePage.destinations.where((place) {
      final name = place['name']!.toLowerCase();

      final matchesSearch = name.contains(searchText.toLowerCase());

      final matchesGovernorate =
          selectedGovernorate == 'Tous' ||
              place['governorate'] == selectedGovernorate;

      final matchesCategory =
          selectedCategory == 'Toutes' ||
              place['category'] == selectedCategory;

      return matchesSearch &&
          matchesGovernorate &&
          matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final places = filteredDestinations;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text('Catalogue touristique'),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Explorez la Tunisie 🇹🇳',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF183D32),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Découvrez les plus beaux endroits de notre pays.',
            style: TextStyle(fontSize: 15),
          ),

          const SizedBox(height: 20),

          // SEARCH
          TextField(
            decoration: InputDecoration(
              hintText: 'Rechercher un endroit...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },
          ),

          const SizedBox(height: 15),

          // GOVERNORATE FILTER
          DropdownButtonFormField<String>(
            initialValue: selectedGovernorate,
            decoration: InputDecoration(
              labelText: 'Filtrer par gouvernorat',
              prefixIcon: const Icon(Icons.location_on),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: governorates.map((governorate) {
              return DropdownMenuItem(
                value: governorate,
                child: Text(governorate),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedGovernorate = value!;
              });
            },
          ),

          const SizedBox(height: 15),

          // CATEGORY FILTER
          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            decoration: InputDecoration(
              labelText: 'Filtrer par catégorie',
              prefixIcon: const Icon(Icons.category),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: categories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedCategory = value!;
              });
            },
          ),

          const SizedBox(height: 20),

          Text(
            '${places.length} destination(s) trouvée(s)',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          // DESTINATIONS
          if (places.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text(
                  'Aucune destination trouvée.',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

          ...places.map((place) {
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              clipBehavior: Clip.antiAlias,
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          DestinationDetailsPage(destination: place),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      place['image']!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 180,
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              size: 45,
                            ),
                          ),
                        );
                      },
                    ),

                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place['name']!,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 18,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 5),
                              Text(place['governorate']!),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Text(
                            place['category']!,
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          const Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'Voir détails',
                                style: TextStyle(
                                  color: Color(0xFF183D32),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 5),
                              Icon(
                                Icons.arrow_forward,
                                color: Color(0xFF183D32),
                                size: 18,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// DETAILS PAGE
class DestinationDetailsPage extends StatelessWidget {
  final Map<String, String> destination;

  const DestinationDetailsPage({
    super.key,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF183D32),
        foregroundColor: Colors.white,
        title: const Text('Détails de destination'),
      ),

      body: ListView(
        children: [
          Image.network(
            destination['image']!,
            height: 260,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 260,
                color: Colors.grey.shade300,
                child: const Center(
                  child: Icon(Icons.image_not_supported, size: 50),
                ),
              );
            },
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  destination['name']!,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF183D32),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  destination['description']!,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Informations',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                ListTile(
                  leading: const Icon(
                    Icons.location_on,
                    color: Color(0xFF183D32),
                  ),
                  title: const Text('Gouvernorat'),
                  subtitle: Text(destination['governorate']!),
                ),

                ListTile(
                  leading: const Icon(
                    Icons.category,
                    color: Color(0xFF183D32),
                  ),
                  title: const Text('Catégorie'),
                  subtitle: Text(destination['category']!),
                ),

                ListTile(
                  leading: const Icon(
                    Icons.place,
                    color: Color(0xFF183D32),
                  ),
                  title: const Text('Localisation'),
                  subtitle: Text(destination['location']!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
