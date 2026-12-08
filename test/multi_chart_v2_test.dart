import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:invest_agent/model/asset_config.dart';
import 'package:invest_agent/model/chart_style.dart';
import 'package:invest_agent/model/indicator_schema.dart';
import 'package:invest_agent/model/period_type.dart';
import 'package:invest_agent/model/portfolio_schema.dart';
import 'package:invest_agent/model/results/asset_allocation.dart';
import 'package:invest_agent/model/results/indicator/price_result.dart';
import 'package:invest_agent/model/results/strategies/strategy_schema.dart';
import 'package:invest_agent/providers/portfolio_provider.dart';
import 'package:invest_agent/themes/app_themes.dart';
import 'package:invest_agent/widgets/charts/controllers/time_controller.dart';
import 'package:invest_agent/widgets/charts/multi_chart.dart';
import 'package:invest_agent/widgets/charts/multi_chart_v2.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

class _TestStrategy extends Strategy {
  final List<AssetAllocation> allocations;

  _TestStrategy(this.allocations)
    : super(id: 1, name: 'Test Strategy', drawingType: StrategyType.asset);

  @override
  List<AssetAllocation> getAssetAllocations() => allocations;

  @override
  Strategy copyWith({int? newId, String? newName, StrategyType? newType}) =>
      this;

  @override
  Strategy fillAssets(List<AssetConfig> assets) => this;

  @override
  Map<String, dynamic> toMap() => {'name': name, 'drawingType': 'asset'};
}

List<IndexPriceItem> _buildSamplePrices({
  required int assetId,
  required DateTime startDate,
  required int days,
}) {
  return List.generate(days, (i) {
    final dt = startDate.add(Duration(days: i));
    final base = 100.0 + i * 0.1;
    return IndexPriceItem(
      id: i + 1,
      assetId: assetId,
      dateTime: dt,
      openPrice: base,
      highPrice: base + 2.0,
      lowPrice: base - 2.0,
      closePrice: base + 1.0,
      volume: 1000.0 + i,
    );
  });
}

