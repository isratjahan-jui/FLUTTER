# AUDIT_REPORT.md — MultiHotelManagement (Flutter + Spring Boot)

**Auditor:** Independent AI auditor (ox-alpha). Code-লেখকের কোনো claim বিশ্বাস করা হয়নি — সব কিছু actual source পড়ে verify করা হয়েছে।
**Audit date:** 2026-08-24
**Backend:** `F:\git hub\practice\FLUTTER\MultiHotelManagement` (Spring Boot, Java 17+, port 8085)
**Frontend:** `F:\git hub\practice\FLUTTER\hotelmanagement` (Flutter + Dio + Provider, baseUrl `http://10.0.2.2:8085`)

---

## 0. Platform note (CORS rule compliance)

- Frontend `lib/core/api/api_endpoints.dart:2` → `baseUrl = 'http://10.0.2.2:8085'` — এটি **Android emulator** alias। অর্থাৎ app টি native Android হিসেবে চলে। **CORS এখানে প্রযোজ্য নয়** (browser-only concept)।
- তবে লক্ষণীয়: backend `SecurityConfig.java:221-225` CORS শুধু `localhost:4200` ও `192.168.88.250:4200` origin-এর জন্য allow করে (Angular-এর জন্য লেখা)। ভবিষ্যতে Flutter Web (Chrome) দিয়ে চালালে network error হবে — কিন্তু বর্তমান target-এ (native Android) এটি কোনো সমস্যা নয়।
- Payment gateway WebView (`payment_gateway.dart`) ভিতরে browser engine ব্যবহার করে — সেখানে SSLCommerz domain থেকে backend callback-এ redirect হওয়ার সময় theoretical CORS প্রশ্ন আসতে পারে; backend `SecurityConfig.java:209-217` callback path-গুলোতে permissive CORS রেখেছে। Runtime behavior **manual testing ছাড়া verify করা যায়নি**।

---

## Build / Compile Evidence (প্রমাণসহ)

| Check | Command | Result |
|---|---|---|
| Backend compile | `.\mvnw.cmd -q -DskipTests compile` (workdir: MultiHotelManagement) | **EXIT=0 — SUCCESS, zero error** |
| Frontend analyze | `flutter analyze --no-pub` (workdir: hotelmanagement) | **ERROR_COUNT=0** (94 issues, সবই `info`/`warning` lint — কোনো compile error নেই) |

> এই রিপোর্টে প্রস্তাবিত **কোনো নতুন কোড লেখা হয়নি**, তাই নতুন snippet compile করার প্রয়োজন হয়নি। সব finding existing code-এর static verification।

---

## STEP 1 — Backend Endpoint Inventory (সংক্ষিপ্ত)

৩০টি `@RestController` স্ক্যান করা হয়েছে। **মোট ২৪৭টি endpoint।**

Role-এর source of truth দুই স্তরে:
1. `security/SecurityConfig.java` → `authorizeHttpRequests` (line 47–171)
2. Controller-level `@PreAuthorize` (`@EnableMethodSecurity` active, SecurityConfig.java:30)

### Critical role map (verbatim evidence)

| Path pattern | Required role | Evidence |
|---|---|---|
| `/api/wallets/credit`, `/api/wallets/debit` | **ADMIN only** | `WalletController.java:28,34` — `@PreAuthorize("hasRole('ADMIN')")` |
| `/api/wallets/user/{userId}` | ADMIN **বা নিজের wallet** | `WalletController.java:22` + `WalletServiceImpl.java:107` (`isOwnWallet` exist করে — SpEL safe) |
| `/api/wallets/{id}/transactions` | ADMIN বা owner | `WalletController.java:40` + `WalletServiceImpl.java:116` |
| `/api/payments/{bookingId}/refund` | **ADMIN only** | `PaymentController.java:72` |
| `/api/payments/sslcommerz/init/{bookingId}` | **CUSTOMER only** | `PaymentController.java:87` |
| `/api/bookings/{id}/cancel` | ADMIN + CUSTOMER (**OWNER নয়**) | `BookingController.java:133` |
| `/api/bookings/{id}/rebook` | ADMIN + CUSTOMER (**OWNER নয়**) | `BookingController.java:139` |
| `/api/bookings/{id}/express-checkout` | ADMIN + CUSTOMER (**OWNER নয়**) | `BookingController.java:107` |
| `/api/bookings/{id}/online-checkin` | ADMIN + CUSTOMER | `BookingController.java:99` |
| `/api/bookings/{id}/status` (PATCH) | ADMIN + HOTEL_OWNER | `BookingController.java:91` |
| `/api/bookings/{id}/no-show` | ADMIN + HOTEL_OWNER | `BookingController.java:119` |
| `/api/bookings/{id}/extra-charges` (PATCH) | ADMIN + HOTEL_OWNER | `BookingController.java:125` |
| `/api/commissions/**` | ADMIN + HOTEL_OWNER | `SecurityConfig.java:165` |
| `/api/admins/**` | ADMIN only | `SecurityConfig.java:93` |
| `/api/locations/**` POST/PUT/DELETE | ADMIN only | `SecurityConfig.java:70-72` |
| `/api/reviews/*/approve`,`*/reject` | ADMIN only | `SecurityConfig.java:77-78` |
| `/api/reviews/*/reply` | HOTEL_OWNER only | `SecurityConfig.java:76` |
| `/api/hotels/*/approve`,`*/reject`,`/all`,`/pending` | ADMIN only | `SecurityConfig.java:103-106` |
| `/api/wishlists/**` | CUSTOMER + ADMIN | `SecurityConfig.java:159` |
| `/api/reports/platform-summary` | ADMIN; বাকি `/api/reports/**` OWNER | `SecurityConfig.java:149-150` + `ReportController.java:39` (`@PreAuthorize hasRole('ADMIN')`) |
| `/api/notifications/**` | ADMIN+CUSTOMER+OWNER (⚠️ broadcast-এও restriction নেই) | `SecurityConfig.java:168`; `NotificationController.java`-এ কোনো `@PreAuthorize` নেই |
| `/api/wallets/**`, `/api/audit/**` | URL-level rule নেই → `anyRequest().authenticated()`; controller-level `@PreAuthorize` govern করে | `SecurityConfig.java:171` |

---

## STEP 2 — Frontend API Call Inventory (সংক্ষিপ্ত)

সব call `DioClient` (`lib/core/api/dio_client.dart`) দিয়ে যায়; Bearer token interceptor attach করে (line 26–29); 401 হলে secure storage clear (line 39–42)।

**Cross-cutting সমস্যা:** কোনো provider-ই exception **rethrow করে না**। বেশিরভাগ `catch(e){ return false; }` বা silent swallow — 401/403/400 সব UI-তে "শুধু কিছু হয় না" মনে হয়। এতে role mismatch-গুলো user-এর কাছে "button কাজ করছে না" রূপে দেখাবে, error message নয়।

Screen → role mapping: `app_router.dart` routes অনুযায়ী `/owner/*` screens = HOTEL_OWNER, `/admin/*` = ADMIN, `/customer/*` = CUSTOMER।

