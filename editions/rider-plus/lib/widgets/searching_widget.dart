import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_app/l10n/app_localizations.dart';
import 'package:users_app/ManageInfo/manage_info.dart';

class SearchingWidget extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onTapSearch;

  const SearchingWidget({
    super.key,
    required this.onMenuTap,
    required this.onTapSearch,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final pickUpLocation = Provider.of<ManageInfo>(context).userPickUpLocation;

    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1F22),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFC6A75E).withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFFC6A75E)),
              onPressed: onMenuTap,
            ),
            Expanded(
              child: GestureDetector(
                onTap: onTapSearch,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      locale.myLocation,
                      style: const TextStyle(
                        color: Color(0xFFC6A75E),
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      pickUpLocation?.placeName ?? locale.loadingAddress,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.search, color: Color(0xFFC6A75E)),
              onPressed: onTapSearch,
            ),
          ],
        ),
      ),
    );
  }
}
