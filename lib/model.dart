import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dashboard.dart';
import 'update.dart';

class Model extends StatelessWidget {
  final dynamic list;

  const Model({super.key, required this.list});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: list == null ? 0 : list.length,
      itemBuilder: (context, index) {
        var item = list[index];

        var name = item["pname"] ?? item["ProductName"] ?? item["name"] ?? item["p_name"] ?? "Untitled";
        var des = item["pdes"] ?? item["Description"] ?? item["des"] ?? item["p_des"] ?? item["description"] ?? "No description available";
        var price = item["pprice"] ?? item["Price"] ?? item["price"] ?? item["p_price"] ?? "0.00";
        var pid = item["pid"] ?? item["ProductID"] ?? item["id"] ?? item["p_id"] ?? "";

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // Product Icon Placeholder
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: const Icon(Icons.inventory_2_outlined, color: Colors.white70, size: 28),
                    ),
                    const SizedBox(width: 16),
                    
                    // Product Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            des.toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 13,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "\$${price.toString()}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Actions
                    Column(
                      children: [
                        _actionButton(
                          icon: Icons.edit_rounded,
                          color: Colors.white.withOpacity(0.7),
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (context, anim, secAnim) => Update(
                                  pid: pid,
                                  pname: name,
                                  pprice: price,
                                  pd: des,
                                ),
                                transitionsBuilder: (context, anim, secAnim, child) =>
                                    FadeTransition(opacity: anim, child: child),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _actionButton(
                          icon: Icons.delete_outline_rounded,
                          color: Colors.redAccent.withOpacity(0.7),
                          onTap: () async {
                            // Confirm Delete
                            bool confirm = await _showDeleteDialog(context);
                            if (confirm) {
                              var url = "https://shivaay.us.cc/task/delete.php";
                              var url2 = Uri.parse(url);
                              await http.post(
                                url2,
                                body: {
                                  "pid": pid.toString(),
                                  "id": pid.toString(),
                                  "ProductID": pid.toString(),
                                },
                              );

                              if (context.mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => const Dashboard()),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _actionButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Future<bool> _showDeleteDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: Colors.white.withOpacity(0.1))),
          title: const Text("Delete Product?", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w300)),
          content: Text("This action cannot be undone.", style: TextStyle(color: Colors.white.withOpacity(0.6), fontWeight: FontWeight.w300)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("CANCEL", style: TextStyle(color: Colors.white70, letterSpacing: 1)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("DELETE", style: TextStyle(color: Colors.redAccent, letterSpacing: 1)),
            ),
          ],
        ),
      ),
    ) ?? false;
  }
}
