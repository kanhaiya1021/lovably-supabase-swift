import { describe, expect, it } from "vitest";
import { serverDeliveryFee } from "@/lib/cart-verify";

describe("server basket delivery fee", () => {
  it("reads the shipping fee returned by the live cart function", () => {
    expect(serverDeliveryFee({ shipping: 149 })).toBe(149);
  });
});