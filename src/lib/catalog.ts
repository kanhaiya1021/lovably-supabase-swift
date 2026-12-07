import { queryOptions } from "@tanstack/react-query";
import { supabase } from "@/integrations/supabase/client";

export type CatalogVariant = {
  id: string;
  name: string;
  price: number;
  compareAtPrice: number | null;
  available: number;
};

export type CatalogProduct = {
  id: string;
  name: string;
  description: string;
  image: string;
  categoryId: string | null;
  currency: string;
  variants: CatalogVariant[];
  /** Sample item shown while the real catalog is empty. Never synced or sold. */
  demo: boolean;
};

export type CatalogCategory = { id: string; name: string };

export type Catalog = { products: CatalogProduct[]; categories: CatalogCategory[] };

async function fetchCatalog(): Promise<Catalog> {
  const [{ data: cats, error: categoriesError }, { data: prods, error: productsError }] = await Promise.all([
    supabase.from("categories").select("id,name").eq("is_active", true).order("sort_order"),
    supabase
      .from("products")
      .select("id,name,description,images,category_id,currency,product_variants(id,name,price,compare_at_price,is_active,inventory(quantity_on_hand,quantity_reserved))")
      .eq("is_published", true)
      .order("created_at", { ascending: false }),
  ]);
  if (categoriesError) throw categoriesError;
  if (productsError) throw productsError;

  const products: CatalogProduct[] = (prods ?? [])
    .map((p) => ({
      id: p.id,
      name: p.name,
      description: p.description ?? "",
      image: p.images?.[0] ?? mug,
      categoryId: p.category_id,
      currency: p.currency,
      demo: false,
      variants: (p.product_variants ?? [])
        .filter((v) => v.is_active)
        .map((v) => {
          const inv = Array.isArray(v.inventory) ? v.inventory[0] : v.inventory;
          return {
            id: v.id, name: v.name, price: Number(v.price),
            compareAtPrice: v.compare_at_price == null ? null : Number(v.compare_at_price),
            available: inv ? Math.max(0, inv.quantity_on_hand - inv.quantity_reserved) : 0,
          };
        }),
    }))
    .filter((p) => p.variants.length > 0);

  return { products, categories: cats ?? [] };
}

export const catalogQuery = queryOptions({ queryKey: ["catalog"], queryFn: fetchCatalog, staleTime: 60_000 });

export function formatPrice(amount: number, currency = "INR") {
  return new Intl.NumberFormat("en-IN", { style: "currency", currency, maximumFractionDigits: 0 }).format(amount);
}
