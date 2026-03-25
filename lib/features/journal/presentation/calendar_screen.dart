import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_repository.dart';
import '../../editor/presentation/create_dream_screen.dart';
import '../../ai_insight/presentation/dream_detail_screen.dart';
import '../domain/dream_entry.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  void _checkGuestAndProceed() {
    final isGuest = ref.read(skipLoginProvider);
    
    if (isGuest) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppTheme.surface : AppTheme.lightSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Diario Protegido', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
          content: Text(
            'Para poder escribir y guardar tus sueños, necesitas tener una cuenta. Es rápido y gratuito.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), height: 1.4, fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Seguir explorando', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ref.read(skipLoginProvider.notifier).state = false;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Crear cuenta', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CreateDreamScreen(selectedDate: _selectedDay ?? _focusedDay),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.surface : AppTheme.lightSurface;
    final textColor = isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary;
    
    List<DreamEntry> dreamsForDay = [];
    if (_selectedDay != null) {
       dreamsForDay = ref.watch(journalProvider.notifier).getDreamsForDay(_selectedDay!);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diario de Sueños'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state = 
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TableCalendar(
                  firstDay: DateTime.utc(2000, 1, 1),
                  lastDay: DateTime.now(), // Evita fechas futuras!
                  focusedDay: _focusedDay,
                  eventLoader: (day) {
                    return ref.watch(journalProvider.notifier).getDreamsForDay(day);
                  },
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                      _selectedDay = null; // Al cambiar el mes, deseleccionamos el día
                    });
                  },
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: const BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    defaultTextStyle: TextStyle(color: textColor),
                    weekendTextStyle: TextStyle(color: textMuted),
                    outsideTextStyle: TextStyle(color: textMuted.withOpacity(0.3)),
                    disabledTextStyle: TextStyle(color: textMuted.withOpacity(0.15)),
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    leftChevronIcon: Icon(Icons.chevron_left, color: textColor),
                    rightChevronIcon: Icon(Icons.chevron_right, color: textColor),
                    titleTextStyle: Theme.of(context).textTheme.titleLarge!.copyWith(color: textColor),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: textMuted),
                    weekendStyle: TextStyle(color: textMuted),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_selectedDay != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sueños del ${_selectedDay!.day}/${_selectedDay!.month}',
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: _selectedDay == null
                ? Center(
                    child: Text(
                      'Selecciona un día en el calendario',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textMuted, height: 1.5),
                    ),
                  )
                : dreamsForDay.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: Center(
                          child: Text(
                            'Aún no has registrado ningún sueño.\n¡Añade múltiples sueños para este día pulsando el +!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: textMuted, height: 1.5),
                          ),
                        ),
                      )
                    : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: dreamsForDay.length,
                    itemBuilder: (ctx, i) {
                      final dream = dreamsForDay[i];
                      return Card(
                        color: surfaceColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: textMuted.withOpacity(0.1)),
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => DreamDetailScreen(dream: dream)),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Sueño #${i+1}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                                    if (dream.insight != null)
                                      const Icon(Icons.auto_awesome, color: AppTheme.accent, size: 16)
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  dream.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: textMuted, height: 1.4),
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _checkGuestAndProceed,
        child: const Icon(Icons.add_rounded, size: 32),
      ),
    );
  }
}
