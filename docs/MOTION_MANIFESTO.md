# Motion Manifesto: Principles of Fluidity

Movement is the second dimension of the Life Ledger UX. We don't just "show" data; we "let it arrive."

## 1. Timing & Pacing
- **Staggering**: Items in a list must never appear at once. Use a 50-100ms delay between items.
- **Duration**: Standard transitions are 400-600ms. Quick feedback animations are 200-300ms.
- **Curves**: Avoid `linear`. Prefer `Curves.easeOutQuad` for arrivals and `Curves.elasticOut` for confirmations.

## 2. Animation Types
- **Entrance**: `fadeIn` + `slideY(begin: 0.1, end: 0)`.
- **Feedback**: `scale(begin: 0.95, end: 1.0)` on tap down.
- **Status**: Subtle looping `shimmer` on high-value cards to indicate activity.

## 3. Implementation Rule
> [!IMPORTANT]
> Always wrap in a standard `Animate(child: ...)` widget to ensure the compiler resolves the extension correctly and the code remains "Update-Friendly".
