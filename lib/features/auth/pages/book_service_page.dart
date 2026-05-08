import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../services/models/service_model.dart';

class BookServicePage extends StatefulWidget {
  final ServiceModel service;

  const BookServicePage({
    super.key,
    required this.service,
  });

  @override
  State<BookServicePage> createState() => _BookServicePageState();
}

class _BookServicePageState extends State<BookServicePage> {
  bool loading = false;

  int quantity = 1;

  String selectedDate = '';

  String selectedSlot = '09:00 AM';

  int remainingSlots = 5;

  final List<String> slots = [
    '09:00 AM',
    '11:00 AM',
    '01:00 PM',
    '03:00 PM',
    '05:00 PM',
  ];

  final List<String> dates = [
    '2026-05-09',
    '2026-05-10',
    '2026-05-11',
    '2026-05-12',
  ];

  @override
  void initState() {
    super.initState();

    selectedDate = dates.first;
  }

  Future<void> addToCart() async {
    try {
      setState(() {
        loading = true;
      });

      final token = await SecureStorageService.getToken();

      final response = await http.post(
        Uri.parse(
          '${ApiConstants.baseUrl}/cart/items',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'serviceId': widget.service.id,
          'date': selectedDate,
          'timeSlot': selectedSlot,
          'quantity': quantity,
        }),
      );

      print(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Added to cart successfully',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              jsonDecode(
                response.body,
              )['message'],
            ),
          ),
        );
      }
    } catch (e) {
      print(e);
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> bookNow() async {
    try {
      setState(() {
        loading = true;
      });

      final token = await SecureStorageService.getToken();

      /// ADD TO CART FIRST
      await http.post(
        Uri.parse(
          '${ApiConstants.baseUrl}/cart/items',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'serviceId': widget.service.id,
          'date': selectedDate,
          'timeSlot': selectedSlot,
          'quantity': quantity,
        }),
      );

      /// CHECKOUT
      final response = await http.post(
        Uri.parse(
          '${ApiConstants.baseUrl}/bookings/checkout',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'paymentMethod': 'cash',
        }),
      );

      print(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Booking confirmed',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              jsonDecode(
                response.body,
              )['message'],
            ),
          ),
        );
      }
    } catch (e) {
      print(e);
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text(
          'Book Service',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(
                service.image,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 24),

            /// TITLE
            Text(
              service.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            /// DESCRIPTION
            Text(
              service.description,
              style: TextStyle(
                color: Colors.grey.shade700,
                height: 1.5,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            /// CATEGORY + PRICE
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFEDE9FE,
                    ),
                    borderRadius: BorderRadius.circular(
                      30,
                    ),
                  ),
                  child: Text(
                    service.category,
                    style: const TextStyle(
                      color: Color(
                        0xFF6D28D9,
                      ),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Rs. ${service.price}',
                  style: const TextStyle(
                    fontSize: 28,
                    color: Color(
                      0xFF4F46E5,
                    ),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            /// SLOT REMAINING
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  18,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_available,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$remainingSlots slots remaining',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// DATE
            const Text(
              'Select Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 10,
              children: dates.map((date) {
                final selected = selectedDate == date;

                return ChoiceChip(
                  label: Text(date),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      selectedDate = date;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            /// SLOT
            const Text(
              'Select Slot',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: slots.map((slot) {
                final selected = selectedSlot == slot;

                return ChoiceChip(
                  label: Text(slot),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      selectedSlot = slot;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            /// QUANTITY
            Row(
              children: [
                const Text(
                  'Quantity',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    if (quantity > 1) {
                      setState(() {
                        quantity--;
                      });
                    }
                  },
                  icon: const Icon(
                    Icons.remove_circle,
                  ),
                ),
                Text(
                  quantity.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      quantity++;
                    });
                  },
                  icon: const Icon(
                    Icons.add_circle,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            /// BUTTONS
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      onPressed: loading ? null : addToCart,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),
                      child: const Text(
                        'Add To Cart',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFF4F46E5,
                        ),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),
                      onPressed: loading ? null : bookNow,
                      child: loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'Book Now',
                            ),
                    ),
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
