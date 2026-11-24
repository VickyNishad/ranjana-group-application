import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/seo/page_meta.dart';
import '../../core/seo/seo_page.dart';
import '../../features/about/presentation/pages/about_page.dart';
import '../../features/careers/presentation/pages/career_page.dart';
import '../../features/careers/presentation/pages/job_details_page.dart';
import '../../features/contact/presentation/pages/contact_page.dart';
import '../../features/enquiry/domain/enquiry_request.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/industries/presentation/pages/industries_page.dart';
import '../../features/legal/presentation/pages/privacy_policy_page.dart';
import '../../features/legal/presentation/pages/terms_page.dart';
import '../../features/manufacturing/presentation/pages/manufacturing_page.dart';
import '../../features/news/presentation/pages/news_article_page.dart';
import '../../features/news/presentation/pages/news_page.dart';
import '../../features/partner/presentation/pages/partner_page.dart';
import '../../features/products/domain/entities/product_query.dart';
import '../../features/products/presentation/pages/product_details_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import '../../features/quality/presentation/pages/quality_page.dart';
import '../../features/shell/presentation/pages/not_found_page.dart';
import '../../features/shell/presentation/widgets/site_shell.dart';
import '../../features/sustainability/presentation/pages/sustainability_page.dart';
import '../theme/app_motion.dart';
import 'app_routes.dart';

/// App router, provided via Riverpod so tests can override the start location.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});

GoRouter createAppRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => SiteShell(
      location: state.uri.path,
      child: SeoPage(
        meta: PageMeta(
          title: 'Page Not Found',
          description: 'The requested page could not be found.',
          path: state.uri.path,
          noIndex: true,
        ),
        child: const NotFoundPage(),
      ),
    ),
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            SiteShell(location: state.uri.path, child: child),
        routes: [
          _route(AppRoutes.home, (_) => const HomePage()),
          _route(AppRoutes.about, (_) => const AboutPage()),
          _route(
            AppRoutes.products,
            (s) => ProductsPage(
              query: ProductQuery.fromParameters(s.uri.queryParameters),
            ),
          ),
          _route(
            AppRoutes.productDetails,
            (s) => ProductDetailsPage(slug: s.pathParameters['slug']!),
          ),
          _route(AppRoutes.manufacturing, (_) => const ManufacturingPage()),
          _route(AppRoutes.quality, (_) => const QualityPage()),
          _route(AppRoutes.sustainability, (_) => const SustainabilityPage()),
          _route(AppRoutes.industries, (_) => const IndustriesPage()),
          _route(AppRoutes.news, (_) => const NewsPage()),
          _route(
            AppRoutes.newsArticle,
            (s) => NewsArticlePage(slug: s.pathParameters['slug']!),
          ),
          _route(
            AppRoutes.contact,
            (s) => ContactPage(
              productSlug: s.uri.queryParameters['product'],
              requestType: s.uri.queryParameters['type'] == 'general'
                  ? RequestType.general
                  : RequestType.quote,
            ),
          ),
          _route(AppRoutes.partner, (_) => const PartnerPage()),
          _route(AppRoutes.career, (_) => const CareerPage()),
          _route(
            AppRoutes.careerJob,
            (s) => JobDetailsPage(slug: s.pathParameters['slug']!),
          ),
          _route(AppRoutes.privacy, (_) => const PrivacyPolicyPage()),
          _route(AppRoutes.terms, (_) => const TermsPage()),
        ],
      ),
    ],
  );
}

/// Builds a route whose page is wrapped with its SEO metadata and a subtle
/// fade transition (disabled when the user prefers reduced motion).
GoRoute _route(AppRoute route, Widget Function(GoRouterState) build) {
  return GoRoute(
    path: route.path,
    pageBuilder: (context, state) => CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: AppMotion.page,
      reverseTransitionDuration: AppMotion.pageReverse,
      transitionsBuilder: (context, animation, _, child) =>
          MediaQuery.disableAnimationsOf(context)
          ? child
          : FadeTransition(opacity: animation, child: child),
      child: SeoPage(
        meta: PageMeta(
          title: route.title,
          description: route.description,
          path: state.uri.path,
          isHome: route == AppRoutes.home,
        ),
        child: build(state),
      ),
    ),
  );
}
