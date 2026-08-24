# MANUAL_TEST_CHECKLIST.md — MultiHotelManagement

**তৈরি:** 2026-08-24 (post-fix audit follow-up) · **পূরক:** AUDIT_REPORT.md

---

## ⚠️ DEPLOY-এর আগে BACKUP (প্রতিবার, সবার আগে)

```bash
mysqldump -u root -p --single-transaction --routines multihotel > multihotel_backup_$(date +%F).sql
```

- এই deploy-এ schema change: Hibernate `ddl-auto=update` (`application.properties:9`) নতুন nullable column add করবে — `bookings.extra_charge_note`, `locations.location_type`, `locations.parent_id`
- Update mode existing data delete/tighten করে না; rollback চাইলে: `ALTER TABLE bookings DROP COLUMN extra_charge_note;` ইত্যাদি
- **Locations.city check (B8):** constraint টা pre-existing (`Location.java:29-30`, আমার change নয়); actual DB column টা nullable (backup.sql:617) তাই startup fail risk শূন্য। তবু restart-এর আগে চালান:
  ```sql
  SELECT id, city FROM locations WHERE city IS NULL OR city = '';
  ```
  Snapshot-এ ৭টি row-ই filled ('Dhaka'×6, 'Coxbazar') ✓

---

## PRIORITY 1 — SSLCommerz Sandbox: পুরো Payment Flow

**Prerequisite:** `application.properties:47` → `sslcommerz.sandbox=true`; app Android emulator-এ চলবে (`10.0.2.2:8085`); sandbox test card নম্বর SSLCommerz dashboard-এর docs থেকে (sandbox VISA/Master test cards)।

### Step-by-step

| # | Action | Verify | Pass criteria | Evidence anchor |
|---|---|---|---|---|
| 1 | Customer login → hotel details → room Book → checkout | Dates select, coupon/deal apply করলে breakdown দেখায় | UI total = base − deal − coupon | booking_checkout.dart `_buildPriceBreakdown` |
| 2 | Confirm & Pay | Backend log: `POST /api/bookings` 201, response JSON-এ `roomId/numberOfRooms` accepted; **400 দেখলে B1 regression** | bookingId return + payment gateway WebView খোলে | BookingRequestDTO validation |
| 3 | Sandbox card দিয়ে pay | WebView-এ success URL ধরা পড়ে? | Success snackbar + customer home-এ redirect। ⚠️ backend redirect target `app.frontend-url` = Angular route — Flutter detection timing-নির্ভর; fail হলে L6 confirm হবে | payment_gateway.dart:23-31, PaymentController.java:109 |
| 4 | DB/backend log check | `payments.status=PAID`, `bank_transaction_id` set; booking `advance_amount` বেড়েছে, `due_amount` কমেছে; due≤0 হলে status=`CONFIRMED` | SslCommerzServiceImpl.java:187-200 | |
| 5 | Invoice | ISSUED invoice `PAID`-তে update | SslCommerzServiceImpl.java:203 | |
| 6 | Receipt | `receipts` table-এ row + receipt number | SslCommerzServiceImpl.java:206 | |
| 7 | Commission | `commissions` table-এ row: rate=5.00%, admin_earnings=amount×5%, owner_earnings=amount×95% | CommissionServiceImpl.java:84-95 | |
| 8 | 🔴 **Owner wallet credit** | Owner login → My Wallet → balance/transaction | **EXPECTED FAIL — new finding F4:** SSL success path commission তো হয় কিন্তু `walletService.credit` কলই নেই (`SslCommerzServiceImpl` grep-zero wallet ref)। Wallet credit শুধু `PaymentServiceImpl:200`-এর অন্য path-এ। **Fix needed:** handleSuccess-এও credit block যোগ (PaymentServiceImpl:194-207 pattern) | F4 |
| 9 | Fail path | Sandbox-এ cancel/fail করে দেখুন | payment FAILED; booking due unchanged | :226-233 |

### 🔴 F4 — suggested fix (backend, আমি apply করিনি — আপনার approval লাগবে)
`SslCommerzServiceImpl.handleSuccess`-এ line ~216-এর পরে PaymentServiceImpl:194-207-এর mirror block:
```java
// Credit owner's net earnings to wallet (parity with PaymentServiceImpl path)
CommissionResponseDTO c = commissionService.getByPaymentId(payment.getId());
if (c != null && c.getHotelOwnerEarnings() != null && c.getHotelOwnerEarnings().compareTo(BigDecimal.ZERO) > 0
        && booking.getHotel() != null && booking.getHotel().getOwner() != null
        && booking.getHotel().getOwner().getUser() != null) {
    walletService.credit(booking.getHotel().getOwner().getUser().getId(), c.getHotelOwnerEarnings(),
            "Earnings from Booking #" + booking.getId(), booking.getId());
}
```
Compile-safety notes: `walletService` field ওই class-এ inject করতে হবে (constructor param); `getByPaymentId` exists (`CommissionController.java:67` same service method)।

