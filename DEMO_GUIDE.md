# FITCO — Demo Guide (project submission)

## 1. Load the demo data (2 minutes)

1. Start Apache + MySQL in XAMPP.
2. phpMyAdmin → select **`mp_db`** → **Import** → choose `fitCo/assets/demo_data.sql` → **Go**.
   - **Or, fresh setup:** import `fitCo/assets/mp_db_full_demo.sql` on any system — no database needed, it creates `mp_db` itself (schema + your data + demo data in one file; replaces all FITCO tables).
3. Done. Your existing records (COSMO FITNESS CENTER, Adarsh, his BMI/split/payments) are kept; demo data is added around them.

**Re-import on demo morning** if you loaded it on an earlier day — all dates are relative to the import date (so "today's attendance", "expiring this week" and "expired" are always correct). Re-importing is safe: it deletes the old demo rows (every demo ID is ≥ 100) and inserts them fresh. It never touches your own rows.

The file also updates the live database:
- Adds the gym **district / place** columns (filled in for every gym, including COSMO → Ernakulam / Kothamangalam) and the admin-managed `districts` / `places` tables (14 Kerala districts, 121 places).
- Removes the old `trainer_change_requests` table (that feature was removed).
- Gives `users.status` a default of `active` (new signups were being saved with a blank status, so they didn't appear under the admin's "Active" filter).

## 2. Logins

| Role | Email | Password | Shows |
|---|---|---|---|
| **Admin** | `admin@fitco.com` | `admin123` | Platform dashboard, 2 gyms awaiting review, 16 users |
| **Gym owner (main demo)** | `jeminjoshypadinjarekuttu@gmail.com` | your password | COSMO FITNESS CENTER — 26 members, 5 trainers, 6 plans |
| Gym owner | `ironparadise@example.com` | `demo123` | Second approved gym (8 members) — shows data isolation |
| Gym owner — **pending** | `musclefactory@example.com` | `demo123` | Login blocked: "awaiting admin review" |
| Gym owner — **rejected** | `flexgym@example.com` | `demo123` | Login blocked: "not approved" |
| Gym owner — **suspended** | `titanfitness@example.com` | `demo123` | Login blocked: "suspended" |
| **Member (main demo)** | `jeminjoshy04@gmail.com` | your password | Adarsh — active plan, trainer, workout plan, 50+ check-ins, BMI trend |
| Member — expires in 3 days | `bincy.joseph@example.com` | `demo123` | Expiry warning on dashboard |
| Member — expires tomorrow | `basil.varghese@example.com` | `demo123` | Renewal chain (2 periods) |
| Member — expired | `nandu.sebastian@example.com` | `demo123` | Expired banner → renew via payment simulator |
| Member — **not linked yet** | `rohit.antony@example.com` | `demo123` | Use to demo **Link membership** (gym: COSMO FITNESS CENTER, email: same) |
| Member — deactivated | `sanjay.kurian@example.com` | `demo123` | Login blocked (account inactive) |

## 3. What's in the data

**COSMO FITNESS CENTER** (your gym, the main demo)
- **Members (26):** active, expiring within 7 days (1, 2, 3, 5 and 6 days), expired (3, 10, 25 days ago), 1 deactivated by owner, 1 registered today with no plan yet (demo "Assign plan").
- **Plans (6):** your Monthly Budget Plan + Monthly Premium (with PT), Quarterly, Half-Yearly, Annual, and a Student plan marked inactive.
- **Trainers (5):** 4 active with specialisations, 1 inactive.
- **Memberships & payments:** renewal chains up to 3 periods (old period kept as `expired`, new one linked via `previous_membership_id`), payments by cash / UPI / card / bank transfer / Razorpay-simulated, 2 pending payments, 2 payments made **today** (so Daily Revenue isn't ₹0).
- **Attendance:** ~940 check-ins across the last 3 months, ~12 check-ins **today**.
- **Workout plans:** realistic multi-day programmes (Upper/Lower, PPL, Fat Loss, Mobility, HIIT), with older plans kept as history.

**Adarsh (your member account)** now also has: trainer Rahul Menon, a current + previous workout plan, ~50 check-ins including today, 6 more BMI entries showing Overweight → Normal progress, a newer "bro split".

**Admin:** 7 gyms (3 approved, 2 pending, 1 rejected, 1 suspended), each with a license document, 16 users (1 inactive), platform revenue across gyms.

## 4. Suggested demo order (~10 min)

1. **Public homepage** → login dropdown.
2. **Admin** → dashboard → **Locations** (add a district + place, see it appear on the gym signup form) → *Gyms awaiting review* → open MUSCLE FACTORY → view license → **Approve**. Log out, log in as `musclefactory@example.com` → now works. (Optionally show the suspended gym's blocked login.)
3. **Gym owner (COSMO)** → dashboard (expiry alerts, revenue, today's attendance) → **Members** → open a member → membership/payment/attendance tabs → **Renewals** → renew an expired member → **Attendance** → mark a check-in → **Payments** → mark a pending one paid.
4. **Member (Adarsh)** → dashboard → membership (history timeline on the right) → payments → printable **receipt** → attendance → trainer → workout plan → **BMI tracker** (add a reading) → **workout split**.
5. **Member (`nandu.sebastian@example.com`)** → expired → **Renew** → card checkout (test card `4111 1111 1111 1111`, any future expiry, any CVV) → membership becomes active, payment appears.
6. **Member (`rohit.antony@example.com`)** → **Link membership** → choose COSMO + email → dashboard fills in.
7. **Validation** — try registering a member with phone `12345` or birthday `3000-01-01`, or a gym with a place outside its district: each is rejected with a clear message.

## 5. Notes

- Emails (OTP, gym registration received / approved, new-member welcome, expiry reminders) need internet. Demo-data emails use `@example.com`, so nothing reaches a real person.
- The cron script (`fitCo/cron/send-membership-notices.php`) will find one member expiring in exactly 2 days (Midhun Menon) if you want to demo it.
- `fitCo/assets/db.php` now pins PHP and MySQL to India time (`Asia/Kolkata`). XAMPP's PHP defaults to Europe/Berlin, which made displayed times 4½ hours off and could shift "today" around midnight.
