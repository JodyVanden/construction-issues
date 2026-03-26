import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "previews"]

  preview() {
    this.previewsTarget.innerHTML = ""
    const files = Array.from(this.inputTarget.files)

    files.forEach((file) => {
      const reader = new FileReader()
      reader.onload = (e) => {
        const img = document.createElement("img")
        img.src = e.target.result
        img.style.maxWidth = "120px"
        img.style.maxHeight = "120px"
        img.style.objectFit = "cover"
        this.previewsTarget.appendChild(img)
      }
      reader.readAsDataURL(file)
    })
  }
}
