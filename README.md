# JEWEL GATE Pay & Park — Flutter source prototype

## Demo login
- Admin: `admin` / `admin123`
- Staff: `staff` / `staff123`

## Included
- JEWEL GATE Pay & Park branding and contact numbers
- Admin and staff demo login
- Car and bike vehicle entry, ticket number and entry timestamp
- Customer mobile number and SMS consent checkbox
- SIM-based entry confirmation SMS and exit/payment SMS (Android SMS permission required)
- Vehicle exit, parking fee calculation, cash/UPI method recording
- Local parking history and collection dashboard
- Admin-only rate settings

## Pricing logic
- Car: ₹60 per 24-hour block from vehicle entry; any part of another 24-hour block is charged as another full block.
- Bike: ₹30 per hour or part thereof.
- Optional bike daily rate can be set by admin; complete 24-hour blocks use that rate and remaining time is charged hourly.

## Build
This ZIP is Flutter source code, NOT an APK. It has not been compiled or tested on a physical phone.
1. Extract ZIP in a Flutter cloud build workflow or a computer with Flutter.
2. Run `flutter pub get`.
3. Ensure `android/app/src/main/AndroidManifest.xml` includes `<uses-permission android:name="android.permission.SEND_SMS" />` directly under `<manifest>` and above `<application>`. A permission note is included in `android_setup/SMS_PERMISSION.txt`.
4. Build with `flutter build apk --release`.

## SIM SMS behaviour and limitations
- At vehicle entry, the app requires the customer's mobile number and an SMS consent checkbox, then attempts to send an entry SMS.
- At exit, after the staff selects Cash or UPI, it attempts to send a fee/payment summary SMS to the same number.
- SMS is sent from the Android phone's SIM. Carrier SMS charges apply; the phone needs an active SIM and cellular network.
- Android may prompt for SEND_SMS permission. Dual-SIM devices may need a default SMS SIM configured.
- SMS sending can fail due to permission, SIM, network, carrier, device restrictions, or unsupported background/runtime conditions. Staff should verify send status and not treat SMS as proof of payment.
- Google Play heavily restricts SMS permissions; private APK distribution may be more suitable, subject to applicable Android/device policies.

## Prototype-only warning
- Data is stored locally on this phone only; it does not sync between staff/admin phones.
- Demo credentials are hard-coded and insecure.
- Rates remain in memory and reset when the app restarts.
- UPI only records the payment method; it does not verify a UPI payment or connect to a payment gateway.
- No cloud backup, server-side access control, audit log, production signing or security review.
- Do not use with real customer/payment records until these are implemented and the app is tested.
