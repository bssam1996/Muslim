enum WebPushBrowserKind {
  appleMobile,
  chrome,
  edge,
  firefox,
  safari,
  samsungInternet,
  opera,
  other,
}

class WebPushBrowserInfo {
  const WebPushBrowserInfo(this.kind, {this.android = false});

  factory WebPushBrowserInfo.detect({
    required String userAgent,
    required String platform,
    required int maxTouchPoints,
  }) {
    final agent = userAgent.toLowerCase();
    final appleMobile =
        RegExp(r'iphone|ipad|ipod').hasMatch(agent) ||
        (platform == 'MacIntel' && maxTouchPoints > 1);
    if (appleMobile) {
      return const WebPushBrowserInfo(WebPushBrowserKind.appleMobile);
    }
    final kind = switch (agent) {
      _ when RegExp(r'edg(?:e|a)?/').hasMatch(agent) => WebPushBrowserKind.edge,
      _ when agent.contains('samsungbrowser/') =>
        WebPushBrowserKind.samsungInternet,
      _ when agent.contains('opr/') || agent.contains('opera/') =>
        WebPushBrowserKind.opera,
      _ when agent.contains('firefox/') => WebPushBrowserKind.firefox,
      _ when agent.contains('chrome/') || agent.contains('chromium/') =>
        WebPushBrowserKind.chrome,
      _ when agent.contains('safari/') => WebPushBrowserKind.safari,
      _ => WebPushBrowserKind.other,
    };
    return WebPushBrowserInfo(kind, android: agent.contains('android'));
  }

  final WebPushBrowserKind kind;
  final bool android;
}
