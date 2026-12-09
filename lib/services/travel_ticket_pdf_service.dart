import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:fofanavoyage/models/ticket_print_settings.dart';

class TravelTicketPrintData {
  final String reference;
  final String qrData;
  final String passengerName;
  final String departure;
  final String destination;
  final String date;
  final String time;
  final int passengerCount;
  final String phone;
  final String amountBase;
  final String taxRate;
  final String taxAmount;
  final String total;
  final String issuerName;
  final String mecefCode;
  final String mecefNim;
  final String mecefCounters;
  final String mecefDate;

  const TravelTicketPrintData({
    required this.reference,
    required this.qrData,
    required this.passengerName,
    required this.departure,
    required this.destination,
    required this.date,
    required this.time,
    required this.passengerCount,
    required this.amountBase,
    required this.taxRate,
    required this.taxAmount,
    required this.total,
    this.phone = '',
    this.issuerName = '',
    this.mecefCode = '',
    this.mecefNim = '',
    this.mecefCounters = '',
    this.mecefDate = '',
  });
}

class TravelTicketPdfService {
  static PdfPageFormat pageFormatFor(TicketPrintSettings settings) =>
      settings.width == '58mm' ? PdfPageFormat.roll57 : PdfPageFormat.roll80;

  Future<Uint8List> buildPdf({
    required TravelTicketPrintData ticket,
    required TicketPrintSettings settings,
  }) async {
    final qrImageData = await QrPainter(
      data: ticket.qrData.isEmpty ? ticket.reference : ticket.qrData,
      version: QrVersions.auto,
      gapless: true,
    ).toImageData(480, format: ui.ImageByteFormat.png);
    if (qrImageData == null) {
      throw Exception('Impossible de préparer le QR code du billet.');
    }

    final qrImage = pw.MemoryImage(qrImageData.buffer.asUint8List());
    final logoImage = await _loadLogo(settings.agencyLogo);
    final pageFormat = pageFormatFor(settings);
    final accent = PdfColor.fromHex(settings.accentColor);
    final hasMecef = ticket.mecefCode.isNotEmpty;
    final cancellationNotice =
        'Annulation possible jusqu\'à ${settings.cancellationDelayDays} jour'
        '${settings.cancellationDelayDays > 1 ? 's' : ''} avant le départ. '
        'Au-delà, une retenue de ${settings.cancellationPenaltyPercent}% '
        'peut être appliquée sur le remboursement.';

    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: pageFormat,
        theme: pw.ThemeData.withFont(
          base: pw.Font.courier(),
          bold: pw.Font.courierBold(),
        ),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _tornEdge(pageFormat.width),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(12.8, 12.8, 12.8, 6.4),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  if (logoImage != null)
                    pw.Center(
                      child: pw.Container(
                        width: 32,
                        height: 32,
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          border: pw.Border.all(color: PdfColors.grey300),
                        ),
                        child: pw.ClipOval(child: pw.Image(logoImage)),
                      ),
                    ),
                  pw.Center(
                    child: pw.Text(
                      settings.agencyName.toUpperCase(),
                      style: pw.TextStyle(
                        color: PdfColors.grey800,
                        fontSize: 9.6,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 0.8),
                  pw.Center(
                    child: pw.Text(
                      hasMecef
                          ? 'FACTURE NORMALISÉE'
                          : (settings.headerText.isEmpty
                                ? settings.title
                                : settings.headerText),
                      style: pw.TextStyle(
                        color: accent,
                        fontSize: 11.2,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  if (settings.showEmetteur)
                    _row('Émetteur', settings.agencyName),
                  if (settings.showContact && settings.telephone.isNotEmpty)
                    _row('Tél', settings.telephone),
                  if (settings.showContact && settings.email.isNotEmpty)
                    _row('Email', settings.email),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'IFU ${settings.ifu}',
                        style: const pw.TextStyle(
                          color: PdfColors.grey600,
                          fontSize: 8,
                        ),
                      ),
                      pw.Text(
                        _formatDate(DateTime.now()),
                        style: const pw.TextStyle(
                          color: PdfColors.grey600,
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                  _dashedLine(),
                  _row('Passager', ticket.passengerName),
                  _routeRow(ticket.departure, ticket.destination),
                  _row('Départ', '${ticket.date} · ${ticket.time}'),
                  _row('Places', '${ticket.passengerCount} place(s)'),
                  if (ticket.phone.isNotEmpty) _row('Tél', ticket.phone),
                  _dashedLine(),
                  _row('Montant HT', ticket.amountBase),
                  _row('Taxe (${ticket.taxRate}%)', ticket.taxAmount),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 4),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'TOTAL TTC',
                          style: pw.TextStyle(
                            color: accent,
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          ticket.total,
                          style: pw.TextStyle(
                            color: accent,
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (settings.showEnregistrePar &&
                      ticket.issuerName.isNotEmpty)
                    _centered(
                      'Facture enregistrée par : ${ticket.issuerName}',
                      PdfColors.grey500,
                      7,
                    ),
                  if (settings.showDgi) ...[
                    pw.SizedBox(height: 6),
                    if (hasMecef)
                      pw.Container(
                        padding: const pw.EdgeInsets.all(6),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.grey100,
                          border: pw.Border.all(color: PdfColors.grey400),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                        child: pw.Column(
                          children: [
                            pw.Text(
                              'ÉLÉMENTS DE SÉCURITÉ DGI',
                              style: pw.TextStyle(
                                color: PdfColors.grey600,
                                fontSize: 7,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            _singleLineRow('CODE', ticket.mecefCode),
                            if (ticket.mecefNim.isNotEmpty)
                              _row('NIM', ticket.mecefNim),
                            if (ticket.mecefCounters.isNotEmpty)
                              _row('COMPTEURS', ticket.mecefCounters),
                            if (ticket.mecefDate.isNotEmpty)
                              _row('DATE', _formatMecefDate(ticket.mecefDate)),
                          ],
                        ),
                      ),
                  ],
                  if (settings.showBarcode) ...[
                    pw.SizedBox(height: 6),
                    pw.Center(
                      child: pw.Container(
                        width: 77.76,
                        height: 77.76,
                        padding: const pw.EdgeInsets.all(6.48),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          border: pw.Border.all(color: PdfColors.grey300),
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(9.6),
                          ),
                        ),
                        child: pw.Image(qrImage, width: 58.32, height: 58.32),
                      ),
                    ),
                    pw.SizedBox(height: 6.4),
                    pw.Center(
                      child: pw.Text(
                        hasMecef
                            ? 'VÉRIFIER SUR EFACTURE.IMPOTS.BJ'
                            : ticket.reference,
                        style: pw.TextStyle(color: accent, fontSize: 6.4),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                  ],
                  pw.SizedBox(height: 6.4),
                  pw.Center(
                    child: pw.Text(
                      settings.footerText,
                      style: const pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ),
                  if (settings.showCancellationNotice) ...[
                    pw.SizedBox(height: 3.2),
                    pw.Center(
                      child: pw.Text(
                        cancellationNotice,
                        textAlign: pw.TextAlign.center,
                        style: const pw.TextStyle(fontSize: 6.4),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _tornEdge(pageFormat.width),
          ],
        ),
      ),
    );

    return document.save();
  }

  Future<pw.MemoryImage?> _loadLogo(String? url) async {
    if (url != null && url.startsWith('http')) {
      try {
        final response = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 5));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          return pw.MemoryImage(response.bodyBytes);
        }
        debugPrint('Logo agence indisponible : HTTP ${response.statusCode}');
      } catch (error) {
        debugPrint('Impossible de charger le logo agence : $error');
      }
    }

    try {
      final logoBytes = await rootBundle.load(
        'assets/images/logo_fofana_no_background.png',
      );
      return pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (error) {
      debugPrint('Logo local du billet indisponible : $error');
      return null;
    }
  }

  pw.Widget _tornEdge(double width) => pw.SizedBox(
    height: 7,
    width: width,
    child: pw.CustomPaint(
      size: PdfPoint(width, 7),
      painter: (canvas, size) {
        const teeth = 16;
        final toothWidth = size.x / teeth;
        canvas
          ..setFillColor(PdfColors.grey400)
          ..moveTo(0, 0);
        for (var index = 0; index < teeth; index++) {
          final x1 = index * toothWidth + toothWidth / 2;
          final x2 = (index + 1) * toothWidth;
          canvas
            ..lineTo(x1, size.y)
            ..lineTo(x2, 0);
        }
        canvas
          ..lineTo(size.x, size.y)
          ..lineTo(0, size.y)
          ..fillPath();
      },
    ),
  );

  pw.Widget _dashedLine() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 5.6),
    child: pw.Container(
      height: 0.8,
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(
            color: PdfColors.grey500,
            width: 0.8,
            style: pw.BorderStyle.dashed,
          ),
        ),
      ),
    ),
  );

  pw.Widget _row(String label, String value, {double fontSize = 8.8}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2.4),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              flex: 5,
              child: pw.Text(
                label,
                style: pw.TextStyle(
                  color: PdfColors.grey500,
                  fontSize: fontSize,
                ),
              ),
            ),
            pw.Expanded(
              flex: 7,
              child: pw.Text(
                value,
                textAlign: pw.TextAlign.right,
                style: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );

  pw.Widget _singleLineRow(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2.4),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Expanded(
          flex: 5,
          child: pw.Text(
            label,
            style: const pw.TextStyle(color: PdfColors.grey500, fontSize: 7.5),
          ),
        ),
        pw.Expanded(
          flex: 7,
          child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  pw.Widget _routeRow(String departure, String destination) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2.4),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Expanded(
          flex: 5,
          child: pw.Text(
            'Trajet',
            style: const pw.TextStyle(color: PdfColors.grey500, fontSize: 7.5),
          ),
        ),
        pw.Expanded(
          flex: 7,
          child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            alignment: pw.Alignment.centerRight,
            child: pw.Row(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Text(
                  departure,
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                  child: pw.SizedBox(
                    width: 10,
                    height: 8,
                    child: pw.CustomPaint(
                      painter: (canvas, size) {
                        canvas
                          ..setStrokeColor(PdfColors.grey800)
                          ..setLineWidth(1)
                          ..moveTo(0, size.y / 2)
                          ..lineTo(size.x - 3, size.y / 2)
                          ..strokePath()
                          ..moveTo(size.x - 5, 1)
                          ..lineTo(size.x, size.y / 2)
                          ..lineTo(size.x - 5, size.y - 1)
                          ..closePath()
                          ..setFillColor(PdfColors.grey800)
                          ..fillPath();
                      },
                    ),
                  ),
                ),
                pw.Text(
                  destination,
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  pw.Widget _centered(String value, PdfColor color, double fontSize) =>
      pw.Center(
        child: pw.Text(
          value,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(color: color, fontSize: fontSize),
        ),
      );

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  String _formatMecefDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
