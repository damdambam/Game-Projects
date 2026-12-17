{{flutter_js}}
{{flutter_build_config}}

// 서비스 워커 없이 불러온다 (claude.ai 페이지 안에서는 서비스 워커를 쓸 수 없음)
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    const l = document.getElementById('loading');
    if (l) l.remove();
    await appRunner.runApp();
  }
});
