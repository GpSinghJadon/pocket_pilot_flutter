import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/expenses_service.dart';
import '../../../../core/services/categories_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> with TickerProviderStateMixin {
  late TabController _tabController;
  final currencyFormatter = NumberFormat.currency(symbol: '\$');
  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'Today', 'This Week', 'This Month'];
  late ExpensesService _expensesService;
  late CategoriesService _categoriesService;
  List<Map<String, dynamic>> _expenses = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // TODO: Replace with your actual baseUrl and accessToken
    _expensesService = ExpensesService();
    _categoriesService = CategoriesService();
    _fetchExpenses();
    _fetchCategories();
  }
  Future<void> _fetchExpenses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      // Map filter to API query params
      String? startDate;
      String? endDate;
      switch (_selectedFilter) {
        case 'Today':
          final today = DateTime.now();
          startDate = DateFormat('yyyy-MM-dd').format(today);
          endDate = startDate;
          break;
        case 'This Week':
          final now = DateTime.now();
          final weekStart = now.subtract(Duration(days: now.weekday - 1));
          startDate = DateFormat('yyyy-MM-dd').format(weekStart);
          endDate = DateFormat('yyyy-MM-dd').format(now);
          break;
        case 'This Month':
          final now = DateTime.now();
          startDate = DateFormat('yyyy-MM-01').format(now);
          endDate = DateFormat('yyyy-MM-dd').format(now);
          break;
      }
      final response = await _expensesService.getExpenses(
        startDate: startDate,
        endDate: endDate,
        page: 1,
        pageSize: 20,
      );
      // Expecting response['expenses'] as list
      final expensesList = response['expenses'] as List<dynamic>? ?? [];
      _expenses = expensesList.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await _categoriesService.getCategories();
      setState(() {
        _categories = categories;
      });
    } catch (e) {
      // Categories are optional, so we don't show error for this
      print('Error fetching categories: $e');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
              _fetchExpenses();
            },
            itemBuilder: (context) => _filterOptions.map((filter) {
              return PopupMenuItem(
                value: filter,
                child: Text(filter),
              );
            }).toList(),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Expenses'),
            Tab(text: 'Categories'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExpensesList(),
          _buildCategoriesView(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddExpenseDialog();
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildExpensesList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }
    return RefreshIndicator(
      onRefresh: _refreshExpenses,
      child: _expenses.isEmpty
          ? const Center(child: Text('No expenses found'))
          : ListView.builder(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              itemCount: _expenses.length,
              itemBuilder: (context, index) {
                final expense = _expenses[index];
                return _buildExpenseItem(expense);
              },
            ),
    );
  }


  Widget _buildExpenseItem(Map<String, dynamic> expense) {
    // Fallbacks for missing fields
    final dateStr = expense['date'] ?? expense['created_at'] ?? '';
    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (_) {
      date = null;
    }
    final amount = (expense['amount'] is num) ? expense['amount'].toDouble() : 0.0;
    final icon = Icons.receipt_long;
    final color = Colors.blue;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppConstants.defaultPadding),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          expense['description'] ?? 'Expense',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${expense['category'] ?? ''} • ${expense['merchant'] ?? ''}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              date != null ? DateFormat('MMM dd, yyyy').format(date) : '',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryColor,
              ),
            ),
          ],
        ),
        trailing: Text(
          '-${currencyFormatter.format(amount)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.expenseColor,
          ),
        ),
        onTap: () {
          _showExpenseDetails(expense);
        },
      ),
    );
  }

  Widget _buildCategoriesView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        return _buildCategoryItem(category);
      },
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    final amount = (category['spent_amount'] ?? category['amount'] ?? 0.0) is num ? 
        (category['spent_amount'] ?? category['amount']).toDouble() : 0.0;
    final budget = (category['budget_amount'] ?? category['budget'] ?? 0.0) is num ? 
        (category['budget_amount'] ?? category['budget']).toDouble() : 0.0;
    final progress = budget > 0 ? amount / budget : 0.0;
    final icon = Icons.category; // Default icon since API won't provide IconData
    final color = Colors.blue; // Default color
    final remaining = budget - amount;
    final transactionCount = category['transaction_count'] ?? category['transactions'] ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category['name']?.toString() ?? category['category_name']?.toString() ?? 'Unknown Category',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${transactionCount} transactions',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      currencyFormatter.format(amount),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.expenseColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${currencyFormatter.format(remaining)} left',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: remaining > 0 ? AppTheme.successColor : AppTheme.errorColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Budget Progress',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}% used',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progress > 1.0 ? AppTheme.errorColor : 
                    progress > 0.8 ? AppTheme.warningColor : 
                    AppTheme.successColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshExpenses() async {
    await _fetchExpenses();
    await _fetchCategories();
  }

  void _showAddExpenseDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Expense'),
        content: const Text('Add expense feature will be available soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showExpenseDetails(Map<String, dynamic> expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (context, scrollController) {
          final dateStr = expense['date'] ?? expense['created_at'] ?? '';
          DateTime? date;
          try {
            date = DateTime.parse(dateStr);
          } catch (_) {
            date = null;
          }
          return Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  'Expense Details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('Description'),
                          subtitle: Text(expense['description'] ?? ''),
                        ),
                        ListTile(
                          title: const Text('Amount'),
                          subtitle: Text(currencyFormatter.format(expense['amount'] ?? 0)),
                        ),
                        ListTile(
                          title: const Text('Category'),
                          subtitle: Text(expense['category']?.toString() ?? ''),
                        ),
                        ListTile(
                          title: const Text('Merchant'),
                          subtitle: Text(expense['merchant']?.toString() ?? ''),
                        ),
                        ListTile(
                          title: const Text('Date'),
                          subtitle: Text(date != null ? DateFormat('MMMM dd, yyyy').format(date) : ''),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}