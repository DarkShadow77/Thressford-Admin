import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thressford_admin/app/view/widgets/buttons/theme_toggle.dart';
import 'package:thressford_admin/core/constants/navigators/route_name.dart';
import 'package:thressford_admin/features/settings/presentation/bloc/admin_bloc.dart';

import '../../../../../app/styles/text_styles.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../app/theme/bloc/theme_bloc.dart';
import '../../../../app/view/widgets/thessford_icon.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/utils/helpers.dart';
import '../../../referral_management/presentation/bloc/referral_bloc.dart';
import '../../../settings/data/models/admin_enum.dart';
import '../../../settings/presentation/widgets/warning_dialog.dart';
import '../../../user_management/presentation/bloc/users_bloc.dart';
import '../../../withdrawal_request/presentation/bloc/transaction_bloc.dart';
import '../bloc/dashboard_bloc.dart';
import '../../../../app/view/widgets/motion/motion.dart';
import '../../../../app/view/widgets/state/empty_state.dart';
import '../../../../app/view/widgets/loading/skeleton.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  AdminRole currentRole = AdminRole.admin;

  @override
  void initState() {
    super.initState();
    final profileBloc = context.read<DashboardBloc>();
    profileBloc.add(GetOverviewEvent());
    context.read<UsersBloc>().add(GetAllUsersEvent());
    context.read<ReferralBloc>().add(GetAllReferralEvent());
    context.read<AdminBloc>().add(GetAllAdminEvent());
    context.read<TransactionBloc>().add(GetAllTransactionEvent());
    final userProfile = profileBloc.state.profile;
    currentRole = userProfile.role;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeMode>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 20.w,
            automaticallyImplyLeading: false,
            toolbarHeight: kToolbarHeight + 20.h,
            title: Row(
              spacing: 16.w,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ThessfordIcon(
                  width: 40,
                  height: 40,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                  radius: 15,
                ),
                Expanded(
                  child: Column(
                    spacing: 4.h,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: "Admin Portal",
                          style: TextStyles.bodySemiBold16(context),
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          text: "Dashboard",
                          style: TextStyles.bodyRegular16(
                            context,
                            opacity: .65,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ThemeToggle(),
              ],
            ),
            centerTitle: false,
          ),
          body: SafeArea(
            child: CustomScrollView(
              physics: BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate(
                      staggered([
                        SizedBox(height: 24.h),
                        OverviewWidget(),
                        SizedBox(height: 32.h),
                        RichText(
                          text: TextSpan(
                            text: "Quick Actions",
                            style: TextStyles.bodyMedium16(context),
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Wrap(
                          spacing: 12.w,
                          runSpacing: 12.h,
                          crossAxisAlignment: WrapCrossAlignment.start,
                          alignment: WrapAlignment.center,
                          children: quickActions.indexed.map((item) {
                            final (index, e) = item;
                            final route = e["route"] as String;
                            final hasAccess = currentRole.canAccess(route);
                            return Entrance(
                              index: index + 2,
                              child: SizedBox(
                                width: (AppSize.width - 40.w - 24.w) / 3,
                                child: QuickAction(
                                  icon: e["icon"] as String,
                                  text: e["title"] as String,
                                  isIcon: e["isIcon"] as bool,
                                  route: route,
                                  hasAccess: hasAccess,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 24.h),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> quickActions = [
    {
      "title": "User Management",
      "icon": AssetsSvgIcons.userGroup,
      "route": RouteName.userManagementPage,
      "isIcon": false,
    },
    {
      "title": "Referrals",
      "icon": AssetsSvgIcons.stickyNote,
      "route": RouteName.referralManagementPage,
      "isIcon": false,
    },
    {
      "title": "Referral Approval",
      "icon": AssetsSvgIcons.pound,
      "route": RouteName.submissionPage,
      "isIcon": true,
    },
    {
      "title": "Payments",
      "icon": AssetsSvgIcons.checkCircle,
      "route": RouteName.paymentPage,
      "isIcon": false,
    },
    {
      "title": "Reports",
      "icon": AssetsSvgIcons.rise,
      "route": RouteName.reportPage,
      "isIcon": false,
    },
    {
      "title": "Settings",
      "icon": AssetsSvgIcons.settings,
      "route": RouteName.settingsPage,
      "isIcon": false,
    },
    {
      "title": "Withdrawal Request",
      "icon": AssetsSvgIcons.pound,
      "route": RouteName.withdrawalRequestPage,
      "isIcon": false,
    },
  ];
}

class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.text,
    required this.icon,
    required this.route,
    this.isIcon = false,
    this.hasAccess = true,
  });

  final String text;
  final String icon;
  final String route;
  final bool isIcon;
  final bool hasAccess;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: Opacity(
        opacity: hasAccess ? 1.0 : 0.4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: surfaceColor(),
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                offset: Offset(0, 1),
                color: AppColors.dynamic10,
                blurRadius: 5.r,
                spreadRadius: 2.r,
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () async {
                if (!hasAccess) {
                  warningDialog(
                    text: "You don't have permission to access this section.",
                  );
                  return;
                }
                if (route.isEmpty) return;
                final dashboardBloc = context.read<DashboardBloc>();
                await Navigator.pushNamed(context, route);
                // Totals may have changed while the user was in that section.
                if (context.mounted)
                  dashboardBloc.add(const GetOverviewEvent());
              },
              borderRadius: BorderRadius.circular(14.r),
              child: Container(
                height: 110.h,
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 14.w),
                child: Column(
                  spacing: 6.h,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      height: 40.r,
                      width: 40.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.dynamic05,
                      ),
                      child: Center(
                        child: isIcon
                            ? HugeIcon(
                                icon: HugeIcons.strokeRoundedUserList,
                                size: 20.sp,
                                color: AppColors.dynamic60,
                              )
                            : SvgPicture.asset(
                                icon,
                                width: 20.w,
                                height: 20.h,
                                colorFilter: ColorFilter.mode(
                                  AppColors.dynamic60,
                                  BlendMode.srcIn,
                                ),
                              ),
                      ),
                    ),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        text: text,
                        style: TextStyles.smallRegular12(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OverviewWidget extends StatelessWidget {
  const OverviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final overview = state.overview;
        final loading = state.isFirstLoad;
        if (state.loadError case final error?) {
          return EmptyState.error(
            compact: true,
            message: error,
            onAction: () =>
                context.read<DashboardBloc>().add(const GetOverviewEvent()),
          );
        }
        return Column(
          spacing: 12.h,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 12.w,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: OverviewSubWidget(
                    title: "Total users",
                    loading: loading,
                    value: overview.totalUsers,
                    color: isDark() ? AppColors.navyBlue : AppColors.dynamic,
                    icon: AssetsSvgIcons.userGroup,
                  ),
                ),
                Expanded(
                  child: OverviewSubWidget(
                    title: "Total Referrals",
                    loading: loading,
                    value: overview.totalReferrals,
                    color: AppColors.orange,
                    icon: AssetsSvgIcons.stickyNote,
                  ),
                ),
              ],
            ),
            Row(
              spacing: 12.w,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: OverviewSubWidget(
                    // A count, not money: pending commissions usually have no
                    // amount set yet.
                    title: "Pending Commissions",
                    loading: loading,
                    value: overview.pendingCommissions,
                    color: AppColors.primary,
                    icon: AssetsSvgIcons.pound,
                  ),
                ),
                Expanded(
                  child: OverviewSubWidget(
                    title: "Paid Commission",
                    loading: loading,
                    value: overview.totalPaidSum,
                    prefix: "£",
                    color: AppColors.green,
                    icon: AssetsSvgIcons.checkCircle,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class OverviewSubWidget extends StatelessWidget {
  const OverviewSubWidget({
    super.key,
    required this.title,
    required this.value,
    this.prefix = "",
    this.loading = false,
    required this.icon,
    required this.color,
  });

  final String title;
  final num value;
  final String prefix;
  final bool loading;
  final String icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: surfaceColor(),
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 1),
            color: AppColors.dynamic10,
            blurRadius: 5.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40.r,
            width: 40.r,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: Center(
              child: SvgPicture.asset(
                icon,
                width: 20.w,
                height: 20.h,
                colorFilter: ColorFilter.mode(AppColors.white, BlendMode.srcIn),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          loading
              ? const Shimmer(child: Bone(width: 64, height: 23))
              : AnimatedCount(
                  value: value,
                  format: (value) => "$prefix${formatAmount(value)}",
                  style: TextStyles.titleSemiBold20(context),
                ),
          SizedBox(height: 4.h),
          RichText(
            text: TextSpan(
              text: title,
              style: TextStyles.smallRegular12(context, opacity: .75),
            ),
          ),
        ],
      ),
    );
  }
}
