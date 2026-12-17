import 'package:file_picker/file_picker.dart';

/// The web options for choosing card images, which do nothing on this
/// platform.
///
/// On the web, `card_images_web_options_web.dart` is imported instead, as
/// its options are from a package that only compiles for the web, so
/// importing it here would stop the tests from compiling.
const cardImagesWebOptions = WebOptions();