void main() {
  group('TimeController interval tests', () {
    final start = DateTime(2020, 1, 1);
    final end = DateTime(2026, 1, 1);
    final domain = [start, end];

    test('setPeriod updates visibleStart for 1M, 3M, 6M, 1Y, 3Y, 5Y, MAX', () {
      final controller = TimeController(
        periodType: PeriodType.year,
        domain: domain,
      );
      expect(controller.visibleEnd, end);
      expect(controller.visibleStart, end.subtract(const Duration(days: 365)));

      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      controller.setPeriod(PeriodType.month);
      expect(controller.periodType, PeriodType.month);
      expect(controller.visibleStart, end.subtract(const Duration(days: 30)));
      expect(notifyCount, 1);

      controller.setPeriod(PeriodType.quaterYear);
      expect(controller.visibleStart, end.subtract(const Duration(days: 90)));

      controller.setPeriod(PeriodType.halfYear);
      expect(controller.visibleStart, end.subtract(const Duration(days: 180)));

      controller.setPeriod(PeriodType.threeYears);
      expect(
        controller.visibleStart,
        end.subtract(const Duration(days: 365 * 3)),
      );

      controller.setPeriod(PeriodType.fiveYears);
      expect(
        controller.visibleStart,
        end.subtract(const Duration(days: 365 * 5)),
      );

      controller.setPeriod(PeriodType.max);
      expect(controller.visibleStart, start);
      expect(controller.visibleEnd, end);
    });

    test('setPeriod clamps visibleStart to minDomainStart', () {
      final shortStart = DateTime(2025, 6, 1);
      final shortEnd = DateTime(2026, 1, 1);
      final controller = TimeController(
        periodType: PeriodType.fiveYears,
        domain: [shortStart, shortEnd],
      );
      expect(controller.visibleStart, shortStart);
      expect(controller.visibleEnd, shortEnd);
    });
  });

  group('IndexPrice range filtering tests', () {
    test('getMin/getMax include boundary dates and handle empty ranges', () {
      final items = _buildSamplePrices(
        assetId: 1,
        startDate: DateTime(2025, 1, 1),
        days: 10,
      );
      final indexPrice = IndexPrice(
        priceData: items,
        style: ChartStyle.line,
        config: Indicator.priceIndicator(),
      );

      expect(
        indexPrice.getMin(items.first.dateTime, items.last.dateTime),
        items.first.closePrice,
      );
      expect(
        indexPrice.getMax(items.first.dateTime, items.last.dateTime),
        items.last.closePrice,
      );
      expect(
        indexPrice.getMin(DateTime(2020, 1, 1), DateTime(2020, 2, 1)),
        0.0,
      );
      expect(
        indexPrice.getMax(DateTime(2020, 1, 1), DateTime(2020, 2, 1)),
        0.0,
      );
    });
  });

  group('MultiChartView2 customizable intervals widget tests', () {
    late PortfolioConfig portfolio;
    late List<IndexPrice> priceSeries;

    setUp(() {
      final asset = AssetConfig(
        id: 1,
        symbol: 'SPY',
        currency: const FiatUsd(),
        stockExchange: StockExchange.lSe,
      );
      final allocation = AssetAllocation(
        asset: asset,
        targetWeight: 100.0,
        assetSharesCount: 10,
      );
      final start = DateTime(2020, 1, 1);
      final end = DateTime(2026, 1, 1);
      portfolio = PortfolioConfig(
        id: 1,
        portfolioName: 'Core ETF',
        startDateTime: start,
        endDateTime: end,
        strategy: _TestStrategy([allocation]),
      );

      final items = _buildSamplePrices(
        assetId: 1,
        startDate: start,
        days: end.difference(start).inDays + 1,
      );
      priceSeries = [
        IndexPrice(
          priceData: items,
          style: ChartStyle.line,
          config: Indicator.priceIndicator(),
        ),
      ];
    });

    Widget buildTestApp({
      List<PeriodType> intervals = PeriodType.defaultChartIntervals,
      PeriodType initialInterval = PeriodType.year,
      bool allowCustomization = true,
      ValueChanged<PeriodType>? onIntervalChanged,
      ValueChanged<List<PeriodType>>? onIntervalsCustomized,
    }) {
      return ProviderScope(
        overrides: [
          portfolioAssetsPriceDataProvider(
            portfolio,
          ).overrideWith((ref) async => priceSeries),
        ],
        child: MaterialApp(
          theme: AppThemes.darkTheme,
          home: Scaffold(
            body: SizedBox(
              width: 900,
              height: 600,
              child: MultiChartView2(
                featureConfig: portfolio,
                chartHeight: 600,
                prefixDomain: 0,
                initialInterval: initialInterval,
                allowIntervalCustomization: allowCustomization,
                onIntervalChanged: onIntervalChanged,
                onIntervalsCustomized: onIntervalsCustomized,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'displays default intervals (1M, 3M, 6M, 1Y, 3Y, 5Y, MAX) and updates range on tap',
      (tester) async {
        PeriodType? lastChanged;
        await tester.pumpWidget(
          buildTestApp(onIntervalChanged: (period) => lastChanged = period),
        );
        await tester.pumpAndSettle();

        for (final label in ['1M', '3M', '6M', '1Y', '3Y', '5Y', 'MAX']) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.text('SPY'), findsOneWidget);
        expect(find.text('2025-01-01 – 2026-01-01'), findsOneWidget);

        await tester.tap(find.text('1M'));
        await tester.pumpAndSettle();
        expect(lastChanged, PeriodType.month);
        expect(find.text('2025-12-02 – 2026-01-01'), findsOneWidget);

        await tester.tap(find.text('3M'));
        await tester.pumpAndSettle();
        expect(lastChanged, PeriodType.quaterYear);
        expect(find.text('2025-10-03 – 2026-01-01'), findsOneWidget);

        await tester.tap(find.text('MAX'));
        await tester.pumpAndSettle();
        expect(lastChanged, PeriodType.max);
        expect(find.text('2020-01-01 – 2026-01-01'), findsOneWidget);
      },
    );

    testWidgets('supports custom interval list passed via widget parameter', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          intervals: const [PeriodType.month, PeriodType.yTd, PeriodType.max],
          initialInterval: PeriodType.month,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1M'), findsOneWidget);
      expect(find.text('YTD'), findsOneWidget);
      expect(find.text('MAX'), findsOneWidget);
      expect(find.text('3M'), findsNothing);
      expect(find.text('2025-12-02 – 2026-01-01'), findsOneWidget);
    });

    testWidgets('supports customizing intervals via the customize dialog', (
      tester,
    ) async {
      List<PeriodType>? customized;
      await tester.pumpWidget(
        buildTestApp(
          onIntervalsCustomized: (intervals) => customized = intervals,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('YTD'), findsNothing);
      await tester.ensureVisible(find.byIcon(Icons.tune));
      await tester.tap(find.byIcon(Icons.tune), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Customize chart intervals'), findsOneWidget);

      // Enable YTD and disable 3M
      await tester.tap(find.widgetWithText(CheckboxListTile, 'YTD'));
      await tester.pump();
      await tester.tap(find.widgetWithText(CheckboxListTile, '3M'));
      await tester.pump();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Apply'));
      await tester.pumpAndSettle();

      expect(find.text('YTD'), findsOneWidget);
      expect(find.text('3M'), findsNothing);
      expect(customized, isNotNull);
      expect(customized!.contains(PeriodType.yTd), isTrue);
      expect(customized!.contains(PeriodType.quaterYear), isFalse);
    });
  });

  group('MultiChartView customizable intervals widget tests', () {
    late AssetConfig asset;
    late IndexPrice priceData;

    setUp(() {
      asset = AssetConfig(
        id: 1,
        symbol: 'AAPL',
        currency: const FiatUsd(),
        stockExchange: StockExchange.lSe,
      );
      final start = DateTime(2020, 1, 1);
      final end = DateTime(2026, 1, 1);
      final items = _buildSamplePrices(
        assetId: 1,
        startDate: start,
        days: end.difference(start).inDays + 1,
      );
      priceData = IndexPrice(
        priceData: items,
        style: ChartStyle.line,
        config: Indicator.priceIndicator(),
      );
    });

    Widget buildMultiChartViewApp({
      List<PeriodType> intervals = PeriodType.defaultChartIntervals,
      PeriodType initialInterval = PeriodType.year,
      bool allowCustomization = true,
      ValueChanged<PeriodType>? onIntervalChanged,
      ValueChanged<List<PeriodType>>? onIntervalsCustomized,
    }) {
      return ProviderScope(
        child: MaterialApp(
          theme: AppThemes.darkTheme,
          home: Scaffold(
            body: SizedBox(
              width: 900,
              height: 600,
              child: MultiChartView(
                priceData: priceData,
                assetConfig: asset,
                chartHeight: 600,
                prefixDomain: 0,
                initialInterval: initialInterval,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'displays default intervals and updates range on tap in MultiChartView',
      (tester) async {
        PeriodType? lastChanged;
        await tester.pumpWidget(
          buildMultiChartViewApp(
            onIntervalChanged: (period) => lastChanged = period,
          ),
        );
        await tester.pumpAndSettle();

        for (final label in ['1M', '3M', '6M', '1Y', '3Y', '5Y', 'MAX']) {
          expect(find.text(label), findsWidgets);
        }

        await tester.tap(find.text('1M').first);
        await tester.pumpAndSettle();
        expect(lastChanged, PeriodType.month);

        await tester.tap(find.text('3M').first);
        await tester.pumpAndSettle();
        expect(lastChanged, PeriodType.quaterYear);
      },
    );

    testWidgets(
      'supports customizing intervals via customize dialog in MultiChartView',
      (tester) async {
        List<PeriodType>? customized;
        await tester.pumpWidget(
          buildMultiChartViewApp(
            onIntervalsCustomized: (intervals) => customized = intervals,
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byIcon(Icons.tune));
        await tester.tap(find.byIcon(Icons.tune), warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(find.text('Customize chart intervals'), findsOneWidget);

        // Enable YTD and disable 3M
        await tester.tap(find.widgetWithText(CheckboxListTile, 'YTD'));
        await tester.pump();
        await tester.tap(find.widgetWithText(CheckboxListTile, '3M'));
        await tester.pump();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Apply'));
        await tester.pumpAndSettle();

        expect(customized, isNotNull);
        expect(customized!.contains(PeriodType.yTd), isTrue);
        expect(customized!.contains(PeriodType.quaterYear), isFalse);
      },
    );
  });
}
