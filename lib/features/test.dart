// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:country_flags/country_flags.dart';
// import 'package:flutter/material.dart';
// import 'package:upwrkz/features/profile_onboarding/presentation/pages/about.dart';
//
// import '../../../../Utils/auth_user.dart';
// import '../../../../core/constants/colors.dart';
// import '../../../../core/session/session.dart';
// import '../../../../core/widgets/buttons/dynamic_button.dart';
// import '../../../../core/widgets/textfields/my_text_field.dart';
// import 'login.dart';
//
// class Signup extends StatefulWidget {
//   const Signup({super.key});
//
//   @override
//   State<Signup> createState() => _SignupState();
// }
//
// class _SignupState extends State<Signup> {
//   final FocusNode countryFocusNode = FocusNode();
//
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController selectedCountryController = TextEditingController();
//
//   bool isButtonEnabled = false;
//   bool isFreelancer = true;
//   bool isLoading = false;
//
//   final LayerLink _layerLink = LayerLink();
//   OverlayEntry? _overlayEntry;
//
//   String selectedCountry = "";
//
//   // COUNTRY LIST
//   List<String> countries = [
//     "India",
//     "United States",
//     "United Kingdom",
//     "Canada",
//     "Australia",
//     "Germany",
//     "France",
//     "Japan",
//     "China",
//     "Brazil",
//     "Pakistan",
//   ];
//
//   List<String> filteredCountries = [];
//
//   Map<String, String> countryCodes = {
//     "India": "IN",
//     "United States": "US",
//     "United Kingdom": "GB",
//     "Canada": "CA",
//     "Australia": "AU",
//     "Germany": "DE",
//     "France": "FR",
//     "Japan": "JP",
//     "China": "CN",
//     "Brazil": "BR",
//     "Pakistan": "PK",
//   };
//
//   @override
//   void initState() {
//     super.initState();
//
//     filteredCountries = countries;
//
//     countryFocusNode.addListener(() {
//       if (!countryFocusNode.hasFocus) {
//         _removeDropdown();
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     countryFocusNode.dispose();
//     nameController.dispose();
//     emailController.dispose();
//     passwordController.dispose();
//     selectedCountryController.dispose();
//     super.dispose();
//   }
//
//   // EMAIL VALIDATION
//   bool _isValidEmail(String email) {
//     return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
//   }
//
//   // FORM VALIDATION
//   void _validateForm() {
//     setState(() {
//       isButtonEnabled =
//           nameController.text.isNotEmpty &&
//               emailController.text.isNotEmpty &&
//               _isValidEmail(emailController.text) &&
//               passwordController.text.length >= 6 &&
//               selectedCountry.isNotEmpty;
//     });
//   }
//
//   void _removeDropdown() {
//     _overlayEntry?.remove();
//     _overlayEntry = null;
//   }
//
//   void _filterCountries(String text) {
//     setState(() {
//       filteredCountries =
//           countries.where((c) => c.toLowerCase().contains(text.toLowerCase())).toList();
//     });
//   }
//
//   void _showDropdown(BuildContext fieldContext, StateSetter setStatePopup) {
//     _removeDropdown();
//
//     final RenderBox renderBox = fieldContext.findRenderObject() as RenderBox;
//     final size = renderBox.size;
//
//     _overlayEntry = OverlayEntry(
//       builder: (_) => Positioned(
//         width: size.width,
//         child: CompositedTransformFollower(
//           link: _layerLink,
//           offset: Offset(0, size.height + 5),
//           child: Material(
//             elevation: 4,
//             borderRadius: BorderRadius.circular(12),
//             child: Container(
//               height: 250,
//               decoration: BoxDecoration(
//                   color: Colors.white, borderRadius: BorderRadius.circular(12)),
//               child: Scrollbar(
//                 thumbVisibility: true,
//                 child: ListView.builder(
//                   padding: EdgeInsets.zero,
//                   itemCount: filteredCountries.length,
//                   itemBuilder: (context, index) {
//                     final country = filteredCountries[index];
//                     final code = countryCodes[country] ?? "IN";
//
//                     return ListTile(
//                       leading: CountryFlag.fromCountryCode(
//                         code,
//                         width: 28,
//                         height: 20,
//                       ),
//                       title: Text(country),
//                       onTap: () {
//                         selectedCountryController.text = country;
//                         selectedCountry = country;
//                         _validateForm();
//                         _removeDropdown();
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//
//     Overlay.of(context).insert(_overlayEntry!);
//   }
//
//   // SIGNUP API CALL
//   void _createAccount() async {
//     if (!isButtonEnabled) return;
//
//     setState(() => isLoading = true);
//
//     try {
//       final api = AuthUser();
//
//       final payload = {
//         // "name": nameController.text,
//         "email": emailController.text,
//         "regpassword": passwordController.text,
//         "country": selectedCountry,
//         "account_type": isFreelancer ? "F" : "E",
//         "regusername":'moin123',
//         "fname":'moin',
//         "lname":'alam'
//       };
//
//       final response = await api.callApi(
//         method: "CUSTOM_POST",
//         api: "/signup",
//         data: payload,
//       );
//       print('resp:$response');
//       if (response["status"] == true) {
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setString("member_data", jsonEncode(response));
//
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => const About()),
//         );
//       } else {
//         _showError(response["message"] ?? "Registration failed");
//       }
//     } catch (e) {
//       _showError("Something went wrong. Try again.");
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//
//   void _showError(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _backButton(),
//                 _header(),
//                 const SizedBox(height: 30),
//                 _userTypeTabs(),
//                 const SizedBox(height: 15),
//
//                 // NAME FIELD
//
//                 MyTextField(
//                   controller: nameController,
//                   label: "Your Name",
//                   prefixIcon: Icons.person,
//                   onChanged: (_) => _validateForm(),
//                 ),
//
//
//                 const SizedBox(height: 15),
//
//                 // EMAIL FIELD
//                 MyTextField(
//                   controller: emailController,
//                   label: "Email Address",
//                   prefixIcon: Icons.email,
//                   keyboardType: TextInputType.emailAddress,
//                   onChanged: (_) => _validateForm(),
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 // PASSWORD FIELD
//                 MyTextField(
//                   controller: passwordController,
//                   label: "Create Password",
//                   prefixIcon: Icons.lock,
//                   suffixIcon: Icons.visibility_off_outlined,
//                   obscureText: true,
//                   onChanged: (_) => _validateForm(),
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 // COUNTRY FIELD
//                 countryField(),
//                 const SizedBox(height: 30),
//
//                 DynamicButton(
//                   text: isLoading ? "Please Wait..." : "Signup",
//                   isEnabled: isButtonEnabled && !isLoading,
//                   onPressed: _createAccount,
//                 ),
//
//                 const SizedBox(height: 20),
//                 _loginText(),
//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // COUNTRY FIELD UI
//   Widget countryField() {
//     return StatefulBuilder(
//       builder: (context, setStatePopup) {
//         return CompositedTransformTarget(
//           link: _layerLink,
//           child: TextField(
//             controller: selectedCountryController,
//             focusNode: countryFocusNode,
//             readOnly: false, // user can type
//             decoration: InputDecoration(
//               prefixIcon: const Icon(Icons.public, color: Colors.grey, size: 18),
//               suffixIcon: Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24,),
//               hintText: "Select Country",
//               hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
//               filled: true,
//               fillColor: Colors.white,
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(30),
//                 borderSide: const BorderSide(color: Colors.black12, width: 1),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(30),
//                 borderSide: const BorderSide(color: Colors.black12, width: 1),
//               ),
//             ),
//
//
//             onTap: () => _showDropdown(context, setStatePopup),
//
//             onChanged: (value) {
//               _filterCountries(value);
//               _showDropdown(context, setStatePopup); // recreated safely now
//             },
//
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _backButton() {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 15),
//       child: GestureDetector(
//         onTap: () => Navigator.pop(context),
//         child: Container(
//           width: 28,
//           height: 28,
//           decoration: BoxDecoration(
//             color: AppColors.primary,
//             shape: BoxShape.circle,
//           ),
//           child:
//           const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
//         ),
//       ),
//     );
//   }
//
//   Widget _header() {
//     return const Center(
//       child: Column(
//         children: [
//           Text(
//             "Sign Up",
//             style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
//           ),
//           SizedBox(height: 10),
//           Text(
//             "Create a new account to get started",
//             textAlign: TextAlign.center,
//             style: TextStyle(color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _userTypeTabs() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(40),
//       ),
//       child: Row(
//         children: [
//           _tabButton("Freelancer", true),
//           const SizedBox(width: 6),
//           _tabButton("Employer", false),
//         ],
//       ),
//     );
//   }
//
//   Widget _tabButton(String text, bool freelancerTab) {
//     final active = freelancerTab == isFreelancer;
//
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => isFreelancer = freelancerTab),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             color: active ? AppColors.primary : Colors.white,
//             borderRadius: BorderRadius.circular(30),
//           ),
//           child: Center(
//             child: Text(
//               text,
//               style: TextStyle(
//                 color: active ? Colors.white : Colors.black,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _loginText() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text("Already have an account? "),
//         GestureDetector(
//           onTap: () => Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const Login()),
//           ),
//           child: const Text(
//             "Sign In",
//             style: TextStyle(
//                 color: AppColors.primary, fontWeight: FontWeight.bold),
//           ),
//         ),
//       ],
//     );
//   }
// }




