import 'package:file_picker/file_picker.dart';
import 'package:file_picker_web/file_picker_web.dart';

/// The web options for choosing card images.
///
/// By default, the picker assumes the player cancelled if the browser
/// hasn't handed over their files half a second after its file dialog
/// closes, and ignores files that arrive later. This relies on the
/// browser's own cancel event instead.
const WebOptions cardImagesWebOptions =
    FilePickerWebOptions(cancelUploadOnWindowBlur: false);
