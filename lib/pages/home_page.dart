import 'dart:convert';

import 'package:chat_bubbles/bubbles/bubble_special_three.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TextEditingController messageController = TextEditingController();

  List<MessageModel> messageList = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ChatBot"),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messageList.length,
              itemBuilder:
                  (context, index) => BubbleSpecialThree(
                    text: messageList[index].userAiMessage,
                    color: Color(0xFFE8E8EE),
                    tail: false,
                    isSender: messageList[index].isSender,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: "Search",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    sendMessage(message: messageController.text);
                    messageController.clear();
                  },
                  icon: Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  sendMessage({required String message}) async {
    messageList.add(MessageModel(userAiMessage: message, isSender: true));
    setState(() {});

    final response = await http.post(
      Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=AIzaSyAnjNP4scx0m0LF0G1Gk8mGapGqh31p1hY",
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": message},
            ],
          },
        ],
      }),
    );

    if (response.statusCode == 200) {
      String mapData = response.body;
      Map<String, dynamic> finalData = jsonDecode(mapData);

      messageList.add(
        MessageModel(
          userAiMessage:
              finalData["candidates"][0]["content"]["parts"][0]["text"],
          isSender: false,
        ),
      );

      setState(() {});
    }
  }
}

class MessageModel {
  final String userAiMessage;
  final bool isSender;

  MessageModel({required this.userAiMessage, required this.isSender});
}
