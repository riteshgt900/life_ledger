# Development Guide

This guide outlines the standards and best practices for developing in the Life Ledger codebase.

## 1. Coding Style & Conventions

- **Null Safety**: Always use exhaustive null checks. Avoid `!` unless absolutely certain.
- **Asynchronous Code**: Always use `async/await` over `.then()`.
- **State Mutation**: Never mutate `AppState` lists directly. Create copies (`List.from`), modify, and re-assign.
- **Naming**:
    - **Classes**: `UpperCamelCase`.
    - **Variables/Functions**: `lowerCamelCase`.
    - **Files**: `snake_case`.
    - **Private members**: Start with an underscore `_`.

## 2. Component Creation Checklist

When creating a new UI component:
- [ ] Place in `lib/presentation/widgets` or a feature-specific `widgets` folder.
- [ ] Use `SpacingTokens` for all margins and padding.
- [ ] Use `AnalysisColors` for all color definitions.
- [ ] Ensure the component is `const` wherever possible.
- [ ] Use `HapticSystem` for all interactive tactile feedback.
- [ ] For animations, use explicit `Animate(child: ...)` wrappers to avoid name collisions with component parameters.

## 3. Adding a New Feature Domain

Follow these steps to ensure consistency across the monolithic architecture:
1. **Entity**: Define the class in `lib/domain/entities/entities.dart` or a new file if complex.
2. **Schema**: Add `CREATE TABLE` to `AppDatabase._onCreate`.
3. **Migration**: Add `onUpgrade` logic in `AppDatabase` for existing users.
4. **Resiliency**: Add any new columns to `AppDatabase._verifyAllTableSchemas` map to ensure auto-fix on startup.
5. **CRUD**: Add methods to `AppDatabase` for that table.
6. **State**: Add a cache list and `_load...`, `add...`, `delete...` methods to `AppState`.
7. **Init**: Call your new `_load` method in `AppState.initialize()` wrapped in a `try-catch` block.
8. **Backup**: Add your new table to `AppDatabase.exportToJson` and `importFromJson`.
9. **Documentation**: Update [FEATURES.md](./FEATURES.md), [ARCHITECTURE.md](./ARCHITECTURE.md), and [COMPONENTS.md](./COMPONENTS.md) as applicable.

### 3.1 Database Protocol

To ensure the app remains "Update-Friendly":
- **Never** perform destructive schema changes (dropping columns/tables).
- **Always** add new columns to `_verifyAllTableSchemas` in `AppDatabase`. This acts as a safety net for users skipping multiple versions.
- **Idempotency**: All migration scripts in `onUpgrade` must be idempotent (use `IF NOT EXISTS` or check for column existence before adding).

## 4. State Management Rules

- **Local State (`setState`)**: Use for UI-only state (e.g., text controller values, modal visibility).
- **Global State (`AppState`)**: Use for any data that needs to persist or be shared across hub screens.
- **Selectors**: Use `Selector<AppState, T>` instead of `Consumer<AppState>` to prevent unnecessary rebuilds of large screens.

## 5. Error Handling Patterns

- **Persistence Layer**: `AppDatabase` methods should generally throw exceptions up to the state layer.
- **State Layer**: Catch exceptions and use `AppToast.show(context, message, type: 'error')`.
- **UI Layer**: Show user-friendly empty states or error widgets if a load fails.

## 6. PR & Commit Rules

- **Commit Messages**: Use semantic prefixes (e.g., `feat:`, `fix:`, `docs:`, `refactor:`).
- **Hard Rules (NEVER DO THIS)**:
    - Never call `AppDatabase` directly from a Screen (always go through `AppState`).
    - Never hardcode color hexes (use `AnalysisColors`).
    - Never perform heavy data processing in a `build()` method.
    - Never skip migration logic when modifying the schema.

## 7. Performance & Accessibility

- **Lists**: Always use `ListView.builder` for infinite or long lists.
- **Images**: Use `ClipRRect` for consistent rounded corners on media.
- **Semantics**: Wrap custom buttons in `Semantics` tags for screen reader support.

## 8. Documentation Maintenance

> [!IMPORTANT]
> **Documentation First**: Whenever a new feature is added or existing logic is updated, the corresponding markdown files in `/docs` **must** be updated in the same task.
> - **New Feature**: Add to `FEATURES.md`, `ARCHITECTURE.md` (if structural), and `COMPONENTS.md` (if UI).
> - **Change**: Update `CHANGELOG.md` and `AI_SUCCESS_LOG.md`.
> - **Bug Fix**: Log the resolution in `AI_ERROR_LOG.md` if it correlates with a previous entry.
