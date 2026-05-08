import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../../core/storage/secure_storage_service.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  bool loading = true;

  List cartItems = [];

  List bookedItems = [];

  List selectedItems = [];

  String paymentMethod = 'cash_on_time';

  @override
  void initState() {
    super.initState();

    tabController =
        TabController(length: 2, vsync: this);

    fetchCartItems();

    /// TAB CHANGE LISTENER
    tabController.addListener(() {

      /// BOOKED TAB
      if (tabController.index == 1) {

        fetchBookings();
      }

      /// CART TAB
      if (tabController.index == 0) {

        fetchCartItems();
      }
    });
  }

  Future<void> fetchCartItems() async {

    try {

      final token =
      await SecureStorageService
          .getToken();

      final response = await http.get(

        Uri.parse(
          '${ApiConstants.baseUrl}/cart',
        ),

        headers: {

          'Authorization':
          'Bearer $token',
        },
      );

      final data =
      jsonDecode(response.body);

      setState(() {

        cartItems =
            data['items'] ?? [];

        loading = false;
      });

    } catch (e) {

      print(e);

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> fetchBookings() async {

    try {

      final token =
      await SecureStorageService
          .getToken();

      final response = await http.get(

        Uri.parse(
          '${ApiConstants.baseUrl}/bookings',
        ),

        headers: {

          'Authorization':
          'Bearer $token',
        },
      );

      final data =
      jsonDecode(response.body);

      setState(() {

        bookedItems = data;
      });

    } catch (e) {

      print(e);
    }
  }

  Future<void> removeCartItem(
      String itemId) async {

    try {

      final token =
      await SecureStorageService
          .getToken();

      await http.delete(

        Uri.parse(
          '${ApiConstants.baseUrl}/cart/items/$itemId',
        ),

        headers: {

          'Authorization':
          'Bearer $token',
        },
      );

      fetchCartItems();

    } catch (e) {

      print(e);
    }
  }

  Future<void> checkout() async {

    try {

      final token =
      await SecureStorageService
          .getToken();

      final status =
      paymentMethod == 'pay_now'
          ? 'paid'
          : 'pending';

      final response = await http.post(

        Uri.parse(
          '${ApiConstants.baseUrl}/bookings/checkout',
        ),

        headers: {

          'Authorization':
          'Bearer $token',

          'Content-Type':
          'application/json',
        },

        body: jsonEncode({

          'selectedItems':
          selectedItems,

          'paymentMethod':
          paymentMethod,

          'status':
          status,
        }),
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        Navigator.pop(context);

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content:
            Text('Booking successful'),
          ),
        );

        selectedItems.clear();

        fetchCartItems();

        fetchBookings();
      }

    } catch (e) {

      print(e);
    }
  }

  void openCheckoutPopup() {

    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      shape:
      const RoundedRectangleBorder(

        borderRadius:
        BorderRadius.vertical(

          top: Radius.circular(30),
        ),
      ),

      builder: (context) {

        final selectedCartItems =
        cartItems.where(

              (item) => selectedItems.contains(
            item['_id'],
          ),
        ).toList();

        double total = 0;

        for (var item
        in selectedCartItems) {

          total +=
              item['price'] *
                  item['quantity'];
        }

        return StatefulBuilder(

          builder:
              (context, setModalState) {

            return Padding(

              padding:
              const EdgeInsets.all(24),

              child: Column(

                mainAxisSize:
                MainAxisSize.min,

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(

                    'Booking Details',

                    style: TextStyle(

                      fontSize: 24,

                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                      height: 20),

                  ...selectedCartItems.map(
                        (item) {

                      return Container(

                        margin:
                        const EdgeInsets.only(
                          bottom: 14,
                        ),

                        padding:
                        const EdgeInsets.all(
                          16,
                        ),

                        decoration:
                        BoxDecoration(

                          color:
                          Colors.grey.shade100,

                          borderRadius:
                          BorderRadius.circular(
                            18,
                          ),
                        ),

                        child: Column(

                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(

                              item['title'],

                              style:
                              const TextStyle(

                                fontWeight:
                                FontWeight.bold,

                                fontSize: 18,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              'Date: ${item['date']}',
                            ),

                            Text(
                              'Slot: ${item['timeSlot']}',
                            ),

                            Text(
                              'Qty: ${item['quantity']}',
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(
                      height: 20),

                  const Text(

                    'Payment Method',

                    style: TextStyle(

                      fontSize: 18,

                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  RadioListTile(

                    value: 'cash_on_time',

                    groupValue:
                    paymentMethod,

                    title: const Text(
                      'Cash On Time',
                    ),

                    onChanged: (value) {

                      setModalState(() {

                        paymentMethod =
                            value.toString();
                      });
                    },
                  ),

                  RadioListTile(

                    value: 'pay_now',

                    groupValue:
                    paymentMethod,

                    title: const Text(
                      'Pay Now',
                    ),

                    onChanged: (value) {

                      setModalState(() {

                        paymentMethod =
                            value.toString();
                      });
                    },
                  ),

                  const SizedBox(
                      height: 10),

                  Row(

                    children: [

                      const Text(

                        'Total',

                        style: TextStyle(

                          fontSize: 20,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const Spacer(),

                      Text(

                        'Rs. $total',

                        style:
                        const TextStyle(

                          fontSize: 24,

                          color:
                          Color(
                            0xFF4F46E5,
                          ),

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 24),

                  SizedBox(

                    width:
                    double.infinity,

                    height: 56,

                    child:
                    ElevatedButton(

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        const Color(
                          0xFF4F46E5,
                        ),

                        foregroundColor:
                        Colors.white,
                      ),

                      onPressed:
                      checkout,

                      child: const Text(
                        'Confirm Checkout',
                      ),
                    ),
                  ),

                  const SizedBox(
                      height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF5F7FB),

      appBar: AppBar(

        title: const Text(
          'My Orders',
        ),

        bottom: TabBar(

          controller: tabController,

          tabs: const [

            Tab(text: 'Cart'),

            Tab(text: 'Booked'),
          ],
        ),
      ),

      body: loading

          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : TabBarView(

        controller: tabController,

        children: [

          /// CART TAB
          Column(

            children: [

              Expanded(

                child:
                cartItems.isEmpty

                    ? const Center(
                  child: Text(
                    'Cart is empty',
                  ),
                )

                    : ListView.builder(

                  padding:
                  const EdgeInsets
                      .all(20),

                  itemCount:
                  cartItems
                      .length,

                  itemBuilder:
                      (context,
                      index) {

                    final item =
                    cartItems[
                    index];

                    final selected =
                    selectedItems
                        .contains(
                      item['_id'],
                    );

                    return GestureDetector(

                      onTap: () {

                        setState(() {

                          if (selected) {

                            selectedItems
                                .remove(
                              item[
                              '_id'],
                            );

                          } else {

                            selectedItems
                                .add(
                              item[
                              '_id'],
                            );
                          }
                        });
                      },

                      child:
                      AnimatedContainer(

                        duration:
                        const Duration(
                          milliseconds:
                          250,
                        ),

                        margin:
                        const EdgeInsets
                            .only(
                          bottom: 18,
                        ),

                        padding:
                        const EdgeInsets
                            .all(
                          18,
                        ),

                        decoration:
                        BoxDecoration(

                          color:
                          Colors
                              .white,

                          borderRadius:
                          BorderRadius.circular(
                            24,
                          ),

                          border:
                          Border.all(

                            color:
                            selected

                                ? const Color(
                              0xFF4F46E5,
                            )

                                : Colors.transparent,

                            width:
                            2.5,
                          ),

                          boxShadow: [

                            BoxShadow(

                              color:
                              selected

                                  ? const Color(
                                0xFF4F46E5,
                              ).withOpacity(
                                0.15,
                              )

                                  : Colors.black.withOpacity(
                                0.05,
                              ),

                              blurRadius:
                              selected
                                  ? 18
                                  : 10,

                              offset:
                              const Offset(
                                0,
                                6,
                              ),
                            ),
                          ],
                        ),

                        child: Row(

                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            /// ICON
                            Container(

                              height:
                              60,

                              width:
                              60,

                              decoration:
                              BoxDecoration(

                                color:
                                selected

                                    ? const Color(
                                  0xFF4F46E5,
                                )

                                    : Colors.grey.shade200,

                                borderRadius:
                                BorderRadius.circular(
                                  18,
                                ),
                              ),

                              child:
                              Icon(

                                Icons.cleaning_services,

                                color:
                                selected

                                    ? Colors.white

                                    : Colors.black54,

                                size:
                                28,
                              ),
                            ),

                            const SizedBox(
                                width:
                                16),

                            /// DETAILS
                            Expanded(

                              child:
                              Column(

                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                children: [

                                  /// TITLE
                                  Row(

                                    children: [

                                      Expanded(

                                        child:
                                        Text(

                                          item[
                                          'title'],

                                          style:
                                          const TextStyle(

                                            fontSize:
                                            18,

                                            fontWeight:
                                            FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      if (selected)

                                        Container(

                                          padding:
                                          const EdgeInsets.all(
                                            6,
                                          ),

                                          decoration:
                                          const BoxDecoration(

                                            color:
                                            Color(
                                              0xFF4F46E5,
                                            ),

                                            shape:
                                            BoxShape.circle,
                                          ),

                                          child:
                                          const Icon(

                                            Icons.check,

                                            color:
                                            Colors.white,

                                            size:
                                            16,
                                          ),
                                        ),
                                    ],
                                  ),

                                  const SizedBox(
                                      height:
                                      12),

                                  /// DATE
                                  Row(

                                    children: [

                                      Icon(
                                        Icons.calendar_today,

                                        size:
                                        18,

                                        color:
                                        Colors.grey.shade700,
                                      ),

                                      const SizedBox(
                                          width:
                                          8),

                                      Text(
                                        item['date'],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                      height:
                                      8),

                                  /// SLOT
                                  Row(

                                    children: [

                                      Icon(
                                        Icons.access_time,

                                        size:
                                        18,

                                        color:
                                        Colors.grey.shade700,
                                      ),

                                      const SizedBox(
                                          width:
                                          8),

                                      Text(
                                        item['timeSlot'],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                      height:
                                      8),

                                  /// QUANTITY
                                  Row(

                                    children: [

                                      Icon(
                                        Icons.shopping_bag,

                                        size:
                                        18,

                                        color:
                                        Colors.grey.shade700,
                                      ),

                                      const SizedBox(
                                          width:
                                          8),

                                      Text(
                                        'Quantity: ${item['quantity']}',
                                      ),
                                    ],
                                  ),

                                  const SizedBox(
                                      height:
                                      16),

                                  /// PRICE + DELETE
                                  Row(

                                    children: [

                                      Text(

                                        'Rs. ${item['price']}',

                                        style:
                                        const TextStyle(

                                          fontSize:
                                          24,

                                          fontWeight:
                                          FontWeight.bold,

                                          color:
                                          Color(
                                            0xFF4F46E5,
                                          ),
                                        ),
                                      ),

                                      const Spacer(),

                                      Container(

                                        decoration:
                                        BoxDecoration(

                                          color:
                                          Colors.red.shade50,

                                          borderRadius:
                                          BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child:
                                        IconButton(

                                          onPressed:
                                              () {

                                            removeCartItem(
                                              item['_id'],
                                            );
                                          },

                                          icon:
                                          const Icon(

                                            Icons.delete_outline,

                                            color:
                                            Colors.red,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              /// CHECKOUT BUTTON
              Padding(

                padding:
                const EdgeInsets.all(
                  20,
                ),

                child: SizedBox(

                  width:
                  double.infinity,

                  height: 56,

                  child:
                  ElevatedButton(

                    style:
                    ElevatedButton.styleFrom(

                      backgroundColor:
                      selectedItems
                          .isEmpty

                          ? Colors.grey

                          : const Color(
                        0xFF4F46E5,
                      ),

                      foregroundColor:
                      Colors.white,
                    ),

                    onPressed:
                    selectedItems
                        .isEmpty

                        ? null

                        : openCheckoutPopup,

                    child: Text(

                      selectedItems
                          .isEmpty

                          ? 'Select Services'

                          : 'Checkout (${selectedItems.length})',
                    ),
                  ),
                ),
              ),
            ],
          ),

          /// BOOKED TAB
          bookedItems.isEmpty

              ? const Center(
            child: Text(
              'No bookings yet',
            ),
          )

              : ListView.builder(

            padding:
            const EdgeInsets
                .all(20),

            itemCount:
            bookedItems.length,

            itemBuilder:
                (context, index) {

              final booking =
              bookedItems[index];

              final status =
              booking['status'];

              final paid =
                  status == 'paid';

              return Container(

                margin:
                const EdgeInsets
                    .only(
                  bottom: 18,
                ),

                padding:
                const EdgeInsets
                    .all(20),

                decoration:
                BoxDecoration(

                  color:
                  Colors.white,

                  borderRadius:
                  BorderRadius.circular(
                    24,
                  ),
                ),

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

                  children: [

                    Row(

                      children: [

                        Container(

                          padding:
                          const EdgeInsets.symmetric(

                            horizontal:
                            14,

                            vertical:
                            6,
                          ),

                          decoration:
                          BoxDecoration(

                            color:
                            paid

                                ? Colors
                                .green
                                .shade100

                                : Colors
                                .orange
                                .shade100,

                            borderRadius:
                            BorderRadius.circular(
                              30,
                            ),
                          ),

                          child: Text(

                            status
                                .toUpperCase(),

                            style:
                            TextStyle(

                              color:
                              paid

                                  ? Colors
                                  .green

                                  : Colors
                                  .orange,

                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 18),

                    const Text(

                      'Services',

                      style: TextStyle(

                        fontSize: 18,

                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                        height: 12),

                    Column(

                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                      children:
                      List.generate(

                        (booking['items']
                        as List)
                            .length,

                            (itemIndex) {

                          final item =
                          booking[
                          'items'][itemIndex];

                          return Container(

                            margin:
                            const EdgeInsets.only(
                              bottom: 10,
                            ),

                            padding:
                            const EdgeInsets.all(
                              14,
                            ),

                            decoration:
                            BoxDecoration(

                              color:
                              Colors.grey.shade100,

                              borderRadius:
                              BorderRadius.circular(
                                16,
                              ),
                            ),

                            child: Row(

                              children: [

                                Container(

                                  height:
                                  46,

                                  width:
                                  46,

                                  decoration:
                                  BoxDecoration(

                                    color:
                                    const Color(
                                      0xFF4F46E5,
                                    ),

                                    borderRadius:
                                    BorderRadius.circular(
                                      14,
                                    ),
                                  ),

                                  child:
                                  const Icon(

                                    Icons.cleaning_services,

                                    color:
                                    Colors.white,
                                  ),
                                ),

                                const SizedBox(
                                    width:
                                    14),

                                Expanded(

                                  child:
                                  Column(

                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                    children: [

                                      Text(

                                        item[
                                        'title'],

                                        style:
                                        const TextStyle(

                                          fontSize:
                                          16,

                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(
                                          height:
                                          4),

                                      Text(
                                        'Qty: ${item['quantity']}',
                                      ),
                                    ],
                                  ),
                                ),

                                Text(

                                  'Rs. ${item['price']}',

                                  style:
                                  const TextStyle(

                                    fontSize:
                                    16,

                                    fontWeight:
                                    FontWeight.bold,

                                    color:
                                    Color(
                                      0xFF4F46E5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(
                        height: 16),

                    Row(

                      children: [

                        const Icon(
                          Icons.payment,
                        ),

                        const SizedBox(
                            width: 8),

                        Text(

                          'Payment: ${booking['paymentMethod']}',

                          style:
                          const TextStyle(
                            fontSize:
                            16,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 14),

                    Row(

                      children: [

                        const Text(

                          'Total Payment',

                          style: TextStyle(

                            fontSize:
                            18,

                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const Spacer(),

                        Text(

                          'Rs. ${booking['totalPrice']}',

                          style:
                          const TextStyle(

                            fontSize:
                            24,

                            color:
                            Color(
                              0xFF4F46E5,
                            ),

                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}