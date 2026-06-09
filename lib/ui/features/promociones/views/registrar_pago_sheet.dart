import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/ui/features/promociones/view_models/mis_promociones_view_model.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kAccent  = Color(0xFF7C3AED);
const _kText    = Color(0xFF18181B);
const _kMuted   = Color(0xFF71717A);
const _kBorder  = Color(0xFFE4E4E7);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class RegistrarPagoSheet extends StatefulWidget {
  final Promocion promo;
  final MisPromocionesViewModel vm;
  const RegistrarPagoSheet({super.key, required this.promo, required this.vm});

  @override
  State<RegistrarPagoSheet> createState() => _RegistrarPagoSheetState();
}

class _RegistrarPagoSheetState extends State<RegistrarPagoSheet> {
  String _metodo = 'nequi';
  final _refCtrl   = TextEditingController();
  final _notasCtrl = TextEditingController();
  bool _loading = false;

  final _metodos = [
    ('nequi',        'Nequi',        Icons.phone_android_rounded),
    ('transferencia','Transferencia', Icons.account_balance_rounded),
    ('efectivo',     'Efectivo',     Icons.payments_rounded),
  ];

  @override
  void dispose() {
    _refCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.promo.plan;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24, right: 24, top: 8,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE4E4E7),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),

            Text('Registrar pago', style: _ts(18, FontWeight.w700, _kText)),
            const SizedBox(height: 4),
            Text(
              'Plan ${plan.nombre} · ${plan.precioFormateado}',
              style: _ts(13, FontWeight.w500, _kMuted),
            ),

            const SizedBox(height: 20),

            // Datos bancarios
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kPrimary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 16, color: _kPrimary),
                      const SizedBox(width: 6),
                      Text('Datos de pago', style: _ts(13, FontWeight.w700, _kPrimary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _DatoRow('Nequi / Cuenta:', '321 000 0000'),
                  _DatoRow('Banco:', 'Bancolombia — Ahorro'),
                  _DatoRow('Cuenta Nro:', '123-456789-00'),
                  _DatoRow('Titular:', 'OficiosApp SAS'),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(const ClipboardData(text: '321 000 0000'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Número copiado'), behavior: SnackBarBehavior.floating),
                      );
                    },
                    child: Row(
                      children: [
                        const Icon(Icons.copy_rounded, size: 13, color: _kPrimary),
                        const SizedBox(width: 4),
                        Text('Copiar número Nequi', style: _ts(12, FontWeight.w600, _kPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Método de pago
            Text('Método de pago', style: _ts(13, FontWeight.w600, _kText)),
            const SizedBox(height: 10),
            Row(
              children: _metodos.map((m) {
                final (val, label, icon) = m;
                final sel = _metodo == val;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _metodo = val),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? _kPrimary : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? _kPrimary : _kBorder),
                      ),
                      child: Column(
                        children: [
                          Icon(icon, size: 18, color: sel ? Colors.white : _kMuted),
                          const SizedBox(height: 4),
                          Text(label, style: _ts(10, FontWeight.w600, sel ? Colors.white : _kMuted)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Referencia
            Text('Referencia / Comprobante *', style: _ts(13, FontWeight.w600, _kText)),
            const SizedBox(height: 8),
            TextField(
              controller: _refCtrl,
              style: _ts(14, FontWeight.w500, _kText),
              decoration: InputDecoration(
                hintText: 'Ej: REF-20240606-001 o número de transacción',
                hintStyle: _ts(13, FontWeight.w400, _kMuted),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kPrimary, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Notas opcionales
            Text('Notas (opcional)', style: _ts(13, FontWeight.w600, _kText)),
            const SizedBox(height: 8),
            TextField(
              controller: _notasCtrl,
              maxLines: 2,
              style: _ts(14, FontWeight.w500, _kText),
              decoration: InputDecoration(
                hintText: 'Algún detalle adicional del pago…',
                hintStyle: _ts(13, FontWeight.w400, _kMuted),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kPrimary, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Botón enviar
            GestureDetector(
              onTap: _loading ? null : _enviar,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_kPrimary, _kAccent]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _loading
                    ? const Center(child: SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      ))
                    : Text(
                        'Confirmar pago',
                        textAlign: TextAlign.center,
                        style: _ts(15, FontWeight.w700, Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _enviar() async {
    if (_refCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Ingresa la referencia del pago'),
        backgroundColor: Color(0xFFF59E0B),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() => _loading = true);
    final ok = await widget.vm.registrarPago(
      promocionId: widget.promo.id,
      monto: widget.promo.plan.precio,
      metodoPago: _metodo,
      referencia: _refCtrl.text.trim(),
      notas: _notasCtrl.text.trim(),
    );
    if (mounted) {
      setState(() => _loading = false);
      if (ok) Navigator.pop(context);
    }
  }
}

class _DatoRow extends StatelessWidget {
  final String label;
  final String value;
  const _DatoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Text(label, style: _ts(12, FontWeight.w600, _kMuted)),
        const SizedBox(width: 6),
        Text(value, style: _ts(12, FontWeight.w700, _kText)),
      ],
    ),
  );
}
