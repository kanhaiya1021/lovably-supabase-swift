CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role public.app_role)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT _user_id = (SELECT auth.uid())
    AND EXISTS (
      SELECT 1
      FROM public.user_roles
      WHERE user_id = _user_id
        AND role = _role
    )
$$;
REVOKE EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) TO authenticated, service_role;

CREATE INDEX IF NOT EXISTS idx_orders_coupon_id ON public.orders(coupon_id);

DROP POLICY IF EXISTS profiles_select_own_or_admin ON public.profiles;
CREATE POLICY profiles_select_own_or_admin ON public.profiles
FOR SELECT TO authenticated
USING (id = (SELECT auth.uid()) OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
DROP POLICY IF EXISTS profiles_update_own ON public.profiles;
CREATE POLICY profiles_update_own ON public.profiles
FOR UPDATE TO authenticated
USING (id = (SELECT auth.uid()))
WITH CHECK (id = (SELECT auth.uid()));

DROP POLICY IF EXISTS roles_select_own_or_admin ON public.user_roles;
CREATE POLICY roles_select_own_or_admin ON public.user_roles
FOR SELECT TO authenticated
USING (user_id = (SELECT auth.uid()) OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
DROP POLICY IF EXISTS roles_insert_admin ON public.user_roles;
CREATE POLICY roles_insert_admin ON public.user_roles
FOR INSERT TO authenticated
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
DROP POLICY IF EXISTS roles_delete_admin ON public.user_roles;
CREATE POLICY roles_delete_admin ON public.user_roles
FOR DELETE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS categories_public_read_active ON public.categories;
DROP POLICY IF EXISTS categories_admin_all ON public.categories;
CREATE POLICY categories_public_read_active ON public.categories
FOR SELECT TO anon
USING (is_active);
CREATE POLICY categories_authenticated_read_active_or_admin ON public.categories
FOR SELECT TO authenticated
USING (is_active OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY categories_admin_insert ON public.categories
FOR INSERT TO authenticated
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY categories_admin_update ON public.categories
FOR UPDATE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY categories_admin_delete ON public.categories
FOR DELETE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS products_public_read_published ON public.products;
DROP POLICY IF EXISTS products_admin_all ON public.products;
CREATE POLICY products_public_read_published ON public.products
FOR SELECT TO anon
USING (is_published AND (category_id IS NULL OR EXISTS (
  SELECT 1 FROM public.categories c WHERE c.id = category_id AND c.is_active
)));
CREATE POLICY products_authenticated_read_published_or_admin ON public.products
FOR SELECT TO authenticated
USING (
  (is_published AND (category_id IS NULL OR EXISTS (
    SELECT 1 FROM public.categories c WHERE c.id = category_id AND c.is_active
  )))
  OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role))
);
CREATE POLICY products_admin_insert ON public.products
FOR INSERT TO authenticated
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY products_admin_update ON public.products
FOR UPDATE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY products_admin_delete ON public.products
FOR DELETE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS variants_public_read ON public.product_variants;
DROP POLICY IF EXISTS variants_admin_all ON public.product_variants;
CREATE POLICY variants_public_read_published ON public.product_variants
FOR SELECT TO anon
USING (
  is_active AND EXISTS (
    SELECT 1 FROM public.products p
    WHERE p.id = product_id AND p.is_published
      AND (p.category_id IS NULL OR EXISTS (
        SELECT 1 FROM public.categories c WHERE c.id = p.category_id AND c.is_active
      ))
  )
);
CREATE POLICY variants_authenticated_read_published_or_admin ON public.product_variants
FOR SELECT TO authenticated
USING (
  (is_active AND EXISTS (
    SELECT 1 FROM public.products p
    WHERE p.id = product_id AND p.is_published
      AND (p.category_id IS NULL OR EXISTS (
        SELECT 1 FROM public.categories c WHERE c.id = p.category_id AND c.is_active
      ))
  ))
  OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role))
);
CREATE POLICY variants_admin_insert ON public.product_variants
FOR INSERT TO authenticated
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY variants_admin_update ON public.product_variants
FOR UPDATE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY variants_admin_delete ON public.product_variants
FOR DELETE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS inventory_public_read ON public.inventory;
DROP POLICY IF EXISTS inventory_admin_all ON public.inventory;
CREATE POLICY inventory_public_read_published ON public.inventory
FOR SELECT TO anon
USING (
  EXISTS (
    SELECT 1
    FROM public.product_variants v
    JOIN public.products p ON p.id = v.product_id
    WHERE v.id = variant_id AND v.is_active AND p.is_published
      AND (p.category_id IS NULL OR EXISTS (
        SELECT 1 FROM public.categories c WHERE c.id = p.category_id AND c.is_active
      ))
  )
);
CREATE POLICY inventory_authenticated_read_published_or_admin ON public.inventory
FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1
    FROM public.product_variants v
    JOIN public.products p ON p.id = v.product_id
    WHERE v.id = variant_id AND v.is_active AND p.is_published
      AND (p.category_id IS NULL OR EXISTS (
        SELECT 1 FROM public.categories c WHERE c.id = p.category_id AND c.is_active
      ))
  )
  OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role))
);
CREATE POLICY inventory_admin_insert ON public.inventory
FOR INSERT TO authenticated
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY inventory_admin_update ON public.inventory
FOR UPDATE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
CREATE POLICY inventory_admin_delete ON public.inventory
FOR DELETE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS carts_select_own ON public.carts;
CREATE POLICY carts_select_own ON public.carts
FOR SELECT TO authenticated USING (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS carts_insert_own ON public.carts;
CREATE POLICY carts_insert_own ON public.carts
FOR INSERT TO authenticated WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS carts_delete_own ON public.carts;
CREATE POLICY carts_delete_own ON public.carts
FOR DELETE TO authenticated USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS cart_items_select_own ON public.cart_items;
CREATE POLICY cart_items_select_own ON public.cart_items
FOR SELECT TO authenticated USING (EXISTS (
  SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())
));
DROP POLICY IF EXISTS cart_items_insert_own ON public.cart_items;
CREATE POLICY cart_items_insert_own ON public.cart_items
FOR INSERT TO authenticated WITH CHECK (
  EXISTS (SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid()))
  AND EXISTS (SELECT 1 FROM public.product_variants v WHERE v.id = variant_id)
);
DROP POLICY IF EXISTS cart_items_update_own ON public.cart_items;
CREATE POLICY cart_items_update_own ON public.cart_items
FOR UPDATE TO authenticated
USING (EXISTS (SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())))
WITH CHECK (EXISTS (SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())));
DROP POLICY IF EXISTS cart_items_delete_own ON public.cart_items;
CREATE POLICY cart_items_delete_own ON public.cart_items
FOR DELETE TO authenticated USING (EXISTS (
  SELECT 1 FROM public.carts c WHERE c.id = cart_id AND c.user_id = (SELECT auth.uid())
));

