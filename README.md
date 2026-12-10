# 021 Trading App (Flutter)

A high-frequency simulated NSE stock trading application built in Flutter using **Clean Architecture**, **GetX** granular state management, and exact **Decimal** financial arithmetic.

## Quick Start

Ensure you have the Flutter SDK (`stable` channel, Dart `>=3.2.0`) installed. No external backend, code generation, or API keys are required.

```bash
flutter pub get && flutter run
```

## Supported Stocks
The app streams continuous simulated ticks for the 10 mandated NSE equities:
`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`

## Architecture & Engineering Highlights

### 1. Clean Architecture & Folder Structure
```text
lib/
├── core/          # Light/Dark/System themes, tabular typography, Decimal formatter, storage & notifications
├── domain/        # Immutable entities (StockTick, Watchlist, TradeOrder, Holding, PortfolioSummary) & contracts
├── data/          # Configurable MockMarketFeedDataSource, JSON DTOs & SharedPreferences repositories
└── presentation/  # Granular GetX controllers, Market, Watchlist, Buy/Sell Ticket, Holdings & Order Book UI
```

### 2. High-Frequency Performance (50–100+ Ticks/Sec)
- **Single Source of Truth:** `MockMarketFeedDataSource` exposes a single broadcast stream with round-robin paise-quantized ticks (`₹0.05` step size).
- **Isolated Row Rebuilds:** `MarketController` stores an individual `Rx<StockTick>` per symbol. Each `PriceFlashTile` and `_HoldingRowCard` wraps **only** its changing price/P&L text in a targeted `Obx()` and drives an isolated `AnimationController` for green/red tick flashes.
- **Stress Testing Built In:** Use the rate selector at the top of the **Market** screen (`1x Normal`, `3x Fast`, `10x Stress = 100 ticks/sec`) to verify zero frame drops while scrolling or reordering watchlists.

### 3. Exact Decimal Financial Math
- All prices, order values, weighted average buy costs, wallet balances, and unrealized P&L calculations use `package:decimal` (`Decimal`) rather than IEEE-754 `double` to prevent floating-point drift.
- `FontFeature.tabularFigures()` is applied across numerical styles to eliminate horizontal jitter during rapid price updates.

### 4. Persistence & Notifications
- Watchlists (including custom order), virtual wallet balance (`₹5,00,000.00` initial margin), holdings, and executed order history persist across app restarts via `SharedPreferences`.
- Executed market orders trigger a local notification and display a timestamped confirmation receipt.

## Running Tests

```bash
# Static analysis
flutter analyze

# Unit and Widget tests
flutter test

# Integration test (requires connected device/emulator)
flutter test integration_test/app_test.dart
```

## CI/CD & Signed Releases
The GitHub Actions workflow in `.github/workflows/ci_cd.yml` runs `flutter analyze` and `flutter test` on every push/PR, and builds signed release `.apk` and `.aab` artifacts on `main` when the following repository secrets are configured:
- `KEYSTORE_BASE64`
- `KEY_ALIAS`
- `KEY_PASSWORD`
- `STORE_PASSWORD`
