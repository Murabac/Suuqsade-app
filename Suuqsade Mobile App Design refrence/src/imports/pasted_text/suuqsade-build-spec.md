# Somalia/Somaliland Proxy-Shopping App — Build Spec

A simple, beautiful app for users to submit Shein/Amazon carts, get a quote, pay via ZAAD/eDahab, and receive their order.

---

## BRANDING

**App name:** Suuqsade

**Logo files** (in `brand-assets/` alongside this spec):
- `logo_purple.pdf` — full logo (icon + wordmark), purple on transparent/white — use on light backgrounds
- `logo_white.jpeg` — full logo, white — use on purple or dark backgrounds
- `icon_purple.pdf` — mark only (the "S" symbol), purple — use for app icon, favicon, small UI spots
- `icon_white.pdf` — mark only, white — use for app icon on dark backgrounds, splash screens

**Color palette:**

| Role | Color | Hex |
|---|---|---|
| Primary (brand purple) | Used for primary buttons, active nav tab, headers, the wordmark | `#431475` |
| Base | White — main backgrounds, cards | `#FFFFFF` |

**Usage guidance for Figma/Cursor:**
- Primary purple (`#431475`) is your one brand color — use it for: primary CTA buttons ("Submit", "Pay now"), active tab indicator, headers/nav bar, the "Total" amount on the quote screen.
- Keep everything else neutral (white backgrounds, gray text/borders) so the purple stands out where it matters — don't tint every screen purple, that dilutes it.
- Status pill colors (from Part 1 of this spec — gray/amber/teal/blue/green) stay as-is; they encode order status and shouldn't be replaced with brand purple, since purple is reserved for actions and navigation.
- App icon: use `icon_purple.pdf` on a white rounded-square background, or `icon_white.pdf` on a purple rounded-square background — pick whichever gives better contrast against the App Store/Play Store grid.
- Splash screen on app launch: purple background (`#431475`) + `icon_white.pdf` or `logo_white.jpeg` centered — this is a clean, common pattern and gives the app an immediate branded moment before the home screen loads.

---

## ARCHITECTURE — two separate codebases, one shared backend

This is a firm split. Do not mix admin screens into the customer app.

| | Customer app | Admin dashboard |
|---|---|---|
| **Platform** | Mobile app (Android/iOS) | Website (any browser, desktop or phone) |
| **Users** | Customers only | You + sales/admin staff only |
| **Built with** | React Native (or Flutter) in Cursor | Next.js / React web app in Cursor |
| **Auth** | Phone number login (customers) | Email/password login (admin staff only) — no customer ever sees this login screen |
| **Hosting** | App Store / Google Play | Any web host (Vercel is the easiest free option) |
| **Data source** | Same Supabase project | Same Supabase project |

**Why this split works well for you:**
- Customers never need to install anything extra or see admin complexity — the mobile app stays clean and simple, matching your "beautiful and simple" goal.
- Your sales team can work from a laptop or even their phone browser — no app install needed for staff, easy to onboard new hires.
- Both apps read/write the same Supabase tables in real time — when admin sends a quote on the dashboard, the customer's app updates instantly via Supabase's realtime subscriptions, no manual refresh needed.
- You can build and deploy updates to the admin dashboard independently of the customer app — no app store review delay when you need to fix something on the admin side.

**Supabase Row Level Security (RLS) — set this up early:**
- Customers can only read/write their own rows in `orders`, `payments`, `users` (matched by their `user_id`)
- Only rows in `admins` can read/write across *all* orders — this is what separates the dashboard's access from the customer app's access
- This is the actual security boundary, not just "different apps" — a customer's app has no admin credentials in it, so even if someone reverse-engineers the app, they can't hit admin-only data.

---

## PART 1 — WIREFRAME SPEC (build in Figma, code in Cursor)

Design principles: 5 tabs max, one primary action per screen, big tap targets (this is a mobile-money-first, low-friction market — no clutter).

### Bottom navigation (5 tabs)
`Home` · `My Orders` · `Trending` · `Notifications` · `Profile`

---

### Screen 1 — Home
**Purpose:** get a link submitted in under 10 seconds.

- Header: app logo + language switcher (SO / EN / AR flags or text toggle)
- Large input field: "Paste your Shein or Amazon link here" with a paste icon
- Below input: "Submit" button (primary color, full width)
- Below that: horizontal scroll card row — "Trending this week" (3-4 item cards: image, name, price range, star rating)
- Empty state (no orders yet): friendly illustration + "Paste your first link to get started"

### Screen 2 — Order submitted (confirmation)
- Checkmark icon + "Order received"
- Text: "We're calculating your total. You'll get a notification within [X hours]."
- Button: "View order" → goes to Order Detail (status: Submitted)

### Screen 3 — My Orders (list)
- List of order cards, each showing:
  - Small thumbnail (if available) or generic bag icon
  - Item name / link preview
  - Status pill (color-coded — see status colors below)
  - Date submitted
  - Tap → Order Detail
- Filter tabs at top: All / Active / Delivered

**Status pill colors:**
| Status | Color |
|---|---|
| Submitted | gray |
| Quoted | amber |
| Payment pending | amber |
| Payment confirmed | teal |
| Ordered | blue |
| Shipped | blue |
| Delivered | green |

### Screen 4 — Order Detail
- Top: item link/name, thumbnail if scraped
- **Status timeline** (vertical stepper): Submitted → Quoted → Paid → Confirmed → Ordered → Shipped → Delivered, with checkmarks on completed steps
- If status = Quoted: price breakdown card
  - Item cost: $X
  - Service fee (X%): $X
  - Shipping/customs: $X
  - **Total: $X** (bold, large)
  - Button: "Pay now" (primary, full width)
