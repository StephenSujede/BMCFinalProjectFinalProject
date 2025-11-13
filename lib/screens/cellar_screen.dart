import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cellar_provider.dart';
import '../models/cellar_item.dart';
import 'cellar_detail_screen.dart';
import 'add_to_cellar_screen.dart';

// Import your color constants
const Color kDeepBurgundy = Color(0xFF6B1C3D);
const Color kChampagneGold = Color(0xFFD4AF37);
const Color kCharcoal = Color(0xFF2C2C2C);
const Color kCreamWhite = Color(0xFFFAF8F3);
const Color kSoftGray = Color(0xFFE8E4DD);
const Color kRoseGold = Color(0xFFB76E79);

class CellarScreen extends StatefulWidget {
  const CellarScreen({super.key});

  @override
  State<CellarScreen> createState() => _CellarScreenState();
}

class _CellarScreenState extends State<CellarScreen> {
  String _selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wine Cellar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddToCellarScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<CellarProvider>(
        builder: (context, cellarProvider, child) {
          // Get filtered items
          List<CellarItem> displayItems;
          if (_searchQuery.isNotEmpty) {
            displayItems = cellarProvider.searchItems(_searchQuery);
          } else if (_selectedFilter == 'Wine') {
            displayItems = cellarProvider.getItemsByType('wine');
          } else if (_selectedFilter == 'Spirit') {
            displayItems = cellarProvider.getItemsByType('spirit');
          } else {
            displayItems = cellarProvider.items;
          }

          return Column(
            children: [
              // Statistics Card
              _buildStatisticsCard(cellarProvider),

              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search wines & spirits...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    _buildFilterChip('All', cellarProvider.items.length),
                    const SizedBox(width: 8),
                    _buildFilterChip('Wine', cellarProvider.wineCount),
                    const SizedBox(width: 8),
                    _buildFilterChip('Spirit', cellarProvider.spiritCount),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Item List
              Expanded(
                child: displayItems.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: displayItems.length,
                        itemBuilder: (context, index) {
                          return _buildCellarItemCard(
                            context,
                            displayItems[index],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatisticsCard(CellarProvider provider) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  'Total Bottles',
                  provider.totalBottles.toString(),
                  Icons.wine_bar,
                ),
                _buildStatItem(
                  'Collection Value',
                  '₱${NumberFormat('#,##0.00').format(provider.totalValue)}',
                  Icons.account_balance_wallet,
                ),
              ],
            ),
            if (provider.approachingPeakItems.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.schedule, color: kChampagneGold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${provider.approachingPeakItems.length} bottle(s) approaching optimal drinking window',
                      style: const TextStyle(
                        color: kChampagneGold,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: kDeepBurgundy, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: kCharcoal,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: kCharcoal.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return FilterChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = label;
          _searchQuery = '';
          _searchController.clear();
        });
      },
      backgroundColor: Colors.white,
      selectedColor: kDeepBurgundy.withOpacity(0.1),
      checkmarkColor: kDeepBurgundy,
      labelStyle: TextStyle(
        color: isSelected ? kDeepBurgundy : kCharcoal,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? kDeepBurgundy : kSoftGray,
      ),
    );
  }

  Widget _buildCellarItemCard(BuildContext context, CellarItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CellarDetailScreen(item: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image placeholder
              Container(
                width: 60,
                height: 80,
                decoration: BoxDecoration(
                  color: kSoftGray,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: item.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.wine_bar,
                            color: kCharcoal,
                          ),
                        ),
                      )
                    : const Icon(Icons.wine_bar, color: kCharcoal),
              ),
              const SizedBox(width: 16),
              // Item details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: kCharcoal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (item.vintage != null)
                      Text(
                        'Vintage: ${item.vintage}',
                        style: TextStyle(
                          fontSize: 13,
                          color: kCharcoal.withOpacity(0.7),
                        ),
                      ),
                    if (item.region != null)
                      Text(
                        item.region!,
                        style: TextStyle(
                          fontSize: 13,
                          color: kCharcoal.withOpacity(0.7),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: kDeepBurgundy.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${item.quantity} bottle${item.quantity > 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: kDeepBurgundy,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (item.isApproachingPeak)
                          const Icon(
                            Icons.schedule,
                            color: kChampagneGold,
                            size: 16,
                          ),
                        if (item.isPastPeak)
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: kRoseGold,
                            size: 16,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: kCharcoal),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.wine_bar_outlined,
            size: 80,
            color: kCharcoal.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'No items found'
                : 'Your cellar is empty',
            style: TextStyle(
              fontSize: 18,
              color: kCharcoal.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try a different search term'
                : 'Start adding wines and spirits to track your collection',
            style: TextStyle(
              fontSize: 14,
              color: kCharcoal.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (_searchQuery.isEmpty)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddToCellarScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('ADD TO CELLAR'),
            ),
        ],
      ),
    );
  }
}