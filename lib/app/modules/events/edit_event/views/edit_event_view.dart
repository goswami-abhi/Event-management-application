import 'package:event_management_system_firebase/import_export.dart';
import 'package:intl/intl.dart';

class EditEventView extends GetView<EditEventController> {
  const EditEventView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text(AppStrings.editEvent),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeInDown(
                child: _buildSectionCard(
                  title: "Basic Information",
                  children: [
                    _buildTextField(
                      controller: controller.titleController,
                      hint: AppStrings.eventTitle,
                      icon: Icons.title_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: controller.descController,
                      hint: AppStrings.eventDescription,
                      icon: Icons.description_outlined,
                      minLines: 5,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FadeInDown(
                delay: const Duration(milliseconds: 200),
                child: _buildSectionCard(
                  title: "Date & Location",
                  children: [
                    _buildDateTimePicker(context),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: controller.locationController,
                      hint: AppStrings.eventLocation,
                      icon: Icons.location_on_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FadeInDown(
                delay: const Duration(milliseconds: 400),
                child: _buildSectionCard(
                  title: "Participation & Pricing",
                  children: [
                    _buildCategoryDropdown(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: controller.maxPartController,
                            hint: AppStrings.maxParticipants,
                            icon: Icons.group_outlined,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTextField(
                            controller: controller.priceController,
                            hint: "Price (Free = 0)",
                            icon: Icons.attach_money_rounded,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Obx(() => ElevatedButton(
                    onPressed: controller.isLoading.value ? null : controller.updateEvent,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppTheme.primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(AppStrings.updateEvent),
                  )),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int? maxLines = 1,
    int? minLines,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppTheme.backgroundColor.withOpacity(0.5),
      ),
    );
  }

  Widget _buildDateTimePicker(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => controller.pickDate(context),
            child: Obx(() => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 20, color: AppTheme.subTextColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          controller.selectedDate.value == null
                              ? AppStrings.eventDate
                              : DateFormat('MMM dd, yyyy').format(controller.selectedDate.value!),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: controller.selectedDate.value == null ? AppTheme.subTextColor : Colors.white,
                              fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => controller.pickTime(context),
            child: Obx(() => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 20, color: AppTheme.subTextColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          controller.selectedTime.value == null
                              ? AppStrings.eventTime
                              : controller.selectedTime.value!.format(context),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: controller.selectedTime.value == null ? AppTheme.subTextColor : Colors.white,
                              fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                )),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    final categories = ['General', 'Music', 'Tech', 'Sports', 'Art', 'Food', 'Business'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Category", style: TextStyle(color: AppTheme.subTextColor, fontSize: 12)),
        const SizedBox(height: 8),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedCategory.value,
                  dropdownColor: AppTheme.cardColor,
                  isExpanded: true,
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(cat, style: const TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) controller.selectedCategory.value = val;
                  },
                ),
              ),
            )),
      ],
    );
  }
}
