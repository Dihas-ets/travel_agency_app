part of 'pages_colis.dart';

class ParcelMenuContent extends StatelessWidget {
  const ParcelMenuContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 6, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ParcelIntroCard(),
          const SizedBox(height: 14),
          _ParcelActionsGrid(
            onSendParcel: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const SendParcelPage(),
              );
            },
            onTrackParcel: () => _openTrackingPage(context),
            onInitiations: () => _openPendingParcels(context),
            onMyParcels: () => _openMyParcels(context),
          ),
        ],
      ),
    );
  }

  void _openPendingParcels(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ColisAttentePage(
          initialTabIndex: 1,
          filterClientParcels: true,
        ),
      ),
    );
  }

  void _openMyParcels(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ColisAttentePage(
          initialTabIndex: 0,
          filterClientParcels: true,
        ),
      ),
    );
  }

  void _openTrackingPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ClientParcelTrackingPage(
          onOpenParcel: (colis) => showParcelTrackingResult(context, colis),
          onSearchReference: ({String? initialReference}) =>
              openTrackParcelDialog(
                context,
                initialReference: initialReference,
              ),
        ),
      ),
    );
  }

  void openTrackParcelDialog(BuildContext context, {String? initialReference}) {
    final controller = TextEditingController(text: initialReference);
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: _fofanaGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.manage_search_rounded,
                          color: _fofanaGreen,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Suivre un colis',
                        style: TextStyle(
                          color: _deepBlue,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Entrez le numéro de référence du colis (ex: FV-COLIS-...)',
                    style: TextStyle(
                      color: Color(0xFF5F6B86),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    style: const TextStyle(
                      color: _deepBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: InputDecoration(
                      hintText: 'ex: FV-COLIS-20260924-0001',
                      prefixIcon: const Icon(
                        Icons.qr_code_rounded,
                        color: _fofanaGreen,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FBFF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE1E4EC)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE1E4EC)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: _fofanaGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: isLoading
                          ? null
                          : () async {
                              final ref = controller.text.trim();
                              if (ref.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Veuillez saisir une référence valide.',
                                    ),
                                    backgroundColor: _logoRed,
                                  ),
                                );
                                return;
                              }

                              setModalState(() => isLoading = true);

                              try {
                                final colis = await ColisService().showColis(
                                  ref,
                                );
                                setModalState(() => isLoading = false);
                                if (!context.mounted) return;

                                if (colis != null) {
                                  Navigator.pop(modalContext);
                                  showParcelTrackingResult(context, colis);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Colis introuvable avec la référence "$ref".',
                                      ),
                                      backgroundColor: _logoRed,
                                    ),
                                  );
                                }
                              } catch (e) {
                                setModalState(() => isLoading = false);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Erreur de recherche : ${e.toString().replaceFirst('Exception: ', '')}',
                                    ),
                                    backgroundColor: _logoRed,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _fofanaGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.search_rounded),
                      label: Text(
                        isLoading ? 'Recherche...' : 'Rechercher',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void showParcelTrackingResult(BuildContext context, ColisModel colis) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        String statusLabel;
        Color statusColor;

        switch (colis.statut) {
          case 'brouillon':
            statusLabel = 'Pré-enregistré';
            statusColor = Colors.orange;
            break;
          case 'a_expedier':
            statusLabel = 'À expédier';
            statusColor = _fofanaGreen;
            break;
          case 'en_transit':
            statusLabel = 'En transit';
            statusColor = Colors.blue;
            break;
          case 'arrive':
            statusLabel = 'Arrivé à destination';
            statusColor = Colors.purple;
            break;
          case 'livre':
            statusLabel = 'Livré';
            statusColor = _fofanaGreen;
            break;
          default:
            statusLabel = colis.statut;
            statusColor = Colors.grey;
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Détails du colis',
                          style: TextStyle(
                            color: _deepBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          colis.reference,
                          style: const TextStyle(
                            color: _fofanaGreen,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'ÉTAPES DU COLIS',
                  style: TextStyle(
                    color: Color(0xFF5F6B86),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 12),
                _ParcelTrackingProgress(status: colis.statut),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FBFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE1E4EC)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Trajet :',
                            style: TextStyle(
                              color: Color(0xFF5F6B86),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${colis.agenceDepotNom ?? "Départ"} → ${colis.agenceRetraitNom ?? "Arrivée"}',
                            style: const TextStyle(
                              color: _deepBlue,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Expéditeur :',
                            style: TextStyle(
                              color: Color(0xFF5F6B86),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            colis.expediteurNom?.isNotEmpty == true
                                ? colis.expediteurNom!
                                : (colis.expediteurTel ?? '--'),
                            style: const TextStyle(
                              color: _deepBlue,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Destinataire :',
                            style: TextStyle(
                              color: Color(0xFF5F6B86),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            colis.destinataireNom?.isNotEmpty == true
                                ? colis.destinataireNom!
                                : (colis.destinataireTel ?? '--'),
                            style: const TextStyle(
                              color: _deepBlue,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Montant :',
                            style: TextStyle(
                              color: Color(0xFF5F6B86),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            colis.montant > 0
                                ? '${colis.montant.toStringAsFixed(0)} FCFA'
                                : 'En attente de calcul',
                            style: const TextStyle(
                              color: _logoRed,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Paiement :',
                            style: TextStyle(
                              color: Color(0xFF5F6B86),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            colis.statutPaiement == 'payé'
                                ? 'Payé (${colis.modePaiement})'
                                : 'Non payé',
                            style: TextStyle(
                              color: colis.statutPaiement == 'payé'
                                  ? _fofanaGreen
                                  : Colors.orange,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      if (colis.statut == 'annule') ...[
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Remboursement :',
                              style: TextStyle(
                                color: Color(0xFF5F6B86),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              colis.statutPaiement != 'payé'
                                  ? 'Aucun remboursement requis'
                                  : switch (colis.refundStatus?.toLowerCase()) {
                                      'succeeded' || 'oui' => 'Effectué',
                                      'processing' || 'pending' => 'En cours',
                                      'manual' => 'À traiter manuellement',
                                      'failed' => 'Échec - à vérifier',
                                      'non' => 'Non effectué',
                                      _ => 'À vérifier',
                                    },
                              style: const TextStyle(
                                color: _deepBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        if (colis.refundAmount > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Montant à rembourser :',
                                style: TextStyle(
                                  color: Color(0xFF5F6B86),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${colis.refundAmount.toStringAsFixed(0)} FCFA',
                                style: const TextStyle(
                                  color: _deepBlue,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _deepBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Fermer',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ClientParcelTrackingPage extends StatefulWidget {
  final String? initialReference;
  final ValueChanged<ColisModel> onOpenParcel;
  final void Function({String? initialReference}) onSearchReference;

  const ClientParcelTrackingPage({
    super.key,
    this.initialReference,
    required this.onOpenParcel,
    required this.onSearchReference,
  });

  @override
  State<ClientParcelTrackingPage> createState() =>
      _ClientParcelTrackingPageState();
}

class _ClientParcelTrackingPageState extends State<ClientParcelTrackingPage> {
  List<ColisModel> _parcels = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadHistory();

    final reference = widget.initialReference?.trim();
    if (reference != null && reference.isNotEmpty && reference != '--') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onSearchReference(initialReference: reference);
        }
      });
    }
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final parcels = await ColisService().getHistoriqueClient();
      parcels.sort((a, b) {
        final dateA = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final dateB = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return dateB.compareTo(dateA);
      });
      if (!mounted) return;
      setState(() {
        _parcels = parcels;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FF),
      appBar: AppBar(
        title: const Text(
          'Suivre mes colis',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _deepBlue,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE7EAF1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Retrouvez l’avancement de vos envois',
                    style: TextStyle(
                      color: _deepBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Actualisez la liste ou recherchez un colis avec sa référence.',
                    style: TextStyle(
                      color: Color(0xFF68738A),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => widget.onSearchReference(),
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Suivre avec une référence'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _fofanaGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mes envois',
                  style: TextStyle(
                    color: _deepBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (!_isLoading && _loadError == null)
                  Text(
                    '${_parcels.length} colis',
                    style: const TextStyle(
                      color: Color(0xFF7B8498),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (_isLoading)
              const SizedBox(
                height: 150,
                child: Center(
                  child: CircularProgressIndicator(color: _fofanaGreen),
                ),
              )
            else if (_loadError != null)
              _TrackingMessageCard(
                icon: Icons.cloud_off_rounded,
                message: _loadError!,
                actionLabel: 'Réessayer',
                onAction: _loadHistory,
              )
            else if (_parcels.isEmpty)
              _TrackingMessageCard(
                icon: Icons.inventory_2_outlined,
                message: 'Aucun colis lié à votre compte pour le moment.',
                actionLabel: 'Rechercher par référence',
                onAction: () => widget.onSearchReference(),
              )
            else
              ..._parcels.map(
                (parcel) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ClientParcelTrackingCard(
                    parcel: parcel,
                    onTap: () => widget.onOpenParcel(parcel),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ClientParcelTrackingCard extends StatelessWidget {
  final ColisModel parcel;
  final VoidCallback onTap;

  const _ClientParcelTrackingCard({required this.parcel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = _parcelStatusColor(parcel.statut);
    final departure = parcel.agenceDepotNom ?? 'Départ non indiqué';
    final arrival = parcel.agenceRetraitNom ?? 'Arrivée non indiquée';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE7EAF1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      parcel.reference,
                      style: const TextStyle(
                        color: _deepBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _parcelStatusLabel(parcel.statut),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '$departure  →  $arrival',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF59657C),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    parcel.isPaid
                        ? Icons.check_circle_outline_rounded
                        : Icons.schedule_rounded,
                    size: 15,
                    color: parcel.isPaid ? _fofanaGreen : Colors.orange,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    parcel.isPaid ? 'Paiement reçu' : 'Paiement en attente',
                    style: TextStyle(
                      color: parcel.isPaid ? _fofanaGreen : Colors.orange,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: Color(0xFF929AAD),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackingMessageCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _TrackingMessageCard({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7EAF1)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: const Color(0xFF7B8498)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF59657C),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _ParcelTrackingProgress extends StatelessWidget {
  final String status;

  const _ParcelTrackingProgress({required this.status});

  static const _steps = [
    ('brouillon', 'Demande enregistrée'),
    ('a_expedier', 'Prêt à être expédié'),
    ('en_transit', 'En transit'),
    ('arrive', 'Arrivé à destination'),
    ('livre', 'Livré'),
  ];

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = status.trim().toLowerCase();
    final currentIndex = _steps.indexWhere(
      (step) => step.$1 == normalizedStatus,
    );
    if (currentIndex < 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.red),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                _parcelStatusLabel(status),
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(_steps.length, (index) {
        final isComplete = index < currentIndex;
        final isCurrent = index == currentIndex;
        final color = index <= currentIndex
            ? _fofanaGreen
            : const Color(0xFFD8DDE7);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index <= currentIndex
                          ? _fofanaGreen
                          : Colors.white,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: Icon(
                      isComplete ? Icons.check_rounded : Icons.circle,
                      size: isComplete ? 15 : 8,
                      color: index <= currentIndex
                          ? Colors.white
                          : const Color(0xFFD8DDE7),
                    ),
                  ),
                  if (index < _steps.length - 1)
                    Container(
                      width: 2,
                      height: 22,
                      color: index < currentIndex
                          ? _fofanaGreen
                          : const Color(0xFFD8DDE7),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3, bottom: 13),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _steps[index].$2,
                        style: TextStyle(
                          color: index <= currentIndex
                              ? _deepBlue
                              : const Color(0xFF929AAD),
                          fontSize: 12,
                          fontWeight: isCurrent
                              ? FontWeight.w900
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isCurrent)
                      const Text(
                        'En cours',
                        style: TextStyle(
                          color: _fofanaGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

String _parcelStatusLabel(String status) {
  switch (status.trim().toLowerCase()) {
    case 'brouillon':
      return 'Demande enregistrée';
    case 'a_expedier':
      return 'Prêt à être expédié';
    case 'en_transit':
      return 'En transit';
    case 'arrive':
      return 'Arrivé à destination';
    case 'livre':
      return 'Livré';
    case 'annule':
    case 'annulé':
      return 'Annulé';
    case 'perdu':
      return 'Colis signalé perdu';
    default:
      return status;
  }
}

Color _parcelStatusColor(String status) {
  switch (status.trim().toLowerCase()) {
    case 'brouillon':
      return Colors.orange;
    case 'a_expedier':
      return _fofanaGreen;
    case 'en_transit':
      return Colors.blue;
    case 'arrive':
      return Colors.deepPurple;
    case 'livre':
      return _fofanaGreen;
    case 'annule':
    case 'annulé':
    case 'perdu':
      return Colors.red;
    default:
      return Colors.blueGrey;
  }
}

class _ParcelIntroCard extends StatelessWidget {
  const _ParcelIntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _fofanaGreen.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: _fofanaGreen.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _fofanaGreen.withValues(alpha: 0.18)),
            ),
            child: const Icon(
              Icons.local_shipping_rounded,
              color: _fofanaGreen,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gestion des colis',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _logoRed,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Envoyez, suivez et retrouvez rapidement vos opérations.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF5F6B86),
                    fontSize: 13.2,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
