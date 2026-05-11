import 'package:event_management_system_firebase/import_export.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      drawer: _buildDrawer(),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInLeft(
                    child: Obx(() => Text(
                      'Hello, ${controller.userModel.value?.name ?? "User"}!',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    )),
                  ),
                  const SizedBox(height: 8),
                  FadeInLeft(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      AppStrings.exploreEvents,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.subTextColor.withOpacity(0.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildStatsRow(),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Events',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      _buildFilterRow(),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Obx(() => controller.filteredEvents.isEmpty 
                      ? _buildEmptyState() 
                      : const SizedBox.shrink()),
                ],
              ),
            ),
          ),
          Obx(() => controller.filteredEvents.isNotEmpty
              ? SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final ev = controller.filteredEvents[index];
                        return FadeInUp(
                          delay: Duration(milliseconds: 100 * index),
                          child: _buildEventCard(ev),
                        );
                      },
                      childCount: controller.filteredEvents.length,
                    ),
                  ),
                )
              : const SliverToBoxAdapter(child: SizedBox.shrink())),
          const SliverToBoxAdapter(child: SizedBox(height: 50)),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(Routes.CREATE_EVENT),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }


  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('All'),
          const SizedBox(width: 8),
          _buildFilterChip('Created'),
          const SizedBox(width: 8),
          _buildFilterChip('Joined'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Obx(() {
      final isSelected = controller.selectedFilter.value == label;
      return GestureDetector(
        onTap: () => controller.selectedFilter.value = label,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : AppTheme.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.subTextColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEventCard(EventModel ev) {

    final seatsLeft = (ev.maxParticipants ?? 0) - (ev.currentParticipants ?? 0);
    
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.EVENT_DETAILS, arguments: ev),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Hero(
              tag: ev.id ?? '',
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryColor.withOpacity(0.2), AppTheme.backgroundColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.event_note, color: AppTheme.primaryColor, size: 30),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ev.title ?? '',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppTheme.subTextColor, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          ev.location ?? '',
                          style: const TextStyle(color: AppTheme.subTextColor, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person_outline, color: AppTheme.primaryColor, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            ev.creatorName ?? 'Organizer',
                            style: const TextStyle(color: AppTheme.subTextColor, fontSize: 11),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: (ev.price ?? 0) == 0 ? Colors.green.withOpacity(0.1) : AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (ev.price ?? 0) == 0 ? "FREE" : "\$${ev.price?.toStringAsFixed(0)}",
                          style: TextStyle(
                            color: (ev.price ?? 0) == 0 ? Colors.greenAccent : AppTheme.primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          ev.category ?? 'General',
                          style: const TextStyle(color: AppTheme.subTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: seatsLeft > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          seatsLeft > 0 ? "$seatsLeft Seats Left" : "Full",
                          style: TextStyle(
                            color: seatsLeft > 0 ? Colors.greenAccent : Colors.redAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {

    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      backgroundColor: AppTheme.backgroundColor,
      elevation: 0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.notes_rounded, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
          onPressed: () {},
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
            child: Obx(() => _buildStatCard(
              title: AppStrings.createdEvents,
              count: controller.userModel.value?.totalEventsCreated?.toString() ?? '0',
              icon: Icons.event_available,
              color: AppTheme.primaryColor,
            )),
        ),
        const SizedBox(width: 16),
        Expanded(
            child: Obx(() => _buildStatCard(
              title: AppStrings.joinedEvents,
              count: controller.userModel.value?.totalEventsJoined?.toString() ?? '0',
              icon: Icons.people_outline,
              color: Colors.purpleAccent,
            )),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 20),
          Text(
            count, 
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.subTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 80),
        Icon(Icons.event_busy_outlined, size: 80, color: AppTheme.subTextColor.withOpacity(0.2)),
        const SizedBox(height: 20),
        const Text(
          AppStrings.noEventsFound,
          style: TextStyle(color: AppTheme.subTextColor),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppTheme.backgroundColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(),
          _buildDrawerItem(Icons.dashboard_rounded, AppStrings.dashboard, () => Get.back()),
          _buildDrawerItem(Icons.person_outline_rounded, AppStrings.profile, () {
            Get.back();
            Get.toNamed(Routes.PROFILE);
          }),
          const Divider(color: Colors.white10, indent: 24, endIndent: 24),
          _buildDrawerItem(Icons.logout_rounded, AppStrings.logout, () => controller.logout(), isDestructive: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }


  Widget _buildDrawerHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 40),
      child: Row(
        children: [
          Obx(() {
            final imageUrl = controller.userModel.value?.profileImage;
            return CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
              backgroundImage: imageUrl != null && imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
              child: imageUrl == null || imageUrl.isEmpty
                  ? Text(
                      (controller.userModel.value?.name ?? "?")[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    )
                  : null,
            );
          }),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                  controller.userModel.value?.name ?? "User",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                )),
                Obx(() => Text(
                  controller.userModel.value?.email ?? "email@example.com",
                  style: const TextStyle(color: AppTheme.subTextColor, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : Colors.white70),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.redAccent : Colors.white, fontWeight: FontWeight.w500),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    );
  }
}
