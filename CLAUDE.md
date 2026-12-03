# Nukkad Mart – Master Context (read before any development)

Folder/package name is `nukkad_mart`, product name is **Nukkad Mart** (renamed from "MLM Mart"
on 2026-11-23 to match the client's logo; `AppConstants.appName`, app class `NukkadMartApp`).
Logo: `assets/brand/nukkad_mart_logo.png` (transparent) via `AppLogo` (`core/widgets/app_logo.dart`).

Nukkad Mart is a **multi-vendor product discovery + referral marketplace**. It is
**inquiry-based, NOT checkout-based**: never add Add to Cart, Buy Now, Checkout,
product payment, order placement or delivery tracking. Customers discover
products/vendors and send an **Enquiry**, or call / WhatsApp the vendor.

**Inquiry Bag (2026-11-28/30):** the only "cart" allowed is the *Inquiry Bag* = the Wishlist tab
(server-backed `/wishlist`, one shop at a time; adding another shop's product asks to replace the
bag). It has NO checkout, payment, order or delivery — shops just reply to the inquiry
(`POST /inquiries`). The old local cart was removed; `/cart` redirects to the wishlist.

**Dual role, one number (2026-11-30):** a phone number can be a consumer AND a shopkeeper. The
backend keeps one user per (phone, role) and one token per role; `verify-otp` takes `role`
(`consumer`|`shopkeeper`) and an OTP is single-use; there is no switch-role endpoint yet.
Client: `AuthSessionStore` keeps a token per role (`PrefKeys.authToken` = consumer,
`PrefKeys.shopkeeperToken`), `PrefKeys.activeRole` (set by the router from the screen) picks the
token the Dio client sends, 401 -> `sessionExpiryProvider` ends that role's session.
`consumerAuthRedirect` (consumer_routes) is the single access gate: opening a dashboard whose role
has no session -> `/switch-role?to=<role>` (OTP once for that role); new number for a role ->
consumer `/register` or shop onboarding/registration. Login screen has a Consumer|Shopkeeper
selector. Shopkeeper logout ends only the shopkeeper session. Shop account is built from
`GET /auth/me` (`ShopAccount.fromMe`) at shopkeeper login. Shopkeeper code never imports auth
(it only reads core `session_providers` / prefs).

## Roles / modules (overall project)
- **Customer App** – current focus (milestone 1).
- **Vendor module** – later milestone.
- **Admin panel** – later milestone.
- **MLM / referral commission engine, wallet transactions, withdrawals** – later milestone.
- **Backend** – none yet. No API docs yet.

Until a milestone explicitly asks for them: do not implement vendor/admin modules,
commission logic, wallet/financial logic, or real API calls. Referral, earnings and
wallet screens are **UI-only placeholders**; never show fake balances as real values,
and keep mock UI data clearly separate from business logic.

## Tech stack
Flutter + Dart, Riverpod (state), GoRouter (navigation), Dio (future API only),
flutter_secure_storage (future auth), shared_preferences (local prefs),
cached_network_image (images). Freezed/json_serializable only if genuinely useful
and properly configured. Do not add unnecessary packages. Do not touch Android/iOS
config without a reason.

## One app, two dashboards (client requirement, 2026-11-19)
A single app holds both the **Consumer** and the **Shopkeeper** dashboard. A segmented
toggle "Consumer | Shopkeeper" sits at the top of both dashboards (`AppModeSwitch`
inside `AppHeader`); **Consumer is selected by default** (app opens on `/home`).
Consumer and Shopkeeper code MUST stay in separate folders and must not import
each other — shared code goes in `core/`.

Shopkeeper access rule (client requirement 2026-11-20): toggle -> `/shopkeeper`.
If a shop account exists -> Shopkeeper dashboard directly; otherwise -> onboarding
(3 slides) -> 4-step registration (Owner, Shop, Location & contact, Review) ->
success -> dashboard. Enforced by `shopkeeperRedirect` in `lib/app_router.dart`.
New shops are "Under review"; the app never approves a shop itself (admin panel later).
Shopkeeper data is mock: account stored locally, products/enquiries in-memory demo data.
Photo upload is a placeholder until backend storage exists.

## Architecture (feature-first, split by dashboard)
```
lib/
  main.dart, app.dart
  app_router.dart          composes consumerRoutes + shopkeeperRoutes
  core/                    shared: constants theme router(app_routes, app_mode) utils widgets network storage mock
  consumer/
    consumer_routes.dart   consumer route tree
    consumer_shell.dart    floating bottom nav (Home | Categories | Wishlist | Inquiries | Profile)
    features/
      home/ categories/ products/ vendors/  (data/ domain/ presentation/)
      search/ wishlist/ inquiries/ profile/ referrals/
  shopkeeper/
    shopkeeper_routes.dart all paths under /shopkeeper + shopkeeperRedirect()
    shopkeeper_shell.dart  floating bottom nav (Dashboard | Products | Inquiries | My Shop)
    shopkeeper_demo_data.dart  MOCK demo products/enquiries per shop category
    features/
      account/    ShopAccount model, local repo (SharedPreferences), onboarding,
                  4-step registration, My Shop profile, Edit shop
      dashboard/  stats, quick actions, recent enquiries, products
      products/   ShopProduct model, mock repo, list (live/hidden), add/edit form
      inquiries/  ShopInquiry model, mock repo, list by status, detail + status update
```
- Shared between dashboards (in core): category catalogue + `CategoryVisual`
  (`core/catalog`), `AppFloatingNavBar`, `AppHeader`/`AppModeSwitch`, Indian states list.
- Imports use `package:nukkad_mart/...` (not long relative paths).
- Mode is derived from the route (`AppMode.fromLocation`); switching = `context.go(mode.homeRoute)`.
- Create only files actually needed; no empty placeholder layers.
- Keep UI, state (providers), models and data sources separate.
- Repository pattern: abstract repository + mock implementation, so a Dio/API
  implementation can replace mocks **without changing UI**.
- Mock data lives in separate data files, never inside widgets.
- Typed models: Product, Category (with subcategories), Vendor, Banner, Inquiry.
- Mock repositories: Products, Categories, Vendors, Wishlist, Inquiries.
- Riverpod providers: home data, categories, products, vendors, search, wishlist,
  inquiries. No global mutable state, no business logic in widgets, no huge controllers.
- Never invent fake API endpoints; no API calls without real API documentation.
- Routing must be structured so auth + role-based routing can be added later.

## Design system
Modern, premium, clean Indian marketplace startup look. Light/white background,
professional typography, rounded cards with subtle borders, consistent spacing,
clear hierarchy, subtle shadows only where needed, consistent icons, mobile-first,
responsive, no overflow, realistic mock products/vendors, reliable images (no broken links),
good empty/loading/error states.
Avoid: over-colourful UI, heavy gradients/shadows, needless animations, clutter,
template look, oversized headings, nested cards, per-screen styles.
Define once in `core/theme`: primary, secondary, background, surface, text, border
colours; typography; spacing scale; radius; button styles; input styles.

## Reusable widgets (core/widgets)
App header, search bar, banner carousel, category card, product card, vendor card,
section heading, price text, wishlist button, filter bottom sheet, empty / loading /
error state, primary & secondary button, input field, status chip.

## Customer App – milestone 1 scope
Bottom nav tabs: **Home | Categories | Wishlist | Inquiries | Profile** (floating rounded bar).
Home look follows the client's reference: warm gradient header (location, round
notification/profile buttons, mode toggle, white search bar), category "bento"
(1 large + 4 compact colour cards with images), quick-actions card (Refer, All Shops,
Wishlist, Inquiries, Wallet), then banners, categories, shops and products.
Secondary screens via routes: product detail, vendor profile, search, inquiry form,
product listing, referral dashboard, etc.

