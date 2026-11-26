(() => {
  let pendingPrompt;
  let installed = false;
  window.addEventListener('beforeinstallprompt', event => {
    event.preventDefault();
    pendingPrompt = event;
  });
  window.addEventListener('appinstalled', () => {
    pendingPrompt = null;
    installed = true;
  });

  window.unlockInstallAvailable = () => window.isSecureContext && !installed &&
    !matchMedia('(display-mode: standalone)').matches && !navigator.standalone;

  window.unlockInstall = async () => {
    const prompt = pendingPrompt;
    if (prompt) {
      pendingPrompt = null;
      try {
        await prompt.prompt();
        return (await prompt.userChoice).outcome;
      } catch {
        // A browser may invalidate an install event after navigation.
      }
    }
    const ios = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
      (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
    return ios ? 'installIos' : 'installBrowser';
  };

  if (document.currentScript.hasAttribute('data-offline') && 'serviceWorker' in navigator) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register(new URL('offline-worker.js', document.baseURI), {
        updateViaCache: 'none',
      }).catch(error => console.warn('Offline registration failed', error));
    });
  }
})();
