import { Controller } from "@hotwired/stimulus"

// Auto-scrolls to the latest comment when new ones stream in via Turbo.
export default class extends Controller {
  static values = { promptId: Number }

  connect() {
    this.observer = new MutationObserver(() => this.scrollToBottom())
    const list = document.getElementById("comments")
    if (list) this.observer.observe(list, { childList: true })
  }

  disconnect() {
    this.observer?.disconnect()
  }

  scrollToBottom() {
    const list = document.getElementById("comments")
    if (list) list.scrollTop = list.scrollHeight
  }
}
