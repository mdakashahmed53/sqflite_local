import 'package:flutter/material.dart';
import 'package:local_storage/DB/task_database.dart';
import 'package:local_storage/Model/task_model.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  TextEditingController controller = TextEditingController();
  TextEditingController taskUpdateController = TextEditingController();
  List<TaskModel> tasks = [];

  void deleteTaskItem(int index) {
    final deleteItem = tasks[index];
    final deleteIdex = index;
    setState(() {
      tasks.removeAt(index);
    });
  }

  Future<void> refreshTask() async {
    tasks = await TaskDatabase.getTask();
    setState(() {});
  }

  Future<void> addTask() async {
    if (controller.text.isNotEmpty) {
      TaskDatabase.insertTask(TaskModel(title: controller.text, isDone: false));
      controller.clear();
      refreshTask();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please Input')));
    }
  }

  // delete method

  Future<void> deleteTask(int id) async {
    await TaskDatabase.deleteTask(id);
    refreshTask();
  }

  // toggle update

  Future<void> toggleUpdate(TaskModel task) async {
    await TaskDatabase.toggleTaskUpdate(
      TaskModel(id: task.id, title: task.title, isDone: !task.isDone),
    );
    refreshTask();
  }

  // task update method

  Future<void> taskUpdate(TaskModel task) async {
    await TaskDatabase.updateTask(
      TaskModel(
        id: task.id,
        title: taskUpdateController.text,
        isDone: task.isDone,
      ),
    );

    refreshTask();
  }

  // alert Dialoge

  // void showAlertDialoge() {
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: Text('Apni Task Update korun'),
  //         content: TextFormField(
  //           controller: taskUpdateController,
  //           decoration: InputDecoration(border: OutlineInputBorder()),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //             },
  //             child: Text('Cancel'),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               taskUpdate(task)
  //             },
  //             child: Text('Update'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    refreshTask();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Task Manger'), backgroundColor: Colors.blue, centerTitle: true,),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    addTask();
                  },
                  icon: Icon(Icons.add_circle_rounded, size: 30),
                ),
              ],
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Dismissible(
                    key: Key(task.id.toString()),
                    direction: DismissDirection.startToEnd,
                    background: Container(
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(15)
                      ),
                      alignment: Alignment.centerLeft,
                      
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(Icons.delete, color: Colors.white, size: 40),
                      ),
                    ),
                    onDismissed: (_) {
                      deleteTask(task.id!);


                      // ScaffoldMessenger.of(context).showSnackBar(
                      //   SnackBar(
                      //     content: Text(''),
                      //     duration: Duration(seconds: 3),
                      //     action: SnackBarAction(
                      //       label: 'Undo',
                      //       onPressed: () {},
                      //     ),
                      //   ),
                      // );

                      
                        // ১. ডিলিট করার আগে আইটেম এবং তার পজিশন সেভ করে রাখা
                        final deletedItem = tasks[index];
                        final deletedIndex = index;

                        setState(() {
                          tasks.removeAt(index);
                        });

                        // ২. স্ন্যাকবার দেখানো
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${deletedItem.title} task ডিলিট করা হয়েছে"),
                            duration: Duration(seconds: 4), // কতক্ষণ দেখাবে
                            action: SnackBarAction(
                              label: "Undo",
                              onPressed: () {
                                // ৩. ইউজার Undo চাপলে আবার লিস্টে ফিরিয়ে আনা
                                setState(() {
                                  tasks.insert(deletedIndex, deletedItem);
                                });
                              },
                            ),
                          ),
                        );
                      

                    },
                    child: Card(
                      color: const Color.fromARGB(231, 234, 192, 192),
                      child: ListTile(
                        subtitle: Text('${task.id}'),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                        leading: Checkbox(
                          value: task.isDone,
                          onChanged: (_) {
                            toggleUpdate(task);
                          },
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                // TextEditingController taskUpdateController =
                                //     TextEditingController(
                                //       text: task.title
                                //     );

                                taskUpdateController.text = task.title;

                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text('Apni Task Update korun'),
                                      content: TextFormField(
                                        controller: taskUpdateController,

                                        decoration: InputDecoration(
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            taskUpdate(task);
                                            Navigator.pop(context);
                                          },
                                          child: Text('Update'),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              icon: Icon(Icons.edit, size: 30),
                            ),
                            IconButton(
                              onPressed: () {
                                deleteTask(task.id!);
                                // ১. ডিলিট করার আগে আইটেম এবং তার পজিশন সেভ করে রাখা
                                final deletedItem = tasks[index];
                                final deletedIndex = index;

                                setState(() {
                                  tasks.removeAt(index);
                                });

                                // ২. স্ন্যাকবার দেখানো
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("${deletedItem.title} task ডিলিট করা হয়েছে"),
                                    duration: Duration(seconds: 4), // কতক্ষণ দেখাবে
                                    action: SnackBarAction(
                                      label: "Undo",
                                      onPressed: () {
                                        // ৩. ইউজার Undo চাপলে আবার লিস্টে ফিরিয়ে আনা
                                        setState(() {
                                          tasks.insert(deletedIndex, deletedItem);
                                        });
                                      },
                                    ),
                                  ),
                                );


                              },
                              icon: Icon(
                                Icons.delete,
                                size: 30,
                                color: Colors.red,
                              ),
                            ),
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
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(15),
        child: FloatingActionButton(
          onPressed: () {
            addTask();
          },
          child: Icon(Icons.add, size: 30, fontWeight: FontWeight.w500),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    );
  }
}
