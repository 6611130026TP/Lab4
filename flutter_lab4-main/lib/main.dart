import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Book Grid Responsive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const BookGridPage(),
    );
  }
}

/// โมเดลข้อมูลหนังสือ
class Book {
  final String id;
  final String title;
  final String author;
  final double price;
  final String imageUrl;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.imageUrl,
  });
}

/// รายการตัวอย่างหนังสือ 6 เล่ม
final List<Book> sampleBooks = const [
  Book(
    id: 'b1',
    title: 'The Midnight Library',
    author: 'Matt Haig',
    price: 320.0,
    imageUrl:
        'https://images.unsplash.com/photo-1544937954-71c6e6e6b2d8?auto=format&fit=crop&w=800&q=80',
  ),
  Book(
    id: 'b2',
    title: 'Atomic Habits',
    author: 'James Clear',
    price: 390.0,
    imageUrl:
        'https://images.unsplash.com/photo-1529651737248-0c3f3d2b3d49?auto=format&fit=crop&w=800&q=80',
  ),
  Book(
    id: 'b3',
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    price: 250.0,
    imageUrl:
        'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=800&q=80',
  ),
  Book(
    id: 'b4',
    title: 'Norwegian Wood',
    author: 'Haruki Murakami',
    price: 300.0,
    imageUrl:
        'https://images.unsplash.com/photo-1516979187457-637abb4f9353?auto=format&fit=crop&w=800&q=80',
  ),
  Book(
    id: 'b5',
    title: 'Thinking, Fast and Slow',
    author: 'Daniel Kahneman',
    price: 450.0,
    imageUrl:
        'https://images.unsplash.com/photo-1507842217343-583bb7270b66?auto=format&fit=crop&w=800&q=80',
  ),
  Book(
    id: 'b6',
    title: 'Sapiens',
    author: 'Yuval Noah Harari',
    price: 520.0,
    imageUrl:
        'https://images.unsplash.com/photo-1526318472351-c75fcf070e3f?auto=format&fit=crop&w=800&q=80',
  ),
];

class BookGridPage extends StatefulWidget {
  const BookGridPage({super.key});

  @override
  State<BookGridPage> createState() => _BookGridPageState();
}

class _BookGridPageState extends State<BookGridPage> {
  Book? _selectedBook;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final bool isNarrow = maxWidth < 600;
        final bool isMedium = maxWidth >= 600 && maxWidth < 900;
        final bool isWide = maxWidth >= 900;

        int crossAxisCount;
        if (isNarrow) {
          crossAxisCount = 1;
        } else if (isMedium) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 3;
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Bookstore')),
          body: isWide && _selectedBook != null
              ? _buildWideLayoutWithDetail(crossAxisCount)
              : _buildGridOnly(crossAxisCount),
        );
      },
    );
  }

  Widget _buildGridOnly(int crossAxisCount) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: sampleBooks.length,
      itemBuilder: (context, index) {
        final book = sampleBooks[index];
        return BookCard(
          book: book,
          onTap: () {
            setState(() {
              _selectedBook = book;
            });
            if (MediaQuery.of(context).size.width < 900) {
              _showBookDetail(context, book);
            }
          },
        );
      },
    );
  }

  Widget _buildWideLayoutWithDetail(int crossAxisCount) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: sampleBooks.length,
            itemBuilder: (context, index) {
              final book = sampleBooks[index];
              final bool isSelected = _selectedBook?.id == book.id;

              return Stack(
                children: [
                  BookCard(
                    book: book,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedBook = book;
                      });
                    },
                  ),
                  if (isSelected)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),

        const VerticalDivider(width: 1),

        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _BookDetailPanel(book: _selectedBook!),
          ),
        ),
      ],
    );
  }

  void _showBookDetail(BuildContext context, Book book) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(child: _BookDetailPanel(book: book)),
        ),
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final bool isSelected;

  const BookCard({
    required this.book,
    required this.onTap,
    this.isSelected = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isSelected ? 8 : 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.grey[200],
                child: Image.network(
                  book.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.book)),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    book.author,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    '${book.price.toStringAsFixed(0)} THB',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookDetailPanel extends StatelessWidget {
  final Book book;

  const _BookDetailPanel({required this.book});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          book.title,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            book.imageUrl,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: double.infinity,
                height: 200,
                color: Colors.grey[300],
                child: const Center(child: Icon(Icons.book)),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        Row(
          children: [
            Text(book.author),
            const SizedBox(width: 8),
            Text(
              '${book.price.toStringAsFixed(0)} THB',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        Text(
          'Description',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'This is a sample description for ${book.title}. You can replace this with any text or real data. It highlights key points about the book and why readers will enjoy it.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Added to cart: ${book.title}')),
              );
            },
            child: const Text('Buy Now'),
          ),
        ),
      ],
    );
  }
}
