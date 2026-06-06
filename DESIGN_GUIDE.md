# 🎨 Shop App Design Guide

## Table of Contents
1. [Theme System](#theme-system)
2. [Color Palette](#color-palette)
3. [Typography](#typography)
4. [Spacing & Layout](#spacing--layout)
5. [Components](#components)
6. [Examples](#examples)

---

## Theme System

### How to Apply Theme
The app automatically applies the theme defined in `AppTheme.lightTheme()` through `main.dart`:

```dart
return MaterialApp(
  theme: AppTheme.lightTheme(),
  home: const SplashScreen(),
);
```

All Material widgets automatically inherit these styles.

---

## Color Palette

### Primary Colors
- **Primary Blue** `#0052CC` - Main brand color for CTAs
- **Primary Light** `#4A90E2` - Lighter shade
- **Primary Dark** `#003A99` - Darker shade

### Secondary Colors
- **Secondary Green** `#00B050` - Success/Positive actions
- **Secondary Light** `#4CAF50` - Lighter shade
- **Secondary Dark** `#006B2D` - Darker shade

### Status Colors
```dart
AppColors.success   // #10B981 - Green (success)
AppColors.warning   // #F59E0B - Orange (warning)
AppColors.error     // #EF4444 - Red (error)
AppColors.info      // #3B82F6 - Blue (info)
```

### Neutral Colors
```dart
AppColors.gray900   // #111827 - Darkest
AppColors.gray800   // #1F2937
AppColors.gray700   // #374151
...
AppColors.gray50    // #F9FAFB - Lightest
```

### Background Colors
```dart
AppColors.bgLight   // #F8FAFE - Light mode background
AppColors.cardBg    // #FFFFFF - Card background
AppColors.borderColor // #E1E8F5 - Border color
```

### Usage
```dart
Container(
  color: AppColors.primary,
  child: Text('Hello', style: TextStyle(color: AppColors.white)),
)
```

---

## Typography

### Text Styles (Pre-defined)
```dart
// Display Styles (Large headings)
style: Theme.of(context).textTheme.displayLarge     // 32px, Bold
style: Theme.of(context).textTheme.displayMedium    // 28px, Bold
style: Theme.of(context).textTheme.displaySmall     // 24px, Bold

// Headline Styles (Medium headings)
style: Theme.of(context).textTheme.headlineMedium   // 22px, Semi-bold
style: Theme.of(context).textTheme.headlineSmall    // 20px, Semi-bold

// Title Styles (Section titles)
style: Theme.of(context).textTheme.titleLarge       // 18px, Semi-bold
style: Theme.of(context).textTheme.titleMedium      // 16px, Semi-bold
style: Theme.of(context).textTheme.titleSmall       // 14px, Semi-bold

// Body Styles (Regular text)
style: Theme.of(context).textTheme.bodyLarge        // 16px, Regular
style: Theme.of(context).textTheme.bodyMedium       // 14px, Regular
style: Theme.of(context).textTheme.bodySmall        // 12px, Regular

// Label Styles (Small labels)
style: Theme.of(context).textTheme.labelLarge       // 14px, Bold
style: Theme.of(context).textTheme.labelMedium      // 12px, Bold
style: Theme.of(context).textTheme.labelSmall       // 10px, Bold
```

### Example
```dart
Text('Welcome', style: Theme.of(context).textTheme.displayLarge)
Text('Product Name', style: Theme.of(context).textTheme.titleLarge)
Text('Description', style: Theme.of(context).textTheme.bodyMedium)
```

---

## Spacing & Layout

### Spacing Scale
```dart
AppSpacing.xs       // 4px
AppSpacing.sm       // 8px
AppSpacing.md       // 12px
AppSpacing.lg       // 16px (most common)
AppSpacing.xl       // 24px (sections)
AppSpacing.xxl      // 32px (large sections)
```

### Usage
```dart
// Padding
Padding(
  padding: const EdgeInsets.all(AppSpacing.lg),
  child: child,
)

// Margins
SizedBox(height: AppSpacing.md)
SizedBox(width: AppSpacing.lg)

// Container spacing
Container(
  margin: const EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: AppSpacing.md,
  ),
)
```

### Border Radius
```dart
AppRadius.xs        // 4px (small corners)
AppRadius.sm        // 8px
AppRadius.md        // 12px
AppRadius.lg        // 16px (standard buttons)
AppRadius.xl        // 20px
AppRadius.xxl       // 24px (cards)
AppRadius.circle    // 50px (circular)
```

### Shadows
```dart
AppShadows.xs       // Subtle
AppShadows.sm       // Light
AppShadows.md       // Normal (most used)
AppShadows.lg       // Strong
AppShadows.xl       // Very strong
```

---

## Components

### 1. Buttons

#### Primary Button
```dart
AppPrimaryButton(
  label: 'Submit',
  onPressed: () => handleSubmit(),
  isLoading: isLoading,
  isFullWidth: true,
  iconData: Icons.check,
)
```

#### Secondary Button
```dart
AppSecondaryButton(
  label: 'Cancel',
  onPressed: () => Navigator.pop(context),
  isFullWidth: true,
)
```

#### Text Button
```dart
AppTextButton(
  label: 'Forgot Password?',
  onPressed: () => navigateTo(ForgotPasswordScreen()),
  textColor: AppColors.primary,
)
```

#### Icon Button
```dart
AppIconButton(
  icon: Icons.close,
  onPressed: () => Navigator.pop(context),
  backgroundColor: AppColors.gray100,
  color: AppColors.gray700,
)
```

### 2. Input Fields

#### Text Field
```dart
AppTextField(
  label: 'Email Address',
  hint: 'Enter your email',
  prefixIcon: Icons.email,
  keyboardType: TextInputType.emailAddress,
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Email is required';
    return null;
  },
)
```

#### Search Field
```dart
AppSearchField(
  hint: 'Search medicines...',
  onChanged: (value) => search(value),
  suffixIcon: Icons.clear,
  onSuffixIconPressed: () => clearSearch(),
)
```

#### Password Field
```dart
AppPasswordField(
  label: 'Password',
  hint: 'Enter your password',
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Password is required';
    return null;
  },
)
```

### 3. Cards

#### Generic Card
```dart
AppCard(
  padding: const EdgeInsets.all(AppSpacing.lg),
  onTap: () => handleCardTap(),
  child: Column(
    children: [
      Text('Title', style: Theme.of(context).textTheme.titleLarge),
      SizedBox(height: AppSpacing.md),
      Text('Description'),
    ],
  ),
)
```

#### Medicine Card
```dart
AppMedicineCard(
  medicineName: 'Paracetamol 500mg',
  price: 50000,
  description: 'For fever and pain',
  imageUrl: 'https://...',
  onTap: () => navigateToDetail(),
  onAddToCart: () => addToCart(),
  isSelected: false,
)
```

#### Pharmacy Card
```dart
AppPharmacyCard(
  pharmacyName: 'Nhà thuốc Tâm Phúc',
  address: '123 Nguyen Trai, District 1, HCMC',
  distance: 2.5,
  imageUrl: 'https://...',
  status: 'open', // 'open' or 'closed'
  onTap: () => navigateToPharmacy(),
)
```

#### Order Card
```dart
AppOrderCard(
  orderId: '123456',
  totalPrice: 250000,
  status: 'pending', // pending, confirmed, preparing, ready, completed, cancelled
  date: '10/01/2024 14:30',
  itemCount: 3,
  onTap: () => navigateToOrderDetail(),
)
```

### 4. App Bars

#### Custom App Bar
```dart
AppCustomAppBar(
  title: 'Screen Title',
  showBackButton: true,
  onBackPressed: () => Navigator.pop(context),
  actions: [
    IconButton(
      icon: Icon(Icons.share),
      onPressed: () => share(),
    ),
  ],
)
```

#### Home App Bar
```dart
AppHomeAppBar(
  userName: 'Nguyễn Văn A',
  avatarPath: 'https://...',
  onProfileTap: () => navigateToProfile(),
)
```

#### Tab App Bar
```dart
AppTabAppBar(
  title: 'Orders',
  tabs: ['Active', 'Completed', 'Cancelled'],
  controller: _tabController,
)
```

### 5. State Widgets

#### Empty State
```dart
AppEmptyState(
  icon: Icons.shopping_bag_outlined,
  title: 'No Items',
  description: 'Your cart is empty. Start shopping now!',
  buttonLabel: 'Continue Shopping',
  onButtonPressed: () => navigateToShop(),
)
```

#### Error State
```dart
AppErrorState(
  title: 'Something Went Wrong',
  description: 'Unable to load data. Please try again.',
  errorCode: 'ERR_001',
  buttonLabel: 'Retry',
  onButtonPressed: () => retry(),
)
```

#### Loading State
```dart
AppLoadingState(
  message: 'Loading medicines...',
)
```

### 6. Notifications

```dart
// Success
AppSnackBars.showSuccess(context, 'Medicine added to cart!');

// Error
AppSnackBars.showError(context, 'Failed to add medicine');

// Warning
AppSnackBars.showWarning(context, 'Stock is low');

// Info
AppSnackBars.showInfo(context, 'Order will arrive in 2 hours');
```

---

## Examples

### Complete Login Screen
```dart
import 'package:flutter/material.dart';
import 'package:shop_app/widgets/common/index.dart';
import 'package:shop_app/config/app_theme.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome Back',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              SizedBox(height: AppSpacing.xl),
              AppTextField(
                label: 'Email',
                hint: 'your@email.com',
                prefixIcon: Icons.email,
                controller: _emailController,
              ),
              SizedBox(height: AppSpacing.lg),
              AppPasswordField(
                label: 'Password',
                controller: _passwordController,
              ),
              SizedBox(height: AppSpacing.xl),
              AppPrimaryButton(
                label: 'Sign In',
                isLoading: _isLoading,
                onPressed: _handleLogin,
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Don\'t have an account? '),
                  AppTextButton(
                    label: 'Sign Up',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RegisterScreen()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleLogin() async {
    setState(() => _isLoading = true);
    try {
      // Login logic
      AppSnackBars.showSuccess(context, 'Login successful!');
    } catch (e) {
      AppSnackBars.showError(context, 'Login failed');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
```

### Complete Product List Screen
```dart
class MedicineListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppCustomAppBar(
        title: 'Medicines',
        showBackButton: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AppSearchField(
              hint: 'Search medicines...',
              onChanged: (value) => search(value),
            ),
            SizedBox(height: AppSpacing.lg),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.lg,
                  mainAxisSpacing: AppSpacing.lg,
                ),
                itemCount: medicines.length,
                itemBuilder: (context, index) {
                  return AppMedicineCard(
                    medicineName: medicines[index].name,
                    price: medicines[index].price,
                    description: medicines[index].description,
                    onTap: () => navigateToDetail(medicines[index]),
                    onAddToCart: () => addToCart(medicines[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Best Practices

1. **Always use AppSpacing** for consistent margins/padding
2. **Use AppColors** instead of hard-coding colors
3. **Use Theme text styles** for consistency
4. **Apply BorderRadius.circular(AppRadius.*)** for consistent corners
5. **Use BoxShadow from AppShadows** for consistency
6. **Wrap content in SafeArea** for safe areas
7. **Use Provider** for state management
8. **Use AppSnackBars** for notifications
9. **Handle errors with ErrorHandler**
10. **Use barrel imports** (index.dart) for clean imports

---

## File Organization

```
lib/
├── config/
│   ├── app_theme.dart         (Theme system)
│   └── app_constants.dart     (Constants)
├── widgets/
│   └── common/
│       ├── app_button.dart
│       ├── app_input.dart
│       ├── app_card.dart
│       ├── app_appbar.dart
│       ├── app_empty_state.dart
│       ├── app_snackbar.dart
│       └── index.dart         (Barrel export)
└── services/
    ├── error_handler.dart
    ├── local_storage_service.dart
    └── ...
```

---

## Resources

- Material Design: https://material.io
- Flutter Docs: https://flutter.dev/docs
- Theme System Docs: https://flutter.dev/docs/cookbook/design/themes