- If "Pay now" tapped → **Payment Screen** (Screen 5)
- If status = Payment pending: show "Waiting for confirmation" + the USSD code again for reference
- If status = Shipped/Delivered: show courier name + delivery address, optional tracking note from admin

### Screen 5 — Payment
- Amount to send: large, bold
- Merchant number: large, copy-able (tap to copy)
- USSD string, pre-filled and copy-able: `*883*[merchant]*[amount]#`
- Instructions text: "Dial this code on your phone to send payment via ZAAD or eDahab"
- Button: "I've sent the payment" → flips order to "Payment pending", notifies admin queue
- Small note: "We'll confirm within [X minutes] and notify you"

### Screen 6 — Trending
- Grid of item cards: image, name, price range, star rating, "X people ordered"
- Tap a card → shows item detail (read-only) with a "Order something similar" button that opens Home with a pre-filled note

### Screen 7 — Notifications
- Simple chronological list: "Your order was quoted — $45 total", "Payment confirmed", "Your order shipped", etc.
- Tap → goes to relevant Order Detail

### Screen 8 — Profile
- Name, phone number (used for ZAAD/eDahab matching)
- Delivery address (saved default, editable per order)
- Language switcher (SO / EN / AR)
- "My reviews" (orders you've rated)
- Support/contact button (WhatsApp link is fine for MVP)

---

### ADMIN DASHBOARD (standalone website — separate codebase from the customer mobile app, see Architecture section above)

### Admin Screen 1 — Incoming Queue
- List of orders with status = Submitted
- Tap order → Quote Builder

### Admin Screen 2 — Quote Builder
- Shows the pasted link (clickable, opens in browser to check the item)
- Input fields: Item cost, Service fee % (pre-filled from settings, editable), Flat shipping/customs charge (pre-filled, editable)
- Auto-calculated total (read-only, large)
- Button: "Send quote to user" → flips status to Quoted, notifies user

### Admin Screen 3 — Payment Confirmation Queue
- List of orders with status = Payment pending
- Shows: user name, phone number, amount expected
- Admin checks their ZAAD/eDahab SMS manually, then taps "Confirm payment" → flips to Payment confirmed, notifies user

### Admin Screen 4 — Order Tracking
- List of orders with status = Payment confirmed / Ordered / Shipped
- Buttons to advance status: "Mark as ordered" → "Mark as shipped" → "Mark as delivered"
- Optional free-text field for tracking notes ("DHL AWB 123456")

### Admin Screen 5 — Settings
- Default service fee %
- Default flat shipping/customs charge
- Merchant ZAAD/eDahab numbers

---

## PART 2 — DATABASE SCHEMA (for Cursor build)

Recommend: Postgres (via Supabase — gives you auth, storage, and realtime for free, which matches a solo-builder timeline well).

### `users`
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| phone_number | text, unique | used for ZAAD/eDahab matching |
| name | text | |
| language | text | 'so' / 'en' / 'ar' |
| delivery_address | text | default address |
| created_at | timestamp | |

### `orders`
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| user_id | uuid, FK → users | |
| product_link | text | pasted Shein/Amazon URL |
| product_note | text, nullable | optional user note (size, color) |
| status | enum | submitted, quoted, payment_pending, payment_confirmed, ordered, shipped, delivered, cancelled |
| item_cost | numeric, nullable | filled by admin |
| service_fee_pct | numeric, nullable | |
| shipping_fee | numeric, nullable | |
| total_amount | numeric, nullable | computed |
| delivery_address | text | can differ from user default |
| tracking_note | text, nullable | admin-entered |
| created_at | timestamp | |
| updated_at | timestamp | |

### `order_status_history`
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| order_id | uuid, FK → orders | |
| status | enum | same as above |
| changed_by | uuid, FK → admins | nullable if system |
| created_at | timestamp | powers the status timeline UI |

### `payments`
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| order_id | uuid, FK → orders | |
| amount | numeric | |
| method | text | 'zaad' / 'edahab' |
| confirmed_by | uuid, FK → admins, nullable | |
| confirmed_at | timestamp, nullable | |
| created_at | timestamp | |

### `admins`
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| name | text | |
| role | text | 'sales' / 'super_admin' |
| created_at | timestamp | |

### `trending_items` (optional, for the Trending tab)
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| name | text | |
| image_url | text, nullable | |
| price_range | text | e.g. "$15-25" |
| order_count | integer | incremented each time an order references this item |
| avg_rating | numeric, nullable | |

### `reviews` (add post-MVP once you have order volume)
| Field | Type | Notes |
|---|---|---|
| id | uuid, PK | |
| order_id | uuid, FK → orders | |
| user_id | uuid, FK → users | |
| rating | integer | 1-5 |
| comment | text, nullable | |
| created_at | timestamp | |

### `settings`
| Field | Type | Notes |
|---|---|---|
| key | text, PK | e.g. 'default_service_fee_pct' |
| value | text | |

---

## Suggested MVP scope (build this first, add the rest later)

**Must-have for launch:**
- User: paste link, view orders, pay screen, notifications
- Admin: incoming queue, quote builder, payment confirmation, order tracking
- Push notifications on every status change

**Add after launch (v2):**
- Trending tab with real order data
- Reviews
- Multiple admin roles/permissions
- Automated payment confirmation (if ZAAD/eDahab ever exposes an API)
