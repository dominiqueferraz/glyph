part of 'level_book.dart';

class _LevelIndex extends StatefulWidget {
  const _LevelIndex(this.levels, this.attempts, this.records);
  final Map<Level, StarRecord> records;
  final List<Level> levels;
  final Map<Level, Attempt> attempts;

  @override
  State<_LevelIndex> createState() => _LevelIndexState();
}

class _LevelIndexState extends State<_LevelIndex> {
  static const groupSize = 25;
  final search = TextEditingController();
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Widget room(int index) {
    final level = widget.levels[index];
    final attempt = widget.attempts[level];
    final resume =
        attempt != null && attempt.step > 0 && attempt.outcome == null;
    return ListTile(
      onTap: () => Navigator.pop(context, index),
      leading: Text(
        levelNumber(index),
        style: const TextStyle(
          color: amber,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      title: Text(
        level.title,
        style: const TextStyle(
          fontFamily: displayFont,
          color: paper,
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: resume ? const Text('Resume') : null,
      trailing: widget.records[level] != null
          ? CompletionMark(level, widget.records[level]!)
          : const Icon(Icons.play_arrow_rounded, color: amber),
    );
  }

  Widget results() {
    final levels = widget.levels;
    if (query.isEmpty && levels.length > groupSize) {
      return ListView.builder(
        key: const PageStorageKey('ranges'),
        itemCount: (levels.length / groupSize).ceil(),
        itemBuilder: (_, group) {
          final start = group * groupSize;
          final end = math.min(start + groupSize, levels.length) - 1;
          if (start == end) return room(start);
          return ExpansionTile(
            key: PageStorageKey(group),
            title: Text(
              '${levelNumber(start)}–${levelNumber(end)}',
              style: const TextStyle(color: amber, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${levels[start].title} – ${levels[end].title}',
              style: const TextStyle(color: paper),
            ),
            children: [for (var i = start; i <= end; i++) room(i)],
          );
        },
      );
    }
    final number = int.tryParse(query);
    final matches = [
      for (final (index, level) in levels.indexed)
        if (number == index + 1 || level.title.toLowerCase().contains(query))
          index,
    ];
    if (matches.isEmpty) return const Center(child: Text('No matching levels'));
    return ListView.builder(
      key: ValueKey(query),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: matches.length,
      itemBuilder: (_, i) => room(matches[i]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: basalt,
      foregroundColor: paper,
      title: const Text(
        'All levels',
        style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.bold),
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: search,
                  onChanged: (text) =>
                      setState(() => query = text.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Name or level number',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: search.text.isEmpty
                        ? null
                        : ActionButton('Clear search', Icons.close_rounded, () {
                            search.clear();
                            setState(() => query = '');
                          }),
                    filled: true,
                    fillColor: const Color(0xff332926),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(child: results()),
            ],
          ),
        ),
      ),
    ),
  );
}
