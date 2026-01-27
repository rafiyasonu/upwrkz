

import 'package:flutter/material.dart';

class MakeDispute extends StatefulWidget {
  const MakeDispute({
    Key? key,
    this.isHourly,
  }) : super(key: key);

  final bool? isHourly;

  @override
  State<MakeDispute> createState() => _MakeDisputeState();
}

class _MakeDisputeState extends State<MakeDispute> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Text("Make Dispute")
    );
  }


}