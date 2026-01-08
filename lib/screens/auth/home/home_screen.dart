import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../../providers/favorites_provider.dart';
import '../../../widgets/pet_card.dart';
import '../../pet_details_screen.dart';
import '../../profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6),
      appBar: AppBar(
        title: const Text('Pet Adoption'),
        actions: [
          // ❤️ Favorites
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.pushNamed(context, '/favorites');
            },
          ),

          // 👤 Profile icon
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('pets').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              return PetCard(
                petId: doc.id,
                name: data['name'] ?? 'Unknown',
                imageUrl: data['imageUrl'] ??
                    'https://i.imgur.com/QCNbOAo.png',
                description:
                    data['description'] ?? 'No description available',
                age: data['age'] ?? 'N/A',
                gender: data['gender'] ?? 'Unknown',
                isFavorite: favoritesProvider.isFavorite(doc.id),
                onFavorite: () {
                  favoritesProvider.toggleFavorite(doc.id);
                },
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PetDetailsScreen(pet: data),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
