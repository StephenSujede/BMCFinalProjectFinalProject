import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sample_demo/providers/cart_provider.dart';
import 'package:sample_demo/screens/cart_screen.dart';
import 'package:sample_demo/screens/product_detail_screen.dart';
import 'package:sample_demo/screens/admin_panel_screen.dart';
import 'package:sample_demo/widgets/product_cart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sample_demo/screens/order_history_screen.dart';
import 'package:sample_demo/screens/profile_screen.dart';
import 'package:sample_demo/screens/chat_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sample_demo/screens/notifications_screen.dart';
import 'dart:math' as math;

const Color kDeepBurgundy = Color(0xFF6B1C3D);
const Color kChampagneGold = Color(0xFFD4AF37);
const Color kCharcoal = Color(0xFF2C2C2C);
const Color kCreamWhite = Color(0xFFFAF8F3);
const Color kSoftGray = Color(0xFFE8E4DD);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late AnimationController _animationController;
  late Animation<double> _buttonAnimation;
  late Animation<double> _translateButton;
  bool _isMenuOpen = false;

  // Search and filter state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedSortBy = 'newest';
  String _selectedCategory = 'All'; // NEW: Category filter
  RangeValues _priceRange = const RangeValues(0, 10000);
  final double _maxPrice = 10000;

  // NEW: Categories list
  final List<String> _categories = [
    'All',
    'Wine',
    'Whiskey',
    'Vodka',
    'Rum',
    'Gin',
    'Tequila',
    'Brandy',
    'Beer',
    'Champagne',
    'Liqueur',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserRole();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _buttonAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _translateButton = Tween<double>(
      begin: 80.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = (doc.data()!['role'] ?? 'user') as String;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching user role: $e');
      }
    }
  }

  void _toggleMenu() {
    setState(() {
      _isMenuOpen = !_isMenuOpen;
      if (_isMenuOpen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: const BoxDecoration(
              color: kCreamWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kCharcoal.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter & Sort',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: kCharcoal,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            _selectedSortBy = 'newest';
                            _priceRange = const RangeValues(0, 10000);
                          });
                          setState(() {
                            _selectedSortBy = 'newest';
                            _priceRange = const RangeValues(0, 10000);
                          });
                        },
                        child: Text(
                          'Reset',
                          style: GoogleFonts.lato(
                            color: kDeepBurgundy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sort By',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: kCharcoal,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildFilterChip('Newest First', 'newest', setModalState),
                            _buildFilterChip('Price: Low to High', 'price_low', setModalState),
                            _buildFilterChip('Price: High to Low', 'price_high', setModalState),
                            _buildFilterChip('Name: A-Z', 'name_asc', setModalState),
                            _buildFilterChip('Name: Z-A', 'name_desc', setModalState),
                          ],
                        ),

                        const SizedBox(height: 32),

                        Text(
                          'Price Range',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: kCharcoal,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₱${_priceRange.start.toInt()}',
                              style: GoogleFonts.lato(
                                fontSize: 14,
                                color: kDeepBurgundy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '₱${_priceRange.end.toInt()}',
                              style: GoogleFonts.lato(
                                fontSize: 14,
                                color: kDeepBurgundy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        RangeSlider(
                          values: _priceRange,
                          min: 0,
                          max: _maxPrice,
                          divisions: 20,
                          activeColor: kDeepBurgundy,
                          inactiveColor: kSoftGray,
                          onChanged: (RangeValues values) {
                            setModalState(() {
                              _priceRange = values;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: kCharcoal.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kDeepBurgundy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'APPLY FILTERS',
                        style: GoogleFonts.lato(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, StateSetter setModalState) {
    final isSelected = _selectedSortBy == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setModalState(() {
          _selectedSortBy = value;
        });
        setState(() {
          _selectedSortBy = value;
        });
      },
      backgroundColor: Colors.white,
      selectedColor: kDeepBurgundy.withOpacity(0.15),
      checkmarkColor: kDeepBurgundy,
      labelStyle: GoogleFonts.lato(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isSelected ? kDeepBurgundy : kCharcoal.withOpacity(0.7),
      ),
      side: BorderSide(
        color: isSelected ? kDeepBurgundy : kSoftGray,
        width: isSelected ? 2 : 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  // NEW: Method to count products by category
  Map<String, int> _getCategoryCounts(List<QueryDocumentSnapshot> products) {
    Map<String, int> counts = {};
    for (var category in _categories) {
      counts[category] = 0;
    }

    for (var product in products) {
      final data = product.data() as Map<String, dynamic>;
      final category = data['category'] ?? 'Other';

      counts['All'] = (counts['All'] ?? 0) + 1;

      if (counts.containsKey(category)) {
        counts[category] = (counts[category] ?? 0) + 1;
      }
    }

    return counts;
  }

  List<QueryDocumentSnapshot> _filterAndSortProducts(List<QueryDocumentSnapshot> products) {
    var filteredProducts = products.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['name'] ?? '').toString().toLowerCase();
      final description = (data['description'] ?? '').toString().toLowerCase();
      final price = (data['price'] ?? 0).toDouble();
      final category = (data['category'] ?? '').toString();

      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!name.contains(query) && !description.contains(query)) {
          return false;
        }
      }

      // NEW: Category filter
      if (_selectedCategory != 'All' && category != _selectedCategory) {
        return false;
      }

      if (price < _priceRange.start || price > _priceRange.end) {
        return false;
      }

      return true;
    }).toList();

    filteredProducts.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;

      switch (_selectedSortBy) {
        case 'price_low':
          return (aData['price'] ?? 0).compareTo(bData['price'] ?? 0);
        case 'price_high':
          return (bData['price'] ?? 0).compareTo(aData['price'] ?? 0);
        case 'name_asc':
          return (aData['name'] ?? '').toString().compareTo((bData['name'] ?? '').toString());
        case 'name_desc':
          return (bData['name'] ?? '').toString().compareTo((aData['name'] ?? '').toString());
        case 'newest':
        default:
          final aTime = aData['createdAt'] as Timestamp?;
          final bTime = bData['createdAt'] as Timestamp?;
          if (aTime == null || bTime == null) return 0;
          return bTime.compareTo(aTime);
      }
    });

    return filteredProducts;
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_selectedSortBy != 'newest') count++;
    if (_selectedCategory != 'All') count++; // NEW: Count category filter
    if (_priceRange.start > 0 || _priceRange.end < _maxPrice) count++;
    return count;
  }

  // NEW: Category chip builder
  Widget _buildCategoryChip(String category, int count, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
            colors: [kDeepBurgundy, kDeepBurgundy.withOpacity(0.8)],
          )
              : null,
          color: isSelected ? null : kCreamWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? kDeepBurgundy : kSoftGray,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: kDeepBurgundy.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              category,
              style: GoogleFonts.lato(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : kCharcoal,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.25)
                    : kChampagneGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: GoogleFonts.lato(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : kDeepBurgundy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCreamWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Image.asset(
              'assets/images/wine_logo.png',
              height: 36,
            ),
            const SizedBox(height: 2),
            Text(
              'FOXSLY VINEYARD VIEW',
              style: GoogleFonts.lato(
                fontSize: 10,
                fontWeight: FontWeight.w400,
                letterSpacing: 2.5,
                color: kCharcoal.withOpacity(0.6),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  kChampagneGold.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined, size: 24),
                    color: kCharcoal,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CartScreen(),
                        ),
                      );
                    },
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: kDeepBurgundy,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          cart.itemCount.toString(),
                          style: GoogleFonts.lato(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Search and Filter Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: kCharcoal.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: kCreamWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kSoftGray),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                          style: GoogleFonts.lato(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Search wines & spirits...',
                            hintStyle: GoogleFonts.lato(
                              color: kCharcoal.withOpacity(0.5),
                              fontSize: 14,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: kCharcoal.withOpacity(0.5),
                              size: 22,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: kCharcoal.withOpacity(0.5),
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Stack(
                      children: [
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: kDeepBurgundy,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: kDeepBurgundy.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.tune, color: Colors.white, size: 22),
                            onPressed: _showFilterBottomSheet,
                          ),
                        ),
                        if (_getActiveFilterCount() > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: kChampagneGold,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Text(
                                _getActiveFilterCount().toString(),
                                style: GoogleFonts.lato(
                                  color: kCharcoal,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Header section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: kCharcoal.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Curated Collection',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: kCharcoal,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [kChampagneGold, kChampagneGold.withOpacity(0)],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Premium wines & spirits',
                          style: GoogleFonts.lato(
                            fontSize: 14,
                            color: kCharcoal.withOpacity(0.6),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // NEW: Category Filter Section
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox.shrink();
                  }

                  final allProducts = snapshot.data!.docs;
                  final categoryCounts = _getCategoryCounts(allProducts);

                  return Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: kCharcoal.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final count = categoryCounts[category] ?? 0;
                        final isSelected = _selectedCategory == category;

                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: _buildCategoryChip(category, count, isSelected),
                        );
                      },
                    ),
                  );
                },
              ),

              // Product grid
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('products')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: kDeepBurgundy,
                          strokeWidth: 2,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 48, color: kCharcoal.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            Text(
                              'Something went wrong',
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                color: kCharcoal.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.wine_bar_outlined,
                              size: 64,
                              color: kCharcoal.withOpacity(0.2),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No products available',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                color: kCharcoal.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Check back soon for new arrivals',
                              style: GoogleFonts.lato(
                                fontSize: 14,
                                color: kCharcoal.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final allProducts = snapshot.data!.docs;
                    final filteredProducts = _filterAndSortProducts(allProducts);

                    if (filteredProducts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: kCharcoal.withOpacity(0.2),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No results found',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                                color: kCharcoal.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your search or filters',
                              style: GoogleFonts.lato(
                                fontSize: 14,
                                color: kCharcoal.withOpacity(0.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(20.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.68,
                      ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final productDoc = filteredProducts[index];
                        final productData = productDoc.data() as Map<String, dynamic>;

                        return ProductCard(
                          productName: productData['name'] ?? '',
                          price: (productData['price'] ?? 0).toDouble(),
                          imageUrl: productData['imageUrl'] ?? '',
                          category: productData['category'],
                          alcoholContent: productData['alcoholContent'],
                          volume: productData['volume'],
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ProductDetailScreen(
                                  product: productData,
                                  productId: productDoc.id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),

          if (_isMenuOpen)
            GestureDetector(
              onTap: _toggleMenu,
              child: Container(
                color: Colors.black.withOpacity(0.3),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _translateButton.value * 5),
                child: Transform.scale(
                  scale: _buttonAnimation.value,
                  child: Opacity(
                    opacity: _buttonAnimation.value,
                    child: _isMenuOpen
                        ? _buildSpeedDialButton(
                      icon: Icons.notifications_outlined,
                      label: 'Notifications',
                      onPressed: () {
                        _toggleMenu();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const NotificationsScreen(),
                          ),
                        );
                      },
                    )
                        : const SizedBox.shrink(),
                  ),
                ),
              );
            },
          ),

          if (_isMenuOpen) const SizedBox(height: 12),

          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _translateButton.value * 4),
                child: Transform.scale(
                  scale: _buttonAnimation.value,
                  child: Opacity(
                    opacity: _buttonAnimation.value,
                    child: _isMenuOpen
                        ? _buildSpeedDialButton(
                      icon: Icons.receipt_long_outlined,
                      label: 'My Orders',
                      onPressed: () {
                        _toggleMenu();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const OrderHistoryScreen(),
                          ),
                        );
                      },
                    )
                        : const SizedBox.shrink(),
                  ),
                ),
              );
            },
          ),

          if (_isMenuOpen) const SizedBox(height: 12),

          if (_userRole == 'admin')
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _translateButton.value * 3),
                  child: Transform.scale(
                    scale: _buttonAnimation.value,
                    child: Opacity(
                      opacity: _buttonAnimation.value,
                      child: _isMenuOpen
                          ? _buildSpeedDialButton(
                        icon: Icons.admin_panel_settings_outlined,
                        label: 'Admin Panel',
                        color: kDeepBurgundy,
                        onPressed: () {
                          _toggleMenu();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AdminPanelScreen(),
                            ),
                          );
                        },
                      )
                          : const SizedBox.shrink(),
                    ),
                  ),
                );
              },
            ),

          if (_isMenuOpen && _userRole == 'admin') const SizedBox(height: 12),

          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _translateButton.value * 2),
                child: Transform.scale(
                  scale: _buttonAnimation.value,
                  child: Opacity(
                    opacity: _buttonAnimation.value,
                    child: _isMenuOpen
                        ? _buildSpeedDialButton(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      onPressed: () {
                        _toggleMenu();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                      },
                    )
                        : const SizedBox.shrink(),
                  ),
                ),
              );
            },
          ),

          if (_isMenuOpen) const SizedBox(height: 12),

          if (_userRole == 'user')
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _translateButton.value * 1),
                  child: Transform.scale(
                    scale: _buttonAnimation.value,
                    child: Opacity(
                      opacity: _buttonAnimation.value,
                      child: _isMenuOpen
                          ? StreamBuilder<DocumentSnapshot>(
                        stream: _firestore.collection('chats').doc(_currentUser!.uid).snapshots(),
                        builder: (context, snapshot) {
                          int unreadCount = 0;
                          if (snapshot.hasData && snapshot.data!.exists) {
                            final data = snapshot.data!.data();
                            if (data != null) {
                              unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
                            }
                          }

                          return _buildSpeedDialButton(
                            icon: Icons.support_agent,
                            label: 'Contact Admin',
                            badge: unreadCount > 0 ? unreadCount : null,
                            onPressed: () {
                              _toggleMenu();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    chatRoomId: _currentUser!.uid,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      )
                          : const SizedBox.shrink(),
                    ),
                  ),
                );
              },
            ),

          if (_isMenuOpen) const SizedBox(height: 16),

          FloatingActionButton(
            backgroundColor: kDeepBurgundy,
            foregroundColor: Colors.white,
            elevation: 4,
            onPressed: _toggleMenu,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _buttonAnimation.value * math.pi / 4,
                  child: Icon(
                    _isMenuOpen ? Icons.close : Icons.menu,
                    size: 28,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedDialButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? color,
    int? badge,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: kCharcoal.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: GoogleFonts.lato(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: kCharcoal,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color ?? kCharcoal, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: kCharcoal.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(icon, color: color ?? kCharcoal, size: 24),
                onPressed: onPressed,
              ),
            ),
            if (badge != null)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kChampagneGold,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    badge.toString(),
                    style: GoogleFonts.lato(
                      color: kCharcoal,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}