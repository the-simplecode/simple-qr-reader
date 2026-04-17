# QR Pro - QR & Barcode Scanner

A modern, minimal QR and barcode scanner app built with Flutter and Material Design 3.

## Features

- **QR & Barcode Scanning**: Scan all types of QR codes and barcodes
- **History Management**: Save and manage scanned items
- **Clipboard Integration**: Automatically copy scanned content to clipboard
- **Vibration Feedback**: Haptic feedback on successful scans
- **Permission Handling**: Proper camera permission management
- **Material Design 3**: Modern, clean interface with blue color scheme

## Getting Started

### Prerequisites

- Flutter SDK (version 3.0.0 or higher)
- Android Studio or VS Code with Flutter plugin
- Android device or emulator

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-username/qr-pro.git
cd qr-pro
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## App Structure

```
lib/
├── main.dart          # Main application entry point
android/
└── app/src/main/      # Android-specific configurations
```

## Key Dependencies

- `mobile_scanner: ^5.2.3` - QR and barcode scanning functionality
- `vibration: ^2.0.0` - Haptic feedback
- `permission_handler: ^11.0.0` - Permission management

## Usage

1. **Grant Camera Permission**: The app will request camera access when first opened
2. **Scan QR/Barcode**: Point your camera at any QR code or barcode
3. **View Results**: Scanned content will be displayed and copied to clipboard
4. **History**: Access previously scanned items from the history section
5. **Scan Again**: Tap "Scan Again" to scan another code

## Play Store Compliance

This app is designed to meet Google Play Store requirements:

- ✅ Proper camera permission handling
- ✅ No unnecessary permissions
- ✅ Material Design 3 compliance
- ✅ Android 5.0+ compatibility
- ✅ Proper app signing configuration

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions, please open an issue on the GitHub repository.