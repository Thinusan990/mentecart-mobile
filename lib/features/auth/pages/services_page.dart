import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../services/models/service_model.dart';
import 'book_service_page.dart';
import 'cart_page.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  List<ServiceModel> services = [];

  List<ServiceModel> filteredServices = [];

  bool loading = true;

  String selectedCategory = 'All';

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchServices();
  }

  Future<void> fetchServices() async {
    try {
      print('STEP 1');

      final response = await http.get(
        Uri.parse(
          '${ApiConstants.baseUrl}/services',
        ),
      );

      print(
        'STATUS CODE => ${response.statusCode}',
      );

      print(
        'BODY => ${response.body}',
      );

      final data = jsonDecode(response.body);

      setState(() {
        services = (data['data'] as List)
            .map(
              (e) => ServiceModel.fromJson(e),
            )
            .toList();

        filteredServices = services;

        loading = false;
      });
    } catch (e) {
      print('ERROR => $e');

      setState(() {
        loading = false;
      });
    }
  }

  void filterServices() {
    setState(() {
      filteredServices = services.where((service) {
        final matchesCategory =
            selectedCategory == 'All' || service.category == selectedCategory;

        final matchesSearch = service.title.toLowerCase().contains(
              searchQuery.toLowerCase(),
            );

        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  Future<void> refreshServices() async {
    setState(() {
      loading = true;
    });

    await fetchServices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : RefreshIndicator(
                onRefresh: refreshServices,
                child: Column(
                  children: [
                    /// HEADER
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(
                        24,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF4F46E5),
                            Color(0xFF7C3AED),
                          ],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Explore Services',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${filteredServices.length} services available',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const CartPage(),
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 55,
                                  width: 55,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      18,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          /// SEARCH BAR
                          Container(
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                18,
                              ),
                            ),
                            child: TextField(
                              onChanged: (value) {
                                searchQuery = value;

                                filterServices();
                              },
                              decoration: InputDecoration(
                                hintText: 'Search services',
                                prefixIcon: const Icon(
                                  Icons.search,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    18,
                                  ),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// CATEGORY CHIPS
                    SizedBox(
                      height: 45,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        children: [
                          categoryChip('All'),
                          categoryChip('Cleaning'),
                          categoryChip('Beauty'),
                          categoryChip('Tutoring'),
                          categoryChip('Repair'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    /// SERVICES LIST
                    Expanded(
                      child: filteredServices.isEmpty
                          ? const Center(
                              child: Text(
                                'No services found',
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(20),
                              itemCount: filteredServices.length,
                              itemBuilder: (context, index) {
                                final service = filteredServices[index];

                                return Container(
                                  margin: const EdgeInsets.only(
                                    bottom: 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(
                                      24,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 12,
                                        offset: const Offset(
                                          0,
                                          6,
                                        ),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      /// IMAGE
                                      ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(
                                            24,
                                          ),
                                          topRight: Radius.circular(
                                            24,
                                          ),
                                        ),
                                        child: Image.network(
                                          service.image,
                                          height: 190,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              height: 190,
                                              color: Colors.grey.shade300,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.image_not_supported,
                                                  size: 40,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.all(
                                          18,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            /// CATEGORY
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                  0xFFEDE9FE,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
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

                                            const SizedBox(height: 14),

                                            /// TITLE
                                            Text(
                                              service.title,
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(height: 10),

                                            /// DESCRIPTION
                                            Text(
                                              service.description,
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                                height: 1.5,
                                              ),
                                            ),

                                            const SizedBox(height: 18),

                                            /// INFO ROW
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey.shade100,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      14,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.schedule,
                                                        size: 18,
                                                      ),

                                                      const SizedBox(width: 6),

                                                      // Text(
                                                      //   '${service.duration} mins',
                                                      // ),
                                                    ],
                                                  ),
                                                ),
                                                const Spacer(),
                                                Text(
                                                  'Rs. ${service.price}',
                                                  style: const TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(
                                                      0xFF4F46E5,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 18),

                                            /// BUTTON
                                            SizedBox(
                                              width: double.infinity,
                                              height: 52,
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xFF4F46E5,
                                                  ),
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      16,
                                                    ),
                                                  ),
                                                ),
                                                onPressed: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          BookServicePage(
                                                        service: service,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                child: const Text(
                                                  'Book Service',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget categoryChip(
    String text,
  ) {
    final isSelected = selectedCategory == text;

    return GestureDetector(
      onTap: () {
        selectedCategory = text;

        filterServices();
      },
      child: Container(
        margin: const EdgeInsets.only(
          right: 12,
        ),
        child: Chip(
          label: Text(text),
          backgroundColor: isSelected
              ? const Color(
                  0xFF4F46E5,
                )
              : Colors.white,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
          ),
        ),
      ),
    );
  }
}
