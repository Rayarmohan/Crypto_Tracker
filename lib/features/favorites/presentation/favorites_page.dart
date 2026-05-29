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
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Divider(color: Theme.of(context).appColors.border, height: 1),
            Expanded(child: _buildFavoritesList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final c = Theme.of(context).appColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: c.textPrimary, size: 18),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your',
                style: GoogleFonts.nunitoSans(
                  color: c.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                'Favorites',
                style: GoogleFonts.nunitoSans(
                  color: c.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesList() {
    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, favState) {
        final favoriteIds = favState.favoriteCoinIds;

        if (favoriteIds.isEmpty) {
          return _buildEmptyState(context);
        }

        return BlocBuilder<CryptoBloc, CryptoState>(
          builder: (context, cryptoState) {
            if (cryptoState is CryptoLoading) return _buildSkeleton(context);
            if (cryptoState is CryptoError) return _buildError(context, cryptoState.message);
            if (cryptoState is CryptoLoaded) {
              final favorites = cryptoState.coins
                  .where((coin) => favoriteIds.contains(coin.id))
                  .toList();

              if (favorites.isEmpty) {
                return _buildNoMatchState(context);
              }

              return _buildCoinList(context, favorites);
            }
            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildCoinList(BuildContext context, List<CryptoModel> coins) {
    final c = Theme.of(context).appColors;
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: coins.length,
      separatorBuilder: (_, __) => Divider(color: c.border, height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) => _FavoriteCoinItem(coin: coins[index], rank: index + 1),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final c = Theme.of(context).appColors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_border_rounded, color: c.textMuted, size: 64),
          const SizedBox(height: 16),
          Text(
            'No favorites yet',
            style: GoogleFonts.nunitoSans(
              color: c.textSecondary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the star icon on any coin\nto add it to your favorites',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunitoSans(
              color: c.textMuted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoMatchState(BuildContext context) {
    final c = Theme.of(context).appColors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sync_problem_rounded, color: c.textMuted, size: 48),
          const SizedBox(height: 12),
          Text(
            'Loading coin data...',
            style: GoogleFonts.nunitoSans(
              color: c.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Please wait for the market data to load',
            style: GoogleFonts.nunitoSans(
              color: c.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    final c = Theme.of(context).appColors;
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (_, __) => Divider(color: c.border, height: 1, indent: 16, endIndent: 16),
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(width: 32, height: 14, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(6))),
            const SizedBox(width: 10),
            Container(width: 36, height: 36, decoration: BoxDecoration(color: c.card, shape: BoxShape.circle)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 100, height: 13, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(6))),
                  const SizedBox(height: 5),
                  Container(width: 50, height: 11, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(6))),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(width: 70, height: 13, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(6))),
                const SizedBox(height: 5),
                Container(width: 50, height: 11, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(6))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final c = Theme.of(context).appColors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: c.priceDown, size: 48),
          const SizedBox(height: 12),
          Text(
            message,
            style: GoogleFonts.nunitoSans(color: c.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCoinItem extends StatelessWidget {
  final CryptoModel coin;
  final int rank;

  const _FavoriteCoinItem({required this.coin, required this.rank});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).appColors;
    final isPositive = coin.priceChangePercentage24h >= 0;
    final pctColor = isPositive ? c.priceUp : c.priceDown;
    final priceFmt = NumberFormat.currency(symbol: '\$', decimalDigits: _decimalDigits(coin.currentPrice));
    final pctFmt = NumberFormat('+0.00;-0.00');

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
            SizedBox(
              width: 32,
              child: Text(
                '$rank',
                style: GoogleFonts.nunitoSans(
                  color: c.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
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
            SizedBox(
              width: 72,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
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

  int _decimalDigits(double price) {
    if (price >= 1000) return 0;
    if (price >= 1) return 2;
    if (price >= 0.01) return 4;
    return 6;
  }
}
