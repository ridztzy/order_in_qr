import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/common/widgets/app_button.dart';
import '../../../core/common/widgets/app_text_field.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/validators.dart';
import '../controllers/table_controller.dart';
import '../models/table_model.dart';

class TablesPage extends ConsumerStatefulWidget {
  const TablesPage({super.key});

  @override
  ConsumerState<TablesPage> createState() => _TablesPageState();
}

class _TablesPageState extends ConsumerState<TablesPage> {
  bool _showAddSheet = false;
  final TextEditingController _numberController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _editNumberController = TextEditingController();
  final GlobalKey<FormState> _editFormKey = GlobalKey();
  String _searchQuery = '';
  double _appBarElevation = 0;
  final _dummyTables = List.generate(
    6,
    (index) => TableModel(
      id: 'dummy_$index',
      restaurantId: 'dummy_rest',
      tableNumber: '0$index',
      qrUrl: null,
      isActive: true,
    ),
  );

  @override
  void dispose() {
    _numberController.dispose();
    _editNumberController.dispose();
    super.dispose();
  }

  void _showAddTableSheet(BuildContext context) {
    setState(() {
      _showAddSheet = true;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (context) {
        return GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {},
              child: DraggableScrollableSheet(
                initialChildSize: 0.45,
                minChildSize: 0.4,
                maxChildSize: 0.6,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppPallete.getCardColor(context),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),

                            Text(
                              "Tambah Meja Baru",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppPallete.getTextPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Masukkan nomor meja untuk QR code",
                              style: TextStyle(
                                fontSize: 14,
                                color: AppPallete.getTextSecondary(context),
                              ),
                            ),
                            const SizedBox(height: 24),

                            AppTextField(
                              hintText: "Contoh: 12",
                              controller: _numberController,
                              validator: Validators.required,
                              keyboardType: TextInputType.number,
                              label: "Nomor Meja *",
                              prefixIcon: Icons.table_bar,
                            ),
                            const SizedBox(height: 32),

                            Consumer(
                              builder: (context, ref, child) {
                                final isLoading = ref
                                    .watch(tableControllerProvider)
                                    .isLoading;
                                return Column(
                                  children: [
                                    MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppPallete.greenPrimary
                                                  .withOpacity(0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: AppButton(
                                          text: "Simpan Meja",
                                          isLoading: isLoading,
                                          onPressed: isLoading
                                              ? null
                                              : () {
                                                  if (_formKey.currentState!
                                                      .validate()) {
                                                    ref
                                                        .read(
                                                          tableControllerProvider
                                                              .notifier,
                                                        )
                                                        .addTable(
                                                          _numberController
                                                              .text,
                                                          context,
                                                        )
                                                        .then((_) {
                                                          if (mounted) {
                                                            _numberController
                                                                .clear();
                                                          }
                                                        });
                                                  }
                                                },
                                          backgroundColor:
                                              AppPallete.greenPrimary,
                                          textColor: Colors.white,
                                          height: 50,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      height: 50,
                                      child: TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppPallete.getTextSecondary(
                                                context,
                                              ),
                                          minimumSize: const Size(
                                            double.infinity,
                                            50,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: const Text("Batal"),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    ).then((_) {
      setState(() {
        _showAddSheet = false;
      });
    });
  }

  void _showEditTableSheet(BuildContext context, TableModel table) {
    _editNumberController.text = table.tableNumber;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (context) {
        return GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {},
              child: DraggableScrollableSheet(
                initialChildSize: 0.45,
                minChildSize: 0.4,
                maxChildSize: 0.6,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppPallete.getCardColor(context),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Form(
                      key: _editFormKey,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            Text(
                              "Edit Nomor Meja",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppPallete.getTextPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Perbarui nomor meja di bawah",
                              style: TextStyle(
                                fontSize: 14,
                                color: AppPallete.getTextSecondary(context),
                              ),
                            ),
                            const SizedBox(height: 24),
                            AppTextField(
                              hintText: "Contoh: 12",
                              controller: _editNumberController,
                              validator: Validators.required,
                              keyboardType: TextInputType.number,
                              label: "Nomor Meja *",
                              prefixIcon: Icons.table_bar,
                            ),
                            const SizedBox(height: 32),
                            Consumer(
                              builder: (context, ref, child) {
                                final isLoading = ref
                                    .watch(tableControllerProvider)
                                    .isLoading;
                                return Column(
                                  children: [
                                    MouseRegion(
                                      cursor: SystemMouseCursors.click,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppPallete.greenPrimary
                                                  .withOpacity(0.3),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: AppButton(
                                          text: "Simpan Perubahan",
                                          isLoading: isLoading,
                                          onPressed: isLoading
                                              ? null
                                              : () {
                                                  if (_editFormKey.currentState!
                                                      .validate()) {
                                                    ref
                                                        .read(
                                                          tableControllerProvider
                                                              .notifier,
                                                        )
                                                        .updateTable(
                                                          tableId: table.id,
                                                          number:
                                                              _editNumberController
                                                                  .text,
                                                          context: context,
                                                        );
                                                  }
                                                },
                                          backgroundColor:
                                              AppPallete.greenPrimary,
                                          textColor: Colors.white,
                                          height: 50,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      height: 50,
                                      child: TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppPallete.getTextSecondary(
                                                context,
                                              ),
                                          minimumSize: const Size(
                                            double.infinity,
                                            50,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: const Text("Batal"),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _showTableActions(BuildContext context, TableModel table) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppPallete.getCardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        final isActive = table.isActive;
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Meja ${table.tableNumber}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.edit, color: AppPallete.greenPrimary),
                title: Text(
                  "Edit Meja",
                  style: TextStyle(
                    color: AppPallete.getTextPrimary(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showEditTableSheet(context, table);
                },
              ),
              if (isActive)
                ListTile(
                  leading: const Icon(
                    Icons.do_not_disturb_on_outlined,
                    color: Colors.red,
                  ),
                  title: const Text(
                    "Nonaktifkan Meja",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDeleteTable(context, table);
                  },
                )
              else
                ListTile(
                  leading: Icon(Icons.restore, color: AppPallete.greenPrimary),
                  title: Text(
                    "Pulihkan Meja",
                    style: TextStyle(
                      color: AppPallete.getTextPrimary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ref
                        .read(tableControllerProvider.notifier)
                        .restoreTable(tableId: table.id, context: context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteTable(BuildContext context, TableModel table) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Nonaktifkan Meja"),
          content: Text("Nonaktifkan meja '${table.tableNumber}'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ref
                    .read(tableControllerProvider.notifier)
                    .deleteTable(tableId: table.id, context: context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                "Nonaktifkan",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showQRSheet(BuildContext context, TableModel table) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: () {},
              child: DraggableScrollableSheet(
                initialChildSize: 0.7,
                minChildSize: 0.5,
                maxChildSize: 0.9,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppPallete.getCardColor(context),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),

                          Text(
                            "QR Code Meja",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppPallete.getTextPrimary(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Meja ${table.tableNumber}",
                            style: TextStyle(
                              fontSize: 16,
                              color: AppPallete.getTextSecondary(context),
                            ),
                          ),
                          const SizedBox(height: 24),

                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                QrImageView(
                                  data: table.qrUrl ?? 'Error',
                                  version: QrVersions.auto,
                                  size: 220,
                                  backgroundColor: Colors.white,
                                ),
                                const SizedBox(height: 20),
                                Divider(color: Colors.grey.withOpacity(0.3)),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.qr_code_scanner,
                                      color: AppPallete.greenPrimary,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Scan untuk pesan menu",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppPallete.getTextSecondary(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),

                          Row(
                            children: [
                              Expanded(
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppPallete.greenPrimary
                                              .withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      onPressed: () {},
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor:
                                            AppPallete.greenPrimary,
                                        minimumSize: const Size(
                                          double.infinity,
                                          50,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          side: BorderSide(
                                            color: AppPallete.greenPrimary
                                                .withOpacity(0.3),
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.share, size: 20),
                                      label: const Text("Bagikan"),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppPallete.greenPrimary
                                              .withOpacity(0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      onPressed: () => Navigator.pop(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppPallete.greenPrimary,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(
                                          double.infinity,
                                          50,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(Icons.done, size: 20),
                                      label: const Text("Selesai"),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tablesData = ref.watch(tableStreamProvider);
    final bool isLoading = tablesData.isLoading;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: _buildModernAppBar(isLoading),

      floatingActionButton: _buildModernFAB(context),
      body: SafeArea(
        bottom: true,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.pixels > 10 && _appBarElevation == 0) {
              setState(() => _appBarElevation = 1);
            } else if (notification.metrics.pixels <= 10 &&
                _appBarElevation == 1) {
              setState(() => _appBarElevation = 0);
            }
            return false;
          },
          child: RefreshIndicator(
            color: AppPallete.greenPrimary,
            backgroundColor: AppPallete.getCardColor(context),
            displacement: 40,
            strokeWidth: 3,
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 300));
              ref.invalidate(tableStreamProvider);
            },
            child: tablesData.when(
              data: (tables) {
                if (tables.isEmpty) {
                  return _buildEmptyState(context);
                }

                final filteredTables = _filterTables(tables);
                if (filteredTables.isEmpty) {
                  return _buildNoResultsState(context);
                }

                return _buildTablesGrid(filteredTables, isLoading: false);
              },
              error: (err, stack) => _buildErrorState(context, err.toString()),
              loading: () => _buildTablesGrid(_dummyTables, isLoading: true),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildModernAppBar(bool isLoading) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Manajemen Meja",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          Text(
            isLoading ? "Memuat data meja..." : "QR code untuk setiap meja",
            style: TextStyle(
              fontSize: 12,
              color: AppPallete.getTextSecondary(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      centerTitle: false,
      backgroundColor: AppPallete.getCardColor(context),
      elevation: _appBarElevation,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
      ),
      actions: [
        Consumer(
          builder: (context, ref, child) {
            final isLoading = ref.watch(tableControllerProvider).isLoading;
            if (isLoading) {
              return const Padding(
                padding: EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppPallete.greenPrimary.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: TextField(
              enabled: !isLoading,
              decoration: InputDecoration(
                hintText: "Cari nomor meja...",
                prefixIcon: Icon(
                  Icons.search,
                  color: isLoading ? Colors.grey : AppPallete.greenPrimary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]!
                    : Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey,
                        ),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
              ),
              onChanged: (value) =>
                  setState(() => _searchQuery = value.toLowerCase()),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernFAB(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 85),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.translationValues(0, _showAddSheet ? 100 : 0, 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppPallete.greenPrimary.withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          heroTag: "fab_add_table",
          onPressed: () => _showAddTableSheet(context),
          backgroundColor: AppPallete.greenPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          icon: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.9),
                  Colors.white.withOpacity(0.7),
                ],
              ),
            ),
            child: Icon(Icons.add, color: AppPallete.greenPrimary, size: 22),
          ),
          label: const Text(
            "Tambah Meja",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  List<TableModel> _filterTables(List<TableModel> tables) {
    if (_searchQuery.isEmpty) return tables;

    return tables.where((table) {
      return table.tableNumber.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  Widget _buildTablesGrid(List<TableModel> tables, {required bool isLoading}) {
    return Skeletonizer(
      enabled: isLoading,
      effect: ShimmerEffect(
        baseColor: AppPallete.getSkeletonBase(context),
        highlightColor: AppPallete.getSkeletonHighlight(context),
        duration: const Duration(milliseconds: 1500),
      ),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 0.85,
        ),
        itemCount: tables.length,
        itemBuilder: (context, index) {
          final table = tables[index];
          return _buildTableCard(context, table);
        },
      ),
    );
  }

  Widget _buildTableCard(BuildContext context, TableModel table) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          if (!table.isActive) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Meja ini sedang nonaktif.')),
            );
            return;
          }
          _showQRSheet(context, table);
        },
        onLongPress: () => _showTableActions(context, table),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          constraints: const BoxConstraints(
            minHeight: 0,
            maxHeight: double.infinity,
          ),
          decoration: BoxDecoration(
            color: table.isActive
                ? AppPallete.getCardColor(context)
                : AppPallete.getCardColor(context).withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: table.isActive
                  ? AppPallete.greenPrimary.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05,
                ),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!table.isActive)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Nonaktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppPallete.getTextSecondary(context),
                      ),
                    ),
                  ),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: table.isActive
                        ? AppPallete.greenPrimary.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.qr_code_2,
                    size: 28,
                    color: table.isActive
                        ? AppPallete.greenPrimary
                        : AppPallete.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Text(
                    "Meja ${table.tableNumber}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppPallete.getTextPrimary(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    table.isActive ? "Tap untuk QR" : "Nonaktif",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: AppPallete.getTextSecondary(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 500),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.all(30),
              margin: const EdgeInsets.only(bottom: 80),
              decoration: BoxDecoration(
                color: AppPallete.getCardColor(context),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      Theme.of(context).brightness == Brightness.dark
                          ? 0.1
                          : 0.05,
                    ),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppPallete.greenPrimary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.table_bar,
                      size: 50,
                      color: AppPallete.greenPrimary,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    "Belum ada meja",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppPallete.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Tambahkan meja pertama untuk membuat QR code",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppPallete.getTextSecondary(context),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppPallete.greenPrimary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: AppPallete.greenPrimary.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tips_and_updates,
                          color: AppPallete.greenPrimary,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Klik tombol + untuk tambah meja",
                          style: TextStyle(
                            color: AppPallete.greenPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 500),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.all(30),
              margin: const EdgeInsets.only(bottom: 80),
              decoration: BoxDecoration(
                color: AppPallete.getCardColor(context),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      Theme.of(context).brightness == Brightness.dark
                          ? 0.1
                          : 0.05,
                    ),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    "Terjadi Kesalahan",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppPallete.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppPallete.getTextSecondary(context),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: AppPallete.greenPrimary,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: AppPallete.greenPrimary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          ref.invalidate(tableStreamProvider);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                        ),
                        child: const Text(
                          "Coba Lagi",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 500),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.all(30),
              margin: const EdgeInsets.only(bottom: 80),
              decoration: BoxDecoration(
                color: AppPallete.getCardColor(context),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      Theme.of(context).brightness == Brightness.dark
                          ? 0.1
                          : 0.05,
                    ),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search_off,
                      size: 50,
                      color: AppPallete.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    "Meja tidak ditemukan",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppPallete.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Tidak ada meja dengan '$_searchQuery'",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppPallete.getTextSecondary(context),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: AppPallete.greenPrimary,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: AppPallete.greenPrimary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () => setState(() => _searchQuery = ''),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                        ),
                        child: const Text(
                          "Reset Pencarian",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
