import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import 'package:myanime_1/anime.dart';

import 'package:myanime_1/anime_card.dart';

import 'package:myanime_1/anime_service.dart';

import 'package:myanime_1/api_exception.dart';

import 'auth_service.dart';

class HomePage extends StatefulWidget {

  const HomePage({super.key});

  @override

  State<HomePage> createState() => _HomePageState();

}

class _HomePageState extends State<HomePage> {

static const int pageSize = 20;

final ScrollController _scrollController = ScrollController();

final TextEditingController _searchController =

TextEditingController();

final List<Anime> animes = [];

int offset = 0;

bool isLoading = false;

bool hasMore = true;

String? errorMessage;

String searchQuery = '';

List<Anime> get filteredAnimes {

if (searchQuery.trim().isEmpty) {

return animes;

}

return animes.where((anime) {

return anime.name.toLowerCase().contains(

searchQuery.trim().toLowerCase(),

);

}).toList();

}

Future<void> _getData() async {

if (isLoading || !hasMore) return;

setState(() {

isLoading = true;

errorMessage = null;

});

try {

final data = await AnimeService.getAllData(offset: offset);

if (!mounted) return;

setState(() {

animes.addAll(data);

offset += data.length;

if (data.length < pageSize) {

hasMore = false;

}

});

} on ApiException catch (e) {

if (!mounted) return;

setState(() {

errorMessage = e.message;

});

} finally {

if (mounted) {

setState(() {

isLoading = false;

});

}

}

}

void _onScroll() {

if (!_scrollController.hasClients) return;

if (_scrollController.position.extentAfter < 200) {

_getData();

}

}

Future<void> _logout() async {

await AuthService.logout();

if (!mounted) return;

context.go('/login');

}

@override

void initState() {

super.initState();

_scrollController.addListener(_onScroll);

_getData();

}

@override

void dispose() {

_scrollController.removeListener(_onScroll);

_scrollController.dispose();

_searchController.dispose();

super.dispose();

}

@override

Widget build(BuildContext context) {

final displayedAnimes = filteredAnimes;

return Scaffold(

appBar: AppBar(

title: const Text('My Anime'),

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

context.go('/fav');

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

body: Column(

children: [

Padding(

padding: const EdgeInsets.all(12),

child: TextField(

controller: _searchController,
  decoration: InputDecoration(

    hintText: 'Search anime...',

    prefixIcon: const Icon(Icons.search),

    suffixIcon: IconButton(

      icon: const Icon(Icons.clear),

      onPressed: () {

        _searchController.clear();

        setState(() {

          searchQuery = '';

        });

      },

    ),

    border: OutlineInputBorder(

      borderRadius: BorderRadius.circular(12),

    ),

  ),

  onChanged: (value) {

    setState(() {

      searchQuery = value;

    });

  },

),

),

  Expanded(

    child: animes.isEmpty

        ? Center(

      child: isLoading

          ? const CircularProgressIndicator()

          : Column(

        mainAxisSize: MainAxisSize.min,

        children: [

          Text(

            errorMessage ?? 'No data available',

          ),

          const SizedBox(height: 12),

          ElevatedButton(

            onPressed: _getData,

            child: const Text('Retry'),

          ),

        ],

      ),

    )

        : displayedAnimes.isEmpty

        ? const Center(

      child: Text('No anime found'),

    )

        : GridView.builder(

      controller: _scrollController,

      gridDelegate:

      const SliverGridDelegateWithFixedCrossAxisCount(

        crossAxisCount: 3,

      ),

      itemCount: displayedAnimes.length +

          (isLoading && searchQuery.isEmpty ? 1 : 0),

      itemBuilder: (context, index) {

        if (index == displayedAnimes.length) {

          return const Center(

            child: CircularProgressIndicator(),

          );

        }

        return AnimeCard(

          anime: displayedAnimes[index],

        );

      },

    ),

  ),

],

),

);

}

}