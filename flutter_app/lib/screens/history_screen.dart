import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/diagnosis_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/diagnosis_card.dart';
import '../utils/constants.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final diagProvider = context.watch<DiagnosisProvider>();
    final history = diagProvider.history;

    return Scaffold(
      backgroundColor: AppConstants.backgroundLight,
      appBar: AppBar(
        title: Text(lang.str('history_title')),
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textDark,
        elevation: 0,
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: AppConstants.severityHigh),
              onPressed: () {
                // Delete all (could add confirm dialog)
                diagProvider.clearHistory(null);
              },
              tooltip: lang.str('clear_all'),
            ),
        ],
      ),
      body: diagProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : history.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history, size: 80, color: Colors.grey.withOpacity(0.3)),
                        const SizedBox(height: 16),
                        Text(
                          lang.str('no_history'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppConstants.textGrey, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.paddingMD),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final diagnosis = history[index];
                    return Dismissible(
                      key: Key(diagnosis.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AppConstants.severityHigh,
                          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        diagProvider.deleteDiagnosis(diagnosis.id, null);
                      },
                      child: DiagnosisCard(
                        diagnosis: diagnosis,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ResultScreen(diagnosis: diagnosis),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
