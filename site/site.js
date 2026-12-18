// Phone menu: the button opens and closes it; Escape closes it. This site loads nothing else and talks to no other server.
(function () {
  var btn = document.getElementById("menu-btn"), nav = document.getElementById("mobile-nav");
  if (!btn || !nav) return;
  function set(on) { nav.classList.toggle("open", on); btn.setAttribute("aria-expanded", on ? "true" : "false"); btn.setAttribute("aria-label", on ? "Close menu" : "Open menu"); }
  btn.addEventListener("click", function () { set(!nav.classList.contains("open")); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape") set(false); });
  nav.addEventListener("click", function (e) { if (e.target.closest("a")) set(false); });
})();
