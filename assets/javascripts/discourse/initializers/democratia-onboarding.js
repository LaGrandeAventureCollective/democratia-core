import { ajax } from "discourse/lib/ajax";
import { withPluginApi } from "discourse/lib/plugin-api";

let checking = false;

async function checkDemocratiaOnboarding(api) {
  const currentUser = api.getCurrentUser();

  if (!currentUser || currentUser.admin || checking) {
    return;
  }

  if (window.location.pathname.startsWith("/democratia/onboarding")) {
    return;
  }

  checking = true;

  try {
    const result = await ajax("/democratia/onboarding/status");

    if (!result.onboarding_completed) {
      window.location.assign("/democratia/onboarding");
    }
  } catch (error) {
    console.warn("Democratia onboarding check failed", error);
  } finally {
    checking = false;
  }
}

export default {
  name: "democratia-onboarding",

  initialize(container) {
    const siteSettings = container.lookup("service:site-settings");

    if (!siteSettings.democratia_core_enabled) {
      return;
    }

    withPluginApi((api) => {
      checkDemocratiaOnboarding(api);
      api.onPageChange(() => checkDemocratiaOnboarding(api));
    });
  },
};
