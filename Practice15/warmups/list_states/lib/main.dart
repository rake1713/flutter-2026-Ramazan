import 'package:flutter/material.dart';

abstract interface class ItemRepository {
  Future<List<String>> getAll();
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({
    this.fail = false,
    this.empty = false,
    this.delay = const Duration(seconds: 1),
    this.sampleItems = const ['Alpha', 'Beta', 'Gamma'],
    this.errorMessage = 'Failed to load items',
  });

  final bool fail;
  final bool empty;
  final Duration delay;
  final List<String> sampleItems;
  final String errorMessage;

  @override
  Future<List<String>> getAll() async {
    await Future<void>.delayed(delay);
    if (fail) {
      throw StateError(errorMessage);
    }
    if (empty) {
      return const <String>[];
    }
    return List<String>.unmodifiable(sampleItems);
  }
}

enum BranchState {
  loading,
  error,
  empty,
  data,
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);

  final ItemRepository _repository;

  bool loading = false;
  String? error;
  List<String> items = const <String>[];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _repository.getAll();
      items = List<String>.unmodifiable(result);
    } catch (e) {
      error = e.toString();
      items = const <String>[];
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

void main() {
  runApp(const ListStatesApp());
}

class ListStatesApp extends StatelessWidget {
  const ListStatesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = FakeItemRepository(
      fail: false,
      empty: false,
    );
    return MaterialApp(
      home: ItemsScreen(repository: repository),
    );
  }
}

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({
    super.key,
    required this.repository,
  });

  final ItemRepository repository;

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  late final ItemsModel _model;

  @override
  void initState() {
    super.initState();
    _model = ItemsModel(widget.repository)..addListener(_onModelChanged);
    _model.load();
  }

  void _onModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _model.removeListener(_onModelChanged);
    _model.dispose();
    super.dispose();
  }

  BranchState _currentBranch() {
    if (_model.error != null) {
      return BranchState.error;
    }
    if (_model.items.isEmpty) {
      return BranchState.empty;
    }
    return BranchState.data;
  }

  Widget _buildBody() {
    if (_model.loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final branch = _currentBranch();
    return switch (branch) {
      BranchState.loading => const Center(
          child: CircularProgressIndicator(),
        ),
      BranchState.error => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_model.error ?? 'Unknown error'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _model.load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      BranchState.empty => const Center(
          child: Text('No items'),
        ),
      BranchState.data => ListView.builder(
          itemCount: _model.items.length,
          itemBuilder: (context, index) => ListTile(
            title: Text(_model.items[index]),
          ),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
      ),
      body: _buildBody(),
    );
  }
}