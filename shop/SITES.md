# Sites

One tab per site in T3 preview browser (reusing loses state); fetch JSON via `preview_evaluate` with `fetch(..., {credentials: 'include'})`.

## Myntra

Best source: only site with per-size garment measurements + fit/length/thickness polls.

- **Search.** `/gateway/v2/search/<slug>?rows=50&o=<offset>&sort=popularity` (e.g. `men-sweatshirts`; price `&rf=Price%3A0.0_1000.0_0.0%20TO%201000.0`). `rows=1` exposes `filters` (color, size, neck, fit IDs). Item fields: `productId`, `brand`, `productName`, `price`, `mrp`, `rating`, `ratingCount`, `primaryColour`, `sizes`, `inventoryInfo`.
- **Details.** `node scripts/myntra.mjs <id>...` (no browser): `sizes[]` (`inStock`, `left`, `garment` inches), `polls`, 12 most helpful `reviews` (lean positive; weight polls higher).
- **Delivery (browser session required; plain requests 401).** Define once in a Myntra tab:

```js
window.deliversTo = async (id, size, pincode) => {
  const style = (await (await fetch(`/gateway/v2/product/${id}`, { credentials: "include" })).json()).style;
  const sku = style.sizes.find((s) => s.label === size);
  const seller = sku?.sizeSellerData?.[0];
  if (!sku?.available || !seller) return { id, inStock: false };
  const response = await fetch("/gateway/v3/serviceability/check", {
    method: "POST",
    credentials: "include",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({
      pincode, clientId: "2297", paymentMode: "ALL", serviceTypes: ["FORWARD"], shippingMethod: "ALL",
      clientReferenceId: `guest_${Date.now()}`,
      items: [{
        itemReferenceId: String(seller.sellerPartnerId), skuId: String(sku.skuId), procurementTimeInDays: 0,
        availableInWarehouses: seller.warehouses, itemValue: seller.discountedPrice, codValue: seller.discountedPrice,
        isHazmat: false, isLarge: false, isJewellery: false, isFragile: false, codEnabled: true, tryAndBuyEnabled: false,
        isExchangeable: true, isReturnable: true, openBoxPickupEnabled: true, measurementModeEnabled: false,
        sampleModeEnabled: false, articleType: style.analytics.articleType, articleGender: style.analytics.gender,
      }],
    }),
  });
  const entry = (await response.json()).itemServiceabilityEntries?.[0];
  return { id, inStock: true, delivers: Boolean(entry?.serviceable) };
};
```

## Nykaa Fashion

Browser only; thin reviews (1 to 11 ratings, few written).
- **Search.** `/rest/appapi/V2/categories/products?searchTerm=<term>&PageSize=40&currentPage=1&sort=popularity&filter_format=v2&apiVersion=5`; append `filters` as `&<key>=<id>,<id>` (`instock_size_nykaa_filter`, `fit_filter`, `color_filter`, `neckline_type_filter`, `price_filter=0-1000`). Keep `PageSize=40` (large combined queries fail).
- **Product.** `/rest/appapi/V3/products/id/<id>` -> `response.product` (`sizeOptions.options`, `pdp_sections`, `review_rating_json`, `productMedia`, `delivery_details`). Charts often images; S runs tight (35.5 to 38" chest).

## Meesho

Product pages block automated browsers (no size chart, stock, or delivery check; charts/stock photos unreliable). Use only if asked or for cheap high-review items; have user verify size/pincode at checkout.

## Bewakoof

Mostly oversized/drop-shoulder (few pass fit); get filter/pagination URL from page network requests.

## Cahoot

Pricier (sweaters ~₹1,299+, hoodies ~₹1,499+); check when budget fits.

## Flipkart and Amazon

Mostly unknown brands, no garment charts, low/pooled reviews. Keep only with thousands of reviews or a real chart.
