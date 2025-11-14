import 'package:flutter/material.dart';
import 'database_manager.dart';
import 'Modele/redacteur.dart';

class RedacteursInterface extends StatefulWidget {
  const RedacteursInterface({super.key});

  @override
  State<RedacteursInterface> createState() => _RedacteursInterfaceState();
}

class _RedacteursInterfaceState extends State<RedacteursInterface> {

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();


  List<Redacteur> _redacteurs = [];
  final DatabaseManager _dbManager = DatabaseManager();

  Future<void> _chargerRedacteurs() async {
    final data = await _dbManager.getAllRedacteurs();
    setState(() {
      _redacteurs = data;
    });
  }

  @override
  void initState() {
    super.initState();
    _chargerRedacteurs();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _ajouterRedacteur() async {
    if (_nomController.text.isEmpty ||
        _prenomController.text.isEmpty ||
        _emailController.text.isEmpty) {
      return;
    }
    
    final nouveauRedacteur = Redacteur.sansId(
      nom: _nomController.text,
      prenom: _prenomController.text,
      email: _emailController.text,
    );

    await _dbManager.insertRedacteur(nouveauRedacteur);

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
    _chargerRedacteurs();
  }

  void _supprimerRedacteur(int id) async {
    await _dbManager.deleteRedacteur(id);
    _chargerRedacteurs();
  }

  Future<void> _modifierRedacteur(Redacteur redacteur) async {
    await _showEditDialog(redacteur);
  }

  void _showDeleteConfirmation(int id, String nom, String prenom) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmation de suppression'),
          content: Text('Êtes-vous sûr de vouloir supprimer $nom $prenom ?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
              onPressed: () {
                _supprimerRedacteur(id);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditDialog(Redacteur redacteur) async {
    final TextEditingController newNomController = TextEditingController(text: redacteur.nom);
    final TextEditingController newPrenomController = TextEditingController(text: redacteur.prenom);
    final TextEditingController newEmailController = TextEditingController(text: redacteur.email);

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Modifier Rédacteur'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: newNomController,
                  decoration: const InputDecoration(labelText: 'Nouveau Nom'), // [cite: 155]
                ),
                TextField(
                  controller: newPrenomController,
                  decoration: const InputDecoration(labelText: 'Nouveau Prénom'), // [cite: 157]
                ),
                TextField(
                  controller: newEmailController,
                  decoration: const InputDecoration(labelText: 'Nouvel Email'), // [cite: 159]
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Enregistrer'),
              onPressed: () async {
                final redacteurModifie = Redacteur(
                  id: redacteur.id,
                  nom: newNomController.text,
                  prenom: newPrenomController.text,
                  email: newEmailController.text,
                );
                await _dbManager.updateRedacteur(redacteurModifie);
                _chargerRedacteurs();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              TextField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
            
              TextField(
                controller: _prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'), // Ajouté pour respecter la Figure 1
              ),
              
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 20),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _ajouterRedacteur,
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter un Rédacteur'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          
          child: ListView.builder(
            itemCount: _redacteurs.length,
            itemBuilder: (context, index) {
              final redacteur = _redacteurs[index];
              return ListTile(
                title: Text('${redacteur.nom} ${redacteur.prenom}', style: const TextStyle(fontWeight: FontWeight.bold)), // [cite: 165]
                subtitle: Text(redacteur.email),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueGrey),
                      onPressed: () => _modifierRedacteur(redacteur),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _showDeleteConfirmation(redacteur.id!, redacteur.nom, redacteur.prenom),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}