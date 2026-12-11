# Campus Canteen App

A Flutter mobile app for ordering food from a university canteen, with a **user app** and an **admin dashboard** in one codebase. Built from a Figma design using **GetX (MVC)** and **Firebase**.

---
## Screenshots

### User app

<table>
  <tr>
    <th>Sign in</th>
    <th>Home</th>
    <th>Category products</th>
    <th>Cart</th>
  </tr>
  <tr>
    <td><img src="screenshots/user/signin.png" width="200"/></td>
    <td><img src="screenshots/user/home.png" width="200"/></td>
    <td><img src="screenshots/user/category-products.png" width="200"/></td>
    <td><img src="screenshots/user/cart.png" width="200"/></td>
  </tr>
  <tr>
    <th>Order summary</th>
    <th>Payment methods</th>
    <th>Profile</th>
    <th>Track order</th>
  </tr>
  <tr>
    <td><img src="screenshots/user/ordersummary.png" width="200"/></td>
    <td><img src="screenshots/user/paymentmethod.png" width="200"/></td>
    <td><img src="screenshots/user/profile.png" width="200"/></td>
    <td><img src="screenshots/user/trackorder.jpeg" width="200"/></td>
  </tr>
</table>

### Admin dashboard

<table>
  <tr>
    <th>Admin sign up</th>
    <th>Dashboard</th>
    <th>Side menu</th>
    <th>Running orders</th>
  </tr>
  <tr>
    <td><img src="screenshots/admin/signup.png" width="200"/></td>
    <td><img src="screenshots/admin/dashboard.png" width="200"/></td>
    <td><img src="screenshots/admin/drawer.png" width="200"/></td>
    <td><img src="screenshots/admin/runningorders.png" width="200"/></td>
  </tr>
  <tr>
    <th>Categories</th>
    <th>Add new menu</th>
    <th>Orders</th>
    <th>Supplier profile</th>
  </tr>
  <tr>
    <td><img src="screenshots/admin/categories.png" width="200"/></td>
    <td><img src="screenshots/admin/newmenu.png" width="200"/></td>
    <td><img src="screenshots/admin/orders.png" width="200"/></td>
    <td><img src="screenshots/admin/profile.png" width="200"/></td>
  </tr>
</table>

---

## Features

### User app
- Sign up / sign in with phone number and password
- Home with categories, deals and most popular items
- Category products with search and an add-to-cart sheet
- Cart, order summary, delivery address and payment methods (card, PayPal, Apple Pay, Google Pay - demo only)
- Payment successful screen
- Profile with ongoing and history orders, re-order
- Live order tracking on a real map (OpenStreetMap) with route and courier progress
- Edit profile with photo upload, saved addresses, change password, delete account

### Admin dashboard
- Admin sign up protected by a secret admin access code
- Dashboard with order statistics, new orders, running orders and order requests
- Categories and menu management (add, edit, delete items with photos and discounts)
- Deals management
- Orders list with day / week / month filters and order status updates
- Notifications and customer reviews
- Supplier profile and edit profile
- Settings (change password, delete account, log out)

---

## Tech stack

| Part | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State management | GetX |
| Architecture | MVC (models, views, controllers) with GetX bindings |
| Navigation | GetX named routes with middleware (role-based) |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Maps | flutter_map + OpenStreetMap tiles, OSRM routing |
| Location | geolocator |
| Images | image_picker (stored as compressed base64 in Firestore) |
| Fonts | Poppins, Prompt, Sen, Lato |

---

## Project structure

```
lib/
├── app/
│   ├── bindings/      # GetX bindings
│   └── routes/        # Route names and pages
├── controllers/       # Business logic (GetX controllers)
├── models/            # Data models
├── services/          # Firebase, menu, route and seed services
├── utils/             # Colors, text styles, sizes, assets, validators
├── views/             # Screens (one folder per screen)
├── widgets/           # Reusable widgets
└── main.dart
assets/
├── fonts/
├── icons/
└── images/
docs/
└── SPEC.md            # Full technical specification
```

---

## Getting started

### Requirements
- Flutter SDK (stable)
- Android Studio or VS Code
- A Firebase project
- Node.js (for the Firebase CLI)

### 1. Clone the repository
```bash
git clone https://github.com/UrwaJamil/Campus-Canteen-App-.git
cd Campus-Canteen-App-
flutter pub get
```

### 2. Connect Firebase
```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```
In the Firebase console:
1. Enable **Authentication > Email/Password**.
2. Create a **Cloud Firestore** database.
3. Publish the security rules described in `docs/SPEC.md` and set your own admin access code inside them.

### 3. Run the app
```bash
flutter run
```

---

## Accounts and roles

- **User:** choose **User** on the sign up screen.
- **Admin:** choose **Admin** on the sign up screen and enter the admin access code. The code exists only in the Firestore security rules and is not stored in this repository.

After sign in, the app opens the user home or the admin dashboard automatically, based on the account role.

## Sample data

The first time an admin signs in, the app saves the example data from the Figma design to Firestore (categories, menu items, deals, sample customers, orders and reviews), so every screen has realistic content.

---

## Demo accounts

Use these accounts to see the screens with the example data from the Figma design:

| Panel | Name | Phone number | Password |
|---|---|---|---|
| Admin | Urwa Jamil | 03000000000 | Abcd@123 |
| User | Ajwa Irfan | 03001111111 | Abcd@123 |

- **Admin panel:** dashboard statistics, new and running orders, categories and menu, deals, orders with status badges, notifications, reviews and the supplier profile.
- **User panel:** home with categories and deals, cart and checkout flow, and a profile with 4 ongoing and 4 delivered orders (track order and re-order).

New accounts start empty. Only these two demo accounts have example orders and profile data.

## Notes

- Payments are a demo. No real payment is processed, and full card numbers or CVV are never stored.
- The courier position on the tracking map is simulated along the real road route until a rider app provides live locations.
- The OSRM public server is used for routing and is meant for demos, not production.

---

## Author

**Urwa Jamil** - [GitHub](https://github.com/UrwaJamil)
