import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const BookApp());

class BookImageCache {
  static final Map<String, String?> _cache = {};

  static String _normalize(String name) => name.trim();

  static Future<String?> findAsset(String name) async {
    final key = _normalize(name);
    if (_cache.containsKey(key)) return _cache[key];

    final variants = <String>{};
    final base = name;
    variants.add(base);
    variants.add(base.replaceAll(' ', '_'));
    variants.add(base.replaceAll(' ', '-'));
    variants.add(base.replaceAll(RegExp(r'[^A-Za-z0-9]'), ''));
    variants.add(base.toLowerCase());
    variants.add(base.toLowerCase().replaceAll(' ', '_'));
    variants.add(base.toLowerCase().replaceAll(' ', '-'));
    variants.add(base.toLowerCase().replaceAll(RegExp(r'[^A-Za-z0-9]'), ''));

    final exts = ['.png', '.jpg', '.jpeg'];
    for (final v in variants) {
      for (final e in exts) {
        final candidate = 'assets/images/$v$e';
        try {
          await rootBundle.load(candidate);
          _cache[key] = candidate;
          return candidate;
        } catch (_) {
          // not found
        }
      }
    }
    _cache[key] = null;
    return null;
  }

  static String? getCached(String name) => _cache[_normalize(name)];

  static Future<void> init(List<String> names) async {
    await Future.wait(names.map((n) => findAsset(n)));
  }
}

class BookImageByName extends StatelessWidget {
  final String name;
  final String? fallbackUrl;
  final BoxFit fit;
  final double? height;

  const BookImageByName(this.name, {this.fallbackUrl, this.fit = BoxFit.cover, this.height, super.key});

  @override
  Widget build(BuildContext context) {
    final cached = BookImageCache.getCached(name);
    if (cached != null) {
      return Image.asset(cached, fit: fit, height: height);
    }

    return FutureBuilder<String?>(
      future: BookImageCache.findAsset(name),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.done && snap.data != null) {
          return Image.asset(snap.data!, fit: fit, height: height);
        }
        if (fallbackUrl != null && (fallbackUrl!.startsWith('http') || fallbackUrl!.startsWith('https'))) {
          return Image.network(fallbackUrl!, fit: fit, height: height);
        }
        return Container(
          color: Colors.grey[300],
          height: height,
          child: const Icon(Icons.image_not_supported, size: 40, color: Colors.black26),
        );
      },
    );
  }
}

class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String coverUrl;
  final String category;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.coverUrl,
    required this.category,
  });
}

const List<Book> sampleBooks = [
  Book(
    id: 'b1',
    title: 'Homelander',
    author: 'Vought',
    description: '''Homelander is the leader of The Seven, the strongest Supe in the world, and the archenemy of Billy Butcher and The Boys. With the face of a movie star and the powers of a god, Homelander is considered the greatest superhero alive. Not only can he fly, but he possesses super strength and super durability far beyond the capacity of other superheroes, super senses (sight, hearing, etc.), X-ray vision, and laser vision.''',
    coverUrl: 'assets/images/Homelander.jpg',
    category: 'Collectible',
  ),
  Book(
    id: 'b2',
    title: 'Soldier Boy',
    author: 'Vought',
    description: '''He was America's first and greatest superhero before Homelander and the former leader of the superhero team Payback. As a young man, Soldier Boy helped good triumph over evil in World War II, widely celebrated as an acclaimed war hero for his efforts. However, it is not made clear how much of that is true, as The Legend claimed that his participation in the war was Vought propaganda whereas Stan Edgar actually claims the opposite by stating that he killed Germans by the dozens. With his superhero team Payback by his side, he was said to have fought for liberty and justice for all until his disappearance during a botched military operation in Nicaragua, with the cover story being that he heroically sacrificed his own life to save America from a nuclear power plant meltdown in 1984.''',
    coverUrl: 'assets/images/SoldierBoy.jpg',
    category: 'Collectible',
  ),
  Book(
    id: 'b3',
    title: 'Black Noir',
    author: 'Vought',
    description: '''He was a mute, darkly-costumed superhero and a member of The Seven. Silent, stealthy, and enigmatic, Black Noir was The Seven’s superpowered ninja. His super strength and heightened senses were matched only by his proficiency in the martial arts. Criminals ran in terror at the mere mention of his name. Little is known about this lethal warrior, other than having trained with a master sensei to become the death dealer he used to be.''',
    coverUrl: 'assets/images/BlackNoir.jpg',
    category: 'Collectible',
  ),
  Book(
    id: 'b4',
    title: 'The Deep',
    author: 'Vought',
    description: '''He is a member of The Seven and an aquatic supe with the ability to breathe underwater and communicate with sea animals.

After defecting from the Church of the Collective, The Deep becomes a favorite on the national talk show circuit with the success of his ghostwritten memoir, Deeper, about his escape from the cult and with his brilliant wife, Cassandra, coaching him along, he’s finally getting the recognition he thinks he deserves. But none of that compares to being a hero in The Seven and he wants back in; really bad.''',
    coverUrl: 'assets/images/TheDeep.jpg',
    category: 'Collectible',
  ),
  Book(
    id: 'b5',
    title: 'A-Train',
    author: 'Vought',
    description: '''He was a speedster who used to be a part of the team known as the Teenage Kix, and was a former member of The Seven. He inadvertently killed Robin Ward, girlfriend of Hughie Campbell, with his powers while high on Compound V. This action led to Hughie becoming his archenemy, ultimately leading him to join The Boys.

A-Train was let go from The Seven, but has since been asked to rejoin, and was the "fastest man in the world". Underneath the cavalier exterior of a celebrity superhero lies the soul of a mortal athlete, with a deep insecurity about staying at the top.''',
    coverUrl: 'assets/images/ATrain.jpg',
    category: 'Collectible',
  ),
];

