import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { on } from "@ember/modifier";
import { ajax } from "discourse/lib/ajax";

export default class DemocratiaOnboarding extends Component {
  @tracked step = this.args.progress.onboarding_step ?? 0;
  @tracked saving = false;
  @tracked error = false;

  get savingOrFinished() {
    return this.saving || this.step >= 4;
  }

  @action
  async nextStep() {
    if (this.saving) {
      return;
    }

    this.saving = true;
    this.error = false;

    try {
      const result = await ajax("/democratia/onboarding/progress", {
        type: "PUT",
        data: { step: this.step + 1 },
      });

      this.step = result.onboarding_step;
    } catch {
      this.error = true;
    } finally {
      this.saving = false;
    }
  }

  <template>
    <div class="democratia-onboarding">
      <h1>Bienvenue dans La Grande Aventure Collective</h1>

      <p>Étape actuelle : {{this.step}}</p>

      {{#if this.error}}
        <p>Impossible de sauvegarder la progression.</p>
      {{/if}}

      <button
        type="button"
        class="btn btn-primary"
        disabled={{this.savingOrFinished}}
        {{on "click" this.nextStep}}
      >
        Étape suivante
      </button>
    </div>
  </template>
}
