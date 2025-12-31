import 'package:flutter/material.dart';

class ProjectDetailsScreen extends StatelessWidget {
  const ProjectDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Fdff',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Data Warehousing Expert, Data Science & Analytics',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _postedDate(),
            const SizedBox(height: 12),
            _descriptionCard(),
            const SizedBox(height: 12),
            _projectDetailsGrid(),
            const SizedBox(height: 12),
            _skillsCard(),
            const SizedBox(height: 12),
            _proposalStats(),
            const SizedBox(height: 16),
            _clientInfo(),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: _bottomButton(),
    );
  }

  Widget _postedDate() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Posted about 14 days ago',
        style: TextStyle(color: Colors.green),
      ),
    );
  }

  Widget _descriptionCard() {
    return _card(
      title: 'Project Description',
      child: const Text(
        'fdsfdsfds',
        style: TextStyle(fontSize: 14, height: 1.5),
      ),
    );
  }

  Widget _projectDetailsGrid() {
    return _card(
      title: 'Project Details',
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
        ),
        children: const [
          _DetailItem(title: 'Payment Type', value: 'Hourly', icon: Icons.payments),
          _DetailItem(title: 'Experience Level', value: 'Entry', icon: Icons.school),
          _DetailItem(title: 'Project Duration', value: 'Less than 1 month', icon: Icons.calendar_today),
          _DetailItem(title: 'Time Required', value: 'Less than 30 hrs/week', icon: Icons.schedule),
          _DetailItem(title: 'Project Type', value: 'One time project', icon: Icons.work_outline),
          _DetailItem(title: 'No. of Freelancer', value: '1', icon: Icons.person),
        ],
      ),
    );
  }

  Widget _skillsCard() {
    return _card(
      title: 'Skills Required',
      child: Wrap(
        spacing: 8,
        children: [
          Chip(
            label: const Text('Angular'),
            backgroundColor: Colors.green.withOpacity(0.1),
            labelStyle: const TextStyle(color: Colors.green),
          ),
        ],
      ),
    );
  }

  Widget _proposalStats() {
    return _card(
      title: 'Activity',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _StatItem(title: 'Proposal', value: '1'),
          _StatItem(title: 'Invite', value: '1'),
          _StatItem(title: 'Interview', value: '0'),
          _StatItem(title: 'Hires', value: '0'),
        ],
      ),
    );
  }

  Widget _clientInfo() {
    return _card(
      title: 'Client Information',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          _InfoRow(icon: Icons.business, text: 'Workwork'),
          _InfoRow(icon: Icons.location_on, text: 'India'),
          _InfoRow(icon: Icons.verified, text: 'Payment method verified'),
          _InfoRow(icon: Icons.star, text: '4.42 of 28 reviews'),
          _InfoRow(icon: Icons.work, text: '171 projects posted • 78 hires'),
          _InfoRow(icon: Icons.attach_money, text: '\$1,449.46 total spent'),
          _InfoRow(icon: Icons.calendar_month, text: 'Member since Dec 10, 2019'),
        ],
      ),
    );
  }

  Widget _bottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Revised Proposal',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _card({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/* ------------------- Components ------------------- */

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _DetailItem({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(height: 6),

          // title
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 4),

          // value
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;

  const _StatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