---

## STEP 3 — Cross-Match Findings

### 🔴 ROLE MISMATCH (সবচেয়ে জরুরি)

| # | Frontend location | Caller role | Endpoint | Backend required role | ফলাফল |
|---|---|---|---|---|---|
| R1 | `screens/hotel_owner/owner_bookings.dart:78` "Cancel" button → `_handleCancel` (line 130–137) → `booking_provider.cancelBooking` (line 129–136) → `POST /api/bookings/{id}/cancel` | **HOTEL_OWNER** | `/api/bookings/{id}/cancel` | ADMIN+CUSTOMER (`BookingController.java:133`) | **403** — Owner কখনোই booking cancel করতে পারবে না |
| R2 | `owner_bookings.dart:83` "Rebook" button → `_handleRebook` (line 139–148) → `rebook` → `POST /api/bookings/{id}/rebook` | **HOTEL_OWNER** | `/api/bookings/{id}/rebook` | ADMIN+CUSTOMER (`BookingController.java:139`) | **403** |
| R3 | `owner_bookings.dart:67` "Exp. Check-out" button → `_handleExpressCheckout` (line 112–119) → `POST /api/bookings/{id}/express-checkout` | **HOTEL_OWNER** | express-checkout | ADMIN+CUSTOMER (`BookingController.java:107`) | **403** |

> এটাই ইতিহাসে উল্লেখিত ধরনের বাগের নতুন রূপ: Owner-এর জন্য বানানো button যেটা backend-এ owner-allowed নয়।
> **ভালো খবর:** আগের claim করা Wallet debit/refund-এর owner-button সমস্যা এখন **নেই** — `grep` প্রমাণ: `debitWallet`/`creditWallet`/`refundPayment` শুধু `screens/admin/admin_finance.dart:116,133,134` থেকে কল হয় (ADMIN screen), এবং `owner_wallet.dart` (85 lines সম্পূর্ণ পড়া) শুধু balance + transaction list দেখায়।

#### Router-level guard gap (defense-in-depth)
`app_router.dart:52-69` global redirect শুধু `isAuthenticated` check করে — **per-role route guard নেই**। একজন CUSTOMER deep-link (`/admin/finance`) দিলে admin screen খুলবে; backend বেশিরভাগ data op 403 করবে, কিন্তু কিছু GET (যেমন `GET /api/reviews/**` permitAll — `SecurityConfig.java:75`) থেকে PENDING review-ও দেখা যাবে। UI-তে role-based guard যোগ করা উচিত।

---

### 🟡 BROKEN / INCOMPLETE CALLS (frontend কল করছে, কিন্তু contract মেলে না → guaranteed 4xx)

| # | Frontend call (file:line) | Backend contract (file:line) | সমস্যা |
|---|---|---|---|
| B1 | `booking_provider.createBooking` (line 53–62): body `{customerId, hotelId, checkInDate, checkOutDate, status}` | `BookingRequestDTO.java:15-33`: `roomId @NotNull`, `numberOfRooms @Min(1)`, `totalGuests @Min(1)`; `@JsonFormat(pattern="yyyy-MM-dd")` (line 25,29) | (a) `roomId` missing → validation fail; (b) `numberOfRooms=0` primitive default → `@Min(1)` fail; (c) frontend full ISO8601 (`2026-..T00:00:00.000Z`) পাঠায়, DTO `yyyy-MM-dd` চায় → parse fail; (d) `status` DTO-তেই নেই। **Customer-এর পুরো booking creation 400 হবে** |
| B2 | `booking_provider.addExtraCharges` (line 120–127): PATCH body `{amount, note}` | `BookingController.java:124-130`: `@RequestParam double amount` (JSON body থেকে পড়ে না), `note` parameter বলেই নেই | **400** — Owner-এর Extra Charge dialog সবসময় fail (silent) |
| B3 | `owner_provider.updateBookingStatus` (line 70–77): PATCH body = raw string `"CHECKED_IN"` | `BookingController.java:90-96`: `@RequestParam String status` | **400** — Check-in/status update owner panel থেকে কাজ করবে না |
| B4 | `booking_provider.rebook` (line 138–148): body `{checkInDate, checkOutDate}` only | `BookingController.java:140-143` `@RequestBody BookingRequestDTO` + `@NotNull customerId/hotelId/roomId` | **400** — Rebook customer+owner কারো জন্যই কাজ করবে না |
| B5 | `wishlist_provider.checkIfExists` (line 34): `GET /api/wishlists/exists/hotel/$hotelId` | Backend আছে `GET /exists/customer?customerId&hotelId` ও `/exists/user` (`WishlistController.java:58,67`) — `/exists/hotel/{id}` বলে কিছু নেই | **404** — সবসময় false → toggle সবসময় ADD করে → duplicate wishlist entry |
| B6 | `wishlist_provider.toggleWishlist` remove branch (line 47): `DELETE /api/wishlists/hotel/$hotelId` | `WishlistController.java:27`: `@DeleteMapping("/{id}")` — single segment (wishlist id) | **404** — remove কখনো কাজ করে না |
| B7 | `location_provider.fetchDivisions/fetchDistricts/fetchUpazilas` (lines 25,39,53): `GET /api/locations/type/DIVISION`, `GET /api/locations/parent/$id` | `LocationController.java`-এ এই দুই pattern-ই নেই (inventory: paginated, /all, /{id}, /{id}/hotels, /city, /search, /with-hotels) | **404** — Location browse + admin manage locations-এর পুরো hierarchy ভাঙা |
| B8 | `location_provider.addLocation` (line 74–78): JSON `{name, locationType, parentId}` | `LocationController.java:26`: `@RequestPart("data")` multipart | **415/400** — Admin "Add Location" কাজ করবে না |
| B9 | `facility_provider.bulkSaveFacilities` (line 36): body raw `[1,2,3]` (ids) | `FacilityController.java:33`: `List<FacilityRequestDTO>` (`{hotelId, facilityName, description}`) | **400** — Jackson int→DTO map করতে পারে না |
| B10 | `extra_service_provider.updateServiceStatus` (line 85): `PATCH /api/extra-services/{id}/status` | `ExtraServiceController.java`: কোনো `@PatchMapping` নেই (POST/PUT/{id}/GET x2/DELETE) | **405** — service status update অসম্ভব |
| B11 | `notification_provider.broadcastNotification` (line 116): body `{title, message}` only | `NotificationController.java:66-72`: `@RequestParam Role role` + `NotificationRequestDTO` | **400** — Admin Broadcast screen কাজ করবে না |
| B12 | `auth_provider.updateProfile` (line 176): `POST /api/users/profile/update` (multipart) | Backend-এ এই path বলে কিছু নেই (AuthController/CustomerController/HotelOwnerController-এ নেই) | **404** — Profile edit তিন role-এর জন্যই ভাঙা |
| B13 | `audit_provider.fetchAuditLogs` (line 47): `GET /api/audit/all` | `AuditTrailController.java`: শুধু `POST /log`, `GET /entity/{type}/{id}`, `GET /entity/{id}` — `/all` নেই | **404** — Admin Audit Logs screen খালি |
| B14 | `admin_provider.fetchAllUsers` (line 110): `GET /api/admins/users/all` | `AdminController.java`: `/profile/{email}`, `/{id}`, `/user/{userId}`, GET list(admins), POST, DELETE — `/users/all` নেই | **404** — Admin User Management screen ভাঙা |
| B15 | `review_provider.replyToReview` (line 51): body = raw string | `ReviewController.java:88`: `Map<String,String>` চায়, key `"reply"` | **400** — (তবে এই method কোনো screen থেকে call-ই হয় না — 🟠 নিচে) |
| B16 | `invoice_provider.downloadAndPrintPdf` (line 51): plain `get()`, `ResponseType.bytes` সেট করা হয়নি | PDF binary response | Dio default json decode → runtime cast error সম্ভাব্য। তবে caller commented out (`invoice_viewer.dart:34`) — dormant bug |

