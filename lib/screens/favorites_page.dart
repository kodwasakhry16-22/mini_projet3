import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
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

  factory FavoritePlace.fromJson(Map<String, dynamic> json) => FavoritePlace(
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
          FavoritePlace.fromJson(jsonDecode(s) as Map<String, dynamic>),
        );
      } catch (_) {
        // donnée corrompue : on l'ignore
      }
    }
    favorites.value = loaded;
  }

  static bool isFavorite(String id) => favorites.value.any((p) => p.id == id);

  static Future<void> add(FavoritePlace place) async {
    if (isFavorite(place.id)) return;
    favorites.value = [...favorites.value, place];
    await _save();
  }

  static Future<void> remove(String id) async {
    favorites.value = favorites.value.where((p) => p.id != id).toList();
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
// Bouton cœur réutilisable (à mettre dans la fiche détaillée)
// Usage : FavoriteButton(place: FavoritePlace(...))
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
          tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
          onPressed: () async {
            // On récupère le messenger AVANT le await : le bouton peut
            // disparaître de l'écran (retrait de la liste).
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

  // TEMPORAIRE : pour tester sans le catalogue. À supprimer à la fin.
  Future<void> _addSample() async {
    await FavoritesService.add(
      const FavoritePlace(
        id: 'sidi-bou-said',
        name: 'Sidi Bou Saïd',
        governorate: 'Tunis',
        category: 'Village',
        lat: 36.8702,
        lng: 10.3417,
      ),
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
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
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
                leading: const Icon(Icons.place, color: Color(0xFF183D32)),
                title: Text(place.name),
                subtitle: Text('${place.governorate} • ${place.category}'),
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
      // TEMPORAIRE : à supprimer quand le catalogue est intégré.
      floatingActionButton: FloatingActionButton(
        onPressed: _addSample,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------------------------------------------------------------
// Carte d'un lieu + ouverture de la carte externe
// Utilisable aussi depuis la fiche détaillée :
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => PlaceMapPage(place: place)));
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
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Impossible d'ouvrir la carte")),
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
        actions: [FavoriteButton(place: place)],
      ),
      body: FlutterMap(
        options: MapOptions(initialCenter: point, initialZoom: 14),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
              TextSourceAttribution('© OpenStreetMap contributors'),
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
void main() => runApp(const MaterialApp(home: FavoritesPage()));