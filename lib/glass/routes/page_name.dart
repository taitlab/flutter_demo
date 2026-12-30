/// 命名路由名统一在这里定义，避免在 app_pages.dart 与各跳转调用处硬编码路径。
abstract final class PageName {
  static const home = '/home';

  static const barToolbar = '/morph/toolbar';
  static const barAddWallet = '/morph/add-wallet';
  static const barShare = '/morph/share';
  static const barSearch = '/morph/search';
  static const barDetail = '/morph/detail';
  static const barMenu = '/morph/menu';
  static const barBack = '/morph/back';
  static const barChoice = '/morph/choice';
  static const barSlider = '/morph/slider';

  static const labConfirmSend = '/effect/confirm-send';
  static const labSuccess = '/effect/success';
  static const labReceipt = '/effect/receipt';
  static const labFailed = '/effect/failed';
}