// "import 'package:country_flags/country_flags.dart';
// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:flutter/material.dart';
// import 'package:upwrkz/features/profile_onboarding/presentation/pages/about.dart';
//
// import '../../../../core/constants/colors.dart';
// import '../../../../core/session/session.dart';
// import '../../../../core/widgets/buttons/dynamic_button.dart';
// import '../../../../core/widgets/textfields/my_text_field.dart';
// import 'login.dart';
//
// class Signup extends StatefulWidget {
// const Signup({super.key});
//
// @override
// State<Signup> createState() => _SignupState();
// }
//
// class _SignupState extends State<Signup> {
// final FocusNode countryFocusNode = FocusNode();
//
// final TextEditingController nameController = TextEditingController();
// final TextEditingController emailController = TextEditingController();
// final TextEditingController passwordController = TextEditingController();
//
// bool isButtonEnabled = false;
// bool isFreelancer = true;
//
// final LayerLink _layerLink = LayerLink();
// final TextEditingController selectedCountryController = TextEditingController();
//
// List<String> filteredCountries = [];
// OverlayEntry? _overlayEntry;
// void _filterCountries(String query) {
// setState(() {
// filteredCountries = countries
//     .where((c) => c.toLowerCase().contains(query.toLowerCase()))
//     .toList();
// });
// }
//
// void _showDropdown(BuildContext context, StateSetter setStateMain) {
// // 1️⃣ Remove existing overlay
// _overlayEntry?.remove();
// _overlayEntry = null;
//
// final RenderBox renderBox = context.findRenderObject() as RenderBox;
// final size = renderBox.size;
//
// filteredCountries = selectedCountryController.text.isEmpty
// ? countries
//     : filteredCountries;
//
// _overlayEntry = OverlayEntry(
// builder: (context) => Positioned(
// width: size.width,
// child: CompositedTransformFollower(
// link: _layerLink,
// offset: Offset(0, size.height + 5),
// showWhenUnlinked: false,
// child: Material(
// elevation: 4,
// borderRadius: BorderRadius.circular(12),
// child: Container(
// height: 270,
// decoration: BoxDecoration(
// color: Colors.white,
// borderRadius: BorderRadius.circular(12),
// ),
// child: Scrollbar(
// thumbVisibility: true,          // 👈 always show scrollbar
// trackVisibility: false,         // optional
// child: ListView.builder(
// padding: EdgeInsets.zero,
// itemCount: filteredCountries.length,
// itemBuilder: (context, index) {
// final country = filteredCountries[index];
// final code = countryCodes[country] ?? "";
//
// return ListTile(
// leading: CountryFlag.fromCountryCode(
// code.toUpperCase(),
// width: 28,
// height: 20,
// ),
// title: Text(country),
// onTap: () {
// selectedCountryController.text = country;
// selectedCountry = country;
// _validateForm();
// _overlayEntry?.remove();
// _overlayEntry = null;
// },
// );
// },
// ),
// ),
//
// ),
// ),
// ),
// ),
// );
//
// Overlay.of(context).insert(_overlayEntry!);
// }
//
//
//
// final TextEditingController countrySearchController = TextEditingController();
// String selectedCountry = "";
//
// List<String> countries = [
// "India",
// "United States",
// "United Kingdom",
// "Canada",
// "Australia",
// "Germany",
// "France",
// "Japan",
// "China",
// "Brazil",
// "Pakistan",
// ];
//
// Map<String, String> countryCodes = {
// "India": "IN",
// "United States": "US",
// "United Kingdom": "GB",
// "Canada": "CA",
// "Australia": "AU",
// "Germany": "DE",
// "France": "FR",
// "Japan": "JP",
// "China": "CN",
// "Brazil": "BR",
// "Pakistan": "PK",
// };
//
//
// @override
// void initState() {
// super.initState();
//
// countryFocusNode.addListener(() {
// if (!countryFocusNode.hasFocus) {
// _overlayEntry?.remove();
// _overlayEntry = null;
// }
// });
// }
//
// @override
// void dispose() {
// countryFocusNode.dispose();
// nameController.dispose();
// emailController.dispose();
// passwordController.dispose();
// selectedCountryController.dispose(); // dispose here safely
// super.dispose();
// }
//
//
// bool _isValidEmail(String email) {
// return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
// }
//
// void _validateForm() {
// setState(() {
// isButtonEnabled = nameController.text.isNotEmpty &&
// emailController.text.isNotEmpty &&
// _isValidEmail(emailController.text) &&
// passwordController.text.length >= 6 &&
// selectedCountry != "Select Country";
// });
// }
//
// void _createAccount() {
// if (isButtonEnabled) {
// userSession.isFreelancer = isFreelancer;
// Navigator.push(
// context,
// MaterialPageRoute(
// builder: (_) => const About(),
// settings: const RouteSettings(name: '/about'),
// ),
// );
// }
// }
//
// @override
// Widget build(BuildContext context) {
// final fullWidth = MediaQuery.of(context).size.width - 30;
//
// return Scaffold(
// backgroundColor: AppColors.backgroundColor,
// body: SafeArea(
// child: Padding(
// padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 15, 0),
// child: SingleChildScrollView(
// child: Column(
// crossAxisAlignment: CrossAxisAlignment.start,
// children: [
// Padding(
// padding: const EdgeInsetsDirectional.fromSTEB(0, 0, 0, 15),
// child: Row(
// mainAxisAlignment: MainAxisAlignment.start,
// children: [
// GestureDetector(
// onTap: () {
// Navigator.pop(context);
// },
// child: Container(
// width: 28,
// height: 28,
// decoration: BoxDecoration(
// color: AppColors.primary,
// shape: BoxShape.circle,
// boxShadow: [
// BoxShadow(
// color: Colors.black.withOpacity(0.1),
// blurRadius: 4,
// offset: Offset(0, 2),
// ),
// ],
// ),
// child: const Padding(
// padding:
// EdgeInsetsDirectional.fromSTEB(6, 0, 0, 0),
// child: Icon(
// Icons.arrow_back_ios,
// size: 18,
// color: Colors.white,
// ),
// ),
// ),
// ),
// ],
// ),
// ),
//
// const Center(
// child: Text(
// "Sign Up",
// style: TextStyle(
// fontSize: 24,
// fontWeight: FontWeight.w600,
// color: Colors.black,
// ),
// ),
// ),
//
// const SizedBox(height: 10),
// const Text(
// "Create a new account to get started and enjoy seamless access to your account",
// textAlign: TextAlign.center,
// style: TextStyle(
// color: AppColors.textColor,
// fontSize: 14,
// fontWeight: FontWeight.w500,
// ),
// ),
//
// const SizedBox(height: 30),
//
// _userTypeTabs(),
//
// const SizedBox(height: 15),
//
// MyTextField(
// controller: nameController,
// label: "Your Name",
// prefixIcon: Icons.person,
// ),
//
// const SizedBox(height: 15),
//
// MyTextField(
// controller: emailController,
// label: "Email Address",
// prefixIcon: Icons.email,
// keyboardType: TextInputType.emailAddress,
// ),
//
// const SizedBox(height: 15),
//
// MyTextField(
// controller: passwordController,
// label: "Create Password",
// prefixIcon: Icons.lock,
// suffixIcon: Icons.visibility_off_outlined,
// obscureText: true,
// ),
//
// const SizedBox(height: 15),
//
// countryField(),
//
// const SizedBox(height: 30),
//
// DynamicButton(
// text: "Signup",
// isEnabled: isButtonEnabled,
// onPressed: _createAccount,
// ),
//
// const SizedBox(height: 15),
//
// _loginText(),
//
// const SizedBox(height: 20),
// Divider(thickness: 1, color: Colors.black12),
// const SizedBox(height: 15),
//
// const Center(
// child: Text(
// "Or continue with",
// style: TextStyle(color: AppColors.subtitleColor),
// ),
// ),
//
// const SizedBox(height: 15),
//
// Row(
// mainAxisAlignment: MainAxisAlignment.center,
// children: [
// _socialButton('assets/images/facebook.png'),
// const SizedBox(width: 15),
// _socialButton('assets/images/google.png'),
// ],
// ),
//
// const SizedBox(height: 40),
// ],
// ),
// ),
// ),
// ),
// );
// }
//
// Widget _userTypeTabs() {
// return Container(
// padding: const EdgeInsets.all(4),
// decoration: BoxDecoration(
// color: Colors.white,
// borderRadius: BorderRadius.circular(40),
// ),
// child: Row(
// children: [
// _tabButton("Freelancer", Icons.engineering, true),
// const SizedBox(width: 6),
// _tabButton("Employer", Icons.business_center, false),
// ],
// ),
// );
// }
//
// Widget _tabButton(String label, IconData icon, bool freelancerTab) {
// final active = freelancerTab == isFreelancer;
//
// return Expanded(
// child: GestureDetector(
// onTap: () {
// setState(() {
// isFreelancer = freelancerTab;
// });
// },
// child: AnimatedContainer(
// duration: const Duration(milliseconds: 200),
// padding: const EdgeInsets.symmetric(vertical: 10),
// decoration: BoxDecoration(
// color: active
// ? (freelancerTab ? AppColors.primary : const Color(0xFF5DBB63))
//     : Colors.transparent,
// borderRadius: BorderRadius.circular(30),
// ),
// child: Row(
// mainAxisAlignment: MainAxisAlignment.center,
// children: [
// Icon(icon, color: active ? Colors.white : Colors.black87, size: 18),
// const SizedBox(width: 6),
// Text(
// label,
// style: TextStyle(
// fontSize: 13,
// fontWeight: FontWeight.w600,
// color: active ? Colors.white : Colors.black87,
// ),
// ),
// ],
// ),
// ),
// ),
// );
// }
//
// Widget _loginText() {
// return Row(
// mainAxisAlignment: MainAxisAlignment.center,
// children: [
// const Text(
// "Already have an account? ",
// style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
// ),
// GestureDetector(
// onTap: () {
// Navigator.pushReplacement(
// context,
// MaterialPageRoute(builder: (context) => const Login()),
// );
// },
// child: const Text(
// "Sign In",
// style: TextStyle(
// color: AppColors.primary,
// fontWeight: FontWeight.bold,
// ),
// ),
// ),
// ],
// );
// }
//
// Widget _socialButton(String asset) {
// return Container(
// height: 40,
// width: 40,
// padding: const EdgeInsets.all(10),
// decoration: BoxDecoration(
// color: Colors.white,
// shape: BoxShape.circle,
// boxShadow: [
// BoxShadow(
// color: Colors.black.withOpacity(0.1),
// blurRadius: 4,
// offset: const Offset(0, 2),
// ),
// ],
// ),
// child: Image.asset(asset),
// );
// }
//
// Widget countryField() {
// return StatefulBuilder(
// builder: (context, setStatePopup) {
// return CompositedTransformTarget(
// link: _layerLink,
// child: TextField(
// controller: selectedCountryController,
// focusNode: countryFocusNode,
// readOnly: false, // user can type
// decoration: InputDecoration(
// prefixIcon: const Icon(Icons.public, color: Colors.grey, size: 18),
// suffixIcon: Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24,),
// hintText: "Select Country",
// hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
// filled: true,
// fillColor: Colors.white,
// contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//
// enabledBorder: OutlineInputBorder(
// borderRadius: BorderRadius.circular(30),
// borderSide: const BorderSide(color: Colors.black12, width: 1),
// ),
// focusedBorder: OutlineInputBorder(
// borderRadius: BorderRadius.circular(30),
// borderSide: const BorderSide(color: Colors.black12, width: 1),
// ),
// ),
//
//
// onTap: () => _showDropdown(context, setStatePopup),
//
// onChanged: (value) {
// _filterCountries(value);
// _showDropdown(context, setStatePopup); // recreated safely now
// },
//
// ),
// );
// },
// );
// }
//
//
//
// }




