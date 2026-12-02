class Anime {

  final String id;

  final String name;

  final String desc;

  final String image;

  final String rating;

  final int? episodeCount;

  const Anime({

    required this.id,

    required this.name,

    required this.desc,

    required this.image,

    required this.rating,

    this.episodeCount,

  });

  factory Anime.fromJson(Map<String, dynamic> data) {

    // Get attributes safely

    final attributes = data['attributes'] is Map

    ? Map<String, dynamic>.from(data['attributes'])

        : <String, dynamic>{};

    // Get poster image safely

    final posterImage = attributes['posterImage'] is Map

    ? Map<String, dynamic>.from(attributes['posterImage'])

        : <String, dynamic>{};

    // ID

    final id = data['id']?.toString() ?? '';

    // Real anime title

    final title = attributes['canonicalTitle'];

    final name = title is String && title.trim().isNotEmpty

    ? title

        : 'Unknown title';

    // Description

    final description = attributes['description'];

    final desc = description is String && description.trim().isNotEmpty

    ? description

        : 'No description';

    // Image

    final imageUrl = posterImage['medium'];

    final image = imageUrl is String ? imageUrl : '';

    // Rating

    final averageRating = attributes['averageRating'];

    final rating = averageRating == null ||

    averageRating.toString().trim().isEmpty

    ? 'N/A'

        : averageRating.toString();

    // Episode count (number)

    final rawEpisodeCount = attributes['episodeCount'];

    final episodeCount = rawEpisodeCount is num

    ? rawEpisodeCount.toInt()

        : int.tryParse(rawEpisodeCount?.toString() ?? '');

    return Anime(

    id: id,

    name: name,

    desc: desc,

    image: image,

    rating: rating,

    episodeCount: episodeCount,

    );

  }

}
