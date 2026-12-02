# Task roadmap

- [ ] Make the storefront production-ready without payments; audit customer, admin, order, and release flows.
- [ ] Keep checkout accepting unpaid orders for admin-managed payment and shipping; verify order status and stock handling.
- [ ] Obtain the current external `create-order` Edge Function source from the user, then update and deploy coupon-safe order totals.
- [x] Make the existing product variant editor clearly labeled and easy to find.
- [x] Run coupon and basket unit tests (7 passed).
- [ ] Verify the applied coupon through checkout and the confirmed order (requires the updated Edge Function and an authenticated session).