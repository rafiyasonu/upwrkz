import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/widgets/bottom_navigation/nav_item.dart';
import 'package:upwrkz/core/widgets/header/header.dart';
import 'package:upwrkz/core/widgets/sidebar/sidebar.dart';
import '../../../../core/widgets/bottom_navigation/bottom_navigation bar.dart';
import '../../../sidebar_menu_screens/presentation/pages/notification.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AddFund extends StatefulWidget {
  const AddFund({super.key});

  @override
  State<AddFund> createState() => _AddFundState();
}

class _AddFundState extends State<AddFund> {
  String? selectedMethod;
  final TextEditingController _amountController = TextEditingController();
  int selectedIndex = 0;
  late Future<List<BottomNavItem>> navItems;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // State variables for payment flow
  bool _isLoading = false;
  late PusherChannelsFlutter _pusher;
  bool _isPusherConnected = false;
  bool _isPusherSubscribed = false;
  String? _currentMemberId;
  
  // WebView controller for modal
  WebViewController? _webViewController;
  bool _showWebViewModal = false;
  bool _isWebViewLoading = true;

  @override
  void initState() {
    super.initState();
    navItems = buildNavItems();
    // Enable hybrid composition if needed for Android
    // WebView.platform = SurfaceAndroidWebView();
    _initializeCurrentUser();
    _initPusher();
  }

  @override
  void dispose() {
    _disconnectPusher();
    if (_webViewController != null) {
      _webViewController = null;
    }
    super.dispose();
  }

  Future<void> _initializeCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberId = prefs.getString("member_id") ?? '';
      print('Current member ID: $memberId');
      
      if (memberId.isEmpty) {
        print('Warning: No member ID found in SharedPreferences');
      }
      
