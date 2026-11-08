// htmx drops 4xx answers; here they are shown in #msg, and any new request clears the message.
document.body.addEventListener("htmx:beforeSwap", (e) => {
  if (e.detail.xhr.status >= 400) {
    e.detail.shouldSwap = true;
    e.detail.target = document.getElementById("msg");
    e.detail.swapOverride = "innerHTML";
  }
});
document.body.addEventListener("htmx:beforeRequest", () => {
  document.getElementById("msg").textContent = "";
});
