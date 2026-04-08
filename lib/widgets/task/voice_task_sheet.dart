import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../services/ai_service.dart';
import '../../models/task.dart';
import '../../models/task_list.dart';
import '../app_colors.dart';

class VoiceTaskSheet extends StatefulWidget {
  final List<TaskList> taskLists;
  final String? initialListId;
  final Function(Task) onTaskCreated;

  const VoiceTaskSheet({
    super.key,
    required this.taskLists,
    this.initialListId,
    required this.onTaskCreated,
  });

  @override
  State<VoiceTaskSheet> createState() => _VoiceTaskSheetState();
}

class _VoiceTaskSheetState extends State<VoiceTaskSheet> {
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool _isProcessing = false;
  bool _speechAvailable = false;
  String _spokenText = '';
  String? _errorMessage;
  AiTaskResult? _previewResult;

  // Selected list — user can override AI suggestion
  late String _selectedListId;

  @override
  void initState() {
    super.initState();
    _selectedListId = widget.initialListId ??
        (widget.taskLists.isNotEmpty ? widget.taskLists.first.id : 'personal');
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onError: (e) => setState(() => _errorMessage = 'Lỗi nhận dạng giọng nói: ${e.errorMsg}'),
    );
    setState(() {});
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      if (_spokenText.isNotEmpty) _callAi();
      return;
    }

    setState(() {
      _spokenText = '';
      _errorMessage = null;
      _previewResult = null;
    });

    await _speech.listen(
      onResult: (result) {
        setState(() {
          _spokenText = result.recognizedWords;
        });
        if (result.finalResult && _spokenText.isNotEmpty) {
          _speech.stop();
          setState(() => _isListening = false);
          _callAi();
        }
      },
      localeId: 'vi_VN',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
    );

    setState(() => _isListening = true);
  }

  Future<void> _callAi() async {
    if (_spokenText.isEmpty) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final ai = AiService();
      final result = await ai.parseTaskFromVoice(
        _spokenText,
        taskLists: widget.taskLists,
        defaultListId: _selectedListId,
      );
      setState(() {
        _previewResult = result;
        // Sync selected list with AI suggestion
        _selectedListId = result.listId;
        _isProcessing = false;
      });
    } catch (e) {
      print(e.toString());
      setState(() {
        _errorMessage = 'Không thể phân tích giọng nói. Vui lòng thử lại.\n${e.toString()}';
        _isProcessing = false;
      });
    }
  }

  void _confirmTask() {
    if (_previewResult == null) return;
    final task = Task(
      title: _previewResult!.title,
      date: _previewResult!.date,
      note: _previewResult!.note,
      listId: _selectedListId,
    );
    widget.onTaskCreated(task);
    Navigator.pop(context);
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$day/$month/${dt.year}  $hour:$minute";
  }

  TaskList? get _selectedTaskList {
    try {
      return widget.taskLists.firstWhere((l) => l.id == _selectedListId);
    } catch (_) {
      return widget.taskLists.isNotEmpty ? widget.taskLists.first : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.greyBorder,
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          const SizedBox(height: 20),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.mic, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                "Thêm việc bằng giọng nói",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── List selector (always visible) ──────────────────────────────
          if (widget.taskLists.isNotEmpty) _buildListSelector(),

          const SizedBox(height: 20),

          if (!_speechAvailable)
            const _InfoBox(
              icon: Icons.warning_amber_rounded,
              color: Color(0xFFFFF3E0),
              iconColor: Color(0xFFE65100),
              text: 'Thiết bị không hỗ trợ nhận dạng giọng nói hoặc chưa cấp quyền micro.',
            )
          else ...[
            // Mic button
            GestureDetector(
              onTap: _isProcessing ? null : _toggleListening,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _isListening ? AppColors.danger : AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (_isListening ? AppColors.danger : AppColors.primary)
                          .withOpacity(0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.stop_rounded : Icons.mic,
                  color: AppColors.white,
                  size: 34,
                ),
              ),
            ),

            const SizedBox(height: 14),

            Text(
              _isListening
                  ? 'Đang nghe... (nhấn để dừng)'
                  : _isProcessing
                      ? 'AI đang xử lý...'
                      : 'Nhấn để bắt đầu nói',
              style: TextStyle(
                fontSize: 13,
                color: _isListening ? AppColors.danger : AppColors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),

            // Spoken text preview
            if (_spokenText.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.greyLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.greyBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bạn đã nói:',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _spokenText,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),

            // Processing indicator
            if (_isProcessing) ...[
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Đang phân tích bằng AI...',
                    style: TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                ],
              ),
            ],

            // Error
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              _InfoBox(
                icon: Icons.error_outline,
                color: const Color(0xFFFFEBEE),
                iconColor: AppColors.danger,
                text: _errorMessage!,
              ),
            ],

            // AI result preview
            if (_previewResult != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI đã tạo công việc:',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Title
                    Row(
                      children: [
                        const Icon(Icons.task_alt, size: 15, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _previewResult!.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Date
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 14, color: AppColors.grey),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(_previewResult!.date),
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    // Note
                    if (_previewResult!.note != null && _previewResult!.note!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.notes, size: 14, color: AppColors.grey),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _previewResult!.note!,
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    // AI-suggested list badge
                    Row(
                      children: [
                        const Icon(Icons.folder_outlined, size: 14, color: AppColors.grey),
                        const SizedBox(width: 6),
                        Text(
                          'AI gợi ý: ',
                          style: const TextStyle(fontSize: 12, color: AppColors.grey),
                        ),
                        _ListBadge(
                          taskList: _selectedTaskList,
                          small: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Override list selector after AI result
              const SizedBox(height: 12),
              _buildListSelectorCompact(label: 'Thay đổi danh sách:'),

              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _previewResult = null;
                        _spokenText = '';
                      }),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: AppColors.greyBorder),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'Thử lại',
                        style: TextStyle(color: AppColors.black, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _confirmTask,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'Xác nhận lưu',
                        style: TextStyle(
                            color: AppColors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  /// Primary list selector shown at top (before recording)
  Widget _buildListSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thêm vào danh sách:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.grey,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.taskLists.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final list = widget.taskLists[index];
              final isSelected = list.id == _selectedListId;
              return GestureDetector(
                onTap: () => setState(() => _selectedListId = list.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? list.color.withOpacity(0.15) : AppColors.greyLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? list.color : AppColors.greyBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: list.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        list.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? list.color : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Compact list selector shown below AI result (for quick override)
  Widget _buildListSelectorCompact({String? label}) {
    return Row(
      children: [
        if (label != null) ...[
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.taskLists.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final list = widget.taskLists[index];
                final isSelected = list.id == _selectedListId;
                return GestureDetector(
                  onTap: () => setState(() => _selectedListId = list.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? list.color.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? list.color : AppColors.greyBorder,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: list.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          list.title,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected ? list.color : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ── Small badge to show a list name with its color dot ──────────────────────
class _ListBadge extends StatelessWidget {
  final TaskList? taskList;
  final bool small;

  const _ListBadge({this.taskList, this.small = false});

  @override
  Widget build(BuildContext context) {
    if (taskList == null) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: taskList!.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: taskList!.color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: small ? 6 : 8,
            height: small ? 6 : 8,
            decoration: BoxDecoration(color: taskList!.color, shape: BoxShape.circle),
          ),
          SizedBox(width: small ? 4 : 6),
          Text(
            taskList!.title,
            style: TextStyle(
              fontSize: small ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: taskList!.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String text;

  const _InfoBox({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: AppColors.black),
            ),
          ),
        ],
      ),
    );
  }
}