- **Home (shop-first, client requirement 2026-11-21)**: header, bento, quick actions,
  banners, category grid, featured shops, then one row of shops per category.
  **No products on Home.** Flow: category -> shops of that category (`/shops?category=&sub=`,
  subcategory chips) -> shop page (`/vendor/:id?sub=`) with products grouped by
  subcategory (chips All | <sub> + one section per subcategory) -> product detail.
  Category taps (bento, grid, Categories tab, banners) all open shop lists, not products.
- **Categories (shop-first)**: left rail of categories; right pane shows the selected
  category's nearby shops (`NearbyShopCard`) with subcategory chips (only subcategories
  that have shops, with counts). Header "View all" -> full `/shops?category=` list.
- **Product listing**: grid, search, filter (category, subcategory, price range,
  vendor, location placeholder) and sort; filters work locally on mock data.
- **Product detail**: image carousel, name, price, description, specifications,
  vendor info + location, wishlist toggle, **Call Vendor**, **WhatsApp Vendor**,
  **Enquiry Now** (opens inquiry form). Mock contacts only, not hardcoded in services.
- **Vendor profile**: banner, logo, name, description, location, category, contact
  buttons, vendor's products.
- **Search**: field, suggestions, recent searches placeholder, product + vendor
  results, filter + sort UI; search logic isolated for later backend search.
