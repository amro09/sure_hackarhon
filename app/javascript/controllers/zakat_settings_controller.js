import { Controller } from "@hotwired/stimulus";

// Zakat settings form: shows only the rules the selected methodology leaves
// to the member, and opens the advanced section when it is needed. A hidden
// rule's field is disabled so it submits nothing, never a blank over a saved
// choice.
export default class extends Controller {
  static targets = ["methodology", "rules", "rule", "advanced"];

  connect() {
    this.update();
  }

  update() {
    const methodology = this.methodologyTarget.value;
    let visible = 0;

    for (const rule of this.ruleTargets) {
      const positioned = (rule.dataset.positionedIn || "")
        .split(" ")
        .filter(Boolean);
      const show = !positioned.includes(methodology);
      rule.hidden = !show;
      for (const field of rule.querySelectorAll("select, input")) {
        field.disabled = !show;
      }
      if (show) visible += 1;
    }

    if (this.hasRulesTarget) this.rulesTarget.hidden = visible === 0;
    if (methodology === "custom" && this.hasAdvancedTarget) {
      this.advancedTarget.open = true;
    }
  }

  openAdvanced(event) {
    if (!this.hasAdvancedTarget) return;

    event.preventDefault();
    this.advancedTarget.open = true;
    const field = document.getElementById(event.currentTarget.hash.slice(1));
    if (field) {
      field.scrollIntoView({ block: "center" });
      field.focus();
    }
  }
}
