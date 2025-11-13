import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cellar_provider.dart';
import '../models/cellar_item.dart';

const Color kDeepBurgundy = Color(0xFF6B1C3D);
const Color kChampagneGold = Color(0xFFD4AF37);
const Color kCharcoal = Color(0xFF2C2C2C);
const Color kSoftGray = Color(0xFFE8E4DD);

class AddToCellarScreen extends StatefulWidget {
  // Optional: Pass item from shop to pre-fill form
  final String? productId;
  final String? productName;
  final double? productPrice;
  final String? productImageUrl;

  const AddToCellarScreen({
    super.key,
    this.productId,
    this.productName,
    this.productPrice,
    this.productImageUrl,
  });

  @override
  State<AddToCellarScreen> createState() => _AddToCellarScreenState();
}

class _AddToCellarScreenState extends State<AddToCellarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _vintageController = TextEditingController();
  final _regionController = TextEditingController();
  final _producerController = TextEditingController();
  final _locationController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedType = 'wine';
  DateTime? _drinkByDate;
  double? _rating;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill from shop if data provided
    if (widget.productName != null) {
      _nameController.text = widget.productName!;
    }
    if (widget.productPrice != null) {
      _priceController.text = widget.productPrice!.toString();
    }
    if (widget.productImageUrl != null) {
      _imageUrlController.text = widget.productImageUrl!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _vintageController.dispose();
    _regionController.dispose();
    _producerController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add to Cellar'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Type Selection
            const Text(
              'Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: kCharcoal,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Wine'),
                    value: 'wine',
                    groupValue: _selectedType,
                    activeColor: kDeepBurgundy,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Spirit'),
                    value: 'spirit',
                    groupValue: _selectedType,
                    activeColor: kDeepBurgundy,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Name (Required)
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                hintText: 'Enter product name',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Price (Required)
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Price per Bottle (₱) *',
                hintText: '0.00',
                prefixText: '₱ ',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a price';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Quantity (Required)
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity *',
                hintText: '1',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter quantity';
                }
                final qty = int.tryParse(value);
                if (qty == null || qty < 1) {
                  return 'Quantity must be at least 1';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Optional Details Section
            const Text(
              'Optional Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kCharcoal,
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _vintageController,
              decoration: const InputDecoration(
                labelText: 'Vintage Year',
                hintText: 'e.g., 2018',
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _producerController,
              decoration: const InputDecoration(
                labelText: 'Producer',
                hintText: 'e.g., Château Margaux',
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _regionController,
              decoration: const InputDecoration(
                labelText: 'Region',
                hintText: 'e.g., Bordeaux, France',
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Storage Location',
                hintText: 'e.g., Rack A, Shelf 2',
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'Image URL',
                hintText: 'https://example.com/image.jpg',
              ),
            ),
            const SizedBox(height: 16),

            // Drink By Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Optimal Drinking Window'),
              subtitle: Text(
                _drinkByDate != null
                    ? DateFormat('MMM dd, yyyy').format(_drinkByDate!)
                    : 'Not set (tap to select)',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _drinkByDate ?? DateTime.now().add(const Duration(days: 365)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 50)),
                );
                if (date != null) {
                  setState(() {
                    _drinkByDate = date;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Rating
            const Text(
              'Your Rating',
              style: TextStyle(fontSize: 15, color: kCharcoal),
            ),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    (_rating ?? 0) > index ? Icons.star : Icons.star_border,
                    color: kChampagneGold,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = (index + 1).toDouble();
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 16),

            // Tasting Notes
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Tasting Notes',
                hintText: 'Add your tasting notes or personal comments...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('ADD TO CELLAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = context.read<CellarProvider>();

      final newItem = CellarItem(
        id: '', // Will be set by Firestore
        productId: widget.productId ?? '',
        name: _nameController.text.trim(),
        type: _selectedType,
        price: double.parse(_priceController.text),
        quantity: int.parse(_quantityController.text),
        addedDate: DateTime.now(),
        vintage: _vintageController.text.isEmpty ? null : _vintageController.text.trim(),
        region: _regionController.text.isEmpty ? null : _regionController.text.trim(),
        producer: _producerController.text.isEmpty ? null : _producerController.text.trim(),
        imageUrl: _imageUrlController.text.isEmpty ? null : _imageUrlController.text.trim(),
        location: _locationController.text.isEmpty ? null : _locationController.text.trim(),
        drinkByDate: _drinkByDate,
        notes: _notesController.text.isEmpty ? null : _notesController.text.trim(),
        rating: _rating,
      );

      await provider.addItem(newItem);

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item added to cellar successfully'),
          backgroundColor: kDeepBurgundy,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}