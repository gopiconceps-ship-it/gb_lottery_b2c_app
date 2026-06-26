import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/supportchat_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class SupportchatRepository {
  final ApiRepository _apiRepository;

  SupportchatRepository(this._apiRepository);

  Future<List<SupportchatModel>> getChatHistory() async {
    try {
      await _apiRepository.getRequest(Constants.api.getChatHistory); // Using new getRequest method
      return const [
        SupportchatModel(
          id: 'msg_1',
          text: "Hey Rahul! How may i help you?",
          isMe: false,
          time: "10:00 AM",
        ),
        SupportchatModel(
          id: 'msg_2',
          text: "Hey Rahul! How may i help you?",
          isMe: true,
          time: "10:01 AM",
        ),
      ];
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> sendMessage(String text) async {
    try {
      await _apiRepository.postRequest(
        url: Constants.api.sendMessage,
        data: {'text': text},
      ); // Using new postRequest method
      return true;
    } catch (e) {
      rethrow;
    }
  }
}

