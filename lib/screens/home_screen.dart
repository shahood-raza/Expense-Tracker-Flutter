import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/theme_provider.dart'; // Theme Provider lazmi import karein
import '../screens/add_expense_screen.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '../models/expense.dart';
import '../models/category.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final storage = const FlutterSecureStorage();
  String userName = "Loading...";
  String userEmail = "Loading...";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserInfo();
    Provider.of<ExpenseProvider>(context, listen: false).fetchExpenses();
  }

  _loadUserInfo() async {
    String? name = await storage.read(key: 'name');
    String? email = await storage.read(key: 'email');
    setState(() {
      userName = name ?? "User";
      userEmail = email ?? "No Email";
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Error UI jo theme ke mutabiq rang badlega
  Widget _buildErrorUI(String message, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded, size: 80, color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
          const SizedBox(height: 20),
          Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onRetry, 
            icon: const Icon(Icons.refresh),
            label: const Text("Retry"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary, 
              foregroundColor: Colors.white
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.tealAccent,
          indicatorWeight: 4,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          tabs: const [Tab(text: 'By Date'), Tab(text: 'By Category')],
        ),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorScheme.primary, colorScheme.primaryContainer.withBlue(100)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
              accountName: Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              accountEmail: Text(userEmail, style: const TextStyle(color: Colors.white70)),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 45, color: colorScheme.primary),
              ),
            ),
            ListTile(leading: Icon(Icons.dashboard_rounded, color: colorScheme.primary), title: const Text('Dashboard'), onTap: () => Navigator.pop(context)),
            ListTile(leading: Icon(Icons.category_rounded, color: colorScheme.primary), title: const Text('Categories'), onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/manage_categories'); }),
            ListTile(leading: Icon(Icons.sell_rounded, color: colorScheme.primary), title: const Text('Tags'), onTap: () { Navigator.pop(context); Navigator.pushNamed(context, '/manage_tags'); }),
            
            const Divider(indent: 20, endIndent: 20),
            
            // --- DARK MODE TOGGLE ---
            ListTile(
              leading: Icon(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode, color: colorScheme.primary),
              title: const Text('Dark Mode'),
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
              ),
            ),

            const Spacer(),
            const Divider(indent: 20, endIndent: 20),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              onTap: () async {
                await storage.deleteAll();
                if (mounted) Navigator.pushReplacementNamed(context, '/login');
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [buildExpenseByDate(context), buildExpenseByCategory(context)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const AddExpenseScreen())); },
        label: const Text("New Expense"),
        icon: const Icon(Icons.add),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget buildExpenseByDate(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        if (provider.errorMessage.isNotEmpty) return _buildErrorUI(provider.errorMessage, () => provider.fetchExpenses());
        if (provider.expenses.isEmpty) return const Center(child: Text('No Expenses Yet!'));

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: provider.expenses.length,
          itemBuilder: (context, index) {
            final expense = provider.expenses[index];
            String formattedDate = DateFormat('MMM dd, yyyy').format(expense.date);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: Key(expense.id),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) => provider.removeExpense(expense.id),
                background: Container(
                  decoration: BoxDecoration(color: Colors.red[400], borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), 
                  child: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 30)
                ),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: Icon(Icons.account_balance_wallet_rounded, color: Theme.of(context).colorScheme.primary),
                    ),
                    title: Text(expense.payee, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    subtitle: Text('$formattedDate • ${getCategoryNameById(context, expense.categoryId)}'),
                    trailing: Text('Rs ${expense.amount.toInt()}', 
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).colorScheme.primary)),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildExpenseByCategory(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return const Center(child: CircularProgressIndicator());
        if (provider.errorMessage.isNotEmpty) return _buildErrorUI(provider.errorMessage, () => provider.fetchExpenses());
        if (provider.expenses.isEmpty) return const Center(child: Text('No Data Available'));

        var grouped = groupBy(provider.expenses, (Expense e) => e.categoryId);
        List<PieChartSectionData> chartSections = [];
        int colorIndex = 0;
        
        grouped.forEach((catId, list) {
          double total = list.fold(0, (sum, e) => sum + e.amount);
          chartSections.add(PieChartSectionData(
            value: total,
            title: '${getCategoryNameById(context, catId)}\nRs ${total.toInt()}',
            radius: 65,
            color: Colors.primaries[colorIndex % Colors.primaries.length],
            titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
          ));
          colorIndex++;
        });

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text("Spending Overview", textAlign: TextAlign.center, 
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
            ),
            SizedBox(
              height: 250,
              child: PieChart(PieChartData(sections: chartSections, centerSpaceRadius: 50, sectionsSpace: 3)),
            ),
            const SizedBox(height: 20),
            ...grouped.entries.map((entry) {
              String categoryName = getCategoryNameById(context, entry.key);
              double total = entry.value.fold(0.0, (prev, e) => prev + e.amount);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: Icon(Icons.donut_large_rounded, color: Theme.of(context).colorScheme.primary),
                  title: Text(categoryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  trailing: Text("Rs ${total.toInt()}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.primary)),
                  children: entry.value.map((expense) => ListTile(
                    title: Text(expense.payee),
                    trailing: Text("Rs ${expense.amount.toInt()}"),
                    subtitle: Text(DateFormat('MMM dd, yyyy').format(expense.date)),
                  )).toList(),
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }

  String getCategoryNameById(BuildContext context, String categoryId) {
    var category = Provider.of<ExpenseProvider>(context, listen: false)
        .categories
        .firstWhere((cat) => cat.id == categoryId,
          orElse: () => ExpenseCategory(id: 'unknown', name: 'Unknown'),
        );
    return category.name;
  }
}