---

### 🔵 LOGIC MISMATCH (endpoint ঠিক, কিন্তু business logic ভুল)

| # | বিবরণ | Evidence |
|---|---|---|
| L1 | **Discount/coupon frontend-only display, backend কখনো apply হয় না।** Checkout UI deal+coupon discount calculate করে "Total: BDT $total" দেখায়, কিন্তু `createBooking` request-এ `couponCode`/`discountRate`/deal info পাঠানো হয় না। Backend নিজের `totalAmount` বানায় (full price) এবং SSLCommerz সেটাই charge করবে। **UI-দেখানো দাম ≠ আসল কাটা যাবে এমন দাম।** | `booking_checkout.dart:177-231` (local calc), `:52-58` (request without couponCode/discountRate); backend recalc: `BookingServiceImple.java:174-180`, coupon server-side validate+redeem: `:846-872` |
| L2 | **Backend discountRate null হলে NPE risk**: `roomTotal.multiply(dto.getDiscountRate())` — `discountRate` optional (`@DecimalMin` null-এ fail করে না), কিন্তু multiply NPE দেবে। Frontend যেহেতু কখনো পাঠায় না, B1 fix করলেও এটা ধরতে হবে (null-safe করা বা DTO-তে required করা)। | `BookingServiceImple.java:174-175` |
| L3 | **`cancelFoodItem(bookingId, foodItemId)` semantics ভুল**: frontend এক item cancel মনে করে body-সহ পাঠায়; backend `cancelFoodItems(id)` body ignore করে **সব** food item cancel করে। | `booking_provider.dart:150-157` vs `BookingController.java:84-88` |
| L4 | **Support ticket status update ভাঙা + latent crash**: frontend `PUT /support/{ticketId}` body `{status}` only — backend full `CustomerSupportRequestDTO` চায় (অন্য field null হয়ে overwrite হতে পারে)। এছাড়া provider line 104-এ `_tickets[index].id as Map<String, dynamic>` cast — reach করলে runtime `TypeError`। | `support_provider.dart:101-105` vs `CustomerSupportController.java:27` |
| L5 | **Coupon redeem endpoint অব্যবহৃত**: `POST /api/coupons/code/{code}/hotel/{hotelId}/redeem` frontend থেকে কখনো কল হয় না। (Backend `applyCoupon` booking-create-এর ভিতরে নিজেই usedCount++ করে — `BookingServiceImple.java:869-870` — কিন্তু L1-এর কারণে couponCode আসেই না, তাই redemption আদৌ ঘটে না।) | `CouponController.java:52`; frontend grep: `redeem` কোথাও নেই |
| L6 | **Payment success detection fragile**: Flutter WebView `onPageStarted`-এ substring match করে (`url.contains('/api/payments/sslcommerz/success')`)। কিন্তু backend success handler সাথে সাথেে `sendRedirect(frontendUrl + '/customer/payment-result...')` করে যেখানে `frontendUrl` default `http://localhost:4200` (**Angular route!**) — device-এ ওই URL load fail করবে। Detection কাজ করবে কি না (redirect ধরা পড়ে কিনা) নির্ভর করে timing-এর উপর — **runtime-এ manual testing ছাড়া confirm করা যায়নি**। Server-side confirmation (tran_id দিয়ে payment status query) করা হয় না — client-side trust only। | `payment_gateway.dart:23-31`; `PaymentController.java:109,122,135`; `application.properties`-এ `app.frontend-url` override আছে কিনা verify করা হয়নি |
| L7 | **Notification broadcast/promotional-এ server-side admin check নেই**: `SecurityConfig` অনুযায়ী যেকোনো authenticated role (CUSTOMER সহ) `/api/notifications/broadcast` ও `/promotional` কল করতে পারবে — controller-এ `@PreAuthorize` নেই। Frontend শুধু admin UI থেকে expose করে, কিন্তু backend-এ privilege escalation path খোলা। | `SecurityConfig.java:168`; `NotificationController.java:66-78` (কোনো security annotation নেই) |

---

### 🟠 MISSING IMPLEMENTATION (backend আছে, frontend ব্যবহার করে না)

- **Deals CRUD**: `POST/PUT/DELETE /api/deals` (`DealsController.java:21,26,36`) — `manage_deals.dart`-এ কোনো HTTP call নেই (DealsProvider-এ শুধু ২টি GET)। Owner deal তৈরি/এডিট করতে পারে না।
- **Coupons CRUD + deactivate**: `POST/PUT/DELETE /{id}/deactivate` (`CouponController.java:20,25,30,36`) — `manage_coupons.dart:27` শুধু GET করে। Owner coupon বানাতে পারে না।
- **Owner review reply**: `PUT /api/reviews/*/reply` (HOTEL_OWNER allowed, `SecurityConfig.java:76`) — `review_provider.replyToReview` define করা আছে কিন্তু কোনো screen কল করে না (grep প্রমাণ)।
- **HotelDetails module সম্পূর্ণ অব্যবহৃত**: `/api/hotel-details/**` ৪টি endpoint — frontend কোথাও কল করে না।
- **Booking lifecycle**: `GET /api/bookings/checkin-checkout`, `GET /api/bookings/hotel/{hotelId}`, `GET /api/bookings/room/{roomId}` — অব্যবহৃত।
- **Payments**: `GET /api/payments/customer/{id}`, `GET /api/payments/booking/{id}`, CRUD-এর বাকি সব — অব্যবহৃত (customer নিজের payment history দেখতে পারে না UI থেকে)।
- **Commission**: ১৬টির মধ্যে ৩টি ব্যবহৃত; `/commissions/booking/{id}`, `/payment/{id}`, `/range`, `/report/monthly` ইত্যাদি অব্যবহৃত।
- **Receipts**: `/receipts/customer/{id}`, `/receipts/payment/{id}`, count/total — অব্যবহৃত।
- **Invoices**: `GET /invoices/booking/{bookingId}` frontend দরকার অনুযায়ী নেই ও কলও হয় না (`invoice_viewer.dart:24` comment নিজেই admit করেছে); admin invoice list/delete অব্যবহৃত।
- **Notifications**: `/user/{userId}/role/{role}` variants, `/unread` — অব্যবহৃত।
- **Support**: close (`PUT /{id}/close`) — অব্যবহৃত (ভুলভাবে `PUT /{id}` দিয়ে status change করার চেষ্টা হয়, দেখুন L4)।
- **Locations**: read API-র প্রায় সব (paginated, /city, /search, /with-hotels) — অব্যবহৃত; আর যেগুলো কল হয় সেগুলোই ভাঙা (B7/B8)। Location module কার্যত non-functional।
- **Rooms**: date-wise availability `GET /rooms/{id}/availability` — অব্যবহৃত।

