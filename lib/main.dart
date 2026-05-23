import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'expense.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(ExpenseAdapter());
  await Hive.openBox<Expense>('expenses');

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box<Expense>('expenses');

  String type = "expense";

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Expense Tracker"),
        centerTitle: true,
      ),

      body: Column(
        children: [

          // INPUT SECTION
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [

                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: "Title",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 10),

                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Amount",
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 10),

                DropdownButton<String>(
                  value: type,
                  isExpanded: true,
                  items: ["income", "expense"]
                      .map((e) =>
                      DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      type = value!;
                    });
                  },
                ),

                SizedBox(height: 10),

                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isEmpty ||
                        amountController.text.isEmpty) return;

                    final data = Expense(
                      title: titleController.text,
                      amount: double.parse(amountController.text),
                      type: type,
                    );

                    box.add(data);

                    titleController.clear();
                    amountController.clear();
                  },
                  child: Text("Add"),
                ),
              ],
            ),
          ),

          // TOTAL INCOME / EXPENSE
          ValueListenableBuilder(
            valueListenable: box.listenable(),
            builder: (context, Box<Expense> box, _) {
              double income = 0;
              double expense = 0;

              for (var item in box.values) {
                if (item.type == "income") {
                  income += item.amount;
                } else {
                  expense += item.amount;
                }
              }

              return Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text("Income: ₹$income",
                        style: TextStyle(
                            color: Colors.green,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Text("Expense: ₹$expense",
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),

          // CHART
          SizedBox(
            height: 200,
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<Expense> box, _) {

                double income = 0;
                double expense = 0;

                for (var item in box.values) {
                  if (item.type == "income") {
                    income += item.amount;
                  } else {
                    expense += item.amount;
                  }
                }

                return PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        value: income,
                        color: Colors.green,
                        title: "Income",
                      ),
                      PieChartSectionData(
                        value: expense,
                        color: Colors.red,
                        title: "Expense",
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // LIST
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<Expense> box, _) {
                if (box.isEmpty) {
                  return Center(child: Text("No Data"));
                }

                return ListView.builder(
                  itemCount: box.length,
                  itemBuilder: (context, index) {
                    final data = box.getAt(index);

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      elevation: 3,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: data!.type == "income"
                              ? Colors.green
                              : Colors.red,
                          child: Icon(
                            data.type == "income"
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          data.title,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(data.type),

                        // EDIT POPUP
                        onTap: () {
                          TextEditingController editTitle =
                          TextEditingController(text: data.title);
                          TextEditingController editAmount =
                          TextEditingController(
                              text: data.amount.toString());

                          showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text("Edit"),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(controller: editTitle),
                                    TextField(
                                      controller: editAmount,
                                      keyboardType: TextInputType.number,
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      data.title = editTitle.text;
                                      data.amount =
                                          double.parse(editAmount.text);
                                      data.save();
                                      Navigator.pop(context);
                                    },
                                    child: Text("Save"),
                                  )
                                ],
                              );
                            },
                          );
                        },

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "₹${data.amount}",
                              style: TextStyle(
                                color: data.type == "income"
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.grey),
                              onPressed: () {
                                box.deleteAt(index);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}