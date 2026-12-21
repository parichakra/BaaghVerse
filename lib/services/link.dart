import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';
import '../features/game/engine/game_engine.dart';
import '../features/game/providers/game_controller.dart';

typedef ChatMessage = ({String sender, String text, DateTime time, bool mine});
const maxChat = 200;

const _service = 'com.example.baag_chaal';
final linkProvider = ChangeNotifierProvider<Link>(Link.new);

class Link extends ChangeNotifier {
  Link(this.ref);
  final Ref ref;
  final name = 'Player ${100 + Random().nextInt(900)}';
  bool? host; // null = same-phone game
  bool connected = false;
  String message = '', gameId = '';
  String? _peer;
  final found = <String, String>{};
  ({String id, String name, String code})? pending;

  String peerName = 'Opponent';
  final chat = <ChatMessage>[];
  int unread = 0;
  bool chatOpen = false;

  void sendChat(String input) {
    final text = input.trim();
    if (!connected || text.isEmpty || text.length > maxChat) return;
    send({'type': 'CHAT_MESSAGE', 'content': text});
    chat.add((sender: name, text: text, time: DateTime.now(), mine: true));
    notifyListeners();
  }

  void openChat(bool open) {
    chatOpen = open;
    unread = 0;
    notifyListeners();
  }

  Piece get side => host == true ? Piece.tiger : Piece.goat;

  void _say(String text) {
    message = text;
    notifyListeners();
  }

  Future<void> start({required bool asHost}) async {
    await leave();
    final results = await [
      Permission.location,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.nearbyWifiDevices,
    ].request();
    if (results.values.any((s) => !s.isGranted)) {
      return _say('Allow Location and Nearby devices in app settings.');
    }
    if (!await Permission.location.serviceStatus.isEnabled) {
      return _say('Turn on Location, then try again.');
    }
    host = asHost;
    gameId = '${DateTime.now().microsecondsSinceEpoch}';
    ref.read(gameProvider.notifier).reset();
    try {
      if (asHost) {
        await Nearby().startAdvertising(name, Strategy.P2P_POINT_TO_POINT,
            serviceId: _service,
            onConnectionInitiated: _initiated,
            onConnectionResult: _result,
            onDisconnected: _lost);
        _say('Waiting for a player to join $name');
      } else {
        await Nearby().startDiscovery(name, Strategy.P2P_POINT_TO_POINT,
            serviceId: _service, onEndpointFound: (id, other, _) {
          found[id] = other;
          notifyListeners();
        }, onEndpointLost: (id) {
          found.remove(id);
          notifyListeners();
        });
        _say('Looking for games nearby');
      }
    } catch (e) {
      _say('Could not start: $e');
    }
  }

  Future<void> join(String id) async {
    _say('Connecting');
    try {
      await Nearby().requestConnection(name, id,
          onConnectionInitiated: _initiated,
          onConnectionResult: _result,
          onDisconnected: _lost);
    } catch (e) {
      _say('Could not connect. Tap Join a game to retry.');
    }
  }

  void _initiated(String id, ConnectionInfo info) {
    peerName = info.endpointName;
    pending = (id: id, name: info.endpointName, code: info.authenticationToken);
    notifyListeners();
  }

  Future<void> answer(bool accept) async {
    final id = pending!.id;
    pending = null;
    _say(accept ? 'Waiting for the other phone to accept' : 'Declined');
    if (accept) {
      await Nearby().acceptConnection(id, onPayLoadRecieved: _receive);
    } else {
      await Nearby().rejectConnection(id);
    }
  }

  void _result(String id, Status status) {
    if (status != Status.CONNECTED) return _say('Connection failed or declined.');
    _peer = id;
    connected = true;
    host! ? Nearby().stopAdvertising() : Nearby().stopDiscovery();
    _say('');
    sync();
  }

  void _lost(String id) {
    if (id != _peer) return;
    connected = false;
    _say('Opponent disconnected. Go back to start again.');
  }

  void send(Map<String, dynamic> data) {
    if (connected) {
      Nearby().sendBytesPayload(
          _peer!, Uint8List.fromList(utf8.encode(jsonEncode(data))));
    }
  }

  /// Only the host's board counts.
  void sync() {
    if (host != true) return;
    send({
      'type': 'GAME_STATE',
      'gameId': gameId,
      'state': ref.read(gameProvider).game.toJson(),
    });
  }

  void _receive(String id, Payload payload) {
    final bytes = payload.bytes;
    if (id != _peer || bytes == null || bytes.length > 4096) return;
    try {
      final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final controller = ref.read(gameProvider.notifier);
      if (data['type'] == 'CHAT_MESSAGE') {
        final text = (data['content'] as String).trim();
        if (text.isEmpty || text.length > maxChat) return;
        chat.add((sender: peerName, text: text, time: DateTime.now(), mine: false));
        if (!chatOpen) unread++;
        notifyListeners();
      } else if (host == false && data['type'] == 'GAME_STATE') {
        gameId = data['gameId'] as String;
        controller.load(GameState.fromJson(data['state']));
      } else if (host == true && data['type'] == 'MOVE_INTENT') {
        final game = ref.read(gameProvider).game;
        if (data['gameId'] == gameId &&
            data['sequence'] == game.sequence &&
            game.turn == Piece.goat) {
          controller.play(Move(data['to'] as int, from: data['from'] as int?));
        }
        sync(); // also corrects the guest after a rejected move
      }
    } catch (e) {
      debugPrint('Ignored bad message: $e');
    }
  }

  Future<void> leave() async {
    final wasOnline = host != null;
    host = null;
    connected = false;
    _peer = null;
    pending = null;
    found.clear();
    chat.clear();
    unread = 0;
    chatOpen = false;
    message = '';
    if (wasOnline) {
      await Nearby().stopAdvertising();
      await Nearby().stopDiscovery();
      await Nearby().stopAllEndpoints();
      ref.read(gameProvider.notifier).reset();
    }
    notifyListeners();
  }
}
