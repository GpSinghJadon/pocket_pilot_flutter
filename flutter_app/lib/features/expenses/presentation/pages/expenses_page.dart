import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    // Apply filter based on selected filter
    final expenses = _getFilteredExpenses();

    return RefreshIndicator(
      onRefresh: _refreshExpenses,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          final expense = expenses[index];
          return _buildExpenseItem(expense);
        },
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredExpenses() {
    final allExpenses = [
      {
        'id': 1,
        'description': 'Grocery Shopping',
        'amount': 85.20,
        'category': 'Food',
        'date': DateTime.now(),
        'merchant': 'Whole Foods',
        'icon': Icons.shopping_cart,
        'color': Colors.green,
      },
      {
        'id': 2,
        'description': 'Gas Station',
        'amount': 45.50,
        'category': 'Transportation',
        'date': DateTime.now().subtract(const Duration(days: 1)),
        'merchant': 'Shell',
        'icon': Icons.local_gas_station,
        'color': Colors.orange,
      },
      {
        'id': 3,
        'description': 'Coffee',
        'amount': 12.80,
        'category': 'Food',
        'date': DateTime.now().subtract(const Duration(days: 1)),
        'merchant': 'Starbucks',
        'icon': Icons.coffee,
        'color': Colors.brown,
      },
      {
        'id': 4,
        'description': 'Movie Tickets',
        'amount': 28.00,
        'category': 'Entertainment',
        'date': DateTime.now().subtract(const Duration(days: 2)),
        'merchant': 'AMC Theater',
        'icon': Icons.movie,
        'color': Colors.purple,
      },
      {
        'id': 5,
        'description': 'Pharmacy',
        'amount': 35.75,
        'category': 'Healthcare',
        'date': DateTime.now().subtract(const Duration(days: 3)),
        'merchant': 'CVS',
        'icon': Icons.local_pharmacy,
        'color': Colors.red,
      },
    ];

    // Apply filter based on _selectedFilter
    switch (_selectedFilter) {
      case 'Today':
        return allExpenses.where((expense) {
          final date = expense['date'] as DateTime;
          final today = DateTime.now();
          return date.year == today.year && 
                 date.month == today.month && 
                 date.day == today.day;
        }).toList();
      case 'This Week':
        return allExpenses.where((expense) {
          final date = expense['date'] as DateTime;
          final now = DateTime.now();
          final weekStart = now.subtract(Duration(days: now.weekday - 1));
          return date.isAfter(weekStart);
        }).toList();
      case 'This Month':
        return allExpenses.where((expense) {
          final date = expense['date'] as DateTime;
          final now = DateTime.now();
          return date.year == now.year && date.month == now.month;
        }).toList();
      default:
        return allExpenses;
    }
  }

  Widget _buildExpenseItem(Map<String, dynamic> expense) {
    final date = expense['date'] as DateTime;
    final amount = expense['amount'] as double;
    final icon = expense['icon'] as IconData;
    final color = expense['color'] as Color;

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
          expense['description'],
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${expense['category']} • ${expense['merchant']}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              DateFormat('MMM dd, yyyy').format(date),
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
    final categories = [
      {
        'name': 'Food',
        'amount': 298.50,
        'budget': 400.00,
        'icon': Icons.restaurant,
        'color': Colors.green,
        'transactions': 8,
      },
      {
        'name': 'Transportation',
        'amount': 185.30,
        'budget': 300.00,
        'icon': Icons.directions_car,
        'color': Colors.orange,
        'transactions': 4,
      },
      {
        'name': 'Entertainment',
        'amount': 156.80,
        'budget': 200.00,
        'icon': Icons.movie,
        'color': Colors.purple,
        'transactions': 6,
      },
      {
        'name': 'Healthcare',
        'amount': 75.40,
        'budget': 150.00,
        'icon': Icons.local_hospital,
        'color': Colors.red,
        'transactions': 2,
      },
      {
        'name': 'Shopping',
        'amount': 234.60,
        'budget': 250.00,
        'icon': Icons.shopping_bag,
        'color': Colors.blue,
        'transactions': 5,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return _buildCategoryItem(category);
      },
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    final amount = category['amount'] as double;
    final budget = category['budget'] as double;
    final progress = amount / budget;
    final icon = category['icon'] as IconData;
    final color = category['color'] as Color;
    final remaining = budget - amount;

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
                        category['name'],
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${category['transactions']} transactions',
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
    // TODO: Implement expense refresh
    await Future.delayed(const Duration(seconds: 1));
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
                // TODO: Add expense details content
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      children: [
                        ListTile(
                          title: const Text('Description'),
                          subtitle: Text(expense['description']),
                        ),
                        ListTile(
                          title: const Text('Amount'),
                          subtitle: Text(currencyFormatter.format(expense['amount'])),
                        ),
                        ListTile(
                          title: const Text('Category'),
                          subtitle: Text(expense['category']),
                        ),
                        ListTile(
                          title: const Text('Merchant'),
                          subtitle: Text(expense['merchant']),
                        ),
                        ListTile(
                          title: const Text('Date'),
                          subtitle: Text(DateFormat('MMMM dd, yyyy').format(expense['date'])),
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