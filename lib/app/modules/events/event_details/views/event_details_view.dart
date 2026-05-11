import 'package:event_management_system_firebase/import_export.dart';
import 'package:intl/intl.dart';

class EventDetailsView extends GetView<EventDetailsController> {
  const EventDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('events').doc(controller.event.value.id).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!.exists) {
          controller.event.value = EventModel.fromMap(snapshot.data!.data() as Map<String, dynamic>, snapshot.data!.id);
        }
        
        final ev = controller.event.value;
        final isOwner = ev.createdBy == FirebaseAuth.instance.currentUser?.uid;

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(ev, isOwner),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCategoryAndPrice(ev),
                      const SizedBox(height: 16),
                      _buildMainInfo(ev),
                      const SizedBox(height: 30),
                      _buildParticipationStats(ev),
                      const SizedBox(height: 30),
                      _buildDescription(ev),
                      const SizedBox(height: 30),
                      _buildCreatorInfo(ev),
                      const SizedBox(height: 30),
                      if (isOwner) _buildRegisteredMembers(),
                      const SizedBox(height: 120), // Space for bottom bar
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomSheet: _buildBottomBar(ev, isOwner),
        );
      },
    );
  }

  Widget _buildSliverAppBar(EventModel ev, bool isOwner) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      backgroundColor: AppTheme.backgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: ev.id ?? '',
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.primaryColor.withOpacity(0.8), AppTheme.backgroundColor],
              ),
            ),
            child: const Center(
              child: Icon(Icons.event_available_rounded, size: 80, color: Colors.white24),
            ),
          ),
        ),
      ),
      actions: [
        if (isOwner) ...[
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
            onPressed: () => Get.toNamed(Routes.EDIT_EVENT, arguments: ev),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            onPressed: () => controller.deleteEvent(),
          ),
        ],
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildMainInfo(EventModel ev) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ev.title ?? '',
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -0.5),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            children: [
              _buildInfoRow(Icons.location_on_rounded, ev.location ?? '', "Location"),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Colors.white10, height: 1),
              ),
              _buildInfoRow(Icons.calendar_month_rounded, 
                ev.date != null ? DateFormat('EEEE, MMM dd, yyyy').format(ev.date!) : '', "Date"),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Colors.white10, height: 1),
              ),
              _buildInfoRow(Icons.access_time_filled_rounded, ev.time ?? '', "Time"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryAndPrice(EventModel ev) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
          ),
          child: Text(
            ev.category ?? 'General',
            style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.greenAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.greenAccent.withOpacity(0.2)),
          ),
          child: Text(
            ev.price == 0 ? "FREE" : "\$${ev.price?.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildParticipationStats(EventModel ev) {
    final progress = (ev.currentParticipants ?? 0) / (ev.maxParticipants ?? 1);
    final seatsLeft = (ev.maxParticipants ?? 0) - (ev.currentParticipants ?? 0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Participation", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text(
                "${ev.currentParticipants}/${ev.maxParticipants} Joined",
                style: TextStyle(color: seatsLeft <= 5 ? Colors.orangeAccent : AppTheme.subTextColor, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress > 0.9 ? Colors.redAccent : AppTheme.primaryColor,
              ),
              minHeight: 8,
            ),
          ),
          if (seatsLeft <= 5 && seatsLeft > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text("Only $seatsLeft seats left!", 
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, String label) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppTheme.backgroundColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 20, color: AppTheme.primaryColor),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppTheme.subTextColor, fontSize: 10, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(EventModel ev) {
    return FadeInUp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppStrings.eventDescription, 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          Text(
            ev.description ?? '',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 15, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorInfo(EventModel ev) {
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
              child: Obx(() => Text(
                    (controller.creatorName.value != 'Loading...' && controller.creatorName.value.isNotEmpty)
                        ? controller.creatorName.value[0].toUpperCase()
                        : "?",
                    style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                  )),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Organizer", style: TextStyle(color: AppTheme.subTextColor, fontSize: 12)),
                  Obx(() => Text(
                        controller.creatorName.value,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      )),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildRegisteredMembers() {
    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Registered Members",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.registrations.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text(
                    "No one has registered yet",
                    style: TextStyle(color: AppTheme.subTextColor, fontSize: 14),
                  ),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.registrations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final reg = controller.registrations[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white10,
                        child: Text(
                          (reg.userName ?? "?")[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reg.userName ?? "Unknown",
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              reg.userEmail ?? "",
                              style: const TextStyle(color: AppTheme.subTextColor, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "Joined",
                          style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomBar(EventModel ev, bool isOwner) {

    final seatsLeft = (ev.maxParticipants ?? 0) - (ev.currentParticipants ?? 0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(AppStrings.availableSeats, style: TextStyle(color: AppTheme.subTextColor, fontSize: 12)),
                Text(
                  "$seatsLeft / ${ev.maxParticipants}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 2,
            child: isOwner
                ? const SizedBox.shrink()
                : Obx(() => controller.hasJoined.value
                        ? ElevatedButton(
                            onPressed: controller.isLoading.value ? null : () => controller.cancelRegistration(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent.withOpacity(0.8),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: controller.isLoading.value
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
                                : const Text("Cancel Registration"),
                          )
                        : ElevatedButton(
                            onPressed: controller.isJoining.value || seatsLeft <= 0
                                ? null
                                : () => controller.joinEvent(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: controller.isJoining.value
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))
                                : const Text(AppStrings.joinEvent),
                          )),
          ),

        ],
      ),
    );
  }

  Widget _buildWebsiteLink(EventModel ev) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Event Website", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.language_rounded, color: AppTheme.primaryColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ev.eventUrl ?? '',
                  style: const TextStyle(color: AppTheme.primaryColor, decoration: TextDecoration.underline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTags(EventModel ev) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Tags", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: (ev.tags ?? []).map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Text(
                "#$tag",
                style: const TextStyle(color: AppTheme.subTextColor, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
