# Verification
Tested in an actual browser using a local static preview.
- Default four $50 budgets show $200 biweekly and $100 weekly target.
- Each local member submitted a budget independently; status updated 0 → 4.
- Example store A ($74.53) selected as cheapest whole basket of three illustrative locations.
- Attempted $201 receipt; rejected because it exceeded member budgets.
- Recorded $74.53 demo receipt; receipt locked to selected location and second receipt was unavailable.
- Week 2 reflected reduced allowance and pantry carryover; cooking checklist checkbox updated.
- Reload preserved receipt and budget submissions. No app-script errors observed in browser logs.
- Visual desktop dashboard reviewed; mobile-responsive styles included; device-specific test is still needed.
- Shared backend SQL and retailer-authorized feed integration are included but **not provisioned or end-to-end tested**.
- GitHub Pages deployment is not complete until authentication/repository creation and settings are verified.
