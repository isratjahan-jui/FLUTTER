# Implementation Plan - Flutter Web Compatibility (File Handling)

I will resolve the `dart:io` and file upload issues to ensure the application works correctly on Flutter Web.

## User Review Required

> [!WARNING]
> **SSE on Web**: The `eventsource` package may have limitations on the web regarding headers and connection persistence. I will keep the current implementation but add error handling.

## Proposed Changes

### Core Services

#### [MODIFY] [AuthService.dart](file:///E:/FLUTTER/hotelmanagement/lib/service/AuthService.dart)
- Replace `import 'dart:io'` with `import 'package:image_picker/image_picker.dart'`.
- Update `updateProfile` to accept `XFile?` instead of `File?`.
- Use adaptive logic for `MultipartFile` creation (bytes for web, file path for mobile).

#### [MODIFY] [FoodService.dart](file:///E:/FLUTTER/hotelmanagement/lib/service/FoodService.dart) & [GalleryService.dart](file:///E:/FLUTTER/hotelmanagement/lib/service/GalleryService.dart)
- Similar changes for file uploads.

### UI Components

#### [MODIFY] [ProfileController.dart](file:///E:/FLUTTER/hotelmanagement/lib/controller/shared/ProfileController.dart)
- Change `File? _image` to `XFile? _image`.
- Update `CircleAvatar` to use `Image.network` or `Image.memory` instead of `FileImage`.
- Remove `import 'dart:io'`.

#### [MODIFY] [AddHotelController.dart](file:///E:/FLUTTER/hotelmanagement/lib/controller/hotel_owner/AddHotelController.dart) etc.
- Update all image picking logic to use `XFile` and avoid `File(picked.path)`.

## Verification Plan

### Automated Tests
- I will verify that the project compiles for web using `flutter build web` (if possible) or by checking for analysis errors.

### Manual Verification
1. Ask the user to try picking an image in the Profile section on Chrome.
2. Verify that the app no longer crashes with "Unsupported operation: Platform._operatingSystem" (which happens when `dart:io` is accessed).
