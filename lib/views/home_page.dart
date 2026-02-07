import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skinfa_library/controllers/auth_controller.dart';
import 'package:skinfa_library/widgets/book_card.dart';
import 'package:skinfa_library/widgets/category_chip.dart';
import 'package:skinfa_library/widgets/search_bar.dart';
import '../models/book.dart';
// import '../models/loan.dart';
// import '../widgets/book_card.dart';
// import '../widgets/category_chip.dart';
// import '../widgets/notification_badge.dart';
// import '../widgets/search_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthController _authController = Get.find<AuthController>();
  // Data dummy untuk contoh
  final List<Book> _featuredBooks = [
    Book(
      id: '1',
      title: 'Atomic Habits',
      author: 'James Clear',
      category: 'Pengembangan Diri',
      coverUrl: 'https://picsum.photos/150/200?random=1',
      availableCopies: 5,
      rating: 4.8,
      isFeatured: true,
    ),
    Book(
      id: '2',
      title: 'Laskar Pelangi',
      author: 'Andrea Hirata',
      category: 'Fiksi',
      coverUrl: 'https://picsum.photos/150/200?random=2',
      availableCopies: 3,
      rating: 4.7,
      isFeatured: true,
    ),
    Book(
      id: '3',
      title: 'Filosofi Teras',
      author: 'Henry Manampiring',
      category: 'Filsafat',
      coverUrl: 'https://picsum.photos/150/200?random=3',
      availableCopies: 2,
      rating: 4.6,
      isFeatured: true,
    ),
  ];

  final List<Book> _recentBooks = [
    Book(
      id: '4',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      category: 'Teknologi',
      coverUrl: 'https://picsum.photos/150/200?random=4',
      availableCopies: 4,
      rating: 4.9,
    ),
    Book(
      id: '5',
      title: 'Bumi Manusia',
      author: 'Pramoedya Ananta Toer',
      category: 'Sejarah',
      coverUrl: 'https://picsum.photos/150/200?random=5',
      availableCopies: 1,
      rating: 4.8,
    ),
  ];

  final List<Loan> _activeLoans = [
    Loan(
      id: '1',
      book: Book(
        id: '6',
        title: 'Dunia Sophie',
        author: 'Jostein Gaarder',
        category: 'Filsafat',
        coverUrl: 'https://picsum.photos/150/200?random=6',
        availableCopies: 0,
      ),
      loanDate: DateTime.now().subtract(const Duration(days: 7)),
      dueDate: DateTime.now().add(const Duration(days: 7)),
      status: 'active',
    ),
  ];

  final List<String> _categories = [
    'Semua',
    'Fiksi',
    'Non-Fiksi',
    'Teknologi',
    'Sejarah',
    'Filsafat',
    'Pengembangan Diri',
  ];

  int _selectedCategoryIndex = 0;
  final int _notificationCount = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.library_books, color: Color(0xFF2c5aa0)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skinfa Library',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                Obx(() {
                  final user = _authController.currentUser.value;
                  return Text(
                    'Selamat datang, ${user?.email ?? 'User'}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  );
                  }),
                ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications),
                if (_notificationCount > 0)
                  Positioned(
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Text(
                        '$_notificationCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              // Navigate to notifications
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.logout
            ),
            onPressed: () async {
              await _authController.logout();
              Get.offAllNamed('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              const LibrarySearchBar(),

              const SizedBox(height: 20),

              // Quick Stats
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      const Color(0xFF4a90e2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      context,
                      icon: Icons.library_books,
                      value: '5',
                      label: 'Dipinjam',
                      color: Colors.white,
                    ),
                    _buildStatItem(
                      context,
                      icon: Icons.access_time,
                      value: '7',
                      label: 'Hari Tersisa',
                      color: Colors.white,
                    ),
                    _buildStatItem(
                      context,
                      icon: Icons.history,
                      value: '12',
                      label: 'Riwayat',
                      color: Colors.white,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Categories
              Text(
                'Kategori',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    return CategoryChip(
                      label: _categories[index],
                      isSelected: _selectedCategoryIndex == index,
                      onTap: () {
                        setState(() {
                          _selectedCategoryIndex = index;
                        });
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              // Featured Books
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rekomendasi',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to all books
                    },
                    child: Row(
                      children: const [
                        Text('Lihat Semua'),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _featuredBooks.length,
                  itemBuilder: (context, index) {
                    return BookCard(
                      book: _featuredBooks[index],
                      isFeatured: true,
                      onTap: () {
                        // Navigate to book detail
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              // Active Loans
              if (_activeLoans.isNotEmpty) ...[
                Text(
                  'Sedang Dipinjam',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: _activeLoans.map((loan) {
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            loan.book.coverUrl,
                            width: 50,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          loan.book.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loan.book.author),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: loan.daysRemaining < 3
                                      ? Colors.red
                                      : Colors.green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Tenggat: ${loan.dueDate.day}/${loan.dueDate.month}/${loan.dueDate.year}',
                                  style: TextStyle(
                                    color: loan.daysRemaining < 3
                                        ? Colors.red
                                        : Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(
                            '${loan.daysRemaining} hari',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                          backgroundColor: loan.daysRemaining < 3
                              ? Colors.red
                              : const Color(0xFF2c5aa0),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Recent Books
              Text(
                'Baru Ditambahkan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemCount: _recentBooks.length,
                itemBuilder: (context, index) {
                  return BookCard(
                    book: _recentBooks[index],
                    onTap: () {
                      // Navigate to book detail
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF2c5aa0),
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Cari',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Koleksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
        onTap: (index) {
          // Handle navigation
        },
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.9),
          ),
        ),
      ],
    );
  }
}