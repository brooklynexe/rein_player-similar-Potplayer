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
          LocaleKeys.menuOpenUrl: 'Buka URL',
          LocaleKeys.menuOpenFolder: 'Buka Folder',
          LocaleKeys.menuOpenClipboard: 'Buka File/URL dari Clipboard',
          LocaleKeys.menuLoadExternalAudio: 'Muat Audio Eksternal',
          LocaleKeys.menuReopenCurrentItem: 'Buka Ulang Item Terakhir',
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
