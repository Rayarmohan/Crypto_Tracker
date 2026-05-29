import 'package:crypto_tracker/core/theme.dart';
import 'package:crypto_tracker/features/ai_chat/bloc/ai_chat_bloc.dart';
import 'package:crypto_tracker/features/ai_chat/data/gemini_service.dart';
import 'package:crypto_tracker/features/ai_chat/presentation/ai_chat_bottom_sheet.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_bloc.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_event.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_state.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_bloc.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_event.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_state.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TIME RANGE CONFIG
// ─────────────────────────────────────────────────────────────────────────────
const _ranges = ['1H', '24H', '7D', '1M', '3M', '1Y', 'MAX'];
const _rangeDays = {
  '1H': '0.04',
  '24H': '1',
  '7D': '7',
  '1M': '30',
  '3M': '90',
  '1Y': '365',
  'MAX': 'max',
};

// ─────────────────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────────────────
class CoinDetailsPage extends StatefulWidget {
  final String coinId;
  const CoinDetailsPage({super.key, required this.coinId});

  @override
  State<CoinDetailsPage> createState() => _CoinDetailsPageState();
}

class _CoinDetailsPageState extends State<CoinDetailsPage>
    with TickerProviderStateMixin {
  String _selectedRange = '24H';
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
    context.read<CoinDetailsBloc>().add(FetchCoinDetails(widget.coinId, '1'));
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _onRangeChanged(String range) {
    setState(() => _selectedRange = range);
    _fadeCtrl.reset();
    context.read<CoinDetailsBloc>().add(
      FetchCoinDetails(widget.coinId, _rangeDays[range] ?? '1'),
    );
    _fadeCtrl.forward();
  }

  void _openAiChat() {
    final state = context.read<CoinDetailsBloc>().state;
    if (state is! CoinDetailsLoaded) return;
    final pctFmt = NumberFormat('+0.00;-0.00');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider(
        create: (_) => AiChatBloc(GeminiService()),
        child: AiChatBottomSheet(
          coinId: widget.coinId,
          coinName: state.name ?? widget.coinId.toUpperCase(),
          coinSymbol: state.symbol ?? '',
          imageUrl: state.imageUrl,
          currentPrice: formatPrice(state.currentPrice),
          change24h: pctFmt.format(state.priceChangePercent24h ?? 0),
          rank: state.marketCapRank,
        ),
      ),
    );
  }

  Widget _buildFab() {
    return FloatingActionButton(
      onPressed: _openAiChat,
      backgroundColor: _c.accent,
      child: const Icon(Icons.auto_awesome, color: Colors.white, size: 22),
    );
  }

  AppColorExt get _c => Theme.of(context).appColors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      floatingActionButton: _buildFab(),
      body: BlocBuilder<CoinDetailsBloc, CoinDetailsState>(
        builder: (context, state) {
          if (state is CoinDetailsLoading) return _buildSkeleton();
          if (state is CoinDetailsError) return _buildError(state.message);
          if (state is CoinDetailsLoaded) return _buildBody(state);
          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ── APP BAR ───────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    leading: IconButton(
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        color: _c.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    actions: [
      BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          final isFav = state.isFavorite(widget.coinId);
          return IconButton(
            icon: Icon(
              isFav ? Icons.star_rounded : Icons.star_border_rounded,
              color: isFav ? Colors.amber : _c.textSecondary,
              size: 22,
            ),
            onPressed: () {
              context.read<FavoritesBloc>().add(ToggleFavorite(widget.coinId));
            },
          );
        },
      ),
      const SizedBox(width: 4),
    ],
  );

  // ── MAIN BODY ─────────────────────────────────────────────────────────────
  Widget _buildBody(CoinDetailsLoaded state) {
    final isPositive = (state.priceChangePercent24h ?? 0) >= 0;
    final changeColor = isPositive ? _c.priceUp : _c.priceDown;

    return FadeTransition(
      opacity: _fadeAnim,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.of(context).padding.top + kToolbarHeight - 8,
            ),
          ),
          SliverToBoxAdapter(
            child: _buildCoinHeader(state, changeColor, isPositive),
          ),
          SliverToBoxAdapter(child: _buildChartSection(state, changeColor)),
          SliverToBoxAdapter(child: _buildRangeSelector()),
          SliverToBoxAdapter(child: _buildStatsGrid(state)),
          SliverToBoxAdapter(child: _buildMarketInfo(state)),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  // ── COIN HEADER ───────────────────────────────────────────────────────────
  Widget _buildCoinHeader(
    CoinDetailsLoaded state,
    Color changeColor,
    bool isPositive,
  ) {
    final priceFmt = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final pctFmt = NumberFormat('+0.00;-0.00');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Identity row ──────────────────────────────────────────────────
          Row(
            children: [
              _coinLogo(state.imageUrl),
              const SizedBox(width: 12),

              Expanded(
                // 👈 must have this
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.name ?? widget.coinId.toUpperCase(),
                      maxLines: 2, // 👈 allow 2 lines
                      overflow:
                          TextOverflow.ellipsis, // 👈 ellipsis after 2 lines
                      style: GoogleFonts.nunitoSans(
                        color: _c.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      (state.symbol ?? '').toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunitoSans(
                        color: _c.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),
              if (state.marketCapRank != null) _rankBadge(state.marketCapRank!),
            ],
          ),

          const SizedBox(height: 22),

          // ── Price row ─────────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatPrice(state.currentPrice),
                style: GoogleFonts.nunitoSans(
                  color: _c.textPrimary,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(width: 10),
              _changeBadge(
                '${pctFmt.format(state.priceChangePercent24h ?? 0)}%',
                changeColor,
                isPositive,
              ),
            ],
          ),

          const SizedBox(height: 4),
          Text(
            '$_selectedRange change',
            style: GoogleFonts.nunitoSans(color: _c.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  Widget _coinLogo(String? url) => Container(
    width: 50,
    height: 50,
    decoration: BoxDecoration(
      color: _c.card,
      shape: BoxShape.circle,
      border: Border.all(color: _c.border, width: 1.5),
    ),
    clipBehavior: Clip.antiAlias,
    child: url != null
        ? Image.network(
            url,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.currency_bitcoin, color: _c.textMuted, size: 20),
          )
        : Icon(Icons.currency_bitcoin, color: _c.textMuted, size: 20),
  );

  Widget _rankBadge(int rank) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: _c.accent.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _c.accent.withOpacity(0.35)),
    ),
    child: Text(
      '#$rank',
      style: GoogleFonts.nunitoSans(
        color: _c.accent,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _changeBadge(String label, Color color, bool up) => Container(
    margin: const EdgeInsets.only(bottom: 5),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          color: color,
          size: 18,
        ),
        Text(
          label,
          style: GoogleFonts.nunitoSans(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  // ── CHART ─────────────────────────────────────────────────────────────────
  Widget _buildChartSection(CoinDetailsLoaded state, Color lineColor) {
    if (state.chartData.isEmpty) return const SizedBox(height: 210);

    final raw = state.chartData;
    final prices = raw.map((e) => (e[1] as num).toDouble()).toList();
    final minP = prices.reduce((a, b) => a < b ? a : b);
    final maxP = prices.reduce((a, b) => a > b ? a : b);
    final range = (maxP - minP).clamp(1.0, double.infinity);

    // Downsample to ≤120 pts for performance
    final step = (raw.length / 120).ceil().clamp(1, raw.length);
    final spots = <FlSpot>[
      for (var i = 0; i < raw.length; i += step)
        FlSpot(i.toDouble(), (raw[i][1] as num).toDouble()),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: 210,
        child: LineChart(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          LineChartData(
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: range / 4,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: _c.border.withOpacity(0.6), strokeWidth: 0.5),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 62,
                  interval: range / 4,
                  getTitlesWidget: (val, meta) {
                    // Suppress labels too close to chart edges (avoids overlap)
                    if ((val - meta.min).abs() < range * 0.08 ||
                        (val - meta.max).abs() < range * 0.08) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        _compactPrice(val),
                        style: GoogleFonts.nunitoSans(
                          color: _c.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => _c.card,
                tooltipBorder: BorderSide(color: _c.border),
                tooltipBorderRadius: BorderRadius.circular(8),
                getTooltipItems: (spots) => spots.map((s) {
                  return LineTooltipItem(
                    '\$${NumberFormat('#,##0.00').format(s.y)}',
                    GoogleFonts.nunitoSans(
                      color: _c.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }).toList(),
              ),
              getTouchedSpotIndicator: (_, indices) => indices.map((_) {
                return TouchedSpotIndicatorData(
                  FlLine(
                    color: lineColor.withOpacity(0.35),
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                  FlDotData(
                    getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                      radius: 4,
                      color: lineColor,
                      strokeWidth: 2,
                      strokeColor: Theme.of(context).scaffoldBackgroundColor,
                    ),
                  ),
                );
              }).toList(),
            ),
            minY: minP - range * 0.05,
            maxY: maxP + range * 0.05,
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.35,
                color: lineColor,
                barWidth: 1.8,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      lineColor.withOpacity(0.22),
                      lineColor.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _compactPrice(double v) {
    if (v >= 1000) return '\$${(v / 1000).toStringAsFixed(1)}K';
    if (v >= 1) return '\$${v.toStringAsFixed(0)}';
    return '\$${v.toStringAsFixed(4)}';
  }

  // ── RANGE SELECTOR ────────────────────────────────────────────────────────
  Widget _buildRangeSelector() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Container(
      height: 40,
      decoration: BoxDecoration(
        color: _c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _c.border),
      ),
      child: Row(
        children: _ranges.map((r) {
          final sel = _selectedRange == r;
          return Expanded(
            child: GestureDetector(
              onTap: () => _onRangeChanged(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: sel ? _c.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                alignment: Alignment.center,
                child: Text(
                  r,
                  style: GoogleFonts.nunitoSans(
                    color: sel ? Colors.white : _c.textSecondary,
                    fontSize: 11,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ),
  );

  // ── STATS GRID ────────────────────────────────────────────────────────────
  Widget _buildStatsGrid(CoinDetailsLoaded state) {
    final compactFmt = NumberFormat.compactCurrency(symbol: '\$');
    final priceFmt = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    final items = [
      _StatItem(
        '24h High',
        state.high24h != null ? priceFmt.format(state.high24h) : '—',
        Icons.arrow_upward_rounded,
        _c.priceUp,
      ),
      _StatItem(
        '24h Low',
        state.low24h != null ? priceFmt.format(state.low24h) : '—',
        Icons.arrow_downward_rounded,
        _c.priceDown,
      ),
      _StatItem(
        'Market Cap',
        state.marketCap != null ? compactFmt.format(state.marketCap) : '—',
        Icons.pie_chart_outline_rounded,
        _c.accent,
      ),
      _StatItem(
        'Volume 24h',
        state.totalVolume != null ? compactFmt.format(state.totalVolume) : '—',
        Icons.bar_chart_rounded,
        AppColors.mediumGreen,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.6,
        children: items.map(_buildStatCard).toList(),
      ),
    );
  }

  Widget _buildStatCard(_StatItem item) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: _c.card,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _c.border),
    ),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: item.color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(item.icon, color: item.color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.label,
                style: GoogleFonts.nunitoSans(
                  color: _c.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.value,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunitoSans(
                  color: _c.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ── MARKET INFO ───────────────────────────────────────────────────────────
  Widget _buildMarketInfo(CoinDetailsLoaded state) {
    final pct = NumberFormat('+0.00;-0.00');

    final rows = <_InfoRow>[
      if (state.priceChange7d != null)
        _InfoRow(
          '7d Change',
          '${pct.format(state.priceChange7d)}%',
          state.priceChange7d! >= 0 ? _c.priceUp : _c.priceDown,
        ),
      if (state.circulatingSupply != null)
        _InfoRow(
          'Circulating Supply',
          '${NumberFormat.compact().format(state.circulatingSupply)} '
              '${(state.symbol ?? '').toUpperCase()}',
          _c.textSecondary,
        ),
      if (state.totalSupply != null)
        _InfoRow(
          'Total Supply',
          '${NumberFormat.compact().format(state.totalSupply)} '
              '${(state.symbol ?? '').toUpperCase()}',
          _c.textSecondary,
        ),
      if (state.ath != null)
        _InfoRow(
          'All-Time High',
          '\$${NumberFormat('#,##0.00').format(state.ath)}',
          _c.textSecondary,
        ),
      if (state.atl != null)
        _InfoRow(
          'All-Time Low',
          '\$${NumberFormat('#,##0.00').format(state.atl)}',
          _c.textSecondary,
        ),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: _c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                'Market Stats',
                style: GoogleFonts.nunitoSans(
                  color: _c.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Divider(color: _c.border, height: 1),
            ...rows.asMap().entries.map(
              (e) => _buildInfoRow(e.value, e.key == rows.length - 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(_InfoRow row, bool isLast) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              row.label,
              style: GoogleFonts.nunitoSans(
                color: _c.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              row.value,
              style: GoogleFonts.nunitoSans(
                color: row.valueColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      if (!isLast)
        Divider(color: _c.border, height: 1, indent: 16, endIndent: 16),
    ],
  );

  // ── SKELETON ──────────────────────────────────────────────────────────────
  Widget _buildSkeleton() => Padding(
    padding: EdgeInsets.only(
      top: MediaQuery.of(context).padding.top + kToolbarHeight,
      left: 20,
      right: 20,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _shimmer(130, 22),
        const SizedBox(height: 14),
        _shimmer(220, 38),
        const SizedBox(height: 8),
        _shimmer(90, 14),
        const SizedBox(height: 28),
        _shimmer(double.infinity, 210),
      ],
    ),
  );

  Widget _shimmer(double w, double h) => Container(
    width: w,
    height: h,
    margin: const EdgeInsets.only(bottom: 4),
    decoration: BoxDecoration(
      color: _c.card,
      borderRadius: BorderRadius.circular(8),
    ),
  );

  // ── ERROR ─────────────────────────────────────────────────────────────────
  Widget _buildError(String msg) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, color: _c.priceDown, size: 48),
        const SizedBox(height: 12),
        Text(
          msg,
          style: GoogleFonts.nunitoSans(color: _c.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => context.read<CoinDetailsBloc>().add(
            FetchCoinDetails(widget.coinId, '1'),
          ),
          child: Text(
            'Retry',
            style: GoogleFonts.nunitoSans(
              color: _c.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  String formatPrice(double? price) {
    if (price == null) return '—';

    if (price >= 1) {
      return NumberFormat('\$#,##0.00').format(price);
    } else if (price >= 0.01) {
      return NumberFormat('\$0.0000').format(price);
    } else if (price >= 0.0001) {
      return NumberFormat('\$0.000000').format(price);
    } else {
      return '\$${price.toStringAsFixed(8)}';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────────────────
class _StatItem {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatItem(this.label, this.value, this.icon, this.color);
}

class _InfoRow {
  final String label, value;
  final Color valueColor;
  const _InfoRow(this.label, this.value, this.valueColor);
}
