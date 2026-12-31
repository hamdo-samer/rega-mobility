import 'package:flutter/material.dart';

class BidDesignWidget extends StatelessWidget {
  final String driverName;
  final String rate;
  final String price;
  final VoidCallback onAccept;

  const BidDesignWidget({
    super.key,
    required this.driverName,
    required this.rate,
    required this.price,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF152A2D),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFC6A75E), width: 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driverName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text("⭐ $rate", style: const TextStyle(color: Colors.white54)),
            ],
          ),
          Text(
            "\$ $price",
            style: const TextStyle(
              color: Color(0xFFC6A75E),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          ElevatedButton(
            onPressed: onAccept,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text("قبول"),
          ),
        ],
      ),
    );
  }
}