---

## STEP 4 — Deep-dive Verification

### Wallet & Commission ✅ (backend সঠিক; frontend role-matched)
- Credit/debit: **ADMIN-only** (`WalletController.java:28,34`) — frontend-এ শুধু `admin_finance.dart:133-134` থেকে কল (ADMIN screen) → **match**।
- Owner wallet view: `GET /wallets/user/{userId}` — ADMIN-or-self SpEL (`WalletServiceImpl.isOwnWallet:107`) → owner নিজের balance দেখতে পারে → **match**।
- Payment success → commission auto-create → owner-এর wallet-এ **net earning** (commission বাদে) credit: `PaymentServiceImpl.java:189-207`; `createForPayment(Payment, BigDecimal)` signature interface-এ আছে (`CommissionService.java:14`) → compile-safe; BigDecimal compare `compareTo(ZERO) > 0` ব্যবহার হয়েছে (line 196) → **সঠিক**।
- Refund → customer wallet credit: `PaymentServiceImpl.java:297-305` — already-refunded guard (266), CANCELLED double-refund guard (275-278), room availability restore (281-287) → logic সঠিক।
- ⚠️ Commission rate কোথা থেকে আসে (`createForPayment(saved, null)` → null rate) — default rate কী সেটা `CommissionServiceImpl.createForPayment` (line 73+) এর ভিতরে fallback করে কিনা সম্পূর্ণ trace করা হয়নি → **"verify করা যায়নি, manual testing দরকার"**।
- ⚠️ Frontend wallet `Transaction.transactionType` parse: `'DEBIT'` ছাড়া সব CREDIT ধরে নেয় — backend অন্য status পাঠালে ভুল icon। Minor।

### Refund ✅ role-wise consistent
- Backend: ADMIN-only trigger (`PaymentController.java:71-73`)। Frontend: শুধু `admin_finance.dart:116` (admin) → **match**। Customer/owner screen-এ refund button নেই (grep প্রমাণ)।

### Booking lifecycle ⚠️ mixed
- Role matrix (উপরের critical map): check-in(status PATCH)/no-show/extra-charges = OWNER ✓; online-checkin/express-checkout/cancel/rebook = CUSTOMER ✓ (my_bookings.dart) — কিন্তু owner screen থেকে cancel/rebook/express-checkout = **R1/R2/R3 mismatch**; এবং status/extra-charges/rebook/create-এ payload-contract break (B1-B4) → **কার্যত পুরো lifecycle ভাঙা বা আধা-ভাঙা**।
- Cancel precondition: backend `cancelBooking`-এর status guard (PENDING/CONFIRMED-only কিনা) `BookingServiceImple.cancelBooking`-এ আছে কিনা আমি সম্পূর্ণ পড়িনি; frontend-এ owner cancel button-এর precondition শুধু `!= CANCELLED && != CHECKED_OUT` (`owner_bookings.dart:76`)। → **service-layer guard verify করা যায়নি, manual testing দরকার**।

### Deals/Coupon discount 🔴 security-relevant finding
- **ভালো দিক:** backend booking-create-এ coupon **server-side validate + recalculate** করে, frontend-এর হিসাব trust করে না (`applyCoupon`, `BookingServiceImple.java:846-872`; usage limit + date window + hotel-scope check আছে; over-discount cap `min(roomTotal)`)।
- **খারাপ দিক:** frontend যেহেতু couponCode পাঠায় না (L1), user UI-তে ছাড় দেখে কিন্তু full pay করবে; আর deal discount backend-এ কোনোভাবেই apply হয় না (deals booking-flow-এ ঢুকেই না)।

### Admin-only endpoints ✅/⚠️
- Hotel approve/reject, pending list, platform-summary, location write, review approve/reject, wallet credit/debit, refund — frontend-এ শুধু admin screen থেকে কল হয় → **match** (payload bugs আলাদা)।
- Exception: notification broadcast/promotional — backend-এ কোনো role enforcement নেই (L7)।
- Router-level role guard নেই (উপরে দেখুন)।

---

## STEP 5 — Module Coverage Tables

লেজেন্ড: ✔ = used & contract OK · ✖ = not used · 💥 = used but broken (contract/404/405/400) · 🔴 = role mismatch

### Auth (6/6 used)
| Endpoint | Method | Role (backend) | Used? | FE Role | Match | File | Notes |
|---|---|---|---|---|---|---|---|
| /api/auth/login | POST | public | ✔ | all | ✓ | auth_provider:49 | DioException-type-wise error handling আছে |
| /api/auth/register | POST | public | ✔ | all | ✓ | auth_provider:95 | backend profile auto-create করে (AuthService:217-231) |
| /api/auth/verify | GET | public | ✔ | all | ✓ | auth_provider:158 | |
| /api/auth/forgot-password | POST | public | ✔ | all | ✓ | auth_provider:131 | error swallowed |
| /api/auth/reset-password | POST | public | ✔ | all | ✓ | auth_provider:140 | |
| /api/auth/change-password | POST | authenticated | ✔ | any logged-in | ✓ | auth_provider:149 | SecurityConfig permit-list-এ নেই, token দিয়ে যায় |

### Hotel (14/17)
| Endpoint | Method | Role | Used? | FE Role | Match | File | Notes |
|---|---|---|---|---|---|---|---|
| /api/hotels (POST) | POST | HOTEL_OWNER | ✔ | owner | ✓ | owner_provider:100 | multipart ✓ |
| /api/hotels/approved | GET | public | ✔ | customer | ✓ | hotel_provider:29 | |
| /api/hotels/all | GET | ADMIN | ✖ | — | — | — | |
| /api/hotels/pending | GET | ADMIN | ✔ | admin | ✓ | admin_provider:46 | |
| /api/hotels/owner/{id} | GET | OWNER+ADMIN | ✔ | owner | ✓ | owner_provider:44 | |
| /api/hotels/division|district|upazila|place/{x}/approved | GET | authenticated (permitAll নয়!) | ✔ | customer | ✓* | location_provider:65 | *login থেকে কল হয় বলে চলে; unauthenticated browsing ভাঙবে |
| /api/hotels/{id} | GET | public (regex) | ✔ | all | ✓ | hotel_provider:45 | |
| /api/hotels/{id}/approve, /reject | PUT | ADMIN | ✔ | admin | ✓ | admin_provider:59,69 | reject-এ backend `RejectRequestDTO` চায়; frontend body ছাড়া পাঠায় — DTO fields optional কিনা **verify করা যায়নি** |
| /api/hotels/{id} (PUT) | PUT | HOTEL_OWNER | 💥 | owner | role✓ payload💥 | owner_provider:147 | JSON body পাঠায়, backend multipart `@RequestPart("data")` চায় → 415 |
| /api/hotels/{id} (DELETE) | DELETE | HOTEL_OWNER | ✔ | owner | ✓ | owner_provider:156 | |
| /api/hotels/search, /city, /location/{id}/approved | GET | public | ✖ | — | — | — | |

