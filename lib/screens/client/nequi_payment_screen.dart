import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/auth_controller.dart';

class NequiPaymentScreen extends StatefulWidget {
  const NequiPaymentScreen({super.key});

  @override
  State<NequiPaymentScreen> createState() => _NequiPaymentScreenState();
}

class _NequiPaymentScreenState extends State<NequiPaymentScreen> {
  final _phoneController = TextEditingController();
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    if (_phoneController.text.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un número de celular válido')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    
    // Simular el tiempo de proceso de pago
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final cart = Provider.of<CartController>(context, listen: false);
    final auth = Provider.of<AuthController>(context, listen: false);

    final ok = await cart.checkout(auth.currentUser!);

    setState(() => _isProcessing = false);

    if (ok && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Column(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 64),
              SizedBox(height: 16),
              Text('¡Pago Exitoso!', textAlign: TextAlign.center),
            ],
          ),
          content: const Text(
            'Tu pedido de café fue registrado con éxito. ¡Gracias por tu compra!',
            textAlign: TextAlign.center,
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Cierra modal
                  Navigator.pop(context); // Sale de Nequi
                  Navigator.pop(context); // Sale del carrito al catálogo
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Volver al Inicio'),
              ),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartController>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Pago Seguro', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Logo simulado Nequi
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: const Column(
                children: [
                  Icon(Icons.account_balance_wallet, size: 80, color: Color(0xFFE91E63)), // Pink/Magenta Nequi style
                  SizedBox(height: 8),
                  Text(
                    'nequi',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFE91E63),
                      letterSpacing: -1.5,
                    ),
                  ),
                ],
              ),
            ),
            
            const Text(
              'Estás a un paso de disfrutar tu café especial.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),

            // Resumen a pagar
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  const Text('Total a pagar', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(
                    '\$${cart.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Formulario
            const Text('Número de celular', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: InputDecoration(
                hintText: '300 000 0000',
                prefixIcon: const Icon(Icons.phone_android),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE91E63), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Botón Pagar
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Pagar con Nequi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
