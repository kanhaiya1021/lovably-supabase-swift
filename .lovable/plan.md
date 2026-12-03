# Payment ke bina production readiness

## Nateeja

Online payment abhi add nahi hoga. Customer order unpaid state mein place kar sakega; admin payment aur shipping manually handle karega. Existing live product/order records ko bina approval badla ya delete nahi kiya jayega.

## Kaam

1. **Store ko bharosemand banana**
   - Live catalog ki asli error/empty state dikhana; database na chale to demo products ko real samajhkar na dikhana.
   - Nakli 4.4-star aur 24-review numbers hatana; asli reviews na hon to rating na dikhana.
   - Private account, checkout aur order pages ke page titles aur search-engine visibility sahi karna.

2. **Unpaid order aur coupon flow**
   - Naye orders ko unpaid hi rakhna; admin ke verify kiye bina unhein paid na dikhana.
   - Inventory hold aur order status ko manual payment/shipping ke saath milana; customer receipt aur admin order detail dono saaf rakhna.
   - Aapke `create-order` function source milne par coupon ki expiry, start date, minimum order, usage cap aur discount ko final order ke waqt server par validate karna.
   - Function source/deployment ke bina live coupon-order flow ko complete ya verified nahi kahunga.

3. **Account, admin aur Supabase safety**
   - Customer sirf apne addresses/orders dekhe; customer details aur store edits sirf admin ko milen—existing access ko badle bina verify karna.
   - Database linter ke role-check aur admin-only function warnings ko function ke andar ke checks dekhkar handle karna; security bypass karke warning chupana nahi.
   - Safe performance findings ko same access rules ke saath sudharna.

4. **Jaanch aur release taiyari**
   - Maujooda unit tests chalana, relevant tests badhana, storefront/admin ko phone aur desktop par check karna, aur Supabase linter dobara chalana.
   - Production database mein sirf test ke liye order place nahi karna; isliye real order ka end-to-end test bina alag test setup ke nahi hoga.
   - App publish nahi karna; changes ko review ke liye taiyar rakhna.

## Aapko manually kya karna hoga

- Supabase Dashboard se `create-order` Edge Function ka poora `index.ts` yahan upload karna. Uske bina secure coupon-enabled order creation rukega.
- Supabase Auth settings mein leaked-password protection on karna; external project ki yeh setting yahan se badli nahi ja sakti.

## Technical details

- Backend wahi external Supabase project rahega; client ke bheje prices/totals par bharosa nahi hoga.
- Linter ne `admin_customers()` aur `has_role()` jaise `SECURITY DEFINER` functions par warnings dikhayi hain. Inmein se admin customer function khud admin role check karta hai; kisi ko bhi blanket access dene ya required grants hatane ke bajay har function ka caller aur RLS path verify hoga.
- Order function project files mein maujood nahi hai. Uske source ke baad hi uska order lifecycle, stock reservation aur coupon claim behavior validate kiya ja sakta hai.