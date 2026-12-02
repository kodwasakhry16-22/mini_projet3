import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';
import 'package:mini_projet3/screens/catalogue_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// ---------------------------------------------------------------
// Modèle + service de favoris (Membre 4)
// ---------------------------------------------------------------

class FavoritePlace {
  final String id;
  final String name;
  final String governorate;
  final String category;
  final double lat;
  final double lng;

  const FavoritePlace({
    required this.id,
    required this.name,
    required this.governorate,
    required this.category,
    required this.lat,
    required this.lng,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'governorate': governorate,
    'category': category,
    'lat': lat,
    'lng': lng,
  };

  factory FavoritePlace.fromJson(Map<String, dynamic> json) =>
      FavoritePlace(
        id: json['id'] as String,
        name: json['name'] as String,
        governorate: json['governorate'] as String,
        category: json['category'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );
}

class FavoritesService {
  static const _key = 'favorite_places';

  static final ValueNotifier<List<FavoritePlace>> favorites =
  ValueNotifier<List<FavoritePlace>>([]);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final loaded = <FavoritePlace>[];

    for (final s in raw) {
      try {
        loaded.add(
          FavoritePlace.fromJson(
            jsonDecode(s) as Map<String, dynamic>,
          ),
        );
      } catch (_) {
        // donnée corrompue : on l'ignore
      }
    }

    favorites.value = loaded;
  }

  static bool isFavorite(String id) =>
      favorites.value.any((p) => p.id == id);

  static Future<void> add(FavoritePlace place) async {
    if (isFavorite(place.id)) return;

    favorites.value = [...favorites.value, place];
    await _save();
  }

  static Future<void> remove(String id) async {
    favorites.value =
        favorites.value.where((p) => p.id != id).toList();

    await _save();
  }

  /// Retourne true si le lieu est maintenant en favori.
  static Future<bool> toggle(FavoritePlace place) async {
    if (isFavorite(place.id)) {
      await remove(place.id);
      return false;
    }

    await add(place);
    return true;
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _key,
      favorites.value.map((p) => jsonEncode(p.toJson())).toList(),
    );
  }
}

// ---------------------------------------------------------------
// Bouton cœur réutilisable
// ---------------------------------------------------------------

class FavoriteButton extends StatelessWidget {
  final FavoritePlace place;

  const FavoriteButton({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<FavoritePlace>>(
      valueListenable: FavoritesService.favorites,
      builder: (context, _, _) {
        final isFav = FavoritesService.isFavorite(place.id);

        return IconButton(
          tooltip: isFav
              ? 'Retirer des favoris'
              : 'Ajouter aux favoris',
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final added = await FavoritesService.toggle(place);

            messenger.hideCurrentSnackBar();

            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  added
                      ? '${place.name} ajouté aux favoris'
                      : '${place.name} retiré des favoris',
                ),
                action: added
                    ? null
                    : SnackBarAction(
                  label: 'Annuler',
                  onPressed: () => FavoritesService.add(place),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------
// Page des favoris
// ---------------------------------------------------------------

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    FavoritesService.load();
  }

  // Ouvrir la liste des destinations du catalogue
  Future<void> _showCatalogueDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Choisir une destination'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView.builder(
              itemCount: CataloguePage.destinations.length,
              itemBuilder: (itemContext, index) {
                final destination =
                CataloguePage.destinations[index];

                return ListTile(
                  leading: const Icon(
                    Icons.place,
                    color: Color(0xFF183D32),
                  ),
                  title: Text(destination['name']!),
                  subtitle: Text(
                    '${destination['governorate']} • ${destination['category']}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.add_circle,
                      color: Color(0xFF183D32),
                    ),
                    onPressed: () async {
                      final place =
                      _convertToFavorite(destination);

                      if (FavoritesService.isFavorite(place.id)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${place.name} est déjà dans vos favoris',
                            ),
                          ),
                        );
                        return;
                      }

                      await FavoritesService.add(place);

                      if (!mounted) return;

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${place.name} ajouté aux favoris',
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  // Transformer une destination du catalogue en FavoritePlace
  FavoritePlace _convertToFavorite(
      Map<String, String> destination,
      ) {
    final coordinates = {
      'Sidi Bou Said': [36.8702, 10.3417],
      'Amphithéâtre d’El Jem': [35.2964, 10.7061],
      'Djerba': [33.8076, 10.8451],
      'Oasis de Tozeur': [33.9197, 8.1335],
      'Kairouan': [35.6781, 10.0963],
      'Parc national de l’Ichkeul': [37.1630, 9.6730],
    };

    final position = coordinates[destination['name']]!;

    return FavoritePlace(
      id: destination['name']!,
      name: destination['name']!,
      governorate: destination['governorate']!,
      category: destination['category']!,
      lat: position[0],
      lng: position[1],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes favoris'),
        backgroundColor: const Color(0xFF183D32),
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<List<FavoritePlace>>(
        valueListenable: FavoritesService.favorites,
        builder: (context, list, _) {
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('Aucun favori pour le moment'),
                  SizedBox(height: 4),
                  Text(
                    'Ajoutez des sites depuis le catalogue.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final place = list[i];

              return ListTile(
                leading: const Icon(
                  Icons.place,
                  color: Color(0xFF183D32),
                ),
                title: Text(place.name),
                subtitle: Text(
                  '${place.governorate} • ${place.category}',
                ),
                trailing: FavoriteButton(place: place),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlaceMapPage(place: place),
                  ),
                ),
              );
            },
          );
        },
      ),

      // Bouton pour choisir une destination du catalogue
      floatingActionButton: FloatingActionButton(
        onPressed: _showCatalogueDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Page de la carte
// ---------------------------------------------------------------

class PlaceMapPage extends StatelessWidget {
  final FavoritePlace place;

  const PlaceMapPage({super.key, required this.place});

  Future<void> _openExternalMaps(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.lat},${place.lng}',
    );

    bool ok = false;

    try {
      ok = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }

    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Impossible d'ouvrir la carte"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = LatLng(place.lat, place.lng);

    return Scaffold(
      appBar: AppBar(
        title: Text(place.name),
        backgroundColor: const Color(0xFF183D32),
        foregroundColor: Colors.white,
        actions: [
          FavoriteButton(place: place),
        ],
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: point,
          initialZoom: 14,
        ),
        children: [
          TileLayer(
            urlTemplate:
            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.mini_projet3',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ],
          ),
          const RichAttributionWidget(
            attributions: [
              TextSourceAttribution(
                '© OpenStreetMap contributors',
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openExternalMaps(context),
        icon: const Icon(Icons.directions),
        label: const Text('Ouvrir dans Maps'),
      ),
    );
  }
}