
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ItinerariesPage extends StatefulWidget {
  const ItinerariesPage({super.key});

  @override
  State<ItinerariesPage> createState() => _ItinerariesPageState();
}

class _ItinerariesPageState extends State<ItinerariesPage> {
  static const Color primaryGreen = Color(0xFF183D32);
  static const Color cream = Color(0xFFF5F3EC);
  static const Color gold = Color(0xFFB28B50);
  static const String storageKey = 'saved_itineraries';

  // Destinations disponibles dans le catalogue de Membre 2
  // Les noms correspondent exactement à son catalogue.
  final List<String> catalogueDestinations = [
    'Sidi Bou Said',
    'Amphithéâtre d’El Jem',
    'Djerba',
    'Oasis de Tozeur',
    'Kairouan',
    'Parc national de l’Ichkeul',
  ];

  final List<_Itinerary> _itineraries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItineraries();
  }

  // CHARGEMENT DES ITINERAIRES
  Future<void> _loadItineraries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(storageKey);

      if (data != null) {
        final List<dynamic> decoded = jsonDecode(data);

        _itineraries
          ..clear()
          ..addAll(
            decoded.map(
                  (item) => _Itinerary.fromJson(
                Map<String, dynamic>.from(item),
              ),
            ),
          );
      }
    } catch (e) {
      debugPrint('Erreur de chargement: $e');
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  // SAUVEGARDE LOCALE
  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final data = jsonEncode(
        _itineraries.map((item) => item.toJson()).toList(),
      );

      await prefs.setString(storageKey, data);
    } catch (e) {
      debugPrint('Erreur de sauvegarde: $e');
    }
  }

  // DIALOGUE DE SAISIE
  Future<String?> _showNameDialog({
    required String title,
    required String label,
    required String hint,
    required String action,
  }) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _NameDialog(
          title: title,
          label: label,
          hint: hint,
          action: action,
        );
      },
    );
  }

  // CREER UN ITINERAIRE
  Future<void> _addItinerary() async {
    final name = await _showNameDialog(
      title: 'Nouvel itinéraire',
      label: 'Nom de l’itinéraire',
      hint: 'Exemple : Voyage à Djerba',
      action: 'Créer',
    );

    if (!mounted || name == null || name.trim().isEmpty) return;

    setState(() {
      _itineraries.add(
        _Itinerary(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name.trim(),
        ),
      );
    });

    await _saveData();
  }

  // CHOISIR UNE DESTINATION DU CATALOGUE
  Future<String?> _chooseCatalogueDestination(
      _Itinerary itinerary,
      ) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Choisir une destination',
            style: TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: catalogueDestinations.map((destination) {
                final alreadyAdded =
                itinerary.destinations.contains(destination);

                return ListTile(
                  leading: Icon(
                    alreadyAdded
                        ? Icons.check_circle
                        : Icons.location_on,
                    color: alreadyAdded ? gold : primaryGreen,
                  ),
                  title: Text(destination),
                  subtitle: alreadyAdded
                      ? const Text('Déjà ajoutée')
                      : null,
                  enabled: !alreadyAdded,
                  onTap: alreadyAdded
                      ? null
                      : () {
                    Navigator.pop(dialogContext, destination);
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Fermer',
                style: TextStyle(color: primaryGreen),
              ),
            ),
          ],
        );
      },
    );
  }

  // AJOUTER UNE DESTINATION DU CATALOGUE
  Future<void> _addFromCatalogue(_Itinerary itinerary) async {
    final destination =
    await _chooseCatalogueDestination(itinerary);

    if (!mounted || destination == null) return;
    if (!_itineraries.contains(itinerary)) return;

    setState(() {
      itinerary.destinations.add(destination);
      itinerary.isSaved = false;
    });

    await _saveData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$destination ajoutée avec succès !'),
        backgroundColor: primaryGreen,
      ),
    );
  }

  // AJOUT MANUEL
  Future<void> _addDestinationManually(
      _Itinerary itinerary,
      ) async {
    final destination = await _showNameDialog(
      title: 'Ajouter une destination',
      label: 'Nom de la destination',
      hint: 'Exemple : Sidi Bou Said',
      action: 'Ajouter',
    );

    if (!mounted || destination == null ||
        destination.trim().isEmpty) {
      return;
    }

    if (!_itineraries.contains(itinerary)) return;

    final name = destination.trim();

    if (itinerary.destinations.contains(name)) {
      _showMessage('Cette destination existe déjà.');
      return;
    }

    setState(() {
      itinerary.destinations.add(name);
      itinerary.isSaved = false;
    });

    await _saveData();
  }

  // AJOUTER UNE DESTINATION
  Future<void> _addDestination(_Itinerary itinerary) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ajouter une destination',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: primaryGreen,
                    child: Icon(
                      Icons.explore,
                      color: Colors.white,
                    ),
                  ),
                  title: const Text('Depuis le catalogue'),
                  subtitle: const Text(
                    'Choisir une destination existante',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _addFromCatalogue(itinerary);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: gold,
                    child: Icon(
                      Icons.edit_location_alt,
                      color: Colors.white,
                    ),
                  ),
                  title: const Text('Ajouter manuellement'),
                  subtitle: const Text(
                    'Saisir un autre lieu',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _addDestinationManually(itinerary);
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // SUPPRIMER UNE DESTINATION
  Future<void> _removeDestination(
      _Itinerary itinerary,
      int index,
      ) async {
    if (index < 0 ||
        index >= itinerary.destinations.length) {
      return;
    }

    setState(() {
      itinerary.destinations.removeAt(index);
      itinerary.isSaved = false;
    });

    await _saveData();
  }

  // REORGANISER LES DESTINATIONS
  Future<void> _reorderDestinations(
      _Itinerary itinerary,
      int oldIndex,
      int newIndex,
      ) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    if (oldIndex < 0 ||
        oldIndex >= itinerary.destinations.length ||
        newIndex < 0 ||
        newIndex >= itinerary.destinations.length) {
      return;
    }

    setState(() {
      final destination =
      itinerary.destinations.removeAt(oldIndex);

      itinerary.destinations.insert(newIndex, destination);
      itinerary.isSaved = false;
    });

    await _saveData();
  }

  // ENREGISTRER UN ITINERAIRE
  Future<void> _saveItinerary(_Itinerary itinerary) async {
    setState(() {
      itinerary.isSaved = true;
    });

    await _saveData();

    if (!mounted) return;

    _showMessage('Itinéraire enregistré avec succès !');
  }

  // SUPPRIMER UN ITINERAIRE COMPLET
  Future<void> _deleteItinerary(
      _Itinerary itinerary,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          title: const Text('Supprimer l’itinéraire'),
          content: Text(
            'Voulez-vous vraiment supprimer "${itinerary.name}" ?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _itineraries.remove(itinerary);
    });

    await _saveData();

    if (!mounted) return;

    _showMessage('Itinéraire supprimé.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryGreen,
      ),
    );
  }

  // INTERFACE PRINCIPALE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Mes itinéraires',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: _isLoading
          ? null
          : FloatingActionButton.extended(
        onPressed: _addItinerary,
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Créer un itinéraire'),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryGreen,
        ),
      )
          : _itineraries.isEmpty
          ? _buildEmptyPage()
          : _buildItinerariesList(),
    );
  }

  // PAGE VIDE
  Widget _buildEmptyPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: primaryGreen.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.map_outlined,
                size: 75,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Aucun itinéraire pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Créez votre premier itinéraire personnalisé '
                  'et découvrez la Tunisie à votre façon !',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 25),
            FilledButton.icon(
              onPressed: _addItinerary,
              icon: const Icon(Icons.add),
              label: const Text('Créer mon itinéraire'),
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LISTE DES ITINERAIRES
  Widget _buildItinerariesList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      children: [
        const Text(
          'VOS VOYAGES PERSONNALISÉS',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
            color: gold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Organisez vos aventures',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Créez, modifiez et enregistrez vos destinations.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 22),

        ..._itineraries.map((itinerary) {
          return Card(
            key: ValueKey('card_${itinerary.id}'),
            margin: const EdgeInsets.only(bottom: 16),
            color: Colors.white,
            elevation: 2,
            shadowColor: primaryGreen.withValues(alpha: 0.10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              key: ValueKey('expansion_${itinerary.id}'),
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: primaryGreen.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.route,
                  color: primaryGreen,
                  size: 26,
                ),
              ),
              title: Text(
                itinerary.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: primaryGreen,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${itinerary.destinations.length} destination(s)',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    if (itinerary.isSaved) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle,
                        size: 14,
                        color: primaryGreen,
                      ),
                      const SizedBox(width: 3),
                      const Text(
                        'Enregistré',
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              trailing: PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: primaryGreen,
                ),
                onSelected: (value) {
                  if (value == 'delete') {
                    _deleteItinerary(itinerary);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        SizedBox(width: 10),
                        Text('Supprimer'),
                      ],
                    ),
                  ),
                ],
              ),
              children: [
                const Divider(height: 1),

                if (itinerary.destinations.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Icon(
                          Icons.add_location_alt_outlined,
                          size: 38,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aucune destination ajoutée.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ReorderableListView.builder(
                    key: ValueKey('list_${itinerary.id}'),
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: itinerary.destinations.length,
                    onReorder: (oldIndex, newIndex) {
                      _reorderDestinations(
                        itinerary,
                        oldIndex,
                        newIndex,
                      );
                    },
                    itemBuilder: (context, index) {
                      final destination =
                      itinerary.destinations[index];

                      return ListTile(
                        key: ValueKey(
                          '${itinerary.id}_$index',
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        leading: CircleAvatar(
                          radius: 17,
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          destination,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Supprimer',
                              onPressed: () {
                                _removeDestination(
                                  itinerary,
                                  index,
                                );
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.drag_handle,
                                  color: gold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          _addDestination(itinerary);
                        },
                        icon: const Icon(
                          Icons.add_location_alt,
                        ),
                        label: const Text(
                          'Ajouter une destination',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryGreen,
                          side: const BorderSide(
                            color: primaryGreen,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      FilledButton.icon(
                        onPressed: () {
                          _saveItinerary(itinerary);
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Enregistrer'),
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// MODELE ITINERAIRE
class _Itinerary {
  final String id;
  final String name;
  final List<String> destinations;
  bool isSaved;

  _Itinerary({
    required this.id,
    required this.name,
    List<String>? destinations,
    this.isSaved = false,
  }) : destinations = destinations ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'destinations': destinations,
      'isSaved': isSaved,
    };
  }

  factory _Itinerary.fromJson(Map<String, dynamic> json) {
    return _Itinerary(
      id: json['id'] as String,
      name: json['name'] as String,
      destinations: List<String>.from(
        json['destinations'] ?? [],
      ),
      isSaved: json['isSaved'] as bool? ?? false,
    );
  }
}

// DIALOGUE DE SAISIE
class _NameDialog extends StatefulWidget {
  final String title;
  final String label;
  final String hint;
  final String action;

  const _NameDialog({
    required this.title,
    required this.label,
    required this.hint,
    required this.action,
  });

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final TextEditingController _controller =
  TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFFF5F3EC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        widget.title,
        style: const TextStyle(
          color: Color(0xFF183D32),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Annuler',
            style: TextStyle(
              color: Color(0xFF183D32),
            ),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF183D32),
          ),
          onPressed: () {
            Navigator.of(context).pop(
              _controller.text.trim(),
            );
          },
          child: Text(widget.action),
        ),
      ],
    );
  }
}
