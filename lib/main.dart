import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const _ink = Color(0xFF20202B);
const _muted = Color(0xFF91909D);
const _paper = Color(0xFFF8F7FA);
const _purple = Color(0xFF7655E8);
const _pink = Color(0xFFFF6F91);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'bloom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(seedColor: _purple),
        fontFamily: 'Roboto',
      ),
      home: const BloomHome(),
    );
  }
}

class SocialPost {
  SocialPost({
    required this.name,
    required this.handle,
    required this.initials,
    required this.avatarColor,
    required this.time,
    required this.caption,
    required this.imageUrl,
    required this.likes,
    required this.comments,
    this.liked = false,
  });

  final String name;
  final String handle;
  final String initials;
  final Color avatarColor;
  final String time;
  final String caption;
  final String? imageUrl;
  final int comments;
  int likes;
  bool liked;
}

class _ComposerResult {
  const _ComposerResult({required this.caption, required this.imageUrl});

  final String caption;
  final String? imageUrl;
}

class BloomHome extends StatefulWidget {
  const BloomHome({super.key});

  @override
  State<BloomHome> createState() => _BloomHomeState();
}

class _BloomHomeState extends State<BloomHome> {
  int _selectedTab = 0;
  String _searchQuery = '';

  final List<SocialPost> _posts = [
    SocialPost(
      name: 'Maya Chen',
      handle: '@mayamakes',
      initials: 'M',
      avatarColor: const Color(0xFFFFB5A7),
      time: '12 min',
      caption: 'A little reminder to take the scenic route sometimes 🌿',
      imageUrl:
          'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=1000&q=85',
      likes: 248,
      comments: 18,
    ),
    SocialPost(
      name: 'Jordan Lee',
      handle: '@jordangoes',
      initials: 'J',
      avatarColor: const Color(0xFFB9C9FF),
      time: '38 min',
      caption: 'Coffee, a good playlist, and absolutely nowhere to be ☕',
      imageUrl:
          'https://images.unsplash.com/photo-1445116572660-236099ec97a0?auto=format&fit=crop&w=1000&q=85',
      likes: 96,
      comments: 7,
    ),
    SocialPost(
      name: 'Amara Okafor',
      handle: '@amaraincolor',
      initials: 'A',
      avatarColor: const Color(0xFFFFD18B),
      time: '1 hr',
      caption: 'Made something just because it makes me happy 🎨',
      imageUrl:
          'https://images.unsplash.com/photo-1541961017774-22349e4a1262?auto=format&fit=crop&w=1000&q=85',
      likes: 421,
      comments: 32,
    ),
  ];

  final List<_Story> _stories = const [
    _Story('Your story', 'Y', Color(0xFFBBA7FF), isOwn: true),
    _Story('Sofia', 'S', Color(0xFFFFAFA0), isLive: true),
    _Story('Noah', 'N', Color(0xFF8ECFC3), isLive: true),
    _Story('Priya', 'P', Color(0xFFFFCC75), isLive: true),
    _Story('Leo', 'L', Color(0xFF91A9F8), isLive: true),
    _Story('Zara', 'Z', Color(0xFFE99CC4), isLive: true),
  ];

  List<SocialPost> get _visiblePosts {
    if (_selectedTab != 1 || _searchQuery.trim().isEmpty) return _posts;
    final query = _searchQuery.toLowerCase().trim();
    return _posts
        .where(
          (post) =>
              post.name.toLowerCase().contains(query) ||
              post.handle.toLowerCase().contains(query) ||
              post.caption.toLowerCase().contains(query),
        )
        .toList();
  }

