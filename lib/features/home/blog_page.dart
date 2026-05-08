import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BlogPage extends StatelessWidget {
  const BlogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B1020), Color(0xFF121B33), Color(0xFF09101A)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/'),
                        child: const Text(
                          'ASTEAI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => context.go('/'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Blog',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Insights, tips, and stories from the ASTEAI community',
                    style: TextStyle(
                      color: Color(0xFFD3DBEA),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Featured Article
                  const Text(
                    'Featured',
                    style: TextStyle(
                      color: Color(0xFF60A5FA),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _BlogCard(
                    title: 'Building Trust in Remote Work',
                    excerpt: 'How verification, transparency, and clear communication create the foundation for successful remote collaborations.',
                    author: 'Sarah Chen',
                    date: 'May 5, 2024',
                    readTime: '5 min read',
                  ),
                  const SizedBox(height: 32),
                  // Recent Articles
                  const Text(
                    'Recent Articles',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _BlogCard(
                    title: 'Expert Tips: How to Write a Winning Proposal',
                    excerpt: 'Stand out from the competition with these tried-and-tested strategies.',
                    author: 'Marcus Rodriguez',
                    date: 'May 1, 2024',
                    readTime: '7 min read',
                  ),
                  const SizedBox(height: 12),
                  const _BlogCard(
                    title: 'Buyer\'s Guide: Finding the Right Expert for Your Project',
                    excerpt: 'Navigate the marketplace with confidence and find professionals that match your needs.',
                    author: 'Emily Watson',
                    date: 'April 28, 2024',
                    readTime: '6 min read',
                  ),
                  const SizedBox(height: 12),
                  const _BlogCard(
                    title: 'Success Stories: From Proposal to Partnership',
                    excerpt: 'Learn how buyers and experts built lasting professional relationships on ASTEAI.',
                    author: 'The ASTEAI Team',
                    date: 'April 24, 2024',
                    readTime: '8 min read',
                  ),
                  const SizedBox(height: 12),
                  const _BlogCard(
                    title: 'Why Clear Communication Matters',
                    excerpt: 'Discover the role of transparent communication in project success.',
                    author: 'David Lee',
                    date: 'April 20, 2024',
                    readTime: '5 min read',
                  ),
                  const SizedBox(height: 12),
                  const _BlogCard(
                    title: 'Managing Project Scope Effectively',
                    excerpt: 'Prevent scope creep and keep your projects on track with these strategies.',
                    author: 'Jessica Brown',
                    date: 'April 16, 2024',
                    readTime: '6 min read',
                  ),
                  const SizedBox(height: 32),
                  // CTA
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF17233E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stay Updated',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Get the latest articles delivered to your inbox',
                          style: TextStyle(
                            color: Color(0xFFD3DBEA),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Enter your email',
                                  hintStyle: const TextStyle(color: Color(0xFF9BA8C1)),
                                  filled: true,
                                  fillColor: const Color(0xFF0B1020),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4),
                                    borderSide: const BorderSide(color: Color(0xFF384860)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(4),
                                    borderSide: const BorderSide(color: Color(0xFF60A5FA)),
                                  ),
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              child: const Text('Subscribe'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BlogCard extends StatelessWidget {
  final String title;
  final String excerpt;
  final String author;
  final String date;
  final String readTime;

  const _BlogCard({
    required this.title,
    required this.excerpt,
    required this.author,
    required this.date,
    required this.readTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF17233E),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              excerpt,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFD3DBEA),
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author,
                      style: const TextStyle(
                        color: Color(0xFF60A5FA),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      style: const TextStyle(
                        color: Color(0xFF9BA8C1),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Text(
                  readTime,
                  style: const TextStyle(
                    color: Color(0xFF9BA8C1),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
