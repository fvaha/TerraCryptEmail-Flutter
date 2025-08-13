# Icon Requirements for Flutter App Platforms

This document provides detailed requirements for creating app icons across all Flutter-supported platforms. Use this as a guide when designing icons from your logo.

## **iOS Requirements**

### **App Store Icon (Required)**
- **Size**: 1024x1024 pixels
- **Format**: PNG
- **Background**: No transparency allowed
- **Design**: Must be a square with no rounded corners
- **Safe Area**: Keep important elements within the center 80% of the icon

### **Device Icons**
All icons should be PNG format with no transparency:

#### **iPhone Icons**
- **20x20@1x**: 20x20 pixels
- **20x20@2x**: 40x40 pixels  
- **20x20@3x**: 60x60 pixels
- **29x29@1x**: 29x29 pixels
- **29x29@2x**: 58x58 pixels
- **29x29@3x**: 87x87 pixels
- **40x40@1x**: 40x40 pixels
- **40x40@2x**: 80x80 pixels
- **40x40@3x**: 120x120 pixels
- **60x60@2x**: 120x120 pixels
- **60x60@3x**: 180x180 pixels

#### **iPad Icons**
- **20x20@1x**: 20x20 pixels
- **20x20@2x**: 40x40 pixels
- **29x29@1x**: 29x29 pixels
- **29x29@2x**: 58x58 pixels
- **40x40@1x**: 40x40 pixels
- **40x40@2x**: 80x80 pixels
- **76x76@1x**: 76x76 pixels
- **76x76@2x**: 152x152 pixels
- **83.5x83.5@2x**: 167x167 pixels

### **iOS Design Guidelines**
- Use simple, recognizable designs
- Avoid text unless it's part of your brand
- Test how the icon looks at small sizes
- Ensure good contrast against light and dark backgrounds

---

## **Android Requirements**

### **Launcher Icons**
All icons should be PNG format:

#### **Standard Icons**
- **mdpi**: 48x48 pixels
- **hdpi**: 72x72 pixels
- **xhdpi**: 96x96 pixels
- **xxhdpi**: 144x144 pixels
- **xxxhdpi**: 192x192 pixels

#### **Round Icons (Adaptive Icons)**
Same sizes as standard icons, but with rounded corners:
- **mdpi**: 48x48 pixels
- **hdpi**: 72x72 pixels
- **xhdpi**: 96x96 pixels
- **xxhdpi**: 144x144 pixels
- **xxxhdpi**: 192x192 pixels

### **Android Design Guidelines**
- Design for adaptive icons (system may apply different shapes)
- Keep important elements in the center 66% of the icon
- Use simple, bold designs that work well at small sizes
- Consider how the icon looks with different adaptive icon shapes
- Test on both light and dark themes

---

## **Windows Requirements**

### **App Icons**
- **ICO Format**: 256x256 pixels (multi-size ICO file)
- **PNG Sizes**: 16x16, 32x32, 48x48, 256x256 pixels

### **Windows Design Guidelines**
- ICO files should contain multiple sizes (16, 32, 48, 256)
- Design should be clear at both small and large sizes
- Consider how the icon looks in the taskbar and start menu
- Use simple, recognizable designs

---

## **macOS Requirements**

### **App Icons**
- **ICNS Format**: Multi-size icon container
- **Individual PNG Sizes**: 16x16, 32x32, 128x128, 256x256, 512x512, 1024x1024 pixels

### **macOS Design Guidelines**
- ICNS files contain all required sizes
- Design should work well in Dock, Finder, and Launchpad
- Consider how the icon looks with different macOS themes
- Use high-quality graphics that scale well

---

## **Linux Requirements**

### **App Icons**
- **Format**: PNG
- **Sizes**: 16x16, 32x32, 48x48, 64x64, 128x128, 256x256, 512x512 pixels

### **Linux Design Guidelines**
- Design should work across different desktop environments
- Consider how the icon looks in application menus
- Use simple, recognizable designs
- Test on different themes and color schemes

---

## **General Design Principles**

### **Universal Guidelines**
1. **Simplicity**: Design should be recognizable at small sizes
2. **Consistency**: Maintain brand identity across all sizes
3. **Contrast**: Ensure good visibility on different backgrounds
4. **Scalability**: Design should work well at all required sizes
5. **Uniqueness**: Make your app easily identifiable

### **Design Process**
1. **Start with 1024x1024**: Create your main icon at the largest size
2. **Simplify for smaller sizes**: Remove details that don't work at small sizes
3. **Test across platforms**: Ensure your design works for each platform's requirements
4. **Consider context**: How will the icon look in app stores, home screens, etc.

### **Technical Requirements**
- **Format**: PNG for most platforms, ICO for Windows, ICNS for macOS
- **Transparency**: Avoid for iOS App Store, okay for other platforms
- **Color Space**: sRGB
- **Compression**: Optimize file sizes without losing quality

### **Testing Checklist**
- [ ] Icon looks good at all required sizes
- [ ] Design is recognizable on light and dark backgrounds
- [ ] Icon works well with platform-specific features (adaptive icons, etc.)
- [ ] File sizes are reasonable
- [ ] No transparency issues for iOS App Store
- [ ] Brand consistency maintained across all sizes

### **Tools for Icon Creation**
- **Vector Graphics**: Adobe Illustrator, Figma, Sketch
- **Icon Generators**: App Icon Generator, Icon Kitchen (Android)
- **Platform Tools**: Xcode (iOS), Android Studio (Android)
- **Online Tools**: Canva, GIMP, Photoshop

### **File Naming Convention**
Use the naming conventions provided in the Flutter project structure:
- iOS: `Icon-App-{size}@{scale}.png`
- Android: `ic_launcher.png` and `ic_launcher_round.png`
- Windows: `app_icon_{size}.png`
- macOS: `app_icon_{size}.png`
- Linux: `app_icon_{size}.png`

---

## **Quick Reference Table**

| Platform | Main Size | Format | Special Requirements |
|----------|-----------|--------|---------------------|
| iOS App Store | 1024x1024 | PNG | No transparency |
| iOS Device | 180x180 | PNG | No transparency |
| Android | 192x192 | PNG | Adaptive icon ready |
| Windows | 256x256 | ICO | Multi-size ICO |
| macOS | 1024x1024 | ICNS | Multi-size container |
| Linux | 512x512 | PNG | Multiple sizes |

---

## **Delivery Checklist**

When delivering icons to developers:

- [ ] All required sizes provided
- [ ] Correct file formats for each platform
- [ ] Proper file naming conventions
- [ ] No transparency in iOS App Store icon
- [ ] Icons tested at small sizes
- [ ] Brand guidelines followed
- [ ] File sizes optimized
- [ ] Documentation provided

---

*This guide ensures your app icons will work correctly across all Flutter-supported platforms while maintaining your brand identity and providing the best user experience.*
