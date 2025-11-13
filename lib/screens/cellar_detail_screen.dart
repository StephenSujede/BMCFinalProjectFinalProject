import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cellar_provider.dart';
import '../models/cellar_item.dart';

const Color kDeepBurgundy = Color(0xFF6B1C3D);
const Color kChampagneGold = Color(0xFFD4AF37);
const Color kCharcoal = Color(0xFF2C2C2C);
const Color kCreamWhite = Color(0xFFFAF8F3);
const Color kSoftGray = Color(0xFFE8E4DD);
const Color kRoseGold = Color(0xFFB76E79);

class CellarDetailScreen extends StatefulWidget {
  final CellarItem item;

  const CellarDetailScreen({super.key, required this.item});

  @override
  State<CellarDetailScreen> createState() => _CellarDetailScreenState();
}

class _CellarDetailScreenState extends State<CellarDetailScreen> {
  late CellarItem _currentItem;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cellar Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteConfirmation(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Container(
              width: double.infinity,
              height: 300,
              color: kSoftGray,
              child: _currentItem.imageUrl != null
                  ? Image.network(
                      _currentItem.imageUrl!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.wine_bar,
                        size: 100,
                        color: kCharcoal,
                      ),
                    )
                  : const Icon(
                      Icons.wine_bar,
                      size: 100,
                      color: kCharcoal,
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Type
                  Text(
                    _currentItem.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: kCharcoal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: kDeepBurgundy.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _currentItem.type.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: kDeepBurgundy,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Details Grid
                  _buildDetailRow('Quantity', '${_currentItem.quantity} bottles'),
                  _buildDetailRow(
                    'Purchase Price',
                    '₱${NumberFormat('#,##0.00').format(_currentItem.price)} per bottle',
                  ),
                  _buildDetailRow(
                    'Total Value',
                    '₱${NumberFormat('#,##0.00').format(_currentItem.totalValue)}',
                  ),
                  if (_currentItem.vintage != null)
                    _buildDetailRow('Vintage', _currentItem.vintage!),
                  if (_currentItem.producer != null)
                    _buildDetailRow('Producer', _currentItem.producer!),
                  if (_currentItem.region != null)
                    _buildDetailRow('Region', _currentItem.region!),
                  if (_currentItem.location != null)
                    _buildDetailRow('Storage Location', _currentItem.location!),
                  _buildDetailRow(
                    'Added',
                    DateFormat('MMM dd, yyyy').format(_currentItem.addedDate),
                  ),
                  if (_currentItem.drinkByDate != null)
                    _buildDetailRow(
                      'Drink By',
                      DateFormat('MMM dd, yyyy').format(_currentItem.drinkByDate!),
                      isWarning: _currentItem.isPastPeak,
                      isHighlight: _currentItem.isApproachingPeak,
                    ),

                  if (_currentItem.rating != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'Rating: ',
                          style: TextStyle(
                            fontSize: 15,
                            color: kCharcoal.withOpacity(0.7),
                          ),
                        ),
                        ...List.generate(5, (index) {
                          return Icon(
                            index < _currentItem.rating!
                                ? Icons.star
                                : Icons.star_border,
                            color: kChampagneGold,
                            size: 20,
                          );
                        }),
                        const SizedBox(width: 8),
                        Text(
                          '${_currentItem.rating}/5.0',
                          style: const TextStyle(
                            fontSize: 15,
                            color: kCharcoal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (_currentItem.notes != null) ...[
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'Tasting Notes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kCharcoal,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _currentItem.notes!,
                      style: TextStyle(
                        fontSize: 15,
                        color: kCharcoal.withOpacity(0.8),
                        height: 1.5,
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showConsumeDialog(context),
                      icon: const Icon(Icons.local_drink),
                      label: const Text('CONSUME BOTTLES'),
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

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isWarning = false,
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: kCharcoal.withOpacity(0.7),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      color: isWarning
                          ? kRoseGold
                          : isHighlight
                              ? kChampagneGold
                              : kCharcoal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isWarning)
                  const Icon(Icons.warning_amber_rounded, color: kRoseGold, size: 18),
                if (isHighlight)
                  const Icon(Icons.schedule, color: kChampagneGold, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConsumeDialog(BuildContext context) {
    final controller = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Consume Bottles'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available: ${_currentItem.quantity} bottles'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Number of bottles',
                hintText: '1',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(controller.text) ?? 0;
              if (quantity > 0 && quantity <= _currentItem.quantity) {
                try {
                  final provider = context.read<CellarProvider>();
                  await provider.consumeBottles(_currentItem.id, quantity);
                  
                  if (!context.mounted) return;
                  Navigator.pop(context); // Close dialog
                  
                  if (quantity == _currentItem.quantity) {
                    // Item was removed
                    Navigator.pop(context); // Close detail screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Item removed from cellar'),
                        backgroundColor: kDeepBurgundy,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Consumed $quantity bottle(s)'),
                        backgroundColor: kDeepBurgundy,
                      ),
                    );
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid quantity')),
                );
              }
            },
            child: const Text('CONSUME'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final locationController = TextEditingController(text: _currentItem.location ?? '');
    final notesController = TextEditingController(text: _currentItem.notes ?? '');
    double? rating = _currentItem.rating;
    DateTime? drinkByDate = _currentItem.drinkByDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Storage Location',
                    hintText: 'e.g., Rack A, Shelf 2',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Tasting Notes',
                    hintText: 'Add your notes here...',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Rating: '),
                    ...List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          (rating ?? 0) > index ? Icons.star : Icons.star_border,
                          color: kChampagneGold,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            rating = (index + 1).toDouble();
                          });
                        },
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Drink By Date'),
                  subtitle: Text(
                    drinkByDate != null
                        ? DateFormat('MMM dd, yyyy').format(drinkByDate!)
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: drinkByDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 50)),
                    );
                    if (date != null) {
                      setDialogState(() {
                        drinkByDate = date;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final updatedItem = _currentItem.copyWith(
                    location: locationController.text.isEmpty ? null : locationController.text,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                    rating: rating,
                    drinkByDate: drinkByDate,
                  );

                  final provider = context.read<CellarProvider>();
                  await provider.updateItem(updatedItem);

                  if (!context.mounted) return;
                  setState(() {
                    _currentItem = updatedItem;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Item updated successfully'),
                      backgroundColor: kDeepBurgundy,
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('SAVE'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from Cellar'),
        content: Text('Are you sure you want to remove "${_currentItem.name}" from your cellar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final provider = context.read<CellarProvider>();
                await provider.removeItem(_currentItem.id);

                if (!context.mounted) return;
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close detail screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Item removed from cellar'),
                    backgroundColor: kDeepBurgundy,
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: kRoseGold),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );
  }
}