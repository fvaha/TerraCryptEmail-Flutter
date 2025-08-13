# Flutter App Icons and Launch Images

This directory contains all the necessary icon and launch image files for all Flutter platforms.

## Directory Structure

```
assets/
├── icons/
│   ├── android/
│   │   ├── mipmap-hdpi/
│   │   │   ├── ic_launcher.png (72x72)
│   │   │   └── ic_launcher_round.png (72x72)
│   │   ├── mipmap-mdpi/
│   │   │   ├── ic_launcher.png (48x48)
│   │   │   └── ic_launcher_round.png (48x48)
│   │   ├── mipmap-xhdpi/
│   │   │   ├── ic_launcher.png (96x96)
│   │   │   └── ic_launcher_round.png (96x96)
│   │   ├── mipmap-xxhdpi/
│   │   │   ├── ic_launcher.png (144x144)
│   │   │   └── ic_launcher_round.png (144x144)
│   │   └── mipmap-xxxhdpi/
│   │       ├── ic_launcher.png (192x192)
│   │       └── ic_launcher_round.png (192x192)
│   ├── ios/
│   │   └── AppIcon.appiconset/
│   │       ├── Contents.json
│   │       ├── Icon-App-20x20@1x.png (20x20)
│   │       ├── Icon-App-20x20@2x.png (40x40)
│   │       ├── Icon-App-20x20@3x.png (60x60)
│   │       ├── Icon-App-29x29@1x.png (29x29)
│   │       ├── Icon-App-29x29@2x.png (58x58)
│   │       ├── Icon-App-29x29@3x.png (87x87)
│   │       ├── Icon-App-40x40@1x.png (40x40)
│   │       ├── Icon-App-40x40@2x.png (80x80)
│   │       ├── Icon-App-40x40@3x.png (120x120)
│   │       ├── Icon-App-60x60@2x.png (120x120)
│   │       ├── Icon-App-60x60@3x.png (180x180)
│   │       ├── Icon-App-76x76@1x.png (76x76)
│   │       ├── Icon-App-76x76@2x.png (152x152)
│   │       ├── Icon-App-83.5x83.5@2x.png (167x167)
│   │       └── Icon-App-1024x1024@1x.png (1024x1024)
│   ├── windows/
│   │   ├── app_icon.ico (256x256)
│   │   ├── app_icon_16.png (16x16)
│   │   ├── app_icon_32.png (32x32)
│   │   ├── app_icon_48.png (48x48)
│   │   └── app_icon_256.png (256x256)
│   ├── macos/
│   │   ├── app_icon.icns
│   │   ├── app_icon_16.png (16x16)
│   │   ├── app_icon_32.png (32x32)
│   │   ├── app_icon_128.png (128x128)
│   │   ├── app_icon_256.png (256x256)
│   │   ├── app_icon_512.png (512x512)
│   │   └── app_icon_1024.png (1024x1024)
│   └── linux/
│       ├── app_icon_16.png (16x16)
│       ├── app_icon_32.png (32x32)
│       ├── app_icon_48.png (48x48)
│       ├── app_icon_64.png (64x64)
│       ├── app_icon_128.png (128x128)
│       ├── app_icon_256.png (256x256)
│       └── app_icon_512.png (512x512)
└── images/
    └── launch_images/
        ├── ios/
        │   ├── LaunchImage.png (320x480)
        │   ├── LaunchImage@2x.png (640x960)
        │   └── LaunchImage@3x.png (1242x2688)
        ├── android/
        │   └── launch_image.png (1080x1920)
        ├── windows/
        │   └── launch_image.png (1920x1080)
        ├── macos/
        │   └── launch_image.png (1920x1080)
        └── linux/
            └── launch_image.png (1920x1080)
```

## Platform-Specific Requirements

### Android
- **Launcher Icons**: PNG format, square with optional rounded corners
- **Densities**: mdpi (48x48), hdpi (72x72), xhdpi (96x96), xxhdpi (144x144), xxxhdpi (192x192)
- **Round Icons**: Same sizes with rounded corners for adaptive icons

### iOS
- **App Store Icon**: 1024x1024 PNG (required)
- **Device Icons**: Various sizes for iPhone and iPad
- **Format**: PNG with no transparency for App Store icon

### Windows
- **App Icon**: ICO format (256x256)
- **Additional Sizes**: 16x16, 32x32, 48x48, 256x256 PNG

### macOS
- **App Icon**: ICNS format (contains multiple sizes)
- **Individual Sizes**: 16x16, 32x32, 128x128, 256x256, 512x512, 1024x1024 PNG

### Linux
- **App Icon**: PNG format in various sizes
- **Sizes**: 16x16, 32x32, 48x48, 64x64, 128x128, 256x256, 512x512

## Launch Images

### iOS
- **iPhone**: 320x480, 640x960, 1242x2688
- **iPad**: Various sizes for different orientations

### Android
- **Standard**: 1080x1920 (9:16 aspect ratio)

### Desktop (Windows/macOS/Linux)
- **Standard**: 1920x1080 (16:9 aspect ratio)

## Usage Instructions

1. Replace the placeholder files with your actual icon images
2. Ensure all images are in the correct format and size
3. For iOS, make sure the App Store icon has no transparency
4. For Android, consider both regular and round icon variants
5. For desktop platforms, ensure icons work well at different sizes

## Notes

- All icons should be high quality and properly scaled
- iOS App Store icon must not have transparency
- Android adaptive icons work best with simple, recognizable designs
- Desktop icons should be clear at both small and large sizes
