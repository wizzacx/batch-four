# Batch/Four — meal prep for four

A static, responsive Canadian meal-prep app built for GitHub Pages. Default CAD $50 per person per 14-day cycle, $200 household projection, $100 weekly target. Each person submits individually. Equal receipt allocation, exact cent rounding, no overspending against individual limits and one recorded receipt per prep week. Change the cycle anchor in settings. Recipes produce **28 main portions**, 12 two-egg add-ons, and three loaves. This is not a complete full-day diet.

## Run

Open index.html, or use `python3 -m http.server 8000` and browse to port 8000. The default mode is an explicitly labelled **local demo**, storing data in the current browser only. Profile switching is not authentication. There are no live grocery prices in the demo.

## Deploy static front end to GitHub Pages

1. Create a **new** repository named e.g. batch-four (do not reuse another project repo).
2. Add the contents of this folder to the root of its main branch. Keep .nojekyll.
3. In repository Settings → Pages, select Deploy from a branch → main → / (root). Save. Wait for the Pages deployment to succeed.
4. For a public repository the app URL is usually https://YOUR-ACCOUNT.github.io/batch-four/. The GitHub Pages frontend is public, but production household data must be protected by the backend. Do not commit actual member emails, budget data, credentials or export files.
5. GitHub Pages cannot host a private database or enforce four logins on a typical personal account. Configure shared mode before entering real household data if private cross-device use is required.

Official docs: https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site

## Four approved users and shared budgets

Use a new Supabase project. No private info or third-party secrets are part of this repository.

1. Run schema.sql in the Supabase SQL editor. Disable new-user signups in Auth settings.
2. Create the four Auth accounts manually in the Dashboard, using an agreed secure password setup method; supply each person with their own credentials privately. Do not publish or store passwords in the source.
3. Insert the four user UUIDs and display names into public.members using the commented example. The database restricts slots to 1–4 and rejects other accounts. All four may read the household budget and receipt ledger; only the signed-in member can submit or revise their own budget. Receipt creation uses a transactional function with a unique prep-week key and checks every budget.
4. Set supabaseUrl and supabasePublishableKey in config.js. Use only the publishable/anon key, never a service-role or secret key. Keep signup disabled. The frontend uses Supabase JS for sign-in.
5. Verify that an unapproved or anonymous account cannot read any household tables and cannot submit budgets. Test 4 accounts on separate devices, including attempts to record the same week's receipt twice. Shared mode and database policies require a provisioned project; no production account or sync is supplied by demo mode.

## Grocery feed integration

**Owner-only live PriceGoose scanner ($0):** In Shop, sign in using the approved owner's email link and scan the saved Canadian postal code. The private Supabase Edge Function uses the personal PriceGoose account via a server-side secret, not a public key embedded in GitHub. It searches a bounded set of ingredient products, checks their exact barcodes at nearby stores on demand, and keeps individual live results only in memory. The provider's personal-use limits apply and the scan is available only to the owner; other users can use the public comparison and budget workflow. Products with missing stock, ambiguous pack sizes, conditional offers or no physical branch are not treated as a verified basket. No retailer checkout is automated. The app saves the actual purchase and user-entered quantities separately from price estimates, even after a quote expires. See https://pricegoose.ca/support/use-the-api/ and https://pricegoose.ca/terms/.

During enrollment, the meal planner continues to use browser-local demo budgets. Private scanner authentication does not activate household sync or enroll other members. Those features require all four approved users. The public config contains only a Supabase publishable key; never add the PriceGoose API key, service role credentials or member emails to the GitHub repo.


**No-signup public comparison:** Shop → enter and save a Canadian postal code → Scan public prices. Calls the documented GroceryPulse.ca shopper plan API directly (no key/account), sending only the FSA (first three characters) and quantities that remain after pantry deduction. Calls are user-initiated; observations stay in memory. The feed returns dated city/chain medians up to eight days old, not exact branch prices or stock. Any missing, differently matched, or assumed quantities remain visible; estimates are separate from branch baskets and cannot be recorded as a verified checkout. Links let shoppers check actual product packs and stock at their selected branch. Costco warehouse, local flyers, Walmart and Superstore verification links are also provided; Costco and online marketplaces are not covered by the feed. See https://grocerypulse.ca/agents and https://grocerypulse.ca/terms. No signup or paid data service is required.


The one-location optimizer is working for full package sizes and prices, with expired/unavailable/missing lines excluding a store. It ranks only complete baskets; does not use unverified individual flyer deals to force an incomplete basket. Enter a Canadian postal code. Grocery prices vary by exact branch, dates, pack sizes and inventory.

- **Manual:** Settings → Grocery price data permits per-location prices and validity dates, or import a JSON file. Download the sample JSON format for the required ingredient IDs. Use the exact store address. Examples are fake, not current prices.
- **Automated:** In config.js set groceryFeedUrl to an authorized HTTPS service returning JSON in the same format. The Scan stores button sends postal_code, date and items (comma-separated ingredient keys). The service must support CORS, return an array of store locations with source URL, price in integer CAD cents, package size in the units in the app, available boolean and ISO validity dates. Secrets and retailer credentials belong on a separate server, not GitHub Pages. Errors retain previously entered values; incomplete baskets are not chosen.
- Flipp offers a partner FlyerKit API requiring an access token (https://api.flipp.com/flyerkit/v3.0/documentation). Flyer-only prices alone cannot guarantee entire-cart availability. No unsupported retailer scraping, fabricated live inventory, or API credentials are bundled. Actual live automatic scanning needs authorized provider access and location coverage. The app does not purchase anything.

## Cooking

A week includes chicken, lentils, canned beans, vegetables, eggs and scratch sandwich bread. Recipes use standard oven/stovetop and an 8 L pressure cooker, with a half-fill warning for legumes. Check manufacturer's manual for your specific model. The default pantry assumes oil, salt and seasoning already on hand; update before shopping. Pack-size overflow is carried into pantry after recording a confirmed receipt. Check actual stock before each prep.

Follow Health Canada: chill promptly, refrigerate leftovers only 2–3 days, freeze later-week meals, reheat to 74°C. https://www.canada.ca/en/health-canada/services/general-food-safety-tips/food-safety-tips-leftovers.html

## Privacy

Local data remains in browser storage; export only if wanted, and keep the file private. The public web shell does not expose real data by itself. The deployed authenticated backend and pricing provider are separately configured.