  void _toggleLike(SocialPost post) {
    setState(() {
      post.liked = !post.liked;
      post.likes += post.liked ? 1 : -1;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _showComposer() async {
    final result = await showModalBottomSheet<_ComposerResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PostComposer(imageUrl: _posts.first.imageUrl),
    );
    if (result != null && mounted) {
      setState(() {
        _posts.insert(
          0,
          SocialPost(
            name: 'You',
            handle: '@you',
            initials: 'Y',
            avatarColor: const Color(0xFFBBA7FF),
            time: 'now',
            caption: result.caption,
            imageUrl: result.imageUrl,
            likes: 0,
            comments: 0,
          ),
        );
        _selectedTab = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(child: _buildPage()),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(21, 12, 21, 8),
      child: Row(
        children: [
          const Text(
            'bloom',
            style: TextStyle(
              color: _ink,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.5,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.local_florist, color: _pink, size: 17),
          const Spacer(),
          _RoundAction(
            icon: Icons.search_rounded,
            onTap: () => setState(() => _selectedTab = 1),
          ),
          const SizedBox(width: 10),
          _RoundAction(
            icon: Icons.chat_bubble_outline_rounded,
            badge: true,
            onTap: () => _showMessage('Your chats are coming soon 💌'),
          ),
        ],
      ),
    );
  }

  Widget _buildPage() {
    switch (_selectedTab) {
      case 1:
        return _buildExplorePage();
      case 3:
        return _buildActivityPage();
      case 4:
        return _buildProfilePage();
      default:
        return _buildHomePage();
    }
  }

  Widget _buildHomePage() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 14),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 2, 22, 14),
          child: Text(
            'A little more you, every day.',
            style: TextStyle(
              color: _muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        _buildStories(),
        const SizedBox(height: 17),
        _buildComposePrompt(),
        const SizedBox(height: 19),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 11),
          child: Row(
            children: [
              const Text(
                'Your little corner',
                style: TextStyle(
                  color: _ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _selectedTab = 1),
                style: TextButton.styleFrom(
                  foregroundColor: _purple,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 30),
                ),
                child: const Text(
                  'Explore',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        for (final post in _posts) _PostCard(post: post, onLike: _toggleLike),
      ],
    );
  }

  Widget _buildStories() {
    return SizedBox(
      height: 102,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 19),
        scrollDirection: Axis.horizontal,
        itemCount: _stories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 17),
        itemBuilder: (context, index) {
          final story = _stories[index];
          return GestureDetector(
            onTap: () => _showMessage(
              story.isOwn
                  ? 'Share a little piece of your day ✨'
                  : '${story.name}’s story is coming up 💜',
            ),
            child: SizedBox(
              width: 58,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: story.isOwn
                          ? null
                          : const LinearGradient(
                              colors: [_pink, _purple, Color(0xFFFFB876)],
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                            ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: _paper,
                        shape: BoxShape.circle,
                      ),
                      child: _Avatar(
                        initials: story.initials,
                        color: story.color,
                        size: 48,
                        showPlus: story.isOwn,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    story.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildComposePrompt() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: _showComposer,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const _Avatar(
                  initials: 'Y',
                  color: Color(0xFFBBA7FF),
                  size: 39,
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Text(
                    'What’s blooming in your world?',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                ),
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EBFF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: _purple,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExplorePage() {
    final posts = _visiblePosts;
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 17, 22, 13),
          child: Text(
            'Find your people',
            style: TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search people or moments',
              prefixIcon: const Icon(Icons.search, color: _muted),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 22, 22, 10),
          child: Text(
            'Made for your feed',
            style: TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (posts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'No moments found yet. Try another search ✨',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted),
            ),
          )
        else
          for (final post in posts) _PostCard(post: post, onLike: _toggleLike),
      ],
    );
  }

  Widget _buildActivityPage() {
    const items = [
      _Activity(
        'Sofia Rivera',
        'loved your latest moment',
        '2 min ago',
        'S',
        Color(0xFFFFAFA0),
        Icons.favorite_rounded,
      ),
      _Activity(
        'Noah Williams',
        'started following you',
        '18 min ago',
        'N',
        Color(0xFF8ECFC3),
        Icons.person_add_alt_1_rounded,
      ),
      _Activity(
        'Priya Shah',
        'loved your latest moment',
        '1 hr ago',
        'P',
        Color(0xFFFFCC75),
        Icons.favorite_rounded,
      ),
      _Activity(
        'Leo Martin',
        'mentioned you in a comment',
        '3 hr ago',
        'L',
        Color(0xFF91A9F8),
        Icons.chat_bubble_rounded,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        const Text(
          'Your people',
          style: TextStyle(
            color: _ink,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Little things happening around you.',
          style: TextStyle(color: _muted, fontSize: 13),
        ),
        const SizedBox(height: 19),
        for (final item in items)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                _Avatar(initials: item.initials, color: item.color, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(color: _ink, fontSize: 13),
                          children: [
                            TextSpan(
                              text: item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(text: ' ${item.action}'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.time,
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Icon(item.icon, color: _pink, size: 19),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProfilePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(21, 18, 21, 24),
      children: [
        const Text(
          'Your space',
          style: TextStyle(
            color: _ink,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [_pink, _purple]),
                ),
                child: const _Avatar(
                  initials: 'Y',
                  color: Color(0xFFBBA7FF),
                  size: 88,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Your name',
                style: TextStyle(
                  color: _ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                '@you · blooming since today',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              const Text(
                'Collecting little moments & good people ✨',
                textAlign: TextAlign.center,
                style: TextStyle(color: _ink, fontSize: 13),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ProfileStat(value: '${_posts.length}', label: 'moments'),
                  const SizedBox(width: 38),
                  const _ProfileStat(value: '128', label: 'friends'),
                  const SizedBox(width: 38),
                  const _ProfileStat(value: '96', label: 'following'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your moments',
                style: TextStyle(
                  color: _ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${_posts.where((post) => post.handle == '@you').length} shared',
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_posts.every((post) => post.handle != '@you'))
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Your first moment is waiting to be shared 🌷',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted),
            ),
          )
        else
          for (final post in _posts.where((post) => post.handle == '@you'))
            _PostCard(post: post, onLike: _toggleLike),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                selected: _selectedTab == 0,
                onTap: () => setState(() => _selectedTab = 0),
              ),
              _NavItem(
                icon: Icons.explore_outlined,
                label: 'Explore',
                selected: _selectedTab == 1,
                onTap: () => setState(() => _selectedTab = 1),
              ),
              GestureDetector(
                onTap: _showComposer,
                child: Container(
                  width: 46,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_purple, Color(0xFF9A68EA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: _purple.withValues(alpha: 0.27),
                        blurRadius: 11,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 27,
                  ),
                ),
              ),
              _NavItem(
                icon: Icons.favorite_border_rounded,
                label: 'Activity',
                selected: _selectedTab == 3,
                onTap: () => setState(() => _selectedTab = 3),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                selected: _selectedTab == 4,
                onTap: () => setState(() => _selectedTab = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostComposer extends StatefulWidget {
  const _PostComposer({required this.imageUrl});

  final String? imageUrl;

  @override
  State<_PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends State<_PostComposer> {
  final _controller = TextEditingController();
  bool _addPhoto = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _publish() {
    final text = _controller.text.trim();
    if (text.isNotEmpty || _addPhoto) {
      Navigator.pop(
        context,
        _ComposerResult(
          caption: text.isEmpty ? 'A moment worth sharing ✨' : text,
          imageUrl: _addPhoto ? widget.imageUrl : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6E4EA),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Share a little ✨',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _publish,
                  child: const Text(
                    'Post',
                    style: TextStyle(
                      color: _purple,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Avatar(
                  initials: 'Y',
                  color: Color(0xFFBBA7FF),
                  size: 42,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    maxLines: 4,
                    minLines: 2,
                    maxLength: 280,
                    decoration: const InputDecoration(
                      hintText: 'What’s blooming in your world?',
                      border: InputBorder.none,
                      counterStyle: TextStyle(color: _muted),
                    ),
                  ),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _addPhoto = !_addPhoto),
              icon: Icon(
                _addPhoto ? Icons.check_circle : Icons.add_photo_alternate,
                color: _purple,
              ),
              label: Text(_addPhoto ? 'Photo added' : 'Add a photo'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _purple,
                side: BorderSide(
                  color: _addPhoto ? _purple : const Color(0xFFE7E2F2),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            if (_addPhoto) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  'https://pin.it/1xFlrP2VO',
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 80,
                    color: const Color(0xFFF0EBFF),
                    alignment: Alignment.center,
                    child: const Icon(Icons.photo_outlined, color: _purple),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post, required this.onLike});

  final SocialPost post;
  final ValueChanged<SocialPost> onLike;

  @override
  Widget build(BuildContext context) {
    final imageUrl = post.imageUrl;
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 12, 11),
            child: Row(
              children: [
                _Avatar(
                  initials: post.initials,
                  color: post.avatarColor,
                  size: 40,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.name,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${post.handle} · ${post.time}',
                        style: const TextStyle(color: _muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('More ways to connect, coming soon ✨'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  icon: const Icon(Icons.more_horiz, color: _muted),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'More options',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 11),
            child: Text(
              post.caption,
              style: const TextStyle(color: _ink, fontSize: 13, height: 1.4),
            ),
          ),
          if (imageUrl != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      height: 220,
                      color: const Color(0xFFF0EBFF),
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        color: _purple,
                        strokeWidth: 2,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 220,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFEDE6FF), Color(0xFFFFE7E6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.photo_outlined,
                      size: 48,
                      color: _purple,
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 5, 12, 6),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => onLike(post),
                  tooltip: post.liked ? 'Unlike post' : 'Like post',
                  icon: Icon(
                    post.liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: post.liked ? _pink : _ink,
                    size: 22,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${post.likes}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 15),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Join ${post.name}’s conversation 💬'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  tooltip: 'Comment',
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: _ink,
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Text(
                  '${post.comments}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Moment ready to share 💌'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  tooltip: 'Share post',
                  icon: const Icon(Icons.send_outlined, color: _ink, size: 19),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Saved to your little corner ✨'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  tooltip: 'Save post',
                  icon: const Icon(
                    Icons.bookmark_border_rounded,
                    color: _ink,
                    size: 21,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.initials,
    required this.color,
    required this.size,
    this.showPlus = false,
  });

  final String initials;
  final Color color;
  final double size;
  final bool showPlus;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [color, Color.lerp(color, Colors.white, 0.38)!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.38,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (showPlus)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: size * 0.36,
                height: size * 0.36,
                decoration: BoxDecoration(
                  color: _purple,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Icon(Icons.add, color: Colors.white, size: size * 0.27),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: _ink),
              if (badge)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: _pink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 57,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? _purple : _muted, size: 21),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: selected ? _purple : _muted,
                fontSize: 9,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: _ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
      ],
    );
  }
}

class _Story {
  const _Story(
    this.name,
    this.initials,
    this.color, {
    this.isOwn = false,
    this.isLive = false,
  });

  final String name;
  final String initials;
  final Color color;
  final bool isOwn;
  final bool isLive;
}

class _Activity {
  const _Activity(
    this.name,
    this.action,
    this.time,
    this.initials,
    this.color,
    this.icon,
  );

  final String name;
  final String action;
  final String time;
  final String initials;
  final Color color;
  final IconData icon;
}
