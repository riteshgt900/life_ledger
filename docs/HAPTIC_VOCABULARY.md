# Haptic Vocabulary: The Tactile Language

Life Ledger speaks to the hand. We use haptics to provide a physical "click" to digital actions.

## 1. Semantic Taps
- **Light Tap (`lightTap`)**: Navigation, toggle switches, opening panels. It should feel like a thin mechanical pencil click.
- **Medium Confirm (`mediumConfirm`)**: Saving a transaction, confirming a budget, successful entry. It should feel like a soft rubber button.
- **Heavy Delete (`heavyDelete`)**: Destructive actions, clearing data, error states. It should feel like a firm warning.

## 2. Result Feedback
- **Success**: A rapid double-tap sequence.
- **Error**: A heavy, dissonant pulse.

## 3. The Code Standard
```dart
// BAD
HapticFeedback.lightImpact();

// GOOD
HapticSystem.lightTap();
```
Using the `HapticSystem` utility ensures that we can refine the "feel" across the entire app from a single place.