### Room (5/9)
| Endpoint | Method | Role | Used? | Match | File | Notes |
|---|---|---|---|---|---|---|
| /api/rooms (POST) | POST | HOTEL_OWNER | ✔ ✓ | owner_provider:100 (addRoom multipart) | OK |
| /api/rooms/hotel/{id} | GET | public | ✔ ✓ | hotel_provider:62 | OK |
| /api/rooms/{id} (PUT) | PUT | HOTEL_OWNER | 💥 | owner_provider:167 | JSON vs multipart mismatch |
| /api/rooms/{id} (DELETE) | DELETE | HOTEL_OWNER | ✔ ✓ | owner_provider:176 | OK |
| /api/rooms/{id}/availability (PATCH) | PATCH | HOTEL_OWNER | 💥🔴 | owner_provider:184-192 | body `'AVAILABLE'/'MAINTENANCE'` string; backend `@RequestParam int count` → 400; semantic mismatch-ও (status vs count) |
| getAll, {id}, available, availability-dates | GET | — | ✖ | — | unused |

### Location (0/10 effective)
| Endpoint | Method | Role | Used? | Match | File | Notes |
|---|---|---|---|---|---|---|
| /api/locations/type/DIVISION, /parent/{id} | GET | — | 💥 | location_provider:25,39,53 | **endpoint-ই নেই → 404** |
| /api/locations (POST) | POST | ADMIN | 💥 (role✓) | manage_locations.dart:54 → location_provider:74 | JSON vs multipart → 415 |
| বাকি ৮টি read/update/delete | — | public/ADMIN | ✖ | — | unused |

### Booking (12/19, তার মধ্যে ৫টি broken/mismatched)
| Endpoint | Method | Role | Used? | Match | File | Notes |
|---|---|---|---|---|---|---|
| POST /api/bookings | POST | CUSTOMER+ADMIN | 💥 | booking_checkout:52 → booking_provider:53 | roomId/numberOfRooms/date-format → 400 (B1) |
| GET /customer/{id} | GET | ADMIN+CUSTOMER | ✔ ✓ | my_bookings → booking_provider:30 | OK |
| GET /owner/{id} | GET | ADMIN+OWNER | ✔ ✓ | owner_bookings → owner_provider:59 | OK |
| PATCH /{id}/status | PATCH | ADMIN+OWNER | 💥 (role✓) | owner_provider:72 | raw-string body vs @RequestParam (B3) |
| POST /{id}/online-checkin | POST | ADMIN+CUSTOMER | ✔ ✓ | online_checkin.dart:43 (multipart ✓) | OK |
| POST /{id}/express-checkout | POST | ADMIN+CUSTOMER | 🔴 | owner_bookings:113 | **owner → 403 (R3)** |
| POST /{id}/no-show | POST | ADMIN+OWNER | ✔ ✓ (role) | owner_bookings:122 | OK |
| PATCH /{id}/extra-charges | PATCH | ADMIN+OWNER | 💥 (role✓) | owner_bookings:169 → provider:122 | @RequestParam mismatch (B2) |
| POST /{id}/cancel | POST | ADMIN+CUSTOMER | 🔴💥 | owner_bookings:131 (R1) + my_bookings:112 (customer ✓) | |
| POST /{id}/rebook | POST | ADMIN+CUSTOMER | 🔴💥 | owner_bookings:142 (R2) + my_bookings:125 (customer-ও payload-এ 400, B4) | |
| POST /{id}/food-items | POST | all 3 | ✔ ✓ | checkout:64 → food_provider:79 | List<int> body matches backend List<Long> |
| PUT /{id}/food-items/cancel | PUT | all 3 | 💥 (logic) | provider:152 | সব food-item cancel হয়ে যায় (L3) |
| GET (all), GET /{id}, GET /hotel, GET /room, DELETE, GET /checkin-checkout | — | ADMIN etc | ✖ | — | unused |

### Booking-Room (1/9)
| POST /multiple | POST | CUSTOMER+ADMIN | ✔ ✓ | booking_provider:67 | OK; তবে step-1 fail হলে orphan booking হয় না কারণ step-1-ই fail করে; step-2 fail হলে rollback নেই |

### Payment (2/13)
| /sslcommerz/init/{bookingId} | POST | CUSTOMER | ✔ ✓ (role) | booking_provider:85 | gatewayUrl পার্স করে; L6 দেখুন |
| /{bookingId}/refund | POST | ADMIN | ✔ ✓ | admin_finance:116 | OK |
| বাকি ১১টি | — | — | ✖ | — | customer payment history UI নেই |

### Invoice (3/9)
| /customer/{id} | GET | ADMIN+CUSTOMER | ✔ ✓ | invoice_provider:23 |
| /owner/{id} | GET | ADMIN+OWNER | ✔ ✓ | invoice_provider:38 |
| /{id}/pdf | GET | all 3 | 💥 (dormant) | invoice_provider:51 ResponseType.bytes নেই; caller commented out |

### Receipt (3/10)
| /hotel/{id} | GET | ADMIN+OWNER | ✔ ✓ | receipt_provider:19 |
| /generate/{paymentId} | POST | all 3 | ✔ (caller?) | receipt_provider:31 — screen-caller আমি সবখানে trace করতে পারিনি → manual verify |
| /number/{n} | GET | all 3 | ✔ ✓ | receipt_lookup.dart:28 (admin) |

### Review (2/13)
| POST /api/reviews | POST | authenticated | ✔ ✓ | submit_review → review_provider:36 |
| GET /hotel/{id}/all | GET | public | ✔ ✓ | hotel_details → review_provider:19 |
| PUT /{id}/reply | PUT | HOTEL_OWNER | ✖ (provider আছে, caller নেই; থাকলেও B15) | 🟠 |
| approve/reject | PUT | ADMIN | ✔ ✓ | review_moderation → admin_provider:94-97 |
| বাকি ৮টি | — | — | ✖ | |

### Wishlist (2/8, ২টি dead-call)
| POST /api/wishlists | POST | CUSTOMER+ADMIN | ✔ ✓ | wishlist_provider:49 |
| GET /customer/{id} | GET | CUSTOMER+ADMIN | ✔ ✓ | wishlist_provider:21 |
| GET /exists/hotel/{id} | GET | — | 💥 404 | wishlist_provider:34 | backend-এ এই shape নেই |
| DELETE /hotel/{id} | DELETE | CUSTOMER+ADMIN | 💥 404 | wishlist_provider:47 | backend `/{id}` single-segment |

