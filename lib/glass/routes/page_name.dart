/// 命名路由名统一在这里定义，避免在 app_pages.dart 与各跳转调用处硬编码路径。
abstract final class PageName {
  static const home = '/home';

  static const barToolbar = '/bar/toolbar';
  static const barAddWallet = '/bar/add-wallet';
  static const barShare = '/bar/share';
  static const barSearch = '/bar/search';
  static const barDetail = '/bar/detail';
  static const barMenu = '/bar/menu';
  static const barBack = '/bar/back';
  static const barChoice = '/bar/choice';
  static const barSlider = '/bar/slider';

  static const labConfirmSend = '/lab/confirm-send';
  static const labSuccess = '/lab/success';
  static const labReceipt = '/lab/receipt';
  static const labFailed = '/lab/failed';
}
