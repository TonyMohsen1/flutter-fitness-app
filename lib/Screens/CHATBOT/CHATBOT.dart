// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../global_variables.dart' as globals;
import '../../constants.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:intl/intl.dart' as intl;
import '../ACTIVITIES/Activities_TABLE.dart';
import '../TableCalendar/CalendarWithEvents.dart';

// The GetCody API key is read at build time and never committed:
//   flutter run --dart-define-from-file=env.json
// env.json is gitignored; env.example.json shows the variable name.
const String _codyApiKey = String.fromEnvironment('GETCODY_API_KEY');

class BotResponse {
  final BotData? data;

  BotResponse({this.data});

  factory BotResponse.fromJson(String jsonString) {
    Map<String, dynamic> json = jsonDecode(jsonString);
    return BotResponse(data: BotData.fromJson(json['data']));
  }
}

class BotData {
  final String? id;
  final String? content;
  final bool? machine;
  final bool? failedResponding;
  final bool? flagged;
  final String? conversationId;
  final int? createdAt;

  BotData({
    this.id,
    this.content,
    this.machine,
    this.failedResponding,
    this.flagged,
    this.conversationId,
    this.createdAt,
  });

  factory BotData.fromJson(Map<String, dynamic> json) {
    return BotData(
      id: json['id'],
      content: json['content'],
      machine: json['machine'],
      failedResponding: json['failed_responding'],
      flagged: json['flagged'],
      conversationId: json['conversation_id'],
      createdAt: json['created_at'],
    );
  }
}

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  late String _conversationId;
  List<Map<String, dynamic>> _botList = []; // Initialize as an empty list
  stt.SpeechToText _speech = stt.SpeechToText();
  bool isListening = false; // Track if speech recognition is ongoing

  @override
  void initState() {
    super.initState();
    _fetchBotList();
    _initSpeechToText();
  }

  Future<void> _initSpeechToText() async {
    bool isAvailable = await _speech.initialize(
      onStatus: (status) {
        print('Speech recognition status: $status');
      },
      onError: (error) {
        print('Speech recognition error: $error');
      },
    );

    if (isAvailable) {
      print('Speech recognition is available');
    } else {
      print('Speech recognition is not available');
    }
  }

  Future<void> _fetchBotList() async {
    var botList = await _getListBots();
    if (botList != null) {
      setState(() {
        _botList = botList;
      });
      if (_botList.isNotEmpty) {
        _initConversation(getBotIdByName("fitness") ??
            _botList[0]['id']); // Initialize with the first bot
      }
    } else {
      print('Error fetching bot list.');
    }
  }

  Future<List<Map<String, dynamic>>?> _getListBots() async {
    var url = 'https://getcody.ai/api/v1/bots';
    var headers = {
      'Authorization':
          'Bearer $_codyApiKey',
    };

    var response = await http.get(
      Uri.parse(url),
      headers: headers,
    );

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      var botData = jsonResponse['data'];
      return List<Map<String, dynamic>>.from(botData);
    } else {
      print('Error fetching bot list: ${response.statusCode}');
      return null;
    }
  }

  String? getBotIdByName(String botName) {
    final bot = _botList.firstWhere(
      (bot) => bot['name'] == botName,
      orElse: () => <String, dynamic>{},
    );
    print('botName=${botName}');
    print('bot[\'id\']=${bot['id']}');
    return bot['id'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('fitness ChatBot'),
            SizedBox(
                height: 4), // Adjust the spacing between title and subtitle
            Text('Ask me Anything', style: TextStyle(fontSize: 12)),
          ],
        ),
        leading: IconButton(
          icon: Image.asset('assets/images/ChatBot-removebg-preview.png'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_codyApiKey.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'The chatbot key is not set. Run the app with '
            '--dart-define-from-file=env.json and put your GetCody key in that file.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return _botList.isNotEmpty
        ? Column(
            children: [
              Expanded(
                child: _buildChatMessages(),
              ),
              _buildInputField(),
            ],
          )
        : const Center(
            child: CircularProgressIndicator(),
          );
  }

  Future<void> _initConversation(String botId) async {
    var conversationId = await _createConversation(botId);
    if (conversationId != null) {
      setState(() {
        _conversationId = conversationId;
      });
    } else {
      print('Error initializing conversation.');
    }
  }

  Future<String?> _createConversation(String botId) async {
    var url = 'https://getcody.ai/api/v1/conversations';
    var headers = {
      'Content-Type': 'application/json',
      'Authorization':
          'Bearer $_codyApiKey',
    };
    var body = {
      'name': 'MyConversation', // You can name your conversation
      'bot_id': botId,
    };

    var response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      var jsonResponse = jsonDecode(response.body);
      var conversationId = jsonResponse['data']['id'];
      return conversationId;
    } else {
      print('Error creating conversation: ${response.statusCode}');
      return null;
    }
  }

  Widget _buildChatMessages() {
    return ListView.builder(
      itemCount: _messages.length,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      itemBuilder: (context, index) {
        const botName = 'fitness ChatBot';
        // ignore: non_constant_identifier_names
        String UserName = globals.Name;
        const botImagePath =
            'assets/images/ChatBot-removebg-preview.png'; // Replace with your bot image file name and extension
        String? userImageUrl = globals.photoURL; // Example URL

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: _messages[index]['isBot']
                ? MainAxisAlignment.start
                : MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_messages[index]['isBot'])
                const CircleAvatar(
                  radius: 20.0,
                  backgroundImage: AssetImage(botImagePath),
                  backgroundColor: kBackgroundColor,
                ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: _messages[index]['isBot']
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      _messages[index]['isBot'] ? botName : UserName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      margin: EdgeInsets.only(
                        right: _messages[index]['isBot'] ? 64.0 : 0.0,
                        left: _messages[index]['isBot'] ? 0.0 : 64.0,
                      ),
                      decoration: BoxDecoration(
                        color: _messages[index]['isBot']
                            ? Colors.grey[300]
                            : Colors.blue[200],
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(
                              _messages[index]['isBot'] ? 0.0 : 12.0),
                          topRight: Radius.circular(
                              _messages[index]['isBot'] ? 12.0 : 0.0),
                          bottomLeft: const Radius.circular(12.0),
                          bottomRight: const Radius.circular(12.0),
                        ),
                      ),
                      child: Text(
                        _messages[index]['message'],
                        style: const TextStyle(
                          fontSize: 16.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // if (!_messages[index]['isBot'])
              //   CircleAvatar(
              //     radius: 20.0,
              //     backgroundImage: NetworkImage(userImageUrl),
              //   ),
              if (!_messages[index]['isBot'])
                CircleAvatar(
                  radius: 20.0,
                  backgroundImage: (userImageUrl.isNotEmpty)
                      ? NetworkImage(userImageUrl) as ImageProvider
                      : const AssetImage('assets/images/default_profile.png'),
                ),
              const SizedBox(width: 8.0),
            ],
          ),
        );
      },
    );
  }

  // Build input field UI
  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            icon: isListening
                ? const Icon(Icons.stop,
                    color: Colors.red) // Adjust color as needed
                : const Icon(Icons.mic),
            onPressed: () async {
              if (isListening) {
                await _stopListening();
              } else {
                await _startListening();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: () {
              _sendMessage(_textController.text);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage(String message) async {
    setState(() {
      _messages.add({'message': message, 'isBot': false});
    });

    // Check if the message indicates the user wants to go to the activity page
    if (message.toLowerCase().contains('activity')) {
      // Navigate to the ActivityPage
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ActivitiesTablePage(
              date: intl.DateFormat('yyyy-MM-dd').format(DateTime.now())),
        ),
      );
    } else if (message.toLowerCase().contains('calendar')) {
      // Navigate to the CalendarPage
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CalendarWithEvents(), // Ensure CalendarPage is defined
        ),
      );
    } else {
      var response = await _sendMessageToCody(message);

      setState(() {
        _messages.add({'message': response, 'isBot': true});
      });

      _textController.clear();
    }
  }

  Future<String?> _sendMessageToCody(String message) async {
    var url = 'https://getcody.ai/api/v1/messages';
    var headers = {
      'Content-Type': 'application/json',
      'Authorization':
          'Bearer $_codyApiKey',
    };
    var body = {
      'content': message,
      'conversation_id': _conversationId,
    };
    print('_conversationId=$_conversationId');
    var response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      print(response.body);
      BotResponse botResponse = BotResponse.fromJson(response.body);
      BotData botData = botResponse.data!;
      return botData.content;
    } else {
      return 'Error: ${response.statusCode}';
    }
  }

  Future<void> _startListening() async {
    if (_speech.isAvailable) {
      setState(() {
        isListening = true;
      });

      try {
        await _speech.listen(
          onResult: (result) {
            setState(() {
              _textController.text = result.recognizedWords;
              print("any");
            });
          },
        );
      } catch (e) {
        print('Error starting speech recognition: $e');
        setState(() {
          isListening = false;
        });
      }
    } else {
      print('Speech recognition not available');
    }
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() {
      isListening = false;
    });
  }
}