### Deals (2/7) — GET all ✓, GET hotel ✓; CRUD ✖ (🟠)
### Coupon (2/9) — validate ✓ (coupon_provider:22), GET hotel ✓ (manage_coupons:27); create/update/deactivate/redeem ✖ (🟠)

### Facility (2/8)
| GET /hotel/{id} | ✔ ✓ | facility_provider:21 |
| POST /bulk/{hotelId} | 💥 | facility_provider:36 — ids পাঠায়, DTO list চায় (B9) |

### Gallery (3/10) — GET hotel ✓, upload/multiple ✓ (multipart ✓), DELETE {id} ✓; বাকি ✖
### Food Item (3/5) — GET hotel ✓, POST ✓ (multipart), DELETE ✓; বাকি ✖
### Hotel Extra Service + Extra Service (4/11)
| GET hes/hotel ✓, POST hes ✓ (owner, role✓), GET es/booking ✓, POST es ✓ | PATCH es/{id}/status 💥 405 (B10) | বাকি ✖ |

### Wallet (4/4) — সব used, role-matched (দেখুন Step 4)
### Commission (3/16) — owner, owner/total, admin/total ✓ role-matched; বাকি ✖
### Notification (5/10)
| GET /user/{userId} ✓, SSE subscribe ✓, PUT read ✓ | POST broadcast 💥 (role-param missing, B11) | POST promotional ✔ ✓ | role variants ✖ |

### Support + Replies (9/14)
POST ✓, GET customer ✓, GET hotel ✓, stats ✓, assign ✓, escalate ✓, replies GET/POST ✓ | PUT /{id} 💥 (partial-DTO, L4) | close ✖ (🟠)

### Report (2/4) — hotel GET ✓ (OWNER), platform-summary ✓ (ADMIN); generate/by-type ✖
### Audit Trail (0/3) — frontend `GET /audit/all` → **endpoint নেই** (B13)
### Admin profile (0/6) — frontend `/admins/users/all` → **নেই** (B14)
### Dashboard (1/1) — stats ✓ ✓ (owner_dashboard)
### Customer/HotelOwner profile CRUD (0/12) — frontend কোথাও কল করে না; নিজস্ব `/users/profile/update` ভাঙা (B12)

---

## STEP 6 — Final Summary

**Coverage (static analysis):**
- মোট backend endpoint: **২৪৭**
- Frontend যেখানে-সেখানে reference করে: **~৮৯ (~৩৬%)**
- এর মধ্যে confirmed broken/dead call: **১৬টি** (B1–B16)
- Contract-ঠিকভাবে কাজ করবে বলে মনে হয়: **~৭৩ (~৩০%)**
- বাকি **~৬৪% endpoint সম্পূর্ণ অব্যবহৃত** (🟠 Missing Implementation)

### 🔴 Priority-1: Role Mismatch (অবশ্যই ঠিক করতে হবে)
1. **R1** Owner "Cancel" button → 403 (owner_bookings.dart:78 ↔ BookingController.java:133)
2. **R2** Owner "Rebook" button → 403 (owner_bookings.dart:83 ↔ :139)
3. **R3** Owner "Exp. Check-out" button → 403 (owner_bookings.dart:67 ↔ :107)
4. **L7** `/api/notifications/broadcast` + `/promotional`-এ backend role-enforcement নেই — CUSTOMER-ও কল করতে পারবে (backend gap)
5. Router-এ per-role guard নেই → admin screen deep-link খোলে (UI hardening দরকার)

**Fix approach (owner side-এর জন্য):** হয় backend-এ এই ৩টি lifecycle endpoint-এ HOTEL_OWNER যোগ করতে হবে (`hasAnyRole('ADMIN','CUSTOMER','HOTEL_OWNER')` — সতর্কতা: cancel/rebook customer-action, owner-কে দিলে policy প্রশ্নে ভাবতে হবে), অথবা owner screen থেকে এই ৩টি button সরাতে হবে। **আমার এই repo-গুলোতে write-access নেই — কোনো কোডই আমি বসাইনি; সিদ্ধান্ত ও implementation developer-কে করতে হবে।**

### 🟡 Priority-2: Broken calls (app-এর core flow কার্যত অচল)
সবচেয়ে গুরুত্বপূর্ণ: **B1 (booking create 400 — পুরো app-এর মূল flow)**, তারপর B2, B3, B4, B7+B8 (location module পুরোটা), B12 (profile edit), B13, B14 (admin screens), B5+B6 (wishlist), B9, B10, B11।

### 🔵 Priority-3: Logic mismatches
L1 (UI-দেখানো discount vs আসল charge — financial trust issue), L2 (NPE risk), L3, L4 (+latent TypeError), L5, L6 (payment result detection — manual test দরকার)।

### Compile/build proof
- Backend: `mvnw compile` → EXIT=0
- Frontend: `flutter analyze` → 0 errors (94 lints)

### Honest "verify করা যায়নি" list (manual testing দরকার)
1. SSLCommerz end-to-end (WebView redirect detection, L6) — sandbox ছাড়া যাচাই অসম্ভব
2. Commission default-rate fallback (`createForPayment` internal logic)
3. `cancelBooking`-এর service-layer status-precondition
4. Hotel reject-এ `RejectRequestDTO`-র required fields
5. B1-এর কোন validation error আগে fire করে (date format vs roomId) — runtime-এ একটাই দেখাবে
6. Receipt `generate`-এর প্রকৃত caller-screen mapping
7. SSE subscribe-এর long-poll stability emulator-এ

---

## APPENDIX — Post-audit fixes applied (2026-08-24, একই auditor)

| Finding | Status | Change |
|---|---|---|
| **B1** booking-create contract | ✅ FIXED (frontend) | `booking_provider.dart` `createBooking`: `roomId` + `numberOfRooms` + `totalGuests` + `advanceAmount: 0` পাঠায়, dates `yyyy-MM-dd`-এ format হয় (`DateFormat('yyyy-MM-dd')`), invalid `status` field বাদ; `/booking-rooms/multiple` সাথে sync |
| **L2** discountRate NPE | ✅ FIXED (backend) | `BookingServiceImple.java` createBooking: null-safe `effectiveDiscountRate` (null → ZERO) |
| **R1/R2/R3** owner-এর ৩টি 403-button | ✅ FIXED (frontend) | `owner_bookings.dart`: Cancel/Rebook/Exp. Check-out button + handler সরানো; Check-in/No Show/Extra Charge (OWNER-allowed) রাখা হয়েছে |
| **L1** coupon/deal UI≠backend | ✅ FIXED (partial) | checkout `_handleBooking` এখন `couponCode` + best PERCENTAGE-deal `discountRate` backend-এ পাঠায়; breakdown backend formula mirror করে (coupon on full base, floor 0)। FIXED_AMOUNT deal backend contract-এ নেই বলে সেগুলো এখন display-ই হয় না — backend support লাগলে আলাদা কাজ |
| B2–B16, 🟠 missing impl, dead screens | ⏳ PENDING | নিচের pending list দেখুন |

