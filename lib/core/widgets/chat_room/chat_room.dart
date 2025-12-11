import 'package:flutter/material.dart';
import 'package:upwrkz/core/constants/colors.dart';

class ChatRoomWidget extends StatelessWidget {
  const ChatRoomWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                /// PROFILE IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: Image.asset(
                    "assets/images/profileimg.png",
                    width: 35,
                    height: 35,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(width: 10),

                /// MAIN CONTENT
                Text(
                  "Archana Rawat",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            Divider(color: Colors.black12,),
            const SizedBox(height: 5),
            Text(
              "Yesterday",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 12),
            /// MESSAGES LIST
            Expanded(
              child: ListView(
                children: [
                  _senderBubble(
                    message: "Hi, any update today?",
                    time: "03:28PM",
                  ),
                  _receiverBubble(
                    message: "Hello, yes . How are you?",
                    time: "03:29PM",
                  ),
                  _senderBubble(
                    message: "I’m good, what about you?",
                    time: "09:08PM",
                  ),
                  _receiverBubble(
                    message:
                    "I’m also good, thank you for asking, your order is on the way, it will expected to deliver on today evening.",
                    time: "10:00PM",
                  ),
                  _senderBubble(
                    message: "I’m good, what about you?",
                    time: "09:08PM",
                  ),
                  _receiverBubble(
                    message:
                    "I’m also good, thank you for asking, your order is on the way, it will expected to deliver on today evening.",
                    time: "10:00PM",
                  ),
                ],
              ),
            ),

            /// TEXT INPUT AREA
            Container(
              padding: const EdgeInsets.fromLTRB(0, 15, 0, 5),
              decoration: const BoxDecoration(color: Colors.white),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const TextField(
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Message",
                          hintStyle: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.send, color: Colors.white, size: 22,),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }

  /// --- RECEIVER BUBBLE (Right side / Green bubble)
  Widget _receiverBubble({required String message, required String time}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(top: 8),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(
            color: const Color(0xffd9fdd3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            message,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
        SizedBox(height: 2),
        Text(
          time,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  /// --- SENDER BUBBLE (Left side / Light Grey bubble)
  Widget _senderBubble({required String message, required String time}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(top: 8),
          constraints: const BoxConstraints(maxWidth: 260),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            message,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
        SizedBox(height: 2),
        Text(
          time,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }
}
