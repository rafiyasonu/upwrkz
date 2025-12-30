import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:upwrkz/features/profile_onboarding/presentation/pages/about.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../services/country_service.dart';
import 'login.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController selectedCountryController = TextEditingController();
  final FocusNode countryFocusNode = FocusNode();

  bool isButtonEnabled = false;
  bool isFreelancer = true;

  List<Map<String, dynamic>> countryList = [];
  Map<String, dynamic>? selectedCountry;
  bool isCountryLoading = true;

  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _countryOverlayEntry;

  List<Map<String, dynamic>> filteredCountries = [];


  @override
  void initState() {
    super.initState();
    loadCountries();

    nameController.addListener(_validateForm);
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
  }

  Future<void> loadCountries() async {
    print("🔵 Fetching countries...");

    countryList = await CountryService.fetchCountries();

    print("🟢 Country list received: ${countryList.length}");

    for (var c in countryList) {
      print("➡ ${c["name"]} | Code: ${c["code"]}");
    }

    setState(() {
      isCountryLoading = false;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    selectedCountryController.dispose();
    countryFocusNode.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  void _validateForm() {
    setState(() {
      isButtonEnabled =
          nameController.text.isNotEmpty &&
              emailController.text.isNotEmpty &&
              _isValidEmail(emailController.text) &&
              passwordController.text.length >= 6 &&
              selectedCountry != null;
    });
  }

  void _createAccount() {
    if (!isButtonEnabled) return;

    userSession.isFreelancer.value = isFreelancer;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const About(),
        settings: const RouteSettings(name: '/about'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(15, 10, 15, 0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _backButton(),

                const Center(
                  child: Text(
                    "Sign Up",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                const Text(
                  "Create a new account to get started and enjoy seamless access to your account",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 30),

                _userTypeTabs(),

                const SizedBox(height: 15),

                MyTextField(
                  controller: nameController,
                  label: "Your Name",
                  prefixIcon: Icons.person,
                ),

                const SizedBox(height: 15),

                MyTextField(
                  controller: emailController,
                  label: "Email Address",
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 15),

                MyTextField(
                  controller: passwordController,
                  label: "Create Password",
                  prefixIcon: Icons.lock,
                  suffixIcon: Icons.visibility_off_outlined,
                  obscureText: true,
                ),

                const SizedBox(height: 15),

                countryDropdown(),

                const SizedBox(height: 30),

                DynamicButton(
                  text: "Signup",
                  isEnabled: isButtonEnabled,
                  onPressed: _createAccount,
                ),

                const SizedBox(height: 15),

                _loginText(),

                const SizedBox(height: 20),
                Divider(thickness: 1, color: Colors.black12),
                const SizedBox(height: 15),

                const Center(
                  child: Text(
                    "Or continue with",
                    style: TextStyle(color: AppColors.subtitleColor),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialButton('assets/images/facebook.png'),
                    const SizedBox(width: 15),
                    _socialButton('assets/images/google.png'),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------- UI COMPONENTS ----------------------

  Widget _backButton() {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 15),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsetsDirectional.only(start: 6),
            child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _userTypeTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        children: [
          _tabButton("Freelancer", Icons.engineering, true),
          const SizedBox(width: 6),
          _tabButton("Employer", Icons.business_center, false),
        ],
      ),
    );
  }

  Widget _tabButton(String label, IconData icon, bool freelancerTab) {
    final active = freelancerTab == isFreelancer;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isFreelancer = freelancerTab;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? (freelancerTab ? AppColors.primary : const Color(0xFF5DBB63))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: active ? Colors.white : Colors.black87, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Already have an account? ",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Login()),
            );
          },
          child: const Text(
            "Sign In",
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButton(String asset) {
    return Container(
      height: 40,
      width: 40,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Image.asset(asset),
    );
  }

  Widget countryDropdown() {
    if (isCountryLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Builder(
      builder: (fieldContext) => CompositedTransformTarget(
        link: _layerLink,
        child: TextField(
          controller: selectedCountryController,
          focusNode: countryFocusNode,
          readOnly: false,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.public, color: Colors.grey, size: 18),
            suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey, size: 24),
            hintText: "Select Country",
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: const BorderSide(color: Colors.black12, width: 1),
            ),
          ),

          onTap: () {
            _showCountryDropdown(fieldContext);   // ← use field context
          },

          onChanged: (value) {
            _filterCountries(value);
            _showCountryDropdown(fieldContext);   // ← use field context
          },
        ),
      ),
    );
  }

  void _filterCountries(String query) {
    setState(() {
      filteredCountries = countryList
          .where((c) {
        final name = c["name"];
        if (name == null) return false;
        return name
            .toString()
            .toLowerCase()
            .contains(query.toLowerCase());
      })
          .toList();
    });
  }
  void _showCountryDropdown(BuildContext context) {
    _countryOverlayEntry?.remove();
    _countryOverlayEntry = null;
    final ScrollController _scrollController = ScrollController();

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    if (filteredCountries.isEmpty) {
      filteredCountries = countryList;
    }

    _countryOverlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 6),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 270,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.zero,
                  itemCount: filteredCountries.length,
                  itemBuilder: (context, index) {
                    final country = filteredCountries[index];
                    final code = country["code"]?.toString() ?? "";
                    return ListTile(
                      leading: code.length == 2
                          ? SizedBox(
                        width: 28,
                        height: 20,
                        child: CountryFlag.fromCountryCode(
                          code.toUpperCase(),
                        ),
                      )
                          : const SizedBox(),
                      title: Text(country["name"]),
                      onTap: () {
                        selectedCountryController.text = country["name"];
                        selectedCountry = country;

                        _countryOverlayEntry?.remove();
                        _countryOverlayEntry = null;

                        _validateForm();
                      },
                    );
                  },
                ),
              )
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_countryOverlayEntry!);
  }

}
