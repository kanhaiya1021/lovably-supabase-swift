import { describe, expect, it } from "vitest";
import { orderQueueCounts, statusLabel } from "@/lib/admin";

describe("manual unpaid-order queue", () => {
  it("keeps unpaid orders separate from orders ready for fulfilment", () => {
    expect(orderQueueCounts([
      { status: "pending" },
      { status: "awaiting_payment" },
      { status: "paid" },
      { status: "processing" },
      { status: "shipped" },
      { status: "cancelled" },
    ])).toEqual({ awaitingPayment: 2, toFulfill: 2 });
  });

  it("labels new and unpaid orders clearly", () => {
    expect(statusLabel("pending")).toBe("New order");
    expect(statusLabel("awaiting_payment")).toBe("Awaiting payment");
  });
});