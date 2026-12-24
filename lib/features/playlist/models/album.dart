import 'package:uuid/uuid.dart';

class Album {
  static const _uuid = Uuid();

  Album({
    required this.name,
    required this.location,
    String? id,
    this.currentItemToPlay = "",
    this.type = AlbumType.internalPlaylist,
    this.rememberPlaybackPositions = false,
    this.remoteProtocol = 'ftp',
    this.remoteHost = '',
    this.remoteEndpoint = '',
    this.remoteBucket = '',
    this.remotePath = '',
    this.remoteRegion = 'us-east-1',
    this.remotePort = 21,
    this.remoteUsername = '',
    this.remoteKeyringAccount = '',
    this.remoteUseSsl = false,
    this.remotePassive = true,
    this.externalSource = '',
    this.externalSourceMode = ExternalSourceMode.fileSelection,
  }) : id = id ?? _uuid.v4();

  String name, location, id, currentItemToPlay;
  AlbumType type;
  bool rememberPlaybackPositions;
  String remoteProtocol;
  String remoteHost;
  String remoteEndpoint;
  String remoteBucket;
  String remotePath;
  String remoteRegion;
  int remotePort;
  String remoteUsername;
  String remoteKeyringAccount;
  bool remoteUseSsl;
  bool remotePassive;
  String externalSource;
  ExternalSourceMode externalSourceMode;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'id': id,
      'currentItemToPlay': currentItemToPlay,
      'type': type.name,
      'rememberPlaybackPositions': rememberPlaybackPositions,
      'remoteProtocol': remoteProtocol,
      'remoteHost': remoteHost,
      'remoteEndpoint': remoteEndpoint,
      'remoteBucket': remoteBucket,
      'remotePath': remotePath,
      'remoteRegion': remoteRegion,
      'remotePort': remotePort,
      'remoteUsername': remoteUsername,
      'remoteKeyringAccount': remoteKeyringAccount,
      'remoteUseSsl': remoteUseSsl,
      'remotePassive': remotePassive,
      'externalSource': externalSource,
      'externalSourceMode': externalSourceMode.name,
    };
  }

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      name: json["name"] ?? "",
      location: json["location"] ?? "",
      id: json["id"],
      currentItemToPlay: json["currentItemToPlay"],
      type: AlbumType.values.byName(
        json["type"] ?? AlbumType.internalPlaylist.name,
      ),
      rememberPlaybackPositions: json["rememberPlaybackPositions"] == true,
      remoteProtocol: json["remoteProtocol"] ?? 'ftp',
      remoteHost: json["remoteHost"] ?? '',
      remoteEndpoint: json["remoteEndpoint"] ?? '',
      remoteBucket: json["remoteBucket"] ?? '',
      remotePath: json["remotePath"] ?? '',
      remoteRegion: json["remoteRegion"] ?? 'us-east-1',
      remotePort: (json["remotePort"] as num?)?.toInt() ?? 21,
      remoteUsername: json["remoteUsername"] ?? '',
      remoteKeyringAccount: json["remoteKeyringAccount"] ?? '',
      remoteUseSsl: json["remoteUseSsl"] == true,
      remotePassive: json["remotePassive"] != false,
      externalSource: json["externalSource"] ?? '',
      externalSourceMode: ExternalSourceMode.values.byName(
        json["externalSourceMode"] ?? ExternalSourceMode.fileSelection.name,
      ),
    );
  }
}

enum AlbumType {
  internalPlaylist,
  localFileNavigator,
  favoriteItem,
  favoriteFolder,
  remoteFileNavigator,
  externalPlaylist,
}

enum ExternalSourceMode {
  fileSelection,
  addressInput,
  playedItems,
  bookmarkedItems,
}
