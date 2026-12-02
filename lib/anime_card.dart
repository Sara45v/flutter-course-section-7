import 'package:flutter/material.dart';

import 'package:myanime_1/anime.dart';

import 'package:myanime_1/favorite_service.dart';

class AnimeCard extends StatefulWidget {

  final Anime anime;

  final VoidCallback? onFavoriteChanged;

  const AnimeCard({

    super.key,

    required this.anime,

    this.onFavoriteChanged,

  });

  @override

  State<AnimeCard> createState() => _AnimeCardState();

}

class _AnimeCardState extends State<AnimeCard> {

bool isFavorite = false;

bool isUpdating = false;

@override

void initState() {

super.initState();

_loadFavorite();

}

Future<void> _loadFavorite() async {

try {

final favorites = await FavoriteService.getFavorites();

if (!mounted) return;

setState(() {

isFavorite = favorites.any(

(item) => item.id == widget.anime.id,

);

});

} catch (_) {}

}

Future<void> _toggleFavorite() async {

if (isUpdating) return;

setState(() {

isUpdating = true;

});

try {

if (isFavorite) {

await FavoriteService.removeFavorite(widget.anime.id);

} else {

await FavoriteService.addFavorite(widget.anime);

}

if (!mounted) return;

setState(() {

isFavorite = !isFavorite;

});

widget.onFavoriteChanged?.call();

ScaffoldMessenger.of(context).showSnackBar(

SnackBar(

content: Text(

isFavorite

? 'Added to Favorites'

: 'Removed from Favorites',

),

duration: const Duration(seconds: 1),

),

);

} catch (_) {

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(

const SnackBar(

content: Text('Could not update Favorites'),

),

);

} finally {

if (mounted) {

setState(() {

isUpdating = false;

});

}

}

}

@override

Widget build(BuildContext context) {

final anime = widget.anime;

final height = MediaQuery.of(context).size.height;

final width = MediaQuery.of(context).size.width;

return Container(

width: height / 4,

padding: const EdgeInsets.all(5),

decoration: BoxDecoration(

borderRadius: BorderRadius.circular(8),

color: Theme.of(context).colorScheme.onPrimary,

border: Border.all(

color: Theme.of(context).colorScheme.primary,

),

),

child: Column(

children: [

Stack(

children: [

anime.image.isNotEmpty

? Image.network(

anime.image,

fit: BoxFit.cover,

width: width / 4,

height: height / 4,

webHtmlElementStrategy:

WebHtmlElementStrategy.prefer,

errorBuilder: (context, error, stackTrace) {

return Container(

width: width / 4,

height: height / 4,

color: Colors.grey.shade300,

child: const Icon(

Icons.image_not_supported,

size: 45,

color: Colors.grey,

),

);

},

)

: Container(

width: width / 4,

height: height / 4,

color: Colors.grey.shade300,

child: const Icon(

Icons.image_not_supported,

size: 45,

color: Colors.grey,

),

),

Positioned(

top: 10,

left: 10,

child: IconButton(

style: IconButton.styleFrom(

backgroundColor: Colors.white,
  padding: const EdgeInsets.all(3),

),

  onPressed: isUpdating ? null : _toggleFavorite,

  icon: Icon(

    isFavorite

        ? Icons.favorite

        : Icons.favorite_border,

    color: Colors.red,

  ),

),

),

  Positioned(

    top: 10,

    right: 10,

    child: Container(

      decoration: BoxDecoration(

        borderRadius: BorderRadius.circular(5),

        border: Border.all(color: Colors.red),

        color: Colors.red,

      ),

      child: Text(

        anime.rating,

        style: const TextStyle(

          color: Colors.black,

          fontSize: 18,

        ),

      ),

    ),

  ),

],

),

  Text(anime.name),

  Text(

    anime.desc,

    maxLines: 3,

    overflow: TextOverflow.ellipsis,

  ),

],

),

);

}

}