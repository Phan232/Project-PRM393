import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shop_app/frontend/shared/utils/vietnamese_text.dart';
import 'package:shop_app/frontend/user/symptoms/suggest_medicine_screen.dart';

class SymptomScreen extends StatefulWidget {
  const SymptomScreen({super.key});

  @override
  State<SymptomScreen> createState() =>
      _SymptomScreenState();
}

class _SymptomScreenState
    extends State<SymptomScreen> {

  final controller = TextEditingController();
  final Set<String> selectedSymptoms = {};
  String searchQuery = "";
  bool showAll = false;

  final Color primaryGreen = const Color(0xFF00B050);
  final Color primaryBlue = const Color(0xFF0052CC);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primaryBlue),
        title: Text(
          "Chọn Triệu Chứng",
          style: TextStyle(
            color: primaryBlue,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thanh tìm kiếm phẳng bo góc sâu
              TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.sentences,
                enableSuggestions: true,
                autocorrect: true,
                inputFormatters: VietnameseText.inputFormattersFor(),
                onChanged: (value) {
                  if (VietnameseText.isComposing(controller.value)) {
                    return;
                  }
                  setState(() {
                    searchQuery = value.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: "Nhập hoặc chọn triệu chứng cần tìm...",
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: primaryBlue),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear_rounded, color: Colors.grey.shade400),
                    onPressed: () {
                      setState(() {
                        controller.clear();
                        searchQuery = "";
                      });
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: primaryBlue.withValues(alpha: 0.5), width: 1.5),
                  ),
                ),
              ),

              if (selectedSymptoms.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  "Triệu chứng đã chọn",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: selectedSymptoms.map((symptom) {
                    return Container(
                      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                      decoration: BoxDecoration(
                        color: primaryBlue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: primaryBlue.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            symptom,
                            style: TextStyle(
                              color: primaryBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedSymptoms.remove(symptom);
                              });
                            },
                            child: Icon(
                              Icons.cancel_rounded,
                              color: primaryBlue.withValues(alpha: 0.6),
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 24),

              const Text(
                "Triệu chứng phổ biến",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("symptoms")
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final symptoms = snapshot.data!.docs;
                    final keyword =
                        VietnameseText.normalizeForSearch(searchQuery);
                    final filteredSymptoms = keyword.isEmpty
                        ? symptoms
                        : symptoms.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final name =
                                VietnameseText.normalizeForSearch(data["name"]);
                            return name.contains(keyword);
                          }).toList();
                    final displayedSymptoms = showAll
                        ? filteredSymptoms
                        : filteredSymptoms.take(12).toList();

                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 10,
                            children: displayedSymptoms.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final String name = data["name"] ?? "";
                              final bool isSelected =
                                  selectedSymptoms.contains(name);

                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      selectedSymptoms.remove(name);
                                    } else {
                                      selectedSymptoms.add(name);
                                    }
                                  });
                                },
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected ? primaryBlue.withValues(alpha: 0.08) : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected ? primaryBlue : Colors.grey.shade200,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: isSelected ? primaryBlue : const Color(0xFF4B5563),
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          if (!showAll && filteredSymptoms.length > 12)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      showAll = true;
                                    });
                                  },
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                                  label: const Text("Xem thêm triệu chứng"),
                                  style: TextButton.styleFrom(
                                    foregroundColor: primaryBlue,
                                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final typedSymptom = controller.text.trim();
                    final symptoms = selectedSymptoms.isNotEmpty
                        ? selectedSymptoms.toList()
                        : typedSymptom
                            .split(",")
                            .map((item) => item.trim())
                            .where((item) => item.isNotEmpty)
                            .toList();

                    if (symptoms.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Vui lòng nhập hoặc chọn triệu chứng"),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SuggestMedicineScreen(
                          symptom: symptoms.join(", "),
                          symptoms: symptoms,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.medication_rounded),
                  label: const Text(
                    "Tìm đơn thuốc tư vấn",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