### Post-audit fix log — Group 1 (2026-08-24)

| Item | Status | Evidence |
|---|---|---|
| **NEW finding F1**: Flutter `Deal.fromJson` পড়ত `title`/`discountValue`, backend `DealsResponseDTO` পাঠায় `dealTitle`/`discountPercent`/`discountAmount`; `Coupon.fromJson`-এও একই (`discountValue`/`expiryDate` vs `discountPercent`/`discountAmount`/`validUntil`) — silent parse failure | ✅ FIXED | `deal_model.dart` + `coupon_model.dart` rewritten to actual DTO fields |
| 🟠 Deals CRUD write | ✅ FIXED | `deals_provider.dart`: createDeal→POST /api/deals, updateDeal→PUT /api/deals/{id}, deleteDeal→DELETE /api/deals/{id}; `manage_deals.dart`: add/edit dialog + delete UI |
| 🟠 Coupon CRUD/deactivate/redeem | ✅ FIXED | `coupon_provider.dart`: create/update/delete/deactivate/redeem methods; `manage_coupons.dart`: provider-based CRUD UI, deactivate Switch wired → PUT /{id}/deactivate, walk-in redeem → POST /code/{code}/hotel/{hotelId}/redeem। (Online booking-এ usedCount backend নিজেই বাড়ায় — applyCoupon) |
| **B15** review reply raw string vs Map | ✅ FIXED | `review_provider.dart:49-58` → data: {'reply': reply} (backend `ReviewController.reply` key "reply")। ⚠️ Owner reply-র UI wiring তখনও নেই — pending dead-screen list-এ থাকবে |

**Group 1 build proof:** `flutter analyze` → DART_ERROR_COUNT=0 (93 lints)। Backend untouched in this group (কোনো backend change লাগেনি — সব endpoint already existed, HOTEL_OWNER role-allowed via SecurityConfig lines 142-148)।

### Post-audit fix log — Backend batch + Group 2 (2026-08-24)

সব change-এর আগে diff/summary chat-এ দেখানো হয়েছিল; প্রতিটার পর `mvnw compile` → EXIT=0।

