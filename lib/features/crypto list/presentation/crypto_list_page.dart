import 'package:crypto_tracker/core/theme.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_bloc.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_event.dart';
import 'package:crypto_tracker/features/coin%20details/data/coin_details_repository.dart';
import 'package:crypto_tracker/features/coin%20details/presentation/coin_details_page.dart';
import 'package:crypto_tracker/features/crypto%20list/bloc/crypto_bloc.dart';
import 'package:crypto_tracker/features/crypto%20list/bloc/crypto_state.dart';
import 'package:crypto_tracker/features/crypto%20list/data/crypto_model.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_bloc.dart';
import 'package:crypto_tracker/features/favorites/bloc/favorites_state.dart';
import 'package:crypto_tracker/features/favorites/presentation/favorites_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CRYPTO LIST PAGE
// ─────────────────────────────────────────────────────────────────────────────
class CryptoListPage extends StatefulWidget {
  const CryptoListPage({super.key});

  @override
  State<CryptoListPage> createState() => _CryptoListPageState();
}

class _CryptoListPageState extends State<CryptoListPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _searchQuery = '';
  bool _isSearching = false;
  late final AnimationController _headerAnim;
  late final Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _headerFade =
        CurvedAnimation(parent: _headerAnim, curve: Curves.easeOut);
    _headerAnim.forward();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _headerAnim.dispose();
    super.dispose();
  }

  AppColorExt get _c => Theme.of(context).appColors;

  void _toggleSearch() {
    setState(() => _isSearching = !_isSearching);
    if (_isSearching) {
      Future.delayed(const Duration(milliseconds: 50),
          () => _searchFocus.requestFocus());
    } else {
      _searchCtrl.clear();
      _searchQuery = '';
      _searchFocus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildSearchBar(),
              _buildColumnLabels(),
              Divider(color: _c.border, height: 1),
              Expanded(child: _buildList()),
            ],
          ),
        ),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return FadeTransition(
      opacity: _headerFade,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Crypto',
                  style: GoogleFonts.nunitoSans(
                    color: _c.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Tracker',
                  style: GoogleFonts.nunitoSans(
                    color: _c.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            const Spacer(),
            _favoritesButton(),
            const SizedBox(width: 4),
            _iconBtn(
              icon: _isSearching ? Icons.close_rounded : Icons.search_rounded,
              onTap: _toggleSearch,
            ),
            const SizedBox(width: 4),
            _iconBtn(
              icon: Icons.tune_rounded,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _favoritesButton() {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, state) {
        final count = state.favoriteCoinIds.length;
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesPage()),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _c.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _c.border),
                ),
                child: Icon(Icons.star_rounded, color: count > 0 ? Colors.amber : _c.textSecondary, size: 18),
              ),
              if (count > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _c.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunitoSans(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _iconBtn({required IconData icon, required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _c.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _c.border),
          ),
          child: Icon(icon, color: _c.textSecondary, size: 18),
        ),
      );

  // ── SEARCH BAR ────────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: _isSearching
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: _c.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _c.accent.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(Icons.search_rounded,
                        color: _c.textMuted, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        focusNode: _searchFocus,
                        style: GoogleFonts.nunitoSans(
                            color: _c.textPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search coins…',
                          hintStyle: GoogleFonts.nunitoSans(
                              color: _c.textMuted, fontSize: 14),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onChanged: (v) =>
                            setState(() => _searchQuery = v),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(Icons.cancel_rounded,
                              color: _c.textMuted, size: 16),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  // ── COLUMN LABELS ─────────────────────────────────────────────────────────
  Widget _buildColumnLabels() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(
      children: [
        SizedBox(
          width: 32,
          child: Text('#',
              style: GoogleFonts.nunitoSans(
                  color: _c.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text('Name',
              style: GoogleFonts.nunitoSans(
                  color: _c.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ),
        SizedBox(
          width: 90,
          child: Text('Price',
              textAlign: TextAlign.end,
              style: GoogleFonts.nunitoSans(
                  color: _c.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ),
        SizedBox(
          width: 72,
          child: Text('24h %',
              textAlign: TextAlign.end,
              style: GoogleFonts.nunitoSans(
                  color: _c.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );

  // ── LIST ──────────────────────────────────────────────────────────────────
  Widget _buildList() {
    return BlocBuilder<CryptoBloc, CryptoState>(
      builder: (context, state) {
        if (state is CryptoLoading) return _buildSkeleton();
        if (state is CryptoLoaded) {
          final filtered = _searchQuery.isEmpty
              ? state.coins
              : state.coins
                  .where((c) => c.name
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ||
                      c.symbol
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()))
                  .toList();

          if (filtered.isEmpty) return _buildEmpty();

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: filtered.length,
            separatorBuilder: (_, __) =>
                Divider(color: _c.border, height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) => _CryptoListItem(
              coin: filtered[index],
              rank: state.coins.indexOf(filtered[index]) + 1,
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // ── EMPTY STATE ───────────────────────────────────────────────────────────
  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.search_off_rounded, color: _c.textMuted, size: 48),
        const SizedBox(height: 12),
        Text('No coins found',
            style: GoogleFonts.nunitoSans(
                color: _c.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Try a different search term',
            style: GoogleFonts.nunitoSans(
                color: _c.textMuted, fontSize: 13)),
      ],
    ),
  );

  // ── SKELETON ──────────────────────────────────────────────────────────────
  Widget _buildSkeleton() => ListView.separated(
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 10,
    separatorBuilder: (_, __) =>
        Divider(color: _c.border, height: 1, indent: 16, endIndent: 16),
    itemBuilder: (_, __) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _bone(32, 14),
          const SizedBox(width: 10),
          _bone(36, 36, radius: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bone(100, 13),
                const SizedBox(height: 5),
                _bone(50, 11),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bone(70, 13),
              const SizedBox(height: 5),
              _bone(50, 11),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _bone(double w, double h, {double radius = 6}) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: _c.card,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// LIST ITEM
// ─────────────────────────────────────────────────────────────────────────────
class _CryptoListItem extends StatelessWidget {
  final CryptoModel coin;
  final int rank;

  const _CryptoListItem({required this.coin, required this.rank});

  AppColorExt get _c => throw UnimplementedError(); // resolved via context below

  @override
  Widget build(BuildContext context) {
    final c          = Theme.of(context).appColors;
    final isPositive = coin.priceChangePercentage24h >= 0;
    final pctColor   = isPositive ? c.priceUp : c.priceDown;
    final priceFmt   = NumberFormat.currency(symbol: '\$', decimalDigits: _decimalDigits(coin.currentPrice));
    final pctFmt     = NumberFormat('+0.00;-0.00');

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => CoinDetailsBloc(CoinDetailsRepository())
              ..add(FetchCoinDetails(coin.id)),
            child: CoinDetailsPage(coinId: coin.id),
          ),
        ),
      ),
      splashColor: c.accent.withOpacity(0.06),
      highlightColor: c.accent.withOpacity(0.04),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // ── Rank ──────────────────────────────────────────────────────
            SizedBox(
              width: 32,
              child: Text(
                '$rank',
                style: GoogleFonts.nunitoSans(
                    color: c.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 8),

            // ── Logo ──────────────────────────────────────────────────────
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.card,
                shape: BoxShape.circle,
                border: Border.all(color: c.border, width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                coin.imageUrl,
                width: 36,
                height: 36,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.currency_bitcoin, color: c.textMuted, size: 18),
              ),
            ),
            const SizedBox(width: 12),

            // ── Name + Symbol ─────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunitoSans(
                      color: c.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    coin.symbol.toUpperCase(),
                    style: GoogleFonts.nunitoSans(
                      color: c.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),

            // ── Price ─────────────────────────────────────────────────────
            SizedBox(
              width: 90,
              child: Text(
                priceFmt.format(coin.currentPrice),
                textAlign: TextAlign.end,
                style: GoogleFonts.nunitoSans(
                  color: c.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // ── 24h % badge ───────────────────────────────────────────────
            SizedBox(
              width: 72,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: pctColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${pctFmt.format(coin.priceChangePercentage24h)}%',
                    style: GoogleFonts.nunitoSans(
                      color: pctColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show more decimals for small-price coins (e.g. SHIB)
  int _decimalDigits(double price) {
    if (price >= 1000) return 0;
    if (price >= 1)    return 2;
    if (price >= 0.01) return 4;
    return 6;
  }
}