import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upwrkz/core/constants/colors.dart';
import 'package:upwrkz/core/localization/t.dart';
import 'package:upwrkz/core/widgets/bottom_navigation/nav_item.dart';
import 'package:upwrkz/core/widgets/sidebar/sidebar.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:upwrkz/Utils/sidebar_state.dart';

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
  // late PusherChannelsFlutter _pusher;
  final _pusher = PusherChannelsFlutter.getInstance();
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
    // _initPusher();
  }

  @override
  void dispose() {
    // _disconnectPusher();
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

  // void _initPusher() async {
  //   _pusher = PusherChannelsFlutter.getInstance();
  //
  //   try {
  //     await _pusher.init(
  //       apiKey: 'cbcd86acc8c9caea91bb',
  //       cluster: 'ap2',
  //       onConnectionStateChange: _onConnectionStateChange,
  //       onError: _onError,
  //       onSubscriptionSucceeded: _onSubscriptionSucceeded,
  //       onEvent: _onEvent,
  //       onSubscriptionError: _onSubscriptionError,
  //       onDecryptionFailure: _onDecryptionFailure,
  //       onMemberAdded: _onMemberAdded,
  //       onMemberRemoved: _onMemberRemoved,
  //     );
  //
  //     await _pusher.connect();
  //   } catch (e) {
  //     print('Pusher initialization error: $e');
  //   }
  // }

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
      throw Exception(
        t('enter_valid_amount', fallback: 'Please enter a valid amount'),
      );
    }

    // Validate member ID
    if (_currentMemberId == null || _currentMemberId!.isEmpty) {
      throw Exception(
        t(
          'user_not_authenticated',
          fallback: 'User not authenticated. Please login again.',
        ),
      );
    }

    // Replace with your actual backend URL
    return 'https://upwrkz.com/app/user/makepayment?member_id=$_currentMemberId&amount=$amount&paymentmode=$method';
  }

  void _handleAddFunds() async {
    // Validation
    if (selectedMethod == null) {
      _showErrorSnackbar(
        t('select_payment_method', fallback: 'Please select a payment method'),
      );
      return;
    }

    if (_amountController.text.isEmpty) {
      _showErrorSnackbar(t('enter_amount', fallback: 'Please enter an amount'));
      return;
    }

    final amount = _amountController.text;
    if (double.tryParse(amount) == null || double.parse(amount) <= 0) {
      _showErrorSnackbar(
        t('enter_valid_amount', fallback: 'Please enter a valid amount'),
      );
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
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PaymentWebViewScreen(url: url)),
      );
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
    // Unfocus keyboard first to prevent it from blinking open/close
    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Close webview modal
      _closeWebViewModal();

      // Determine success message
      String successMessage = t(
        'funds_added_success',
        fallback: 'Funds added successfully to your wallet.',
      );

      if (eventData != null && eventData['message'] != null) {
        successMessage = eventData['message'].toString();
      } else if (eventData != null && eventData['amount'] != null) {
        final amount = eventData['amount'].toString();
        successMessage = t(
          'successfully_added_amount',
          fallback: 'Successfully added \$$amount to your wallet.',
        );
      }

      // Show success message using SnackBar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Pop the AddFund page (WebView is already popped)
        Navigator.of(context).pop();
      }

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
      String errorMessage = t(
        'payment_failed',
        fallback: 'Payment failed. Please try again.',
      );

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
    String successMessage = t(
      'funds_added_success',
      fallback: 'Funds added successfully to your wallet.',
    );

    if (eventData != null && eventData['message'] != null) {
      successMessage = eventData['message'].toString();
    } else if (eventData != null && eventData['amount'] != null) {
      final amount = eventData['amount'].toString();
      successMessage = t(
        'successfully_added_amount',
        fallback: 'Successfully added \$$amount to your wallet.',
      );
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          t('payment_successful', fallback: 'Payment Successful'),
          style: const TextStyle(color: Colors.green),
        ),
        content: Text(successMessage),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Refresh wallet balance
              _refreshWalletBalance();
            },
            child: Text(t('ok', fallback: 'OK')),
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
        title: Text(
          t('payment_failed', fallback: 'Payment Failed'),
          style: const TextStyle(color: Colors.red),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t('ok', fallback: 'OK')),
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
      backgroundColor: const Color.fromARGB(255, 253, 252, 250),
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
                  padding: const EdgeInsets.fromLTRB(15, 45, 15, 22),
                  child: Row(
                    children: [
                      /// Back
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(
                          Icons.arrow_back,
                          size: 20,
                          color: Colors.black,
                        ),
                      ),

                      const SizedBox(width: 15),

                      /// Title
                      Text(
                        t(
                          'add_fund_to_wallet',
                          fallback: "Add fund to your wallet",
                        ),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Amount field with currency prefix
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFF1F3F5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            const Text(
                              "\$",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _amountController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  hintText: t('amount_hint', fallback: "0.00"),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  hintStyle: const TextStyle(
                                    color: Colors.black26,
                                  ),
                                ),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      /// Processing fee badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFDBEAFE)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: Color(0xFF1E40AF),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              t('processing_fee', fallback: "Processing Fee:"),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF1E40AF),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              t(
                                'processing_fee_percentage',
                                fallback: "2.9% + \$0.30",
                              ),
                              style: const TextStyle(
                                color: Color(0xFF1E40AF),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Payment options title
                      Text(
                        t('payment_options', fallback: "Payment options"),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Payment methods
                      ..._paymentMethods.map(
                        (method) => _buildPaymentMethodCard(method),
                      ),
                      const SizedBox(height: 22),

                      // Pay Now button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed:
                              (selectedMethod == null ||
                                  _amountController.text.isEmpty ||
                                  _isLoading)
                              ? null
                              : _handleAddFunds,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: Colors.grey.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                            shadowColor: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.2),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  t(
                                    'open_payment_page',
                                    fallback: "Open Payment Page",
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue : const Color(0xFFF1F3F5),
            width: isSelected ? 1.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: method['color'],
                borderRadius: BorderRadius.circular(6),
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
            Expanded(
              child: Text(
                method['name'],
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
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

class PaymentWebViewScreen extends StatefulWidget {
  final String url;

  const PaymentWebViewScreen({super.key, required this.url});

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController controller;
  bool isLoading = true;
  bool _isPopped = false;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() => isLoading = true);
            _checkUrl(url);
          },
          onPageFinished: (url) {
            setState(() => isLoading = false);
            _checkUrl(url);
          },
          onNavigationRequest: (request) {
            _checkUrl(request.url);
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _checkUrl(String url) {
    if (_isPopped) return;
    final lowerUrl = url.toLowerCase();

    // Check if the URL indicates payment success
    if (lowerUrl.contains('success') ||
        lowerUrl.contains('thank-you') ||
        lowerUrl.contains('completed') ||
        lowerUrl.contains('thank_you')) {
      _isPopped = true;
      if (mounted) {
        // Show success message using SnackBar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'funds_added_success',
                fallback: 'Funds added successfully to your wallet.',
              ),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Trigger auto-refresh of the dashboard
        dashboardRefreshNotifier.value++;

        // Pop both WebView and AddFund screens in a single transition
        int count = 0;
        Navigator.of(context).popUntil((_) => count++ >= 2);
      }
    }
    // Check if the URL indicates payment cancellation or failure
    else if (lowerUrl.contains('cancel') ||
        lowerUrl.contains('error') ||
        lowerUrl.contains('failed')) {
      _isPopped = true;
      if (mounted) {
        // Pop the WebView screen
        Navigator.of(context).pop();

        // Show error snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t(
                'payment_failed',
                fallback: 'Payment failed. Please try again.',
              ),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ Minimal UI (important!)
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(t('secure_payment', fallback: "Secure Payment")),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),

          if (isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.green)),
        ],
      ),
    );
  }
}
