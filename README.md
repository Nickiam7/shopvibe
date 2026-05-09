# ShopVibe

A Rails 8 indie eCommerce storefront. Built for makers who want a clean, opinionated alternative to Shopify — no themes shop, no app marketplace bloat, just a fast catalog, real cart, and a Stripe checkout that doesn't fight you.

## Status

**In progress.** The foundation is laid — products, variants, cart, line items, orders, Stripe webhook intake, admin scaffolding, and the inventory reservation flow are wired up. The storefront UI, full Stripe checkout flow, abandoned-cart recovery, shipping rate integration, and customer email lifecycle are next.

## Stack

- **Ruby** 3.4.3
- **Rails** 8.0
- **PostgreSQL**
- **Hotwire** (Turbo + Stimulus) on Importmap
- **Bootstrap 5** for layout
- **Stripe** for payment processing (PaymentIntents)
- **Devise** for customer auth
- **money-rails** for currency handling
- **friendly_id** for product slugs
- **Active Storage** for product images
- **Solid Queue / Solid Cache / Solid Cable** (Rails 8 defaults)

## Domain models

- `User` — Devise customer with addresses and orders
- `Address` — shipping / billing address, tied to user
- `Product` — name, slug, status (draft/published/archived), base price
- `Variant` — SKU, inventory_on_hand + inventory_reserved, options jsonb
- `ProductImage` — Active Storage attachment, position
- `Cart` — guest or user-bound, session-tokenized, expires after 14 days
- `LineItem` — belongs to cart or order (xor), variant, quantity, frozen unit price
- `Order` — status enum (pending → paid → fulfilled → shipped → delivered → cancelled/refunded), totals in cents, Stripe `payment_intent_id`
- `WebhookEvent` — Stripe event idempotency log

## Services (`app/services/`)

- `Stripe::CheckoutService#call` — creates a PaymentIntent for an order, idempotency-keyed by `order_id` + lock_version
- `Stripe::WebhookProcessor` — handles `checkout.session.completed`, `payment_intent.succeeded`, `payment_intent.payment_failed`, `charge.refunded`. Uses `WebhookEvent` for idempotency.
- `Cart::AddItemService` — row-locks the variant, adds or merges into existing line item
- `Cart::CheckoutService` — converts cart → order, calls `Inventory::ReservationService#reserve!`
- `Inventory::ReservationService` — reserve / release / commit, all with `lock!` for concurrency
- `Order::FulfillmentService` — commits inventory, transitions order to `fulfilled`, sends `OrderMailer.confirmation`

## Background jobs

- `AbandonedCartReaperJob` — destroys carts past their `expires_at`
- `StripeWebhookJob` — async webhook processing via `Stripe::WebhookProcessor`

## Routes

- `/` — products index
- `/products/:slug` — product detail
- `/cart` — cart show / update
- `/checkout` — new / create payment intent
- `/orders` — customer order history
- `/admin` — dashboard, products + variants CRUD, orders index/show
- `POST /webhooks/stripe` — Stripe event intake

## Local development

```bash
bin/setup
bin/dev
```

Then visit `http://localhost:3000`. Stripe keys go in Rails credentials under `:stripe, :secret_key` and `:stripe, :webhook_secret`, or via `STRIPE_SECRET_KEY` env var.

## What's next

Pulled into a SprintVibe project for the next sprint:

- Real customer-facing checkout UI (currently just creates the intent + redirects)
- Address management UI for customers
- Stripe Checkout Session vs hosted page decision (currently raw PaymentIntent)
- Abandoned-cart email + recovery deeplink
- Real shipping rate calculation (currently flat $5)
- Tax via Stripe Tax (currently flat 7%)
- Admin auth (currently no auth on admin namespace — placeholder)
- Product image upload UI in admin
- Inventory adjustments + audit log
- Refund flow from admin orders page