- **Wishlist**: list, empty state, remove, open detail; repository abstraction ready
  for backend sync.
- **Inquiry form**: Customer Name, Mobile, City, Message (product & vendor IDs passed
  internally); required + mobile validation, loading + success states; mock submit.
- **My Inquiries**: product, vendor, date, status chip (New / Contacted / Converted /
  Rejected), detail view if appropriate.
- **Profile**: image, name, mobile, Edit Profile, My Inquiries, Wishlist, My Referral,
  My Earnings (placeholder), Wallet (placeholder), Settings, About Us, Privacy Policy,
  Terms & Conditions, Logout.
- **Referral dashboard (UI placeholder)**: referral code, share link button, total
  team, direct referrals, Level 1-5 summary cards, earnings placeholder. No commissions.

## Working rules
1. Inspect existing code first; never blindly overwrite. Follow/improve existing architecture.
2. Build incrementally: architecture + theme -> shell + navigation -> home ->
   category/product -> vendor/search/wishlist/inquiry. Validate each step.
3. Run `flutter analyze` (and tests) before reporting.
4. Final report for a milestone: structure created, packages added/changed, screens,
   navigation, mock data, reusable widgets, validation done, analyze result, remaining issues.
5. Talk to the user in Hinglish (Hindi in Latin script) as they do.

## Status
- 2026-11-27 (customer sign-in): `consumer/features/auth` — Send OTP (`/login`) -> Verify OTP
  (`/login/verify`) -> Register (`/register`: name, mobile (verified, read-only), city, PIN code,
  email optional) -> Home. Returning number skips Register. `consumerAuthRedirect` (consumer_routes)
  gates the whole app and runs before `shopkeeperRedirect`. MOCK: no SMS, fixed demo OTP `123456`
  (`MockAuthRepository.demoOtp`, shown in a "Demo mode" note), accounts + session in
  SharedPreferences. Profile now comes from the session (old MockProfileRepository removed;
  `CustomerProfile` gained pincode + JSON). Logout clears the session -> `/login`.
  Tests use `test/test_helpers.dart` `signedInPrefs()`. 21 tests.
- 2026-11-23 (branding): brand renamed MLM Mart -> Nukkad Mart everywhere (UI text, WhatsApp
  messages, Android label, iOS display name). Logo shown in `AppHeader` top row (Home + Shopkeeper
  dashboard, `showBrand`), Shopkeeper onboarding top bar, Profile footer, About Us. 18 tests.
- 2026-11-21 (categories tab): Categories tab reworked to the shop-first flow (shops shown
  directly, subcategory chips without dead ends). 18 tests.
- 2026-11-21 (shop reels): shop page app bar has a red "Reels (n)" pill (hidden when the shop
  has no reels) -> `/reels?shop=<vendorId>` (`AppRoutes.shopReels`) shows only that shop's
  reels (`vendorReelsProvider`, `ReelRepository.getVendorReels`); in shop mode "Visit shop"
  is hidden and tapping the shop goes back. 4 more mock reels (same sample clips). 17 tests.
- 2026-11-21 (nearby shops): category -> nearby shops list uses `NearbyShopCard`
  (logo/initials, name, rating, full address, hours, WhatsApp / Directions / Website /
  Instagram buttons via `ContactLauncher`). `Vendor` gained addressLine, pincode, website,
  instagram, distanceKm (null until backend + location). Mock sort: customer city
  (`AppConstants.defaultLocation`) first, then rating. Mock websites are example.com,
  Instagram handles are placeholders. 15 tests.
- 2026-11-21 (later): Home UI tweaks — Reels pill is red (`AppColors.reels`), promo banner
  carousel moved to the top of Home (right under the header), Consumer|Shopkeeper toggle
  uses a light cool-blue track (`AppColors.modeTrack`) with white selected pill + primary text.