class BookApp extends StatelessWidget {
  const BookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Seven - The Boys Trading Cards',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[200],
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          bodyMedium: TextStyle(color: Colors.black),
          titleLarge: TextStyle(color: Colors.black),
          titleMedium: TextStyle(color: Colors.black),
        ),
      ),
      home: const LibraryHomePage(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => const BookApp();
}

class LibraryHomePage extends StatefulWidget {
  const LibraryHomePage({super.key});

  @override
  State<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends State<LibraryHomePage> {
  @override
  void initState() {
    super.initState();
    _warmCache();
  }

  Future<void> _warmCache() async {
    await BookImageCache.init(sampleBooks.map((b) => b.title).toList());
    if (!mounted) return;
    for (final b in sampleBooks) {
      final path = BookImageCache.getCached(b.title);
      if (path != null) {
        try {
          await precacheImage(AssetImage(path), context);
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'The Seven - The Boys Trading Cards',
                  style: TextStyle(color: Colors.black),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.deepPurpleAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.black54,
                  indicatorColor: Colors.black,
                  tabs: const [Tab(text: 'About'), Tab(text: 'Collections')],
                ),
              ),
            ),
          ],
          body: const TabBarView(children: [AboutPage(), GalleryPage()]),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _TabBarDelegate(this._tabBar);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Colors.grey[200], child: _tabBar);
  }

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}

class AllBooksPage extends StatelessWidget {
  const AllBooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey('all_books'),
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final book = sampleBooks[index];
              return Column(
                children: [
                  BookTile(book: book),
                  const Divider(height: 1),
                ],
              );
            },
            childCount: sampleBooks.length,
          ),
        ),
      ],
    );
  }
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey('gallery'),
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(8.0),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = sampleBooks[index];
                return BookGridTile(book: book);
              },
              childCount: sampleBooks.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
          ),
        ),
      ],
    );
  }
}

class BookTile extends StatelessWidget {
  final Book book;
  const BookTile({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookDetailPage(book: book))),
        child: ListTile(
          leading: SizedBox(
            width: 56,
            child: ClipRRect(borderRadius: BorderRadius.circular(4), child: BookImageByName(book.title, fallbackUrl: book.coverUrl, fit: BoxFit.cover)),
          ),
          title: Text(book.title),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}

class BookGridTile extends StatelessWidget {
  final Book book;
  const BookGridTile({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookDetailPage(book: book))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
                child: BookImageByName(book.title, fallbackUrl: book.coverUrl, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookDetailPage extends StatelessWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            clipBehavior: Clip.hardEdge,
            child: BookImageByName(book.title, fallbackUrl: book.coverUrl, fit: BoxFit.cover, height: 260),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text('by ${book.author}', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Text(book.description),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('Save'),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share),
                        label: const Text('Share'),
                      ),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey('about'),
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16.0),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              [
                const Text(
                  'The Seven are a team of legendary superheroes owned and managed by Vought International, who are usually supposed to be composed of seven members and generally reside in the Vought Tower. They are also archenemies to the anti-supe vigilante group The Boys and function as the series’s main antagonists.',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
