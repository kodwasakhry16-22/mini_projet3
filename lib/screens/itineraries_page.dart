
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
  static const String storageKey = 'saved_itineraries';

  final List<_Itinerary> _itineraries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItineraries();
  }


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


  Future<bool> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final data = jsonEncode(
        _itineraries.map((item) => item.toJson()).toList(),
      );

      return await prefs.setString(storageKey, data);
    } catch (e) {
      debugPrint('Erreur de sauvegarde: $e');
      return false;
    }
  }


  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : primaryGreen,
      ),
    );
  }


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


  Future<void> _addItinerary() async {
    final name = await _showNameDialog(
      title: 'Nouvel itinéraire',
      label: 'Nom de l’itinéraire',
      hint: 'Exemple : Voyage à Djerba',
      action: 'Créer',
    );

    if (!mounted || name == null) return;

    final cleanName = name.trim();

    if (_itineraries.any(
          (item) => item.name.toLowerCase() == cleanName.toLowerCase(),
    )) {
      _showMessage('Cet itinéraire existe déjà.', error: true);
      return;
    }

    setState(() {
      _itineraries.add(
        _Itinerary(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: cleanName,
        ),
      );
    });

    final success = await _saveData();

    if (mounted) {
      _showMessage(
        success
            ? 'Itinéraire créé avec succès !'
            : 'Erreur lors de la sauvegarde.',
        error: !success,
      );
    }
  }


  Future<void> _addDestination(_Itinerary itinerary) async {
    final destination = await _showNameDialog(
      title: 'Ajouter une destination',
      label: 'Nom de la destination',
      hint: 'Exemple : Sidi Bou Said',
      action: 'Ajouter',
    );

    if (!mounted || destination == null) return;
    if (!_itineraries.contains(itinerary)) return;

    final cleanDestination = destination.trim();

    if (itinerary.destinations.any(
          (item) => item.toLowerCase() == cleanDestination.toLowerCase(),
    )) {
      _showMessage(
        'Cette destination existe déjà.',
        error: true,
      );
      return;
    }

    setState(() {
      itinerary.destinations.add(cleanDestination);
      itinerary.isSaved = false;
    });

    final success = await _saveData();

    if (mounted && !success) {
      _showMessage('Erreur lors de la sauvegarde.', error: true);
    }
  }


  Future<void> _removeDestination(
      _Itinerary itinerary,
      int index,
      ) async {
    if (index < 0 || index >= itinerary.destinations.length) return;

    setState(() {
      itinerary.destinations.removeAt(index);
      itinerary.isSaved = false;
    });

    final success = await _saveData();

    if (mounted && !success) {
      _showMessage('Erreur lors de la sauvegarde.', error: true);
    }
  }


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
      final destination = itinerary.destinations.removeAt(oldIndex);
      itinerary.destinations.insert(newIndex, destination);
      itinerary.isSaved = false;
    });

    final success = await _saveData();

    if (mounted && !success) {
      _showMessage('Erreur lors de la sauvegarde.', error: true);
    }
  }


  Future<void> _saveItinerary(_Itinerary itinerary) async {
    setState(() {
      itinerary.isSaved = true;
    });

    final success = await _saveData();

    if (!mounted) return;

    if (success) {
      _showMessage('Itinéraire enregistré avec succès !');
    } else {
      setState(() {
        itinerary.isSaved = false;
      });

      _showMessage(
        'Erreur lors de la sauvegarde.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes itinéraires'),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _itineraries.isEmpty
          ? _buildEmptyPage()
          : _buildItinerariesList(),
    );
  }


  Widget _buildEmptyPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.map_outlined,
              size: 75,
              color: primaryGreen,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun itinéraire pour le moment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Créez votre premier itinéraire personnalisé !',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _addItinerary,
              icon: const Icon(Icons.add),
              label: const Text('Créer un itinéraire'),
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildItinerariesList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Itinéraires personnalisés',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),
        const SizedBox(height: 16),

        ..._itineraries.map((itinerary) {
          return Card(
            key: ValueKey('card_${itinerary.id}'),
            margin: const EdgeInsets.only(bottom: 14),
            child: ExpansionTile(
              key: ValueKey('expansion_${itinerary.id}'),
              leading: const Icon(
                Icons.route,
                color: primaryGreen,
              ),
              title: Text(
                itinerary.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${itinerary.destinations.length} destination(s)'
                    '${itinerary.isSaved ? ' • Enregistré' : ''}',
              ),
              children: [
                if (itinerary.destinations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Aucune destination ajoutée.'),
                  )
                else
                  ReorderableListView.builder(
                    key: ValueKey('list_${itinerary.id}'),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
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
                          '${itinerary.id}_$destination',
                        ),
                        leading: CircleAvatar(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          child: Text('${index + 1}'),
                        ),
                        title: Text(destination),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                _removeDestination(
                                  itinerary,
                                  index,
                                );
                              },
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: const Icon(Icons.drag_handle),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          _addDestination(itinerary);
                        },
                        icon: const Icon(Icons.add_location_alt),
                        label: const Text('Ajouter'),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          _saveItinerary(itinerary);
                        },
                        icon: const Icon(Icons.save),
                        label: const Text('Enregistrer'),
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 12),

        FilledButton.icon(
          onPressed: _addItinerary,
          icon: const Icon(Icons.add),
          label: const Text('Créer un nouvel itinéraire'),
          style: FilledButton.styleFrom(
            backgroundColor: primaryGreen,
            padding: const EdgeInsets.all(14),
          ),
        ),
      ],
    );
  }
}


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

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Ce champ est obligatoire.';
            }
            return null;
          },
          onFieldSubmitted: (_) {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                _controller.text.trim(),
              );
            }
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(
                _controller.text.trim(),
              );
            }
          },
          child: Text(widget.action),
        ),
      ],
    );
  }
}
