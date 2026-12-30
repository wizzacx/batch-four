# Batch/Four: from admin dashboard to everyday cooking companion

## Phase 1 — experience architecture (before code)
**Brief:** a capable thirteen-year-old should know what to do without understanding budget finance, stock verification, APIs, or pressure cooker terminology. No infantilizing voice; honest constraints; a welcoming identity. This is a real household tool, not a landing page. Preserve four individual two-week budgets, one physical store and receipt per week, pantry, live price authorization, and local data. Never report a guessed price as live.

**Key flows**
- Home = this week's food and one next action. Visually connect Budget → Shop → Cook with visible completion. Current person always visible. Calendar is context, not a separate workflow.
- Money = "How much can you spend for these two weeks?" default $50. Confirmation and remaining amount. Four people's status in the same list; never treat the switched local profile as private authentication.
- Shop = three explicit steps: 1 check what you have (optional adjustment), 2 find one store (save postal code without a separate mandatory workflow; owner email sign-in via disclosure only when needed; public estimates clearly distinguished), 3 shopping checklist and actual receipt. Can proceed with an unpriced list, but not pretend it's a verified store. Show eligible complete branches, partial coverage, date and source. No purchase or signup automations. Receipt blocked until independent budgets confirmed; no duplicate receipt; actual values preserved.
- Cook = guided mode, one task at a time, a big "Done, next step" action, Back/Next navigation, all steps expandable and independently reversible. Recipe method and storage guidance are always available. Teen safety: adult help with sharp knives, oven or pressure cooker if new; pressure release and raw poultry precautions retain existing detail. No timers pretending to know when food is cooked.
- More = advanced settings, pantry quantities and price feeds behind labeled disclosure. All pages remain directly accessible.
- First visit: no invented estimates; actual pantry and postal code can be set from Shop. No data reset or added account/payments.

**References (inspiration, not copying):**
- [Recipe Box](https://dribbble.com/shots/26000843-Recipe-Box-Planned-Meals-Shopping-Lists), clear connection between recipe planning and grocery list for younger cooks.
- [Asol meal planner](https://dribbble.com/shots/27809570-Mobile-App-Design-Meal-Planner-Recipe-App-Food-UI-UX), focus on the first completed plan rather than the interface's display of data.
- [Noisy List](https://dribbble.com/shots/26524960-Noisy-List), list-centered structure and straightforward collaborative tasks.
- [Awwwards mobile best practices](https://www.awwwards.com/mobile-excellence-guidelines.pdf), prioritize visible actions, mobile tap targets, legible type and performance.
- [Awwwards reliable experiences](https://pwa-book.awwwards.com/chapter-6), truthful offline/errors and visible status.
- [Awwwards UX/UI directory](https://www.awwwards.com/directory/ux-ui/), distinctive editorial art direction and interactions, not a claim of an award.

## Phase 2 — layout
Phone order:
    [brand]              [profile]
    THIS WEEK / dates
    [Full-bleed brand illustration: four places at one table]
    DINNER FOR FOUR / short text
    [Next action →]
    [01 Budget / 02 Shop / 03 Cook progress]
    This week's food    [day ribbon]
    (illustration)  Chicken + vegetables
    (illustration)  Lentil stew
    (illustration)  Beans
    [fixed bottom nav]
Desktop: slim masthead and rail; same content order, next-action story at left and food illustration right; meal rows and simple stage progress in a quiet split. No three metric cards. Sheet-style budget and purchase flows. Guided cooking takes over central reading column so each action is easy to find.

Visual signature: ink/cream, paprika and yolk, custom vector food illustrations, squared editorial composition with restrained rounding and offset printed-label details. Use a single strong action color with legible contrast. No stock photos, gradients, glossy glass cards or meaningless statistics.

## Phase 3 — surface and states
Implemented the distinctive tomato/yolk/ink identity and original SVG food art directly in the existing static app. Home, Budget, and Cook now tell a linear story; Shop presents only the selected stage. Household profiles remain plainly local, and the owner scanner authentication stays separate. No illustrative prices show in actual planning. Receipt and pantry state retain prior storage. All special offer detail, source disclosure, manual branch entry and actual receipts are still available. Contrast token calculations: body 13.59, muted text 6.60, primary white text 6.52, yellow feature copy 6.66, feature kicker 6.14, warning 7.90, disabled text 4.91, status 6.77 (ratio :1). These are targeted checks, not accessibility certification.

## Phase 4 — choreography
Fast, small native CSS transitions for button press, recipe art, route reveal, progress, and status; reduced-motion preference honored. Guided steps allow a user to skip forward/back, independently uncheck tasks, and resume where they stopped. No decorative animations delay an action.

## Functional critique before deployment
Simulated the entire local flow with a generic postal code, four $50 limits, pantry edit, unpriced grocery list, item check, receipt for $80, duplicate prevention, and eight cook steps; verified $20/share and $120 remaining group cap. Verified owner gating and absence of persisted live price lines with a mock response. Backend branch isolation/stock/promotion tests unchanged. A complete verified basket cannot be inferred from partial offers. Long names, zero results, no receipt, and completed states included. Rendered review after publication is a separate step. No claim of Awwwards recognition or actual usability research with teenagers.
