import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_bloc.dart';
import 'package:crypto_tracker/features/coin%20details/bloc/coin_details_event.dart';
import 'package:crypto_tracker/features/coin%20details/data/coin_details_repository.dart';
import 'package:crypto_tracker/features/coin%20details/presentation/coin_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/crypto_model.dart';

class CryptoListItem extends StatelessWidget {
  final CryptoModel coin;
  final int rank;

  const CryptoListItem({super.key, required this.coin, required this.rank});

  @override
  Widget build(BuildContext context) {
    final isPositive =
        coin.priceChangePercentage24h >=
        0; // Assuming you add this to your model

    return ListTile(
      // Inside CryptoListItem
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BlocProvider(
              // Inject the repository and fetch data immediately
              create: (context) =>
                  CoinDetailsBloc(CoinDetailsRepository())
                    ..add(FetchCoinDetails(coin.id)),
              child: CoinDetailsPage(coinId: coin.id),
            ),
          ),
        );
      },
      leading: SizedBox(
        width: 40,
        child: Text("#$rank", style: Theme.of(context).textTheme.bodySmall),
      ),
      title: Row(
        children: [
          Image.network(coin.imageUrl, width: 24, height: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coin.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  coin.symbol.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text("\$${coin.currentPrice.toStringAsFixed(2)}"),
          Text(
            "${isPositive ? '+' : ''}${coin.priceChangePercentage24h.toStringAsFixed(2)}%",
            style: TextStyle(color: isPositive ? Colors.green : Colors.red),
          ),
        ],
      ),
    );
  }
}
