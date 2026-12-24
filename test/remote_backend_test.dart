import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/remote_backend.dart';
import 'package:rein_player/features/playlist/models/album.dart';

void main() {
  group('RemoteBackend.buildRootUri', () {
    test('builds FTP and secure WebDAV roots with configured ports', () {
      final ftp = RemoteBackend.buildRootUri(Album(
        name: 'FTP',
        location: '',
        remoteProtocol: 'ftp',
        remoteHost: 'media.example/videos',
        remotePort: 2121,
      ));
      final webdav = RemoteBackend.buildRootUri(Album(
        name: 'WebDAV',
        location: '',
        remoteProtocol: 'webdav',
        remoteHost: 'dav.example/library',
        remotePort: 8443,
        remoteUseSsl: true,
      ));

      expect(ftp.toString(), 'ftp://media.example:2121/videos/');
      expect(webdav.toString(), 'https://dav.example:8443/library/');
    });

    test('builds S3 and configured rclone remote roots', () {
      final s3 = RemoteBackend.buildRootUri(Album(
        name: 'S3',
        location: '',
        remoteProtocol: 's3',
        remoteBucket: 'media-library',
        remotePath: 'shows/season 1',
        remoteRegion: 'us-west-2',
        remoteUsername: 'access-key',
        remoteKeyringAccount: 's3-test',
      ));
      final rclone = RemoteBackend.buildRootUri(Album(
        name: 'rclone',
        location: '',
        remoteProtocol: 'rclone',
        remoteHost: 'my-cloud',
        remotePath: 'Movies',
      ));

      expect(s3.toString(), 's3://media-library/shows/season%201/');
      expect(rclone.toString(), 'rclone://my-cloud/Movies/');
    });

    test('rejects invalid S3 buckets and traversal in remote prefixes', () {
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'S3',
          location: '',
          remoteProtocol: 's3',
          remoteBucket: 'invalid_bucket',
          remoteRegion: 'us-east-1',
        )),
        throwsFormatException,
      );
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'rclone',
          location: '',
          remoteProtocol: 'rclone',
          remoteHost: 'my-cloud',
          remotePath: '../private',
        )),
        throwsFormatException,
      );
    });

    test('rejects credentials embedded in the host and invalid ports', () {
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'Remote',
          location: '',
          remoteProtocol: 'http',
          remoteHost: 'https://user:secret@example.com/',
          remotePort: 443,
        )),
        throwsFormatException,
      );
      expect(
        () => RemoteBackend.buildRootUri(Album(
          name: 'Remote',
          location: '',
          remoteProtocol: 'http',
          remoteHost: 'example.com',
          remotePort: 70000,
        )),
        throwsFormatException,
      );
    });
  });
}