---

## PRIORITY 2 — Commission Default Rate verify

**Backend fact (আগেই static-verified):** rate null হলে `DEFAULT_RATE = BigDecimal.valueOf(5.0)` — **hardcoded constant**, config/DB থেকে নয় (`CommissionServiceImpl.java:35,84`)। Hotel-specific override API নেই (createForPayment সবসময় null pass করে)।

### Verify steps
1. নতুন hotel+owner register করুন (fresh booking)
2. Priority 1-এর flow complete করুন (যেকোনো amount, যেমন BDT 1000)
3. Check:
   ```sql
   SELECT commission_rate, payment_amount, admin_earnings, hotel_owner_earnings
   FROM commissions ORDER BY id DESC LIMIT 1;
   ```
4. **Pass:** rate=`5.00`, admin=`50.00`, owner=`950.00` (±rounding HALF_UP)
5. Negative test: admin token দিয়ে `GET /api/commissions/admin/total` → মোট = sum(admin_earnings)

> Decision point: rate configurable করতে চাইলে `@Value("${commission.default-rate:5.0}")` — বললে implement করব।

---

## PRIORITY 3 — Cancel Precondition Matrix

**Backend guards (static-verified, `BookingServiceImple.cancelBooking`):**

| From status | Cancel | Backend behavior |
|---|---|---|
| PENDING | ✅ allowed | proceed → refund policy |
| CONFIRMED | ✅ allowed | proceed |
| CHECKED_IN | ✅ allowed* | *guard list-এ নেই — technically হয়; policy question হলে guard যোগ করা উচিত |
| CANCELLED | ❌ 409-style error "already cancelled" | :697 |
| CHECKED_OUT | ❌ "Cannot cancel a checked-out booking" | :700 |
| NO_SHOW | ❌ "Cannot cancel a NO_SHOW booking" | :704-706 |
| EXPIRED | ❌ (same) | rebook ব্যবহার করুন |

### Test cases (UI বা curl)
Token: CUSTOMER (cancel endpoint ADMIN+CUSTOMER; owner button already removed)

1. PENDING booking → My Bookings → Cancel → success; room `available_rooms` ফিরে পেয়েছে কিনা DB-তে মিলান
2. CONFIRMED booking → Cancel → success
3. একই booking আবার Cancel → error message দেখায়
4. CHECKED_OUT (check-in → express-checkout admin/customer দিয়ে) → Cancel button UI-তে থাকবে না; curl দিয়ে force করলে error
5. NO_SHOW (owner panel) → customer curl cancel → error
6. **Refund policy matrix** (advance>0 booking দিয়ে, hotelDetails.cancellationDepositRefundable set করে):
   - FULL_REFUND → advance 100% customer wallet-এ (transactions table + balance)
   - PARTIAL_REFUND → 50%
   - CONDITIONAL_REFUND → deadline-এর আগে 100%, পরে 30%
   - NON_REFUNDABLE → 0, payment REFUNDED-এ যায় না
7. Frontend note: my_bookings cancel button সব status-এ visible — backend error-গুলো silent swallow হয় (provider returns false) → user কোনো feedback পায় না। UX gap, functional bug না।

---

## Secondary checklist (priority-এর পরে)

- [ ] Rebook (customer, cancelled/expired booking): নতুন dates দিয়ে নতুন booking তৈরি হয়, old stays CANCELLED
- [ ] Extra charge: owner dialog → amount+note persist (`bookings.extra_charge_note`), dueAmount বাড়ে
- [ ] Coupon lifecycle: create → validate in checkout → booking create-এ usedCount++ → deactivate → validate fails → activate again works
- [ ] Location hierarchy: admin Add Location (DIVISION w/ city) → location_browse-এ দেখায় → child DISTRICT under parent
- [ ] Broadcast: CUSTOMER token curl POST /broadcast → 403; ADMIN token + role=CUSTOMER → 201
- [ ] Wishlist toggle: heart on/off ×2 → no duplicate rows
- [ ] Invoice print: PDF opens (bytes fix), content correct
- [ ] Router guard: CUSTOMER token deep-link `/admin/finance` → bounced to `/customer`

— End of checklist —
