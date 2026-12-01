# Task roadmap

- [ ] Update and deploy coupon validation and totals in the external `create-order` Edge Function (blocked: its source is not in this project, and this environment blocks adding Edge Function files).
- [x] Make the existing product variant editor clearly labeled and easy to find.
- [x] Run coupon and basket unit tests (7 passed).
- [ ] Verify the applied coupon through checkout and the confirmed order (requires the updated Edge Function and an authenticated session).