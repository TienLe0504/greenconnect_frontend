# Footer Widget - Green Connect

## Tổng Quan

Footer widget là một component responsive, có thể tùy chỉnh hoàn toàn với các hiệu ứng hover đẹp mắt và hỗ trợ đầy đủ trên Desktop, Tablet và Mobile.

## Tính Năng

### ✅ Responsive Layout
- **Desktop (≥1024px)**: 4 cột
- **Tablet (600-1024px)**: 2 cột  
- **Mobile (<600px)**: 1 cột

### ✅ 4 Cột Chính

#### 1. CÔNG TY
- Các link footer với hover effect (underline animation)
- Icons mạng xã hội (Instagram, Facebook)
- Hover effect: background color change

#### 2. CẦN GIÚP ĐỠ?
- Link hỗ trợ
- Số điện thoại với icon
- Email với icon

#### 3. ĐỊA CHỈ
- Google Maps tích hợp
- Click để mở trong Google Maps
- Fallback UI nếu map không load được

#### 4. TẢI ỨNG DỤNG CỦA CHÚNG TÔI
- Buttons download app (Google Play, App Store)
- Hover effect: border color & box shadow

### ✅ Hover Effects

1. **Footer Links**: 
   - Chữ chuyển từ xám (#9E9E9E) sang đen
   - Underline animation chạy từ trái sang phải
   
2. **Social Icons**:
   - Background hover: #F5F5F5
   - Icon color: xám → đen

3. **App Download Buttons**:
   - Border: 1px → 2px
   - Border color: #E0E0E0 → #757575
   - Box shadow nổi lên

### ✅ Styling
- Font: Montserrat (từ pubspec.yaml)
- Border top: 1px solid #E0E0E0
- Background: White
- Text colors:
  - Headings: Black (#000000)
  - Links/Content: Grey (#9E9E9E)
  - Hover: Black

## Cách Sử Dụng

### Cơ Bản

```dart
const Footer()
```

### Với Dữ Liệu Tùy Chỉnh

```dart
Footer(
  companyTitle: 'CÔNG TY',
  companyLinks: [
    FooterLink(title: 'Về chúng tôi', url: '/about'),
    FooterLink(title: 'Trở thành tài xế giao hàng', url: '/driver'),
    FooterLink(title: 'Nhà quảng cáo', url: '/advertise'),
  ],
  helpTitle: 'CẦN GIÚP ĐỠ?',
  supportText: 'Hỗ trợ khách hàng',
  phoneNumber: '+84 987 654 321',
  email: 'info@greenconnect.vn',
  addressTitle: 'ĐỊA CHỈ',
  address: '456 Nguyễn Văn Linh, Quận 7, TP.HCM',
  latitude: 10.7356416,
  longitude: 106.7019223,
  appTitle: 'TẢI ỨNG DỤNG CỦA CHÚNG TÔI',
  appDownloadLinks: [
    AppDownloadLink(
      platform: 'Google Play',
      icon: FontAwesomeIcons.googlePlay,
      url: 'https://play.google.com/store/apps/details?id=com.greenconnect',
    ),
    AppDownloadLink(
      platform: 'App Store',
      icon: FontAwesomeIcons.appStore,
      url: 'https://apps.apple.com/app/id123456789',
    ),
  ],
)
```

### Trong Home Screen

```dart
import 'package:green_connect/features/11_footer/Footer.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ... nội dung khác
        
        const SizedBox(height: 48),
        
        // Footer
        const Footer(),
      ],
    );
  }
}
```

## Data Models

### FooterLink

```dart
class FooterLink {
  final String title;
  final String url;
  
  FooterLink({required this.title, required this.url});
}
```

### AppDownloadLink

```dart
class AppDownloadLink {
  final String platform;
  final IconData icon;
  final String url;
  
  AppDownloadLink({
    required this.platform,
    required this.icon,
    required this.url,
  });
}
```

## Parameters

| Parameter | Type | Default | Mô Tả |
|-----------|------|---------|-------|
| companyTitle | String? | 'CÔNG TY' | Tiêu đề cột công ty |
| companyLinks | List<FooterLink>? | Default links | Danh sách links công ty |
| helpTitle | String? | 'CẦN GIÚP ĐỠ?' | Tiêu đề cột hỗ trợ |
| supportText | String? | 'Hỗ trợ' | Text hỗ trợ |
| phoneNumber | String? | '+84 123 456 789' | Số điện thoại |
| email | String? | 'support@greenconnect.com' | Email |
| addressTitle | String? | 'ĐỊA CHỈ' | Tiêu đề địa chỉ |
| address | String? | '123 Đường ABC...' | Địa chỉ |
| latitude | double? | 10.762622 | Vĩ độ |
| longitude | double? | 106.660172 | Kinh độ |
| appTitle | String? | 'TẢI ỨNG DỤNG...' | Tiêu đề app |
| appDownloadLinks | List<AppDownloadLink>? | Default apps | Link download apps |

## Dependencies

```yaml
dependencies:
  font_awesome_flutter: ^10.9.1
  url_launcher: ^6.2.5
```

## Lưu Ý

1. **Google Maps API**: Để hiển thị map thật, cần thay thế `YOUR_API_KEY` trong `_getStaticMapUrl()` bằng API key thật từ [Geoapify](https://www.geoapify.com/) (free).

2. **URL Launcher**: Package này đã được thêm vào pubspec.yaml để mở links external.

3. **Responsive**: Widget tự động điều chỉnh layout dựa trên kích thước màn hình.

4. **Performance**: Sử dụng `const` constructor khi có thể để tối ưu performance.

## Customization

### Thay Đổi Màu Sắc

Trong code `Footer.dart`, tìm và thay đổi:

```dart
// Border top color
Color(0xFFE0E0E0) 

// Text color - headings
Colors.black

// Text color - content
Color(0xFF9E9E9E)

// Hover background
Color(0xFFF5F5F5)
```

### Thay Đổi Font

Đảm bảo font đã được khai báo trong `pubspec.yaml`:

```yaml
fonts:
  - family: Montserrat
    fonts:
      - asset: fonts/Montserrat-Regular.ttf
      - asset: fonts/Montserrat-Medium.ttf
        weight: 500
      - asset: fonts/Montserrat-SemiBold.ttf
        weight: 600
```

## Screenshots

Xem file đính kèm để biết design mong muốn.

## License

© 2025 Green Connect. All rights reserved.