- 2026-11-21: Home made shop-first (no products). `Vendor.subcategoryIds`, `Category.shopCount`,
  `shopsByCategoryProvider`, `AppRoutes.shopList()`; shop page groups products by subcategory.
  6 more mock shops (+13 products) so each category has 2+ shops. 14 tests.
- 2026-11-20 (later): Shopkeeper module built (UI + flow, mock data): onboarding, registration,
  dashboard, products CRUD with live/hidden, customer enquiries with status updates, My Shop
  + Edit shop, log out. Category catalogue moved to `core/catalog`; shared floating nav bar.
  13 tests (incl. full registration flow). Android main manifest has INTERNET permission.
- 2026-11-20: Toggle pill fixed (fills track height with padding). Reels added:
  `consumer/features/reels` (model, mock repo, provider, vertical `ReelsPage` + `ReelPlayer`),
  route `/reels`, dark "Reels" pill in the Home header. Reel videos are public sample clips
  (placeholders) — real shop videos come from backend later. Package added: `video_player`.
  Android main manifest now has INTERNET permission (needed for release builds).
  Web-only caveat: the HTML <video> element takes mouse events, so mouse-drag swipe does not
  work in a browser preview; touch swipe on Android/iOS is unaffected.
- 2026-11-19 (later): Consumer/Shopkeeper toggle added, code split into `lib/consumer` and
  `lib/shopkeeper`, home redesigned to match client reference, All Shops page added.
  Android: `kotlin.incremental=false` in android/gradle.properties (pub cache on C:, project on D:).
- 2026-11-19: Milestone 1 (Customer App UI with mock data) implemented.
  Flutter 3.44.7 / Dart 3.12.2, flutter_riverpod 3.x, go_router 18.x.
  `flutter analyze` clean, `flutter test` passing.

## Implementation notes (follow these conventions)
- Routes: `core/router/app_routes.dart` (path helpers) + `lib/app_router.dart`
  (`appRouterProvider`, `redirect` hook reserved for auth/roles). Consumer tabs live in a
  `StatefulShellRoute` (`consumer/consumer_shell.dart`); secondary screens are top-level routes.
- Each feature: `domain/` models, `data/` abstract repository + Mock/Local impl +
  `*_mock_data.dart`, `presentation/providers|pages|widgets`. Providers expose the
  repository (`xxxRepositoryProvider`) so an API impl is a one-line swap.
- Mock image URLs only via `core/mock/mock_images.dart` inside mock data files.
- Mock vendor phone numbers are placeholders (90000000xx) — replace with real data.
- Wishlist + recent searches persist via SharedPreferences (`core/storage`).
- No web/desktop platform folders in the repo (only android/ios). For a browser
  preview, copy `lib` to a scratch folder and run `flutter create . --platforms web` there.
- Riverpod 3: use `Notifier`/`AsyncNotifier`, `.value` (nullable), no StateProvider.

**Shop branding (2026-11-30):** shop registration/edit has a logo (`image`) and a colour (`color`,
`#RRGGBB`) picked from `ShopTheme.palette` (`core/theme/shop_theme.dart`: soft/mid tones only, no
dark colours; `ShopTheme.fromHex` also lightens any dark value the server sends). The colour tints the
shop card (`NearbyShopCard`, `VendorCard`), the shop page (`VendorProfilePage`) and My Shop; the logo
shows in the avatar. Edit = `PUT /shops/:id` multipart with only CHANGED fields, never mobile or
Aadhaar/PAN; field names other than `color`/`aboutShop`/`image` are the registration names (backend to
confirm). After a save `/auth/me` is re-read so the app shows what the server stored.

**Categories are dynamic (2026-12-02):** every category / subcategory list comes from the API
(`core/catalog/category_api.dart`, `catalogProvider` for pickers; consumer `categoriesProvider` adds shop
counts). `CategoryCatalog` (static) is only mock data for tests. Shop flow: the shopkeeper picks ONE
category at registration (read-only afterwards, also in Edit shop); in "Add product" the category is
shown locked and only a REQUIRED subcategory of it is chosen (`findShopCategory` matches the shop's
category by id, else name; unmatched shops get the full category dropdown). Product POST sends
`category` = shop category id + `subcategory`. `GET /categories` needs a token: for a not-yet-registered
shopkeeper the Dio client falls back to any token on the device (backend should make it public).
