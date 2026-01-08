import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/favorites_provider.dart';
import '../../widgets/pet_card.dart';
import '../pet_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final favoriteIds = favoritesProvider.favoritePetIds.toList();

    if (favoriteIds.isEmpty) {
      return const Center(
        child: Text("No favorites found ❤️"),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: favoriteIds.length,
      itemBuilder: (context, index) {
        final petId = favoriteIds[index];

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('pets')
              .doc(petId)
              .get(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox();
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            return PetCard(
              petId: petId,
              name: data['name'] ?? 'Unknown',
              imageUrl: data['imageUrl'] ?? '',
              description: data['description'] ?? 'No description available',
              age: data['age'] ?? 'N/A',
              gender: data['gender'] ?? 'Unknown',

              isFavorite: true,

              onFavorite: () {
                favoritesProvider.toggleFavorite(petId);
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
          },
        );
      },
    );
  }
}