      setState(() {
        _currentMemberId = memberId;
      });
    } catch (e) {
      print('Error initializing user: $e');
    }
  }

  void _initPusher() async {
    _pusher = PusherChannelsFlutter.getInstance();
    
    try {
      await _pusher.init(
        apiKey: 'cbcd86acc8c9caea91bb',
        cluster: 'ap2',
        onConnectionStateChange: _onConnectionStateChange,
        onError: _onError,
        onSubscriptionSucceeded: _onSubscriptionSucceeded,
        onEvent: _onEvent,
        onSubscriptionError: _onSubscriptionError,
        onDecryptionFailure: _onDecryptionFailure,
        onMemberAdded: _onMemberAdded,
        onMemberRemoved: _onMemberRemoved,
      );
      
      await _pusher.connect();
    } catch (e) {
      print('Pusher initialization error: $e');
    }
  }

  void _disconnectPusher() async {
    try {
      await _unsubscribeFromPaymentChannel();
      await _pusher.disconnect();
      setState(() {
        _isPusherConnected = false;
        _isPusherSubscribed = false;
      });
    } catch (e) {
      print('Error disconnecting Pusher: $e');
    }
  }

  void _onConnectionStateChange(dynamic currentState, dynamic previousState) {
    print('Pusher Connection State: $currentState');
    
    if (currentState == 'CONNECTED') {
      setState(() {
        _isPusherConnected = true;
      });
      print('Pusher connected successfully');
    } else if (currentState == 'DISCONNECTED') {
      setState(() {
        _isPusherConnected = false;
        _isPusherSubscribed = false;
      });
      print('Pusher disconnected');
    }
  }

  void _onError(String message, int? code, dynamic e) {
    print('Pusher error: $message, Code: $code');
  }

  void _onSubscriptionSucceeded(String channelName, dynamic data) {
    print('✅ Successfully subscribed to channel: $channelName');
    setState(() {
      _isPusherSubscribed = true;
    });
  }

  void _onEvent(PusherEvent event) {
    print('📨 Pusher event received:');
    print('  Channel: ${event.channelName}');
    print('  Event: ${event.eventName}');
    print('  Data: ${event.data}');
    
    // Only handle events from payment_acknowledgement channel
    if (event.channelName.startsWith('payment_acknowledgement_')) {
      // Parse event data if available
      Map<String, dynamic>? eventData;
      try {
        if (event.data != null && event.data.isNotEmpty) {
          eventData = json.decode(event.data);
          print('  Parsed data: $eventData');
        }
      } catch (e) {
        print('  Error parsing event data: $e');
      }
      
      // Handle success event
      if (event.eventName == 'success') {
        print('🎉 Payment success event received');
        _handlePaymentSuccess(eventData);
      }
      // Handle error event  
      else if (event.eventName == 'error') {
        print('❌ Payment error event received');
        _handlePaymentError(eventData);
      }
      // Handle other events if needed
      else {
        print('ℹ️ Other event received: ${event.eventName}');
      }
    }
  }

  void _onSubscriptionError(String message, dynamic e) {
    print('❌ Subscription error: $message');
    setState(() {
      _isPusherSubscribed = false;
    });
  }

  void _onDecryptionFailure(String event, String reason) {
    print('🔒 Decryption failure: $reason for event $event');
  }

  void _onMemberAdded(String channelName, PusherMember member) {
    print('👤 Member added to $channelName: ${member.userId}');
  }

  void _onMemberRemoved(String channelName, PusherMember member) {
    print('👤 Member removed from $channelName: ${member.userId}');
  }

  Future<String> _constructPaymentUrl(String method, String amount) async {
    // Validate amount
    if (amount.isEmpty || double.tryParse(amount) == null) {
      throw Exception('Please enter a valid amount');
    }
    
    // Validate member ID
    if (_currentMemberId == null || _currentMemberId!.isEmpty) {
      throw Exception('User not authenticated. Please login again.');
    }
    
    // Replace with your actual backend URL
    return 'https://upwrkz.com/app/user/makepayment?member_id=$_currentMemberId&amount=$amount&paymentmode=$method';
  }

  void _handleAddFunds() async {
    // Validation
    if (selectedMethod == null) {
      _showErrorSnackbar('Please select a payment method');
      return;
    }
    
    if (_amountController.text.isEmpty) {
      _showErrorSnackbar('Please enter an amount');
      return;
    }
    
    final amount = _amountController.text;
    if (double.tryParse(amount) == null || double.parse(amount) <= 0) {
      _showErrorSnackbar('Please enter a valid amount');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final url = await _constructPaymentUrl(selectedMethod!, amount);
      print('Payment URL: $url');
      
      // Subscribe to payment channel
      await _subscribeToPaymentChannel();
      
      // Show bottom modal with WebView
      _showPaymentWebViewModal(url);
      
    } catch (e) {
      print('Error processing payment: $e');
      _showErrorDialog(e.toString());
      await _unsubscribeFromPaymentChannel();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showPaymentWebViewModal(String url) {
    setState(() {
      _showWebViewModal = true;
      _isWebViewLoading = true;
    });

    // Initialize WebViewController
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            print('WebView loading: $progress%');
          },
          onPageStarted: (String url) {
            setState(() {
              _isWebViewLoading = true;
            });
            print('Page started loading: $url');
          },
          onPageFinished: (String url) {
            setState(() {
              _isWebViewLoading = false;
            });
            print('Page finished loading: $url');
            
            // Check if this is a success/error page and close modal if needed
            _checkForPaymentCompletion(url);
          },
          onWebResourceError: (WebResourceError error) {
            print('WebView error: ${error.description}');
            setState(() {
              _isWebViewLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            print('Navigation request: ${request.url}');
            
            // Check if this navigation indicates payment completion
            _checkForPaymentCompletion(request.url);
            
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }

  void _checkForPaymentCompletion(String url) {
    // Check URL for payment completion indicators
    if (url.contains('/success') || 
        url.contains('/payment-success') ||
        url.contains('/thank-you') ||
        url.contains('/completed')) {
      // Payment likely completed, keep modal open for Pusher events
      print('Detected payment completion URL');
    }
    
    // Also check for error/cancel URLs
    if (url.contains('/cancel') || 
        url.contains('/error') ||
        url.contains('/failed')) {
      print('Detected payment cancellation/failure URL');
    }
  }

  void _closeWebViewModal() {
    setState(() {
      _showWebViewModal = false;
      _isWebViewLoading = false;
    });
    _webViewController = null;
    _unsubscribeFromPaymentChannel();
  }

  Future<void> _subscribeToPaymentChannel() async {
    if (_currentMemberId == null || _currentMemberId!.isEmpty) {
      print('❌ Cannot subscribe: No member ID available');
      return;
    }
    
    if (!_isPusherConnected) {
      print('❌ Cannot subscribe: Pusher not connected');
      return;
    }

    final channelName = 'payment_acknowledgement_$_currentMemberId';
    
    try {
      print('🔔 Subscribing to channel: $channelName');
      
      // First unsubscribe if already subscribed (clean state)
      await _unsubscribeFromPaymentChannel();
      
      // Subscribe to the channel
      await _pusher.subscribe(channelName: channelName);
      
      print('✅ Subscription request sent for: $channelName');
    } catch (e) {
      print('❌ Failed to subscribe to payment channel: $e');
      setState(() {
        _isPusherSubscribed = false;
      });
    }
  }

  Future<void> _unsubscribeFromPaymentChannel() async {
    if (_currentMemberId == null || _currentMemberId!.isEmpty) {
      return;
    }

    final channelName = 'payment_acknowledgement_$_currentMemberId';
    
    try {
      if (_isPusherSubscribed) {
        await _pusher.unsubscribe(channelName: channelName);
        print('🔕 Unsubscribed from channel: $channelName');
        setState(() {
          _isPusherSubscribed = false;
        });
      }
    } catch (e) {
      print('❌ Error unsubscribing from payment channel: $e');
    }
  }

  void _handlePaymentSuccess(Map<String, dynamic>? eventData) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Close webview modal
      _closeWebViewModal();
      
      // Show success dialog
      _showSuccessDialog(eventData);
      
      // Reset form
      _amountController.clear();
      setState(() {
        selectedMethod = null;
      });
      
      print('✅ Payment success handled');
    });
  }

  void _handlePaymentError(Map<String, dynamic>? eventData) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Close webview modal
      _closeWebViewModal();
      
      // Show error dialog
      String errorMessage = 'Payment failed. Please try again.';
      
      if (eventData != null && eventData['message'] != null) {
        errorMessage = eventData['message'].toString();
      } else if (eventData != null && eventData['error'] != null) {
        errorMessage = eventData['error'].toString();
      }
      
      _showErrorDialog(errorMessage);
      
      print('❌ Payment error handled: $errorMessage');
    });
  }

  void _showErrorSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showSuccessDialog(Map<String, dynamic>? eventData) {
    String successMessage = 'Funds added successfully to your wallet.';
    
    if (eventData != null && eventData['message'] != null) {
      successMessage = eventData['message'].toString();
    } else if (eventData != null && eventData['amount'] != null) {
      final amount = eventData['amount'].toString();
      successMessage = 'Successfully added \$$amount to your wallet.';
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Payment Successful', style: TextStyle(color: Colors.green)),
        content: Text(successMessage),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Refresh wallet balance
              _refreshWalletBalance();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _refreshWalletBalance() {
    // Implement wallet balance refresh logic here
    print('Refreshing wallet balance...');
    // Example: Provider.of<WalletProvider>(context, listen: false).refreshBalance();
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Failed', style: TextStyle(color: Colors.red)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  final List<Map<String, dynamic>> _paymentMethods = [
    {'id': 'paypal', 'name': 'PayPal', 'color': const Color(0xFF0070BA)},
    {'id': 'stripe', 'name': 'Stripe', 'color': const Color(0xFF635BFF)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF6F4F1),
      extendBody: true,
      drawer: const Sidebar(),
      body: Stack(
        children: [
          SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 38, 15, 15),
                  child: Row(
                    children: [
                      /// Back
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(
                          Icons.arrow_back,
                          size: 24,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(width: 12),

                      /// Title
                      const Text(
                        "Add fund to your wallet",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Amount field with currency prefix
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                        child: Row(
                          children: [
                            const Text(
                              "\$",
                              style: TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _amountController,
                                keyboardType: TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  hintText: "0.00",
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Processing fee
                      const Row(
                        children: [
                          Text(
                            "Processing Fee:",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(width: 5),
                          Text(
                            "2.9% + \$0.30",
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // Payment options title
                      const Text(
                        "Payment options",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                      ),

                      const SizedBox(height: 10),

                      // Payment methods
                      ..._paymentMethods.map((method) => _buildPaymentMethodCard(method)),
                      const SizedBox(height: 35),

                      // Pay Now button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: (selectedMethod == null || _amountController.text.isEmpty || _isLoading)
                              ? null
                              : _handleAddFunds,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF64BE43),
                            disabledBackgroundColor: Colors.grey.shade400,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : const Text(
                                  "Open Payment Page",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      // Connection status (for debugging - remove in production)
                      // const SizedBox(height: 20),
                      // Container(
                      //   padding: const EdgeInsets.all(12),
                      //   decoration: BoxDecoration(
                      //     color: Colors.grey.shade100,
                      //     borderRadius: BorderRadius.circular(8),
                      //   ),
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //       Text(
                      //         'Pusher Status:',
                      //         style: TextStyle(
                      //           fontSize: 12,
                      //           color: Colors.grey.shade700,
                      //           fontWeight: FontWeight.w600,
                      //         ),
                      //       ),
                      //       const SizedBox(height: 4),
                      //       Row(
                      //         children: [
                      //           Container(
                      //             width: 10,
                      //             height: 10,
                      //             decoration: BoxDecoration(
                      //               shape: BoxShape.circle,
                      //               color: _isPusherConnected ? Colors.green : Colors.red,
                      //             ),
                      //           ),
                      //           const SizedBox(width: 8),
                      //           Text(
                      //             _isPusherConnected ? 'Connected' : 'Disconnected',
                      //             style: TextStyle(
                      //               fontSize: 12,
                      //               color: _isPusherConnected ? Colors.green : Colors.red,
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //       if (_isPusherSubscribed) ...[
                      //         const SizedBox(height: 4),
                      //         Row(
                      //           children: [
                      //             Container(
                      //               width: 10,
                      //               height: 10,
                      //               decoration: const BoxDecoration(
                      //                 shape: BoxShape.circle,
                      //                 color: AppColors.primary,
                      //               ),
                      //             ),
                      //             const SizedBox(width: 8),
                      //             Text(
                      //               'Subscribed to payment channel',
                      //               style: TextStyle(
                      //                 fontSize: 12,
                      //                 color: AppColors.primary,
                      //               ),
                      //             ),
                      //           ],
                      //         ),
                      //       ],
                      //     ],
                      //   ),
                      // ),
                      //
                      // const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bottom Modal with WebView
          if (_showWebViewModal)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Column(
                  children: [
                    // Top spacing
                    SizedBox(height: MediaQuery.of(context).padding.top),

                    // WebView Container - Takes full width
                    Expanded(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Modal Header
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(20),
                                  topRight: Radius.circular(20),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Payment Gateway',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _closeWebViewModal,
                                    icon: const Icon(Icons.close, size: 24),
                                    color: Colors.black54,
                                  ),
                                ],
                              ),
                            ),

                            // WebView with loading indicator
                            Expanded(
                              child: Stack(
                                children: [
                                  if (_webViewController != null)
                                    WebViewWidget(
                                      controller: _webViewController!,
                                    ),

                                  // Loading overlay
                                  if (_isWebViewLoading)
                                    Container(
                                      color: Colors.white,
                                      child: const Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            CircularProgressIndicator(
                                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                                            ),
                                            SizedBox(height: 16),
                                            Text(
                                              'Loading payment gateway...',
                                              style: TextStyle(
                                                color: Colors.black54,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Bottom navigation for WebView (optional)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border(
                                  top: BorderSide(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (_webViewController != null) {
                                        _webViewController!.goBack();
                                      }
                                    },
                                    icon: const Icon(Icons.arrow_back),
                                    tooltip: 'Go back',
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      if (_webViewController != null) {
                                        _webViewController!.reload();
                                      }
                                    },
                                    icon: const Icon(Icons.refresh),
                                    tooltip: 'Reload',
                                  ),
                                  IconButton(
                                    onPressed: _closeWebViewModal,
                                    icon: const Icon(Icons.cancel_outlined),
                                    color: Colors.red,
                                    tooltip: 'Cancel payment',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(Map<String, dynamic> method) {
    final isSelected = selectedMethod == method['id'];
    
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = method['id'];
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F8FF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: method['color'],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  method['name'].substring(0, 2),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Text(
              method['name'],
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _sectionTitle(String normal, String bold) {
  return RichText(
    text: TextSpan(
      text: normal,
      style: const TextStyle(
        fontSize: 24,
        color: Colors.black,
        fontWeight: FontWeight.w700,
      ),
      children: [
        TextSpan(
          text: bold,
          style: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}