import '../locale_keys.dart';
import 'en.dart';

class IdTranslations {
  IdTranslations._();

  static final Map<String, String> translations =
      Map<String, String>.from(EnTranslations.translations)
        ..addAll({
          LocaleKeys.success: 'Berhasil',
          LocaleKeys.error: 'Kesalahan',
          LocaleKeys.info: 'Informasi',
          LocaleKeys.warning: 'Peringatan',
          LocaleKeys.close: 'Tutup',
          LocaleKeys.cancel: 'Batal',
          LocaleKeys.confirm: 'Konfirmasi',
          LocaleKeys.delete: 'Hapus',
          LocaleKeys.clearAll: 'Hapus Semua',
          LocaleKeys.noVideoPlaying: 'Tidak ada video yang sedang diputar',
          LocaleKeys.menuNavigate: 'Navigasi',
          LocaleKeys.menuOpenFile: 'Buka File',
          LocaleKeys.menuOpenRemote: 'Buka FTP/WebDAV/HTTP',
          LocaleKeys.menuLoadSubtitle: 'Muat Subtitle',
          LocaleKeys.menuReloadSubtitle: 'Muat Ulang Subtitle',
          LocaleKeys.menuOpenScreenCapture: 'Buka Tangkapan Layar',
          LocaleKeys.menuConnect: 'Hubungkan',
          LocaleKeys.remoteConnectionName: 'Nama koneksi',
          LocaleKeys.remoteHostRootPath: 'Host / Jalur akar',
          LocaleKeys.remoteUsername: 'Nama pengguna',
          LocaleKeys.remotePassword: 'Kata sandi',
          LocaleKeys.remotePort: 'Port',
          LocaleKeys.remoteSsl: 'SSL',
          LocaleKeys.remotePassive: 'Pasif',
          LocaleKeys.remoteInvalidPort:
              'Masukkan port yang valid dari 1 sampai 65535.',
          LocaleKeys.remoteInvalidAddress:
              'Masukkan host dan jalur jarak jauh yang valid: @error',
          LocaleKeys.remoteCredentialStoreFailed:
              'Tidak dapat menyimpan kredensial jarak jauh: @error',
          LocaleKeys.openUrlInvalid:
              'Masukkan URL dengan skema, misalnya https://.',
          LocaleKeys.openUrlInvalidHost: 'Host URL tidak valid.',
          LocaleKeys.subtitleBackendRequired:
              'Pemuatan subtitle memerlukan backend pemutaran mpv.',
          LocaleKeys.subtitleLoadFailed: 'Tidak dapat memuat subtitle: @error',
          LocaleKeys.snackNoSupportedFilesToOpen:
              'Tidak ada file media atau daftar putar yang didukung dipilih.',
          LocaleKeys.openPlaylistTooLarge:
              'Ukuran file daftar putar terlalu besar untuk dibuka.',
          LocaleKeys.openPlaylistReadFailed:
              'Tidak dapat membaca daftar putar @file: @error',
          LocaleKeys.menuOpenUrl: 'Buka URL',
          LocaleKeys.menuOpenFolder: 'Buka Folder',
          LocaleKeys.menuOpenClipboard: 'Buka File/URL dari Clipboard',
          LocaleKeys.menuLoadExternalAudio: 'Muat Audio Eksternal',
          LocaleKeys.menuReopenCurrentItem: 'Buka Ulang Item Terakhir',
          LocaleKeys.keyboardHoldAlt: 'Tekan Alt + tombol',
          LocaleKeys.keyboardHoldCtrlAlt: 'Tekan Ctrl + Alt + tombol',
          LocaleKeys.kbdOpenFile: 'Buka File',
          LocaleKeys.kbdOpenUrl: 'Buka URL',
          LocaleKeys.kbdOpenFolder: 'Buka Folder',
          LocaleKeys.kbdOpenRemote: 'Buka FTP/WebDAV/HTTP',
          LocaleKeys.kbdOpenClipboard: 'Buka File/URL dari Clipboard',
          LocaleKeys.kbdReopenCurrentItem: 'Buka Ulang Item Saat Ini/Terakhir',
          LocaleKeys.kbdLoadSubtitle: 'Muat Subtitle',
          LocaleKeys.kbdReloadSubtitle: 'Muat Ulang Subtitle',
          LocaleKeys.kbdOpenScreenCapture: 'Buka Tangkapan Layar',
          LocaleKeys.snackSubtitleReloadUnavailable:
              'Tidak ada file subtitle yang dapat dimuat ulang.',
          LocaleKeys.menuAlbumFavorites: 'Album/Favorit',
          LocaleKeys.menuAddCurrentItemToFavorites:
              'Tambahkan Item Saat Ini ke Favorit',
          LocaleKeys.menuAddCurrentFolderToFavorites:
              'Tambahkan Folder Saat Ini ke Favorit',
          LocaleKeys.menuEditFavorites: 'Edit Favorit',
          LocaleKeys.menuTools: 'Alat',
          LocaleKeys.menuClosePlayback: 'Tutup Pemutaran',
          LocaleKeys.menuPlayback: 'Pemutaran',
          LocaleKeys.menuSubtitles: 'Subtitle',
          LocaleKeys.menuAddSubtitle: 'Tambah Subtitle',
          LocaleKeys.menuDisableSubtitle: 'Nonaktifkan Subtitle',
          LocaleKeys.menuSubtitleSettings: 'Pengaturan Subtitle',
          LocaleKeys.navigatorFile: 'Penjelajah File',
          LocaleKeys.navigatorAlbum: 'Penjelajah Album',
          LocaleKeys.navigatorUrl: 'Penjelajah URL',
          LocaleKeys.navigatorMenu: 'Penjelajah Menu',
          LocaleKeys.navigatorHome: 'Beranda',
          LocaleKeys.navigatorDesktop: 'Desktop',
          LocaleKeys.navigatorDownloads: 'Unduhan',
          LocaleKeys.navigatorVideos: 'Video',
          LocaleKeys.navigatorMusic: 'Musik',
          LocaleKeys.navigatorParentFolder: 'Folder induk',
          LocaleKeys.navigatorLocation: 'Lokasi',
          LocaleKeys.navigatorGoToLocation: 'Buka lokasi',
          LocaleKeys.navigatorAddSupportedFiles:
              'Tambahkan file yang didukung ke daftar putar',
          LocaleKeys.navigatorSearchFilesFolders: 'Cari file dan folder',
          LocaleKeys.navigatorNoSupportedItems:
              'Tidak ada file atau folder yang didukung.',
          LocaleKeys.navigatorCouldNotList:
              'Tidak dapat menampilkan @path:\n@error',
          LocaleKeys.navigatorNoMediaInFolder:
              'Tidak ada file media yang didukung di folder ini.',
          LocaleKeys.navigatorAddedFilesToPlaylist:
              '@count file media ditambahkan ke daftar putar.',
          LocaleKeys.navigatorCouldNotOpenFile:
              'Tidak dapat membuka @file: @error',
          LocaleKeys.navigatorMediaUrl: 'URL Media',
          LocaleKeys.navigatorOpen: 'Buka',
          LocaleKeys.navigatorNoSavedNavigators:
              'Tidak ada penjelajah URL atau jarak jauh yang tersimpan.',
          LocaleKeys.navigatorNoAlbumItems: 'Tidak ada item di album ini.',
          LocaleKeys.navigatorCouldNotOpenUrl:
              'Tidak dapat membuka URL: @error',
        });
}
