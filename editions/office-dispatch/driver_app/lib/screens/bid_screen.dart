import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shared/models/bid_model.dart';
import '../shared/services/firebase_service.dart';
import '../shared/services/auth_provider.dart';

class BidScreen extends StatefulWidget {
  final String requestId;
  const BidScreen({super.key, required this.requestId});

  @override
  State<BidScreen> createState() => _BidScreenState();
}

class _BidScreenState extends State<BidScreen> {
  final _priceController = TextEditingController();
  final _etaController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Send Bid')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Your Price ($)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _etaController,
              decoration: const InputDecoration(
                labelText: 'ETA (e.g. 5 mins)',
                prefixIcon: Icon(Icons.timer),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                if (user == null) return;
                
                final bid = BidModel(
                  driverId: user.uid,
                  driverName: user.name,
                  price: double.parse(_priceController.text),
                  eta: _etaController.text,
                  timestamp: DateTime.now(),
                );
                
                await _firebaseService.placeBid(widget.requestId, bid);
                if (mounted) Navigator.pop(context);
              },
              child: const Text('SEND BID'),
            ),
          ],
        ),
      ),
    );
  }
}