| # | Item | Type | Change | Proof |
|---|---|---|---|---|
| 1 | Coupon `/activate` | Backend ×3 files | Service+Impl+Controller (`setActive(true)`, mirror of deactivate); SecurityConfig untouched (PUT /coupons/** already OWNER-only :147) | EXIT=0 |
| 2 | B10 extra-service status | Backend ×3 + Frontend pending | `PATCH /{id}/status?status=` + ownershipGuard; ⚠️ frontend `extra_service_provider.dart:85` এখনও raw-string body পাঠায় — **query-param-এ বদলাতে হবে (Group 4)** | EXIT=0 |
| 3 | B13 audit/all | Backend ×3 | GET /api/audit/all + 🔒 `@PreAuthorize("hasRole('ADMIN')")` (নতুন restriction — audit data ADMIN-only); impl findAll sorted by createdAt desc | EXIT=0 |
| 4 | B14 users/all | Backend ×3 | GET /api/admins/users/all → [{id,name,email,phone,role}] (Flutter User.fromJson-matched); `/admins/**` ADMIN guard-এর ভিতরেই | EXIT=0 |
| 5 | B7 location hierarchy | Backend ×7 files | Entity+`locationType`/`parent(self @ManyToOne)` · repo finders · service · `GET /type/{type}`, `GET /parent/{parentId}` · DTO+Mapper। **📋 MIGRATION (rule 4):** ddl-auto=update দুটো nullable column যোগ করবে (`location_type`, `parent_id`) — non-destructive; legacy rows type-null থাকবে (admin re-save করলেই হবে); rollback = drop 2 columns | EXIT=0 |
| 6 | FIXED_AMOUNT deal | Backend ×2 | BookingRequestDTO + `dealDiscountAmount` (@DecimalMin ≥0); createBooking formula-তে flat subtract (floor 0); invoice discountAmount = %-part+flat-part, tax base সেটার উপর। **Migration নেই** | EXIT=0 |
| 7 | B12 profile update | Backend new file | `UserProfileController` POST /api/users/profile/update (multipart name/phone/image); user token-derived (IDOR-proof); syncs Customer/HotelOwner row; SecurityConfig untouched (anyRequest.authenticated) | EXIT=0 |
| G2 | B3 status body | Frontend | owner_provider:72 → `?status=$status` query param | analyze 0 err |
| G2 | B2 extra-charges | Frontend | booking_provider → `?amount=$amount`; note body-তে থাকে কিন্তু backend এখনো persist করে না (documented) | analyze 0 err |
| G2 | B4 rebook | Frontend | provider rebook(): আগে GET /bookings/{id} → hotelId/roomId/numberOfRooms নিয়ে full DTO; customerId caller দেয় (my_bookings.dart updated) | analyze 0 err |
| G2 | Checkin-checkout dashboard | Frontend new | `my_checkins.dart` + route `/my-checkins` + customer_home AppBar icon; GET /checkin-checkout?customerId= (CUSTOMER+ADMIN ✓) | analyze 0 err |

**Build proof (এই batch):** backend compile EXIT=0 ×৭; frontend `flutter analyze` DART_ERROR_COUNT=0 (93 lints)।

### Post-audit fix log — B2 note persistence (2026-08-24)

**প্রশ্নের উত্তর:** amount আগে থেকেই persist হতো (`Booking.extraCharges`, Booking.java:58); **note-এর কোনো field-ই ছিল না** → নতুন nullable column লেগেছে।

| File | Change |
|---|---|
| `Booking.java` | + `String extraChargeNote` (nullable) |
| `BookingService.java` / `BookingServiceImple.java` | `addExtraCharges(id, amount, note)` — note non-blank হলে set+save |
| `BookingController.java` | + `@RequestParam(required=false) String note` |
| `BookingResponseDTO` + `BookingMapperDTO` | response-এ `extraChargeNote` expose |
| Frontend `booking_provider.addExtraCharges` | `Uri(queryParameters:)` দিয়ে URL-encoded `amount`+`note` query param |

**📋 Migration (rule 4):** `bookings.extra_charge_note VARCHAR(nullable)` — ddl-auto=update auto-add; existing rows unaffected; rollback = DROP COLUMN।

**Proof:** backend compile EXIT=0; flutter analyze DART_ERROR_COUNT=0 (93 lints)। *(নোট: প্রথম analyze run ভুল workdir-এ হয়ে false-zero দিয়েছিল — ধরা পড়ে সঠিক directory থেকে re-run করে verify করা হয়েছে।)*

### Post-audit fix log — Group 3 (2026-08-24)

Backend untouched (সব existing endpoint); frontend-only। প্রতিটির আগে diff + security note দেখানো হয়েছিল।

| Item | Status | Evidence |
|---|---|---|
| **NEW finding F2**: Flutter `Wishlist.fromJson` nested `json['hotel']` পড়ত — backend `WishlistResponseDTO` flat (`hotelId/hotelName/hotelImage/hotelAddress`) → null crash, list কখনোই render হতো না | ✅ FIXED | `wishlist_model.dart` rewritten: flat parse + display-only Hotel synthesize (HotelStatus.APPROVED) |
| B5 exists-check 404 | ✅ FIXED | `wishlist_provider.checkIfExists` → `GET /exists/customer?customerId&hotelId` |
| B6 delete-by-hotel 404 | ✅ FIXED | toggle: local list থেকে wishlist-id resolve → `DELETE /{id}`; empty-list edge-এ re-fetch retry |
| Customer payment history | ✅ NEW | `my_payments.dart` + `/my-payments` route + home icon; GET /payments/customer/{id} (@PreAuthorize ADMIN+CUSTOMER ✓); PaymentResponseDTO keys parsed (LocalDateTime array format handled) |
| HotelDetails module dead | ✅ FIXED | hotel_details.dart: public GET /hotel-details/hotel/{id} → "Hotel Policies" section (check-in/out, policies, contact) |
| B16 invoice PDF | ✅ FIXED | dio_client.get + Options param; ResponseType.bytes; invoice_viewer mock → real (fetchBookingInvoices via GET /invoices/booking/{bookingId} — পুরনো comment ভুলভাবে claim করেছিল endpoint নেই) |

**Security:** এই group-এ কোনো role/SecurityConfig change নেই — সব call existing guards-এর ভিতরে।
**Proof:** flutter analyze DART_ERROR_COUNT=0 (96 lints)।

### Post-audit fix log — Group 4 + B11/L7 + Router guard (2026-08-24)

| # | Item | Type | Change | Proof |
|---|---|---|---|---|
| F3 | **NEW finding**: `Facility.fromJson` পড়ে `name` (backend: `facilityName`), `Location.fromJson` পড়ে `name` (backend: `locationName`) — silent null | Frontend | hotel_models.dart fallback parse | 0 err |
| B8 | Location create multipart | Frontend ×3 | FormData 'data' part (LocationRequestDTO JSON, application/json part-type via http_parser — pubspec-এ dep added) + dialog-এ City field (`city` column NOT NULL); POST /locations ADMIN-only ✓ | 0 err |
| B9 | Facility bulk DTO | Frontend | saveSelection(hotelId, names): DELETE /facilities/hotel/{id} (replace-all, no duplicates) → POST /facilities/bulk/{id} body=[{hotelId,facilityName}]; chips wired | 0 err |
| B10 FE | status query param | Frontend | extra_service_provider → PATCH ?status= | 0 err |
| — | Coupon activate wiring | Frontend | provider.activateCoupon; Switch ON→/activate, OFF→/deactivate | 0 err |
| — | FIXED_AMOUNT frontend | Frontend | checkout: PERCENTAGE→discountRate + FIXED_AMOUNT→dealDiscountAmount দুটোই send+display; breakdown = backend formula | 0 err |
| — | Audit createdAt key | Frontend | AuditLog.fromJson parses createdAt (ISO string or LocalDateTime array) | 0 err |
| 🔒 L7+B11 | broadcast admin-guard | Backend + Frontend | NotificationController: @PreAuthorize("hasRole('ADMIN')") on broadcast+promotional (আগে customer token দিয়েও broadcast possible — confirmed hole); SecurityConfig untouched; frontend role query-param + target-role dropdown | backend EXIT=0, Dart 0 err |
| 🔒 Router guard | per-role routes | Frontend | app_router redirect: /admin* ADMIN-only, /owner* OWNER-only; violation → role-home redirect; customer-flow open to all authenticated | 0 err |

**Proofs:** প্রতিটা fix-এর পরে analyze; শেষ state: DART_ERROR_COUNT=0 (99 lints), backend compile EXIT=0।

### Post-audit addendum (2026-08-24, checklist phase)

| # | Finding/Answer | Detail |
|---|---|---|
| **B8 city** | ✅ Confirmed safe | Constraint pre-existing (`Location.java:29-30`, audit change নয়); actual DB column nullable (`db_backup/backup.sql:617`) → ddl-auto=update retroactively tighten করে না, startup fail impossible; snapshot data: 7/7 rows city-filled। Restart-আগে optional check: `SELECT id FROM locations WHERE city IS NULL OR city='';` |
| 🔴 **NEW F4** | SSLCommerz success path-এ owner wallet credit **নেই** | `SslCommerzServiceImpl.handleSuccess` commission create করে (:210) কিন্তু class-এ walletService ref-ই নেই; credit শুধু `PaymentServiceImpl:200`-এর অন্য path-এ। Real gateway flow-তে owner টাকা পাবে না। Suggested compile-safe fix + test steps: MANUAL_TEST_CHECKLIST.md Priority 1 step 8 |
| Commission rate | Fact | `DEFAULT_RATE = 5.0%` hardcoded (`CommissionServiceImpl.java:35,84`), config/DB থেকে নয়, hotel-specific override নেই |
| Cancel guards | Fact | Throws on CANCELLED(:697)/CHECKED_OUT(:700)/NO_SHOW+EXPIRED(:704); PENDING/CONFIRMED/CHECKED_IN allowed; refund policy hotelDetails.cancellationDepositRefundable (default FULL_REFUND), refund→customer wallet :786 |

**Manual testing:** সম্পূর্ণ step-by-step guide `MANUAL_TEST_CHECKLIST.md`-এ (backup command top-এ)।

### Remaining (rule-5 list-এর frontend side + Group 3–4)
1. B8: `addLocation` → multipart FormData('data') পাঠাতে হবে (LocationRequestDTO fields এখন locationName/city/district/division/upazila/locationType/parentId — frontend-এর `{name, locationType, parentId}` JSON contract-ও মেলে না)
2. B9: facility bulk → `List<FacilityRequestDTO>` objects পাঠানো
3. B10 frontend half: extra_service_provider → `?status=` query
4. Coupon /activate frontend wiring (manage_coupons Switch ON → activate API)
5. FIXED_AMOUNT frontend: checkout-এ FIXED_AMOUNT deal → `dealDiscountAmount` পাঠানো + breakdown display
6. Audit screen: frontend parse key `timestamp` → backend পাঠায় `createdAt`
7. Group 3: B5/B6 wishlist, customer payment history + HotelDetails, B16 PDF bytes
8. Group 4: B11 broadcast role-param + L7 backend admin-guard (🔒 আলাদা approval), router per-role guard

**Fix-পরবর্তী build proof:** backend `mvnw compile` → EXIT=0; frontend `flutter analyze` → DART_ERROR_COUNT=0 (92 lints, error 0)।

### Pending fix list (B2–B16)
- B2 extra-charges @RequestParam mismatch · B3 status raw-string body · B4 rebook partial DTO
- B5/B6 wishlist exists+delete wrong path · B7/B8 location module (type/parent 404 + JSON vs multipart)
- B9 facility bulk ids-vs-DTO · B10 extra-service PATCH 405 · B11 broadcast role param
- B12 profile-update 404 · B13 audit/all 404 · B14 admins/users/all 404 · B15 review reply body · B16 invoice PDF ResponseType

— End of report —