DROP POLICY IF EXISTS addresses_select_own ON public.addresses;
CREATE POLICY addresses_select_own ON public.addresses
FOR SELECT TO authenticated USING (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS addresses_insert_own ON public.addresses;
CREATE POLICY addresses_insert_own ON public.addresses
FOR INSERT TO authenticated WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS addresses_update_own ON public.addresses;
CREATE POLICY addresses_update_own ON public.addresses
FOR UPDATE TO authenticated USING (user_id = (SELECT auth.uid()))
WITH CHECK (user_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS addresses_delete_own ON public.addresses;
CREATE POLICY addresses_delete_own ON public.addresses
FOR DELETE TO authenticated USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS coupons_admin_all ON public.coupons;
CREATE POLICY coupons_admin_all ON public.coupons
FOR ALL TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS orders_select_own_or_admin ON public.orders;
CREATE POLICY orders_select_own_or_admin ON public.orders
FOR SELECT TO authenticated
USING (user_id = (SELECT auth.uid()) OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));
DROP POLICY IF EXISTS orders_update_admin ON public.orders;
CREATE POLICY orders_update_admin ON public.orders
FOR UPDATE TO authenticated
USING ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
WITH CHECK ((SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)));

DROP POLICY IF EXISTS order_items_select_own_or_admin ON public.order_items;
CREATE POLICY order_items_select_own_or_admin ON public.order_items
FOR SELECT TO authenticated USING (EXISTS (
  SELECT 1 FROM public.orders o
  WHERE o.id = order_id
    AND (o.user_id = (SELECT auth.uid()) OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
));
DROP POLICY IF EXISTS payments_select_own_or_admin ON public.payments;
CREATE POLICY payments_select_own_or_admin ON public.payments
FOR SELECT TO authenticated USING (EXISTS (
  SELECT 1 FROM public.orders o
  WHERE o.id = order_id
    AND (o.user_id = (SELECT auth.uid()) OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
));
DROP POLICY IF EXISTS order_status_events_select ON public.order_status_events;
CREATE POLICY order_status_events_select ON public.order_status_events
FOR SELECT TO authenticated USING (EXISTS (
  SELECT 1 FROM public.orders o
  WHERE o.id = order_id
    AND (o.user_id = (SELECT auth.uid()) OR (SELECT public.has_role((SELECT auth.uid()), 'admin'::public.app_role)))
));