# Wedding Planner

[Open the live Wedding Planner](https://layaldev.github.io/WeddingPlanner/)

CSCI410 Project 1. Wedding Planner is a Flutter app for planning a Lebanese wedding. The app keeps the plan in memory while it is open. Catalog prices are approximate USD planning amounts, and venue capacities are hypothetical.

Authors: Hussein Hraibi and Layal Abdul Khalek

## Pages
1. **Home** – welcome, wedding reception photo, and *Start Planning*
2. **Wedding Details** – names, date, guest count, and available budget in USD
3. **Budget Planner** – 12 expense categories start unchecked. Choosing a package adds its cost and unchecking it removes that cost. Venue options show estimated seated limits. Social media invitations are assumed to be free.
4. **Wedding Summary** – budget result panel, compact service breakdown, venue capacity warning, and edit and reset actions

Budget Planner and Wedding Summary share the same estimator. Package and inclusion changes update the line subtotals and budget balance. Summary also shows how many guests the selected packages and example venue can accommodate within budget, plus up to three savings alternatives when the plan is over budget.

Home photograph by Jonathan Borba, bundled as a local asset. [Photo on Pexels](https://www.pexels.com/photo/elegant-indoor-wedding-reception-table-setting-28994225/) · [Pexels License](https://www.pexels.com/license/)

## Seated venue estimates

These are representative planning limits for generic Lebanese venues. Confirm seating for your table layout, dance floor, and service areas with the venue. The app disables venues that are too small and excludes a saved venue if a higher guest count makes it unsuitable.

| Venue type | App limit | Lebanese venue references |
|---|---:|---|
| Wedding hall | 300 guests | La Magnanerie lists 300 seated guests indoors. [La Magnanerie](https://lamagnanerie-beirut.com/the-venue.html) |
| Outdoor garden | 400 guests | Pleine Nature lists up to 400 guests in its wedding garden. Bzommar Palace lists 350 seated in its garden. [Pleine Nature agreement](https://pleinenature.info/wedding-offer-2024.pdf) · [Bzommar Palace](https://www.bzommar.com/en/garden.html) |
| Beach resort | 500 guests | Kempinski Summerland lists up to 500 guests for beachfront lawn weddings. Janna Beach Resort lists up to 700 at its Island venue and offers seated dinner. [Kempinski Summerland](https://www.kempinski.com/en/kempinski-summerland-hotel-resort/weddings) · [Janna Beach Resort](https://wedding.jannaresorts.com/wedding/) |
| Hotel ballroom | 600 guests | A large-ballroom planning estimate. Four Seasons Beirut lists 500 for banquet rounds, and the Nuit Blanche ballroom lists 600 seated. [Four Seasons Beirut](https://www.fourseasons.com/beirut/meetings-and-events/function-rooms/first-floor/the_grand_ballroom/) · [Nuit Blanche brochure](https://nuitblanchevenue.com/catalog.pdf) |

## Pricing references

The catalog uses rounded USD planning amounts informed by publicly available Lebanese prices reviewed in November 2026. Venue options represent rental only. Catering and drinks are priced separately. The references below are benchmarks for the generic packages.

| Category | Benchmarks and assumptions |
|---|---|
| Venue, catering and drinks | Solis lists venue hire at $6,000–$8,500, wedding menus at $50 and $70 per person, and several drinks packages. Gourmet Saad starts wedding catering at $25 per person. Liza Beirut lists soft drinks at $8 and an open local bar at $20 per person. Other venue types use planning allowances. [Solis](https://solislb.com/venue), [Gourmet Saad](https://gourmetsaad.com/catering-prices-lebanon/), [Liza Beirut](https://lizabeirut.com/wp-content/uploads/2024/01/Liza-Beirut-Brochure-2024.pdf) |
| Cake and decorations | The Caesar lists custom cake from $1.50 per slice. The planner budgets more for wedding finishes and tiered construction. Decoration rates use Exotica's arrangement prices as context, with a separate setup allowance. [The Caesar](https://thecaesar.online/), [Exotica](https://exotica.com/collections/flower-arrangements) |
| Photography and entertainment | George Lteif lists photo and video coverage at $1,500–$2,200, including drone coverage in the top package. Photos-only coverage is an allowance. DJ Touma lists DJ-only rates of $800–$2,500 and larger productions starting at $3,500. Live-band rates are allowances. [George Lteif](https://www.georgelteif.com/packages.html), [DJ Touma](https://djtouma.com/) |
| Zaffe | Allowances reflect performer estimates of $480–$800 for a classic troupe and $960–$1,600 for a premium troupe. [Learn Dabke](https://learndabke.co/zaffe-price-lebanon-cost-guide/) |
| Dress and suit | The Four Vows publishes rental prices and estimates for gowns bought off the rack or made to order. O,Zero lists ready-made tuxedos at $250–$390 and Syllogos lists a bespoke suit at $900. Suit rental is an allowance. [The Four Vows](https://thefourvows.com/wedding-dress-cost-lebanon/), [O,Zero](https://www.ozerocenter.com/collections/tuxedo), [Syllogos](https://mandolin-ladybug-n984.squarespace.com/bespoke) |
| Favors | Per-guest allowances reflect small chocolates or personalized keepsakes. Actual costs depend on packaging, personalization, and quantity. [The Caesar](https://thecaesar.online/), [Savon Du Liban](https://savonduliban.com/pages/wedding-custom-soap-favors-lebanon) |
| Bridal hair and makeup | Joe Jemmo lists bridal makeup at $200. La Maison Tess lists bridal makeup at $500 and bridal hair at $250. The $1,100 on-site tier is a planning allowance for travel and on-location service. [Joe Jemmo](https://joejemmo.setmore.com/), [La Maison Tess](https://lamaisontess.com/), [Leila Obeid](https://www.leilaobeid.com/wp-content/uploads/2022/01/Makeup.pdf) |

## Run locally

```powershell
flutter pub get
flutter run -d chrome
```

To test on a phone, connect it to the same network as your computer. Run the web server and open `http://<computer-IPv4-address>:8080/` on the phone.

```powershell
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
```

## Check and build for the web

All 21 tests passed. The suite covers all 12 expense lines, budget and guest limits, savings, venue eligibility, navigation, and reset.

```powershell
flutter analyze
flutter test
flutter build web --release --base-href "/WeddingPlanner/" --no-web-resources-cdn
```

The release build is written to `build/web/`. Open `build/web/index.html` in an editor and check that its base path is `/WeddingPlanner/`. To preview this release in a browser, serve the build directory at that URL path on a local HTTP server.

GitHub Pages publishes the compiled files in `docs/` on `main`. For future releases, build with the `/WeddingPlanner/` base path, update `docs/` with the generated files, and review the changes before merging. Keep course materials, private references, and unrelated generated files out of staging.
