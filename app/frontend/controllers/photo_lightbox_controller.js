import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "image", "caption"]

  open(event) {
    const btn = event.currentTarget
    this.imageTarget.src = btn.dataset.src
    this.imageTarget.alt = btn.dataset.caption || "Photo"
    this.captionTarget.textContent = btn.dataset.caption || ""
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  stopPropagation(event) {
    event.stopPropagation()
  }
}
