import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'auth_service.dart';

import 'favorite_service.dart';

import 'anime.dart';

import 'anime_card.dart';

class FavPage extends StatefulWidget {

  const FavPage({super.key});

  @override

  State<FavPage> createState() => _FavPageState();

}

class _FavPageState extends State<FavPage> {

  List<Anime> favorites = [];

  bool isLoading = true;

  @override

  void initState() {

    super.initState();

    _loadFavorites();

  }

  Future<void> _loadFavorites() async {

    try {

      final data = await FavoriteService.getFavorites();

      if (!mounted) return;

      setState(() {

        favorites = data;

        isLoading = false;

      });

    } catch (_) {

      if (!mounted) return;

      setState(() {

        isLoading = false;

      });

    }

  }

  void _removeFromList(String animeId) {

    setState(() {

      favorites.removeWhere((anime) => anime.id == animeId);

    });

  }

  Future<void> _logout() async {

    await AuthService.logout();

    if (!mounted) return;

    context.go('/login');

  }

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text('Favorites'),

      ),

      drawer: Drawer(

        child: ListView(

          padding: EdgeInsets.zero,

          children: [

            const DrawerHeader(

              decoration: BoxDecoration(

                color: Colors.deepPurple,

              ),

              child: Align(

                alignment: Alignment.bottomLeft,

                child: Text(

                  'My Anime Menu',

                  style: TextStyle(

                    color: Colors.white,

                    fontSize: 22,

                  ),

                ),

              ),

            ),

            ListTile(

              leading: const Icon(Icons.home),

              title: const Text('Home'),

              onTap: () {

                Navigator.pop(context);

                context.go('/home');

              },

            ),

            ListTile(

              leading: const Icon(Icons.favorite),

              title: const Text('Favorites'),

              onTap: () {

                Navigator.pop(context);

                _loadFavorites();

              },

            ),

            ListTile(

              leading: const Icon(Icons.logout),

              title: const Text('Logout'),

              onTap: _logout,

            ),

          ],

        ),

      ),

      body: isLoading

          ? const Center(

        child: CircularProgressIndicator(),

      )

          : favorites.isEmpty

          ? const Center(

        child: Text('No favorites yet'),

      )

          : GridView.builder(

        gridDelegate:

        const SliverGridDelegateWithFixedCrossAxisCount(

          crossAxisCount: 3,

        ),

        itemCount: favorites.length,

        itemBuilder: (context, index) {

          final anime = favorites[index];

          return AnimeCard(

            key: ValueKey(anime.id),

            anime: anime,

            onFavoriteChanged: () {

              _removeFromList(anime.id);

            },

          );

        },

      ),

    );

  }

